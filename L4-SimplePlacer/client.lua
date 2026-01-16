local isPlacing = false
local currentProp = nil
local currentHeading = 0.0
local currentCoords = vector3(0, 0, 0)
local propModel = nil

-- Configuration for movement modes
local modes = {
    { name = "NORMAL", move = 0.05, rot = 1.0 },
    { name = "FAST",   move = 0.25, rot = 4.0 },
    { name = "DETAIL", move = 0.005, rot = 0.1 }
}
local currentModeIndex = 1

local function SpawnProp(model)
    local hash = GetHashKey(model)
    RequestModel(hash)
    while not HasModelLoaded(hash) do
        Wait(10)
    end

    local ped = PlayerPedId()
    local offset = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.0, 0.0)
    
    local prop = CreateObject(hash, offset.x, offset.y, offset.z, false, false, false)
    SetEntityCollision(prop, false, false)
    SetEntityAlpha(prop, 200, false)
    FreezeEntityPosition(prop, true)
    
    return prop
end

local function StartPlacer(model)
    if isPlacing then 
        print("Already placing a prop!")
        return 
    end

    propModel = model
    currentProp = SpawnProp(model)
    
    if DoesEntityExist(currentProp) then
        isPlacing = true
        currentCoords = GetEntityCoords(currentProp)
        currentHeading = GetEntityHeading(currentProp)
        currentModeIndex = 1 
        
        -- Show UI
        SendNUIMessage({
            type = 'setShow',
            status = true,
            model = model
        })
        SendNUIMessage({
            type = 'updateMode',
            mode = modes[currentModeIndex].name
        })

        CreateThread(function()
            while isPlacing do
                Wait(0)
                
                SendNUIMessage({
                    type = 'updateCoords',
                    coords = currentCoords,
                    heading = currentHeading
                })
                
                DisableControlAction(0, 30, true) 
                DisableControlAction(0, 31, true) 
                DisableControlAction(0, 44, true) 
                DisableControlAction(0, 24, true) 
                DisableControlAction(0, 25, true) 
                DisableControlAction(0, 19, true) 
                DisableControlAction(0, 38, true) 
                
                if IsDisabledControlJustPressed(0, 19) then 
                    currentModeIndex = currentModeIndex + 1
                    if currentModeIndex > #modes then
                        currentModeIndex = 1
                    end
                    SendNUIMessage({
                        type = 'updateMode',
                        mode = modes[currentModeIndex].name
                    })
                end

                local speed = modes[currentModeIndex].move
                local rotSpeed = modes[currentModeIndex].rot
                
                local changed = false

                -- Movement X/Y
                if IsControlPressed(0, 172) then 
                    currentCoords = vector3(currentCoords.x, currentCoords.y + speed, currentCoords.z)
                    changed = true
                end
                if IsControlPressed(0, 173) then 
                    currentCoords = vector3(currentCoords.x, currentCoords.y - speed, currentCoords.z)
                    changed = true
                end
                if IsControlPressed(0, 174) then 
                    currentCoords = vector3(currentCoords.x - speed, currentCoords.y, currentCoords.z)
                    changed = true
                end
                if IsControlPressed(0, 175) then 
                    currentCoords = vector3(currentCoords.x + speed, currentCoords.y, currentCoords.z)
                    changed = true
                end

                -- Movement Z
                if IsControlPressed(0, 10) then 
                    currentCoords = vector3(currentCoords.x, currentCoords.y, currentCoords.z + speed)
                    changed = true
                end
                if IsControlPressed(0, 11) then 
                    currentCoords = vector3(currentCoords.x, currentCoords.y, currentCoords.z - speed)
                    changed = true
                end

                -- Rotation
                if IsDisabledControlPressed(0, 44) then 
                    currentHeading = currentHeading - rotSpeed
                    changed = true
                end
                if IsDisabledControlPressed(0, 38) then 
                    currentHeading = currentHeading + rotSpeed
                    changed = true
                end

                if changed then
                    if currentHeading >= 360.0 then currentHeading = currentHeading - 360.0 end
                    if currentHeading < 0.0 then currentHeading = currentHeading + 360.0 end

                    SetEntityCoords(currentProp, currentCoords.x, currentCoords.y, currentCoords.z, false, false, false, false)
                    SetEntityHeading(currentProp, currentHeading)
                end

                -- Confirm / Cancel
                if IsDisabledControlJustPressed(0, 191) or IsControlJustPressed(0, 191) then 
                    TriggerServerEvent('L4-SimplePlacer:save', propModel, currentCoords, currentHeading)
                    DeleteEntity(currentProp)
                    isPlacing = false
                    currentProp = nil
                    
                    SendNUIMessage({ type = 'setShow', status = false })
                end

                if IsControlJustPressed(0, 177) then 
                    DeleteEntity(currentProp)
                    isPlacing = false
                    currentProp = nil
                    
                    SendNUIMessage({ type = 'setShow', status = false })
                    print("Cancelled placement")
                end
            end
        end)
    else
        print("Failed to spawn model: " .. model)
    end
