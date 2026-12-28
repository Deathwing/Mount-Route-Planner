# Mount Route Planner: Mounts, Pets & Toys

Open `/mrp` to plan a trip for missing mounts, toys and pets. Mount Route Planner checks your collection, current location and travel options, then puts the next stops on your world map.

![Mount Route Planner showing the next stops and rewards](https://raw.githubusercontent.com/Deathwing/Mount-Route-Planner/main/Screenshots/Gallery_8.png)

## Quick start

1. Open the planner with `/mrp` or the minimap button. Let it scan your collection.
2. Choose mounts, toys and pets where available. Narrow your list by expansion, source type or faction.
3. Open the world map and follow the numbered pins. Each step shows the next reward and how to get there.
4. Type `/mrp route` to recalculate after changing plans. Enable **Auto-Advance** to move on as you complete steps.

## Installation

The [CurseForge download](https://www.curseforge.com/wow/addons/mount-route-planner) includes everything in one folder. [Wago](https://addons.wago.io/addons/mount-route-planner) and [WoWInterface](https://www.wowinterface.com/downloads/info27171-MountRoutePlanner.html) include the companion folders. [Mount Route Planner Data](https://www.curseforge.com/wow/addons/mount-route-planner-data) provides separate updates to sources and route steps.

For a manual install, choose one option from [GitHub Releases](https://github.com/Deathwing/Mount-Route-Planner/releases).

- **One folder** — `MountRoutePlanner_Embedded.zip`.
- **Separate folders in one download** — `MountRoutePlanner_Bundled.zip`.
- **Separate downloads** — for the full set, install `MountRoutePlanner.zip`, `MountRoutePlannerData.zip`, `FarstriderLib.zip` and `FarstriderLibData.zip`.

Extract the folders into your client's `Interface/AddOns` directory and restart the game.

## Supported clients and languages

- **Retail, Mists of Pandaria Classic, Cataclysm Classic, Wrath Classic and WoW Forever** support mount, toy and pet routes.
- **TBC Anniversary and Classic Era** support mount routes.
- On **Classic Era, TBC Anniversary and WoW Forever**, open a flight master's map so the planner can learn which flight paths your character knows.

The interface has English, German, Russian, Simplified Chinese and Traditional Chinese translations. Coverage varies and some text remains in English. Other client languages use English for the planner.

## Features

### Plan the route

The planner connects stops on the world map and highlights your current step. It considers travel options such as hearthstones, mage teleports and portals. It can skip collected rewards, locked bosses and instances, and steps that do not apply to your current location.

![Numbered route pins and connecting lines on the world map](https://raw.githubusercontent.com/Deathwing/Mount-Route-Planner/main/Screenshots/Gallery_7.png)

### Prepare for the trip

Check the list of helpful travel items before leaving town. The planner flags missing items and abilities that could shorten the trip. For directions, choose the built-in waypoint option or use TomTom if you have it installed.

![Helpful items window with missing travel items](https://raw.githubusercontent.com/Deathwing/Mount-Route-Planner/main/Screenshots/Gallery_6.png)

### Collect along the way

Watch for nearby alerts for world bosses, rares, treasures, quests and vendors. Use the target button where available. Toy and pet routes also include holiday sources on supported clients. On Retail and Mists of Pandaria Classic, each zone's wild pets share one pet battle stop, with pins for known spawn locations.

## Commands

- `/mrp` opens or closes the planner. `/mrp settings` opens its settings.
- `/mrp route` recalculates the route. `/mrp reset` returns to the first step.
- `/mrp waypoint waypoint` selects built-in waypoints. `/mrp waypoint tomtom` selects TomTom and `/mrp waypoint none` turns directions off.
- `/mrp versions` shows addon and library versions. `/mrp update` shows download links and `/mrp changelog` reopens the release notes.

## Help and feedback

Join [Discord](https://discord.gg/TrJFGcah7z) for help or suggestions. For an incorrect route, include your client, the mount, toy or pet, the step and the output of `/mrp versions`.

[Changelog](https://github.com/Deathwing/Mount-Route-Planner/blob/main/CHANGELOG.md) · [Source code](https://github.com/Deathwing/Mount-Route-Planner) · [Mount Route Planner Data](https://www.curseforge.com/wow/addons/mount-route-planner-data)

## Related addons

[FarstriderLib](https://www.curseforge.com/wow/addons/farstriderlib) and [FarstriderLib Data](https://www.curseforge.com/wow/addons/farstriderlib-data) provide travel information for the planner. [Achievements](https://www.curseforge.com/wow/addons/achievements-addon) tracks character goals on Classic Era, TBC Anniversary and WoW Forever.
