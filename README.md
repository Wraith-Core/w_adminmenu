# w_adminmenu

Clean, open-source **RedM Admin Menu** built 100% with **`w_lib`** native interfaces (`lib.registerContext`, `lib.inputDialog`, `lib.alertDialog`, `lib.notify`, `lib.showTextUI`, `lib.setClipboard`) for **Wraith Framework RedM**.

Zero custom NUI frames, 100% server-authoritative permission checks, and full English & Arabic localization.

## Features

- **Admin Tools & Self:** Noclip (camera-aligned flight), God Mode, Invisibility, Heal/Revive Self, Teleport to Waypoint, Teleport to Coordinates, Quick Town Teleports, Horse/Wagon Spawner, Delete Nearby Entity.
- **Online Players:** Live player list with Character Summary, Heal & Revive, Go To, Bring, Spectate, Freeze/Unfreeze, Open Player Inventory (`w_inventory`), Give Item, Manage Cash/Bank, Set Job & Grade, Set Gang & Grade, Kick, and Ban (`w_core`).
- **World & Server:** Server-wide Announcements (`w_hud`), Weather Presets, Time of Day, Freeze Time, Dynamic Weather, Blackout (`w_weathersync`), and Active Bans viewer + Unban.
- **Developer Tools:** Live Coordinates Overlay (`lib.showTextUI`) and one-click clipboard copy (`vec3`, `vec4`, Lua table).

## Installation

1. Place `w_adminmenu` in `resources/[wraith]/w_adminmenu`.
2. Add `ensure w_adminmenu` to `server.cfg` (after `w_lib` and `w_core`).
3. Grant access via ACE in `permissions.cfg` (included by default for `group.admin` / `group.god`):
   ```cfg
   add_ace group.admin w_adminmenu.open allow
   ```

## Usage

- Press **`F10`** (default keybind) or type **`/admin`** in chat.
- Customize the command, keybind, towns, weather presets, and spawn presets in [`config.lua`](config.lua).

## License

MIT — © Wraith Studio