end

local spawnedProps = {}

local function DeleteAllSpawnedProps()
    for _, prop in ipairs(spawnedProps) do
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end
    spawnedProps = {}
end

local function RefreshProps(propsData)
    DeleteAllSpawnedProps()
    
    for _, data in ipairs(propsData) do
        local hash = GetHashKey(data.model)
        RequestModel(hash)
        while not HasModelLoaded(hash) do
            Wait(10)
        end
        
        local x = data.coords.x
        local y = data.coords.y
        local z = data.coords.z
        local h = data.heading
        
        local prop = CreateObject(hash, x, y, z, false, false, false)
        SetEntityCoords(prop, x, y, z, false, false, false, false) 
        SetEntityHeading(prop, h)
        FreezeEntityPosition(prop, true)
        SetEntityAsMissionEntity(prop, true, true) 
        
        table.insert(spawnedProps, prop)
    end
end

RegisterNetEvent('L4-SimplePlacer:updateProps')
AddEventHandler('L4-SimplePlacer:updateProps', function(propsData)
    RefreshProps(propsData)
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    TriggerServerEvent('L4-SimplePlacer:requestProps')
end)

CreateThread(function()
    TriggerServerEvent('L4-SimplePlacer:requestProps')
end)

-- Delete Mode Logic

local isDeleting = false
local deleteMarkerColor = { r = 255, g = 0, b = 0, a = 150 }

local function RaycastFromCamera(distance)
    local cameraRotation = GetGameplayCamRot()
    local cameraCoord = GetGameplayCamCoord()
    local direction = RotationToDirection(cameraRotation)
    local destination = { 
        x = cameraCoord.x + direction.x * distance, 
        y = cameraCoord.y + direction.y * distance, 
        z = cameraCoord.z + direction.z * distance 
    }
    local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x, destination.y, destination.z, -1, PlayerPedId(), 0))
    return b, c, e
end

function RotationToDirection(rotation)
    local adjustedRotation = { 
        x = (math.pi / 180) * rotation.x, 
        y = (math.pi / 180) * rotation.y, 
        z = (math.pi / 180) * rotation.z 
    }
    local direction = { 
        x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
        y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)), 
        z = math.sin(adjustedRotation.x) 
    }
    return direction
end

local function StartDeleter()
    if isDeleting or isPlacing then return end
    isDeleting = true
    

    SendNUIMessage({ type = 'showDeleteConfirm', status = true })

    CreateThread(function()
        while isDeleting do
            Wait(0)
            
            DisableControlAction(0, 24, true) 
            DisableControlAction(0, 25, true) 
            
            local hit, coords, entity = RaycastFromCamera(10.0)
            
            if hit == 1 then
                DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.2, 0.2, 0.2, deleteMarkerColor.r, deleteMarkerColor.g, deleteMarkerColor.b, deleteMarkerColor.a, false, true, 2, nil, nil, false)
                
                local isPlacedProp = false
                for _, p in ipairs(spawnedProps) do
                    if p == entity then isPlacedProp = true break end
                end
                
                if isPlacedProp then
                    DrawMarker(28, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, 0.3, 0.3, 0.3, 0, 255, 0, 200, false, true, 2, nil, nil, false)
                    
                    if IsControlJustPressed(0, 191) then 
                        local model = GetEntityModel(entity)
                        local propCoords = GetEntityCoords(entity)
                        
                        TriggerServerEvent('L4-SimplePlacer:deleteProp', model, propCoords)

                        Wait(200) 
                    end
                end
            end
            
            if IsControlJustPressed(0, 177) then 
                isDeleting = false
                SendNUIMessage({ type = 'showDeleteConfirm', status = false })

            end
        end
    end)
end

RegisterNetEvent('L4-SimplePlacer:client:openPlacer')
AddEventHandler('L4-SimplePlacer:client:openPlacer', function(modelName)
    StartPlacer(modelName)
end)

RegisterNetEvent('L4-SimplePlacer:client:toggleDelete')
AddEventHandler('L4-SimplePlacer:client:toggleDelete', function()
    StartDeleter()
end)


