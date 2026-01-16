local function LoadProps()
    local resourceName = GetCurrentResourceName()
    local content = LoadResourceFile(resourceName, "props.json")
    if content then
        return json.decode(content) or {}
    else
        return {}
    end
end

local function SaveProps(props)
    local resourceName = GetCurrentResourceName()
    SaveResourceFile(resourceName, "props.json", json.encode(props, { indent = true }), -1)
end

RegisterNetEvent('L4-SimplePlacer:save')
AddEventHandler('L4-SimplePlacer:save', function(model, coords, heading)
    local src = source
    local props = LoadProps()
    
    local newProp = {
        model = model,
        coords = { x = coords.x, y = coords.y, z = coords.z },
        heading = heading
    }
    
    table.insert(props, newProp)
    SaveProps(props)
    
    print("^2[L4-SimplePlacer] Saved prop: " .. model .. "^0")
    
    TriggerClientEvent('L4-SimplePlacer:updateProps', -1, props)
end)

RegisterNetEvent('L4-SimplePlacer:deleteProp')
AddEventHandler('L4-SimplePlacer:deleteProp', function(model, coords)
    local props = LoadProps()
    local foundIndex = nil

    for i, p in ipairs(props) do
        local pHash = GetHashKey(p.model)
        if pHash == model or p.model == model then
            local pCoords = vector3(p.coords.x, p.coords.y, p.coords.z)
            local targetCoords = vector3(coords.x, coords.y, coords.z)
            if #(pCoords - targetCoords) < 1.0 then 
                foundIndex = i
                break
            end
        end
    end

    if foundIndex then
        table.remove(props, foundIndex)
        SaveProps(props)
        TriggerClientEvent('L4-SimplePlacer:updateProps', -1, props)

    end
end)

RegisterNetEvent('L4-SimplePlacer:requestProps')
AddEventHandler('L4-SimplePlacer:requestProps', function()
    local src = source
    local props = LoadProps()
    TriggerClientEvent('L4-SimplePlacer:updateProps', src, props)
end)

-- Admin Commands
RegisterCommand('placer', function(source, args, rawCommand)
    if IsPlayerAceAllowed(source, "command.placer") then
        local modelName = args[1]
        if not modelName then
            TriggerClientEvent('chat:addMessage', source, { args = { "^1SYSTEM", "Usage: /placer [modelName]" } })
            return
        end
        TriggerClientEvent('L4-SimplePlacer:client:openPlacer', source, modelName)
    else
        TriggerClientEvent('chat:addMessage', source, { args = { "^1SYSTEM", "Access Denied." } })
    end
end, true)

RegisterCommand('placerdel', function(source, args, rawCommand)
    if IsPlayerAceAllowed(source, "command.placer") then
        TriggerClientEvent('L4-SimplePlacer:client:toggleDelete', source)
    else
        TriggerClientEvent('chat:addMessage', source, { args = { "^1SYSTEM", "Access Denied." } })
    end
end, true)
