# L4-SimplePlacer

## Installation

1.  Download and put the `L4-SimplePlacer` folder into your `resources` directory 
2.  Add the following to your `server.cfg`:
    ```cfg
    ensure L4-SimplePlacer
    add_ace group.admin command.placer allow
    ```
    *Note: You must grant the `command.placer` permission to allow access to the commands.*

## Commands

| Command | Description |
| `/placer [modelName]` | Spawns the specified prop in placement mode. |
| `/placerdel` | Toggles Delete Mode to remove placed props. |

**Example:** `/placer prop_vending_machine`

## Controls

### Placement Mode
| Key | Action |
| **Arrow Keys** | Move Prop (X / Y) |
| **Page Up / Down** | Adjust Height (Z) |
| **Q / E** | Rotate Prop (Left / Right) |
| **Left Alt** | **Cycle Speed Mode** (Normal / Fast / Detail) |
| **Enter** | **Save** and Place Prop |
| **Backspace / Esc** | Cancel Placement |

### Delete Mode
1.  Run `/placerdel`.
2.  Aim at a prop.
    *   **Red Marker** = No valid prop.
    *   **Green Marker** = Valid prop selected.
3.  Press **ENTER** to Delete the prop.
4.  Press **ESC** to Exit Delete Mode.

## Configuration
-   **Props**: Saved data is located in `props.json`. Do not edit manually unless the server is stopped, as the file is overwritten by the server script.

## Support
Created by **L4-Scripts**.
