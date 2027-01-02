# Mount Route Planner

## [v2.9.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.9.1) (2027-01-02)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.9.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- WoW Forever now includes routes for Felsteed, Dreadsteed and the Venomhide Ravasaur.
- Lindormi lists 16 more mounts on Retail. Updated vendor prices and Brawler's Guild ranks.
- Holiday stops follow realm time. Winter Veil alerts stop for each gift you claim. Timewalking vendors and difficulties refresh without a reload.
- Collecting mounts, toys or pets updates your route even with the planner closed. Collecting several at once no longer skips the next stop.
- Auto-Skip moves past claimed chests even when your collection takes a moment to update.
- Classic keeps learned flight paths when both standalone and embedded travel data are loaded. Choosing a Pandaren faction preserves your filters.

## [v2.9.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.9.0) (2026-12-28)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.9.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- Plan routes for missing pets on Retail, MoP, Cata, Wrath Classic and WoW Forever.
- Find pets from vendors, drops, quests, treasures, dungeon and raid bosses and holiday events.
- Retail and MoP Classic group wild pets by zone and mark known spawn locations on the map.
- Filter by mounts, toys and pets, and get nearby alerts for pet sources.

### Fixes
- The minimap button stays where you drag it, and world map pins are back on MoP Classic.

### Changes
- Vendor tooltips show more prices and flag absent holiday vendors. Popups wait until you’re resting.

## [v2.8.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.8.0) (2026-12-11)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.8.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- Toys: routes now include toys you have not collected yet, in Retail, MoP, Cata and Wrath Classic and WoW Forever.
- Toy stops cover vendors, rares, bosses, quests, treasures, reputation caches, holidays and crafted toys.
- The filter menu can show mounts, toys or both.
- Shift + Left-click a toy to open the Toy Box, and the rare alert also announces toy sources.

## [v2.7.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.7.1) (2026-12-09)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.7.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- Routes for the Zereth Mortis Protoform mounts and profession mounts whose recipe drops from a boss.
- More rare and open-world mounts are routed, such as Dune Scavenger and Elusive Quickhoof.

### Fixes
- Classic Era and TBC: racial mounts show the Exalted reputation other races need.
- MoP Classic: Flying Machine and Flying Carpet trainers, and the Trial of the Crusader tribute mounts.
- Corrected rare spawn spots, and more Brown Horse vendors in Classic versions.

### Changes
- WoW Forever: raid mounts stay hidden until raids open.

## [v2.7.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.7.0) (2026-12-04)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.7.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- Crafted, fished and Archaeology mounts now route to their trainer or recipe, with the skill needed.
- Warlock and Paladin class mount quests are routed, and class-only mounts show only for that class.
- Patch 12.1.7: the Talebound shop mounts at the Traveling Raven and the Winter Veil Greench mount.

### Fixes
- Classic versions show each vendor's real price and recognize mounts you already own.
- Many more mounts are routed in every game version, and the other faction's vendors are hidden.
- Reputation, race, Darkmoon Faire and Noblegarden requirements are now shown and respected.

## [v2.6.2](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.6.2) (2026-12-03)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.6.2) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Support for WoW Patch 12.1.7.

## [v2.6.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.6.1) (2026-11-25)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.6.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Fixes
- WoW Forever: Mount Route Planner no longer answers its own version check.

## [v2.6.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.6.0) (2026-11-18)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.6.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- **Flight paths on Classic Era, WoW Forever and TBC Classic.** Travel routing now uses the flight paths your character knows, including connecting flights, with realistic flight times. The game does not report the flight paths you know, so flight masters count as known once you have opened their flight map; until then routes do not use flight paths, and when a route runs on a continent where your character has no flight data yet, a chat message asks you to talk to a flight master there once.

### Fixes
- On Classic Era, WoW Forever, TBC, Wrath and Cataclysm Classic, route travel times now use mount speeds for your level (flying speeds on Cataclysm Classic from level 60) and allow for terrain, so boats, zeppelins, portals, flights and your hearthstone are suggested when they save time. On Classic Era, WoW Forever and TBC, routes between towns that a known flight connects (for example Ironforge and Menethil Harbor, also right after a Hearthstone) fly from the flight master you are near instead of riding over the mountains.
- Routes use your Hearthstone or Astral Recall when it lands close to where you are going. A Horde mage in Orgrimmar with the Hearthstone set to Cenarion Hold who planned a route to the Temple of Ahn'Qiraj was told to create a portal to Thunder Bluff and ride from there to Silithus; the route now starts with the Hearthstone to Cenarion Hold.
- Hearthstones, Astral Recall and teleport items with a cooldown of 15 minutes or more are only used when they save more than about a minute, so a long cooldown is not spent on a few seconds. For example, on Cataclysm and Mists Classic, Razor Hill to Orgrimmar now rides instead of hearthing to Orgrimmar.
- Hearthstone routing on Classic Era, WoW Forever, TBC and Wrath now works when you are bound at Valley of Trials, Shadowglen, Thunderbrew Distillery, Craftsmen's Terrace, Grom'gol Base Camp or Ammen Vale, or at the inns of Goldshire, Kharanos, Brill, Dolanaar, Razor Hill, Bloodhoof Village, The Crossroads, Feathermoon Stronghold, Darnassus, Azure Watch and Falconwing Square. A Hearthstone set at Theramore Isle, Grom'gol Base Camp or Feathermoon Stronghold no longer counts as landing at Brackenwall Village, Rebel Camp or Camp Mojache. New characters can use the Hearthstone before setting it at an inn: Northshire Valley counts as Northshire Abbey, and Deathknell, Camp Narache, Coldridge Valley and Sunstrider Isle count as Brill, Bloodhoof Village, Kharanos and Falconwing Square.
- More inns work with Hearthstone routing: Fairbreeze Village on TBC and Wrath; Cenarion Refuge (it counts as Swamprat Post, the nearest flight master) and the Lower City inn in Shattrath from TBC on; the inns of New Agamand and Vengeance Landing from Wrath on; The Commons in Ironforge, Talonbranch Glade and the Northwatch Expedition Base Camp inn on Cataclysm Classic, Mists Classic and retail; the Sri-La Inn on Mists Classic and retail; and on retail the Salty Sailor, Scarlet Raven, Pig and Whistle and Broken Keel taverns, World's End Tavern in Shattrath, The Exobar, Nighthaven Inn, The Cat and the Shaman in Thunder Bluff, The Keggary in the Shrine of Two Moons, The Wyvern's Tail in Orgrimmar, the Stormwind Embassy (not on French clients, where it has the same name as the Orgrimmar Embassy), Throm'var, the Weaver's Lair, the Howling Ridge and the Bronze Enclave. Some bind points counted as another town and now land where you set them: Valgarde, Westguard Inn, Moa'ki Harbor and Westfall Brigade Encampment from Wrath on; Lion's Pride Inn (it counted as Northshire Abbey instead of Goldshire), The Farstrider Lodge, Falconwing Inn, Fallowmere Inn, Nordrassil Inn, Speedbarge Bar and Schnottz's Hostel from Cataclysm Classic on; Paw'don Village, The Drunken Hozen and Valiant Rest on Mists Classic and retail; Stormshield (it counted as Warspear), Fort Wrynn, Vol'mar Hold, Greywatch Barracks, Prepfoot Compound, Zul'jan Ruins, Seekers' Vista and Har'alnor Den on retail.
- Route steps now appear on the zone map instead of the continent map, so TomTom arrows and map pins land on the right spot.
- Travel routing on Classic Era, WoW Forever, TBC and Wrath: Horde routes use the Orgrimmar zeppelins at the tower in Durotar (to Undercity and Grom'gol, and on Wrath to Thunder Bluff and Borean Tundra). Alliance routes to Teldrassil and Darnassus take the Auberdine boat and the Rut'theran Village teleporter instead of walking across the sea.
- Wrath and Cataclysm Classic routes no longer send you walking up into Dalaran. They use the Violet Stand teleport crystal (after "Learning to Leave and Return: the Magical Way"), the city's portals or, on Cataclysm Classic from level 60, flying.
- TBC Classic no longer suggests the capital portals to the Blasted Lands or the Stair of Destiny portals in Hellfire Peninsula, which only arrived in later expansions (the Stair portals are also gone on Wrath, Cataclysm and Mists Classic). Cataclysm and Mists Classic no longer suggest the Shattrath and Dalaran portals that Cataclysm removed, and Alliance routes there use the Shattrath and Dalaran portals to Stormwind again.
- Classic: mages are no longer sent through Create a portal to Darnassus, which used retail's landing spot in north Darkshore, and Classic clients no longer load the retail-only Void Elf portals.
- Routes no longer suggest a teleport spell, Create a portal, your Hearthstone or a teleport item that lands in the zone or city you are already in. A mage in Orgrimmar's Cleft of Shadow was told to cast Teleport: Orgrimmar to reach a vendor in Orgrimmar; the route now walks there.
- On Classic Era, WoW Forever, TBC, Wrath and Cataclysm Classic, mage teleports and portals, which cost a rune, are only suggested when they save about half a minute or more.
- Mages who know a teleport, such as Teleport: Thunder Bluff, are told to cast it instead of Create a portal to the same city. Create a portal is only suggested when you know just the portal. On Cataclysm and Mists Classic, Teleport: Tol Barad lands at your faction's base camp instead of the middle of the peninsula.
- Travel routing on Cataclysm Classic now knows the guild cloaks (Wrap of Unity, Shroud of Cooperation, Cloak of Coordination); they were written with retail map IDs and were silently ignored there.
- Retail: routes from Stormwind use the Wizard's Sanctum portals again (Boralus, Valdrakken, Silvermoon, the Exodar, Shattrath, the Jade Forest, Azsuna, Dornogal), as long as your character can use them; the Boralus portal needs the Battle for Azeroth intro, a Kul Tiran or level 40. The boats to Boralus and the Waking Shores keep the game's own travel time.
- Retail: returning from your house plot is planned from the spot you go back to instead of your Hearthstone location.
- The Hulking Deathroc step now points at the Pool of Mixed Monstrosities in the House of Plagues (Maldraxxus 58.5, 74.2), where Violet Mistake is summoned with 30 Oozing Ingredients (equal parts Viscous Oil and Mephitic Goo), instead of the House of Eyes. Rare alerts now also match it by NPC ID.
- Temple of Ahn'Qiraj: on Classic Era and WoW Forever the step is now called "Ahn'Qiraj Temple", the game's own name for the raid, instead of "Ruins of Ahn'Qiraj". The Stratholme pin marks the Service Entrance on Classic Era, TBC and WoW Forever (it was 100 to 200 yards off).
- The pins for Veron Amberstill and Milli Featherwhistle in Dun Morogh and Lelanai in Darnassus sit at the vendors on Classic Era, WoW Forever, TBC and Wrath, as do Harb Clawhoof in Mulgore on WoW Forever and Lieutenant Karter in Stormwind on WoW Forever and Wrath. On Wrath and Cataclysm Classic, The Culling of Stratholme (and Dragon Soul on Cataclysm Classic) is pinned on the Tanaris map instead of a map those clients do not have.
- The route no longer resets in mid-air while you are on a flight path; it is planned again after you land and whenever newly learned flight paths, a level-up or a data update change the travel network. Fear, charm or mind control ending no longer re-plans it.
- Your saved route order is planned again once after a mount data update or when step locations change. Before, an order saved long ago was never planned again, even after steps had moved. Each character's route is planned once more after this update. Logging in inside a dungeon or raid on Classic Era or WoW Forever no longer causes a Lua error when that happens.
- Inside a dungeon or raid, the route to a step outside it is now planned on every game version: the first step is "Leave <instance name>", and the route continues from the instance's entrance, for example from the Cleft of Shadow in Orgrimmar when you are in Ragefire Chasm. When your Hearthstone, Astral Recall, a mage teleport or a teleport item is quicker, the route starts with it right inside the instance instead, for example "Use Hearthstone to Cenarion Hold" from Ragefire Chasm on the way to the Temple of Ahn'Qiraj. Before, routes started from the middle of the surrounding map, and Classic Era and WoW Forever, where the game hides your position in instances, said "You can't reach this destination.". Steps in the instance you are in still say "Run the instance". WoW Forever's own dungeons, such as The Drowned City and Blackmaw Hold, are left through their entrances too. Only where the entrance is not known, such as Manor Mistmantle on WoW Forever and the Season of Discovery dungeons and raids, the step says "Leave the instance to see your route.". Inside your house on retail, the route still starts with Return from Plot.
- `/mrp versions` no longer says "embedded in Mount Route Planner" when the active FarstriderLib or data copy comes from another addon.
- Steps your character cannot use right now, such as Lelanai in Darnassus on a Horde character or a holiday vendor outside the holiday, no longer say "You can't reach this destination" or plan a route there; only the requirement is shown. On Classic versions and WoW Forever, a destination you cannot reach now just says "You can't reach this destination." without the retail hint about Campaign progress.
- Reputation requirements are checked correctly. On Classic versions, Drake Dealer Hurlunk is no longer skipped once you are Revered with the Netherwing, and the requirement names the faction instead of a number. On retail and WoW Forever, Trinket in Highmountain, Drake Dealer Hurlunk, Okamache and Huey Sunnydale count as available only once you reach the required standing, not with any amount of reputation.
- WoW Forever and retail: in dungeons, raids, delves and Mythic+ the game hides some information from addons, such as creature names, cooldowns, auras and the calendar. Mount Route Planner no longer runs into Lua errors there: rare alerts skip creatures whose name and ID are hidden, holiday and timewalking steps use what was known before you entered, and teleport spells are still offered when the game shows them as ready. If you log in or reload there, holiday steps count as available and timewalking steps are hidden until the game shows your buffs again (after the fight, the encounter or the instance); timewalking difficulties are no longer left out for the rest of the session. On retail, portals that need a buff, such as the portal to the Fel Hammer, are no longer left out of routes until the next login.
- Route steps call the Deeprun Tram between Stormwind and Ironforge the Deeprun Tram instead of a portal.

## [v2.5.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.5.0) (2026-11-10)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.5.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### New Features
- **World of Warcraft: Forever support.** Mount Route Planner loads on Forever (Interface 16001) with mount, step, zone and waypoint data generated from Forever's own game build. Routes know Forever's new travel links: the Powderfuse Port boat to Steamwheedle Port and the faction skycutters to Zephras Isle (Alliance via the Dalaran ruins, Horde via Mulgore). Route steps cover the Galestrider vendor Genn Fairweather on Zephras Isle and the Pack Kodo quartermasters (Okamache in the Barrens, Huey Sunnydale in Redridge Mountains). As on retail, the Waypoint option uses the game's own map pin, and teleport spells are not suggested while you are in combat. Forever has no Encounter Journal, so the "Right-click to view in Encounter Journal" hint is not shown there, and the bundled HereBeDragons library is updated so world map pins land in the right place.
- **One download on CurseForge.** The CurseForge file now carries FarstriderLib and the data packages inside the Mount Route Planner folder. When a copy from this release or later is also installed separately, the newest one is used. Separately installed copies released before this one (FarstriderLib 1.4.3 or earlier, data packages dated before 2026-11-10) still take precedence, so update or remove them. `/mrp versions` shows which copy is active, with FarstriderLib as 1.x.y and the data packages by release date.

### Fixes
- Route directions ("Take the portal to …", "Take the boat from … to …") are now in French on French clients. The translation existed but was never loaded. ([FarstriderLib#3](https://github.com/Deathwing/FarstriderLib/pull/3), thanks @Neogeekmo)
- Classic versions now point Pinto and Timber Wolf at the Pinto Bridle and Horn of the Timber Wolf sold by the vendors instead of old unobtainable items.
- Travel routing on Classic Era, TBC, Wrath and Cataclysm Classic now knows connections that were written with retail map IDs and were silently ignored on those clients. On all four: the Deeprun Tram, mage teleports, the Everlook and Gadgetzan Dimensional Ripper and Ultrasafe Transporter, Atiesh, Teleport: Moonglade, the Lunar Festival Invitation and the Menethil Harbor–Theramore boat. From TBC on: the Blasted Lands, Shattrath and Exodar–Darnassus portals, the Orb of Translocation to Silvermoon, the Blessed Medallion of Karabor and the Area 52 and Toshley's Station Ripper and Transporter. On Wrath and Cataclysm Classic: Death Gate, the Dalaran portals, the Menethil Harbor–Valgarde and Stormwind–Borean Tundra boats, the Shattered Sun Staging Area flight paths and the Sholazar Basin–Un'Goro Crater portal, plus Boots of the Bay on Wrath. On Cataclysm Classic: the Booty Bay–Ratchet boat and the Orgrimmar zeppelins.
- Chat channels stay in order. The addon could re-join its discovery channel although the game had already restored it at login, which hands the channel number back and can push General and Trade down. It now waits until the game has restored your cached channels and only joins when it is not already a member of any of its channels, so it never sits in two of them.
- Fixed the WoWInterface button sticking out of the "update available" window. The download-source buttons now sit in a two-per-row grid, and the window is sized to fit them. CurseForge is now listed first and preselected, and the update chat message mentions WoWInterface too.

### Changes
- Added support for Interface 120105 (Patch 12.1.5)

## [v2.4.5](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.5) (2026-08-12)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.5) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Fixes
- Route lines and direction arrows are no longer hidden by explored map areas on retail; they now render above the map exploration textures but below the route pins (thanks Neko-Chan for the report and suggested fix!)

### Changes
- Added support for Patch 12.1.0 (Interface 120100) and updated all data to the 12.1.0 game build
- Added the new 12.1 mounts with routes and steps: The Coiled Isle rares (Ruby Writhe, Topaz Skyfang), Ral'kala prey boss (Hexflame Reaver), Gnarldor Isle delve treasure (Delver's Arcane Golem), Zul'jarra's Forces and Captain Tokka vendors (Indigo Coiled Horror, Violet-Backed Skyfang, Sea-Dwelling Isle Serpent, Caustic Venomfang), the Spirit of Tok'jara questline, Altar of Fangs (The Writhing Brood, Mythic) and The Venomous Abyss (Primeval Skyfriend, Mythic)
- Removed mounts that are no longer obtainable: Carcinized Zerethsteed (Leading Motives quest removed), Spectral Hawkstrider and Lucent Hawkstrider (Windrunner Spire and Magisters' Terrace rotated out of the Season 2 Mythic+ pool)
- Version discovery now works across the open world, not just within your guild or group, so update reminders reach more players.

## [v2.4.4](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.4) (2026-07-24)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.4) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- The update-available and changelog popups now only appear while you are resting (in an inn or city) instead of anywhere out of combat, so they no longer interrupt you in the open world.
- Added a `/mrp versions` command that prints the versions of Mount Route Planner and its bundled components (FarstriderLib and, if installed, the data packages), and notes when a newer version has been seen from other players.

## [v2.4.3](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.3) (2026-07-23)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.3) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added support for Interface 11509 (Classic Era 1.15.9)

## [v2.4.2](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.2) (2026-07-22)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.2) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added low-volume guild/group version discovery and an `/mrp update` source chooser with official GitHub, CurseForge, and Wago download links.
- Release tags now produce installable GitHub assets and publish the bundled addon family to Wago while retaining split dependency packages on CurseForge.

## [v2.4.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.1) (2026-07-16)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Fixes
- Travel routing no longer sends Alliance characters through Horde-only transports (Grom'gol/Undercity zeppelins, Ruins of Lordaeron portals); a 12.0.7 data format change had silently dropped all faction restrictions from the travel graph (FarstriderLib #1)
- Fixed a taint issue in the world map route overlay that could block Blizzard's own map pins (`ADDON_ACTION_BLOCKED` on `SetPassThroughButtons` when targeting rares) and cause "secret number value" errors when hovering points of interest
- The "Hide Minimap Button" checkbox and the "Recalculate Route" button no longer overlap in the settings panel
- Route pins are now visible on the fullscreen world map on classic clients (TBC Anniversary, Mists); they were previously rendered behind the map because those clients move the maximized map to a higher frame strata
- The Waypoint System dropdown and checkboxes now show their current values the first time the settings panel is opened after login
- Midnight open-world, treasure, vendor, and quest steps (Ritual Sites, Zul'Aman/Eversong/Harandar/Voidstorm rares, Silvermoon vendors, and more) are now correctly tagged as Midnight content, so they respect the expansion filter instead of showing as The War Within

### Changes
- Added support for Interface 20506
- Updated data sources
- Updated Russian (ruRU) localization (thanks ZamestoTV) (#19)

## [v2.4.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.4.0) (2026-06-27)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.4.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added an option to hide the minimap button (Settings → Mount Route Planner); the panel can still be opened with `/mrp`
- Travel routing now suggests the Silvermoon City portal to Stormwind for Alliance characters

### Fixes
- Engineering-only travel toys (Wormhole Generators, Dimensional Rippers, Ultrasafe Transporters) are no longer suggested to characters who cannot use them, by deferring to the game's own toy usability check
- The Confiscated Cultist's Bag (Void-Scarred Lynx) now points to the Nightfall daily turn-in in Hallowfall instead of Voidstorm
- The Void-Scarred Gryphon, Void-Forged Stallion, Void-Scarred Pack Mother, and Void-Scarred Windrider now point to the correct Horrific Visions of Stormwind/Orgrimmar instead of Voidstorm
- Zul'Aman mounts and treasures (Magovu, Honored Warrior's Cache, Abandoned Ritual Skull) now use the Zul'Aman map instead of Harandar
- The Sun Festival's Painted Roc is now flagged as a Midnight mount so it respects the expansion filter
- Fixed a taint error in holiday detection where comparing the calendar event type could spread taint into Blizzard's map and tooltip code (#18, #17)
- The Mobile Telemancy Beacon is no longer suggested outside Suramar, where it cannot be used (#15)

### Changes
- Added how-to-obtain notes for the Vicious Saddle and Mark of Honor vendor mounts
- Removed Brawler's Burly Basilisk and Bruce, which are no longer obtainable
- Added 12.0.7 entries and updated data sources
- Updated Russian (ruRU) localization (thanks ZamestoTV) (#16)

## [v2.3.4](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.3.4) (2026-06-12)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.3.4) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added support for Interface 120007

## [v2.3.3](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.3.3) (2026-05-24)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.3.3) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added support for Interface 50504

## [v2.3.2](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.3.2) (2026-05-17)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.3.2) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Updated for TBC Phase 2

## [v2.3.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.3.1) (2026-04-30)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.3.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Replaced the "Use TomTom for waypoints" checkbox with a Waypoint System dropdown offering three options: None, Waypoint (Blizzard's built-in map pin), and TomTom
- Existing settings are migrated automatically: previously enabled maps to TomTom, previously disabled maps to Waypoint
- `/mrp tomtom on|off` is now deprecated and prints a warning; use `/mrp waypoint none|waypoint|tomtom` instead
- Updated Russian (ruRU) localization (thanks ZamestoTV)

## [v2.3.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.3.0) (2026-04-26)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.3.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added Timewalking filter: steps tied to specific Timewalking events (Classic, TBC, Wrath, Cata, MoP, WoD, Legion, BfA, Shadowlands) are automatically shown or hidden based on the currently active event
- Added Shadowlands Timewalking detection
- Added `MRP_API.Frames` exposing references to key addon frames (main frame, alert frame, warning frame, changelog frame, and options frames) for external addon use

### Changes
- Timewalking detection result is now cached and refreshed at the top of each hour to reduce redundant polling
- Changelog window now closes with the Escape key
- Changelog frame is no longer a named global; frame references are exposed through `MRP.Frames` instead

## [v2.2.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.2.1) (2026-04-20)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.2.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added explicit in-game changelog versioning so patch-only releases can reuse the previous popup notes without showing a new changelog automatically

## [v2.2.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.2.0) (2026-04-14)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.2.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added holiday and condition-based filters (Love is in the Air, Brewfest, Hallow's End, Feast of Winter Veil, WoW Anniversary, and more)
- Filter dropdowns now automatically hide options that have no matching steps in the loaded data

### Changes
- Added 7 missing holiday mounts: Love Witch's Sweeper, Spring Butterfly, Brewfest Bomber, Minion of Grumpus, The Headless Horseman's Ghoulish Charger, Illidari Doomhawk, and Azure Worldchiller
- Added Historian Ma'di (Anniversary vendor) and Izzy Hollyfizzle (Winter Veil vendor) as new step sources

### Bug Fixes
- Fixed restricted-identity errors from nearby rare alerts in delves and similar content where unit GUIDs or names can be secret ([#11](https://github.com/Deathwing/Mount-Route-Planner/issues/11))

## [v2.1.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.1.0) (2026-04-12)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.1.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added table-driven setup issue detection with clear, actionable warnings when required companion addons are missing or outdated

### Changes
- Introduced a stable public API (`MRP_API`) exposing DATA, FARSTRIDER, and Rebuild for external addons
- Replaced direct global access to `MRPData`, `FarstriderLib`, and `FarstriderLibData` with proxy-based abstraction layers (`MRP.Data`, `MRP.Farstrider`) that fall back to safe defaults when dependencies are absent
- Moved all data key names to UPPER_CASE (`DUNGEONS`, `RAIDS`, `WORLD_BOSSES`, `OPEN_WORLD`, `STEPS`) for API consistency
- Moved player housing event handling from MRP into FarstriderLibData where it belongs
- Relocated `GetPlayerLocation` from Util to Route and added `Util.HasData`, `Util.HasFarstrider`, `Util.HasFarstriderData` helpers
- Removed named global frame identifiers (`MRP_Frame`, `MRP_FilterDropdown`, `MRP_MinimapButton`, sliders) in favor of anonymous frames

### Improvements
- Added `Core:Rebuild()` to allow full re-initialization after data updates
- Added `UI:IsShown()` for cleaner visibility checks
- Softened the unreachable destination message ("might be required" instead of "required")

### Bug Fixes
- Fixed heavy lag spikes from nearby rare alerts in crowded areas, especially with nameplates enabled

## [v2.0.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v2.0.0) (2026-04-10)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v2.0.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added an in-game changelog popup that shows after updates and can be reopened with `/mrp changelog`
- Added brand-new support for Vanilla, TBC, Wrath, and Cataclysm clients; before 2.0.0, Mount Route Planner only supported Mists and Retail
- Added a world map route overview with numbered pins, clustering, arrows, and current-step guidance
- Added nearby source alerts for world bosses, open-world rares, quests, treasures, and vendors, including a target button and scan macro support
- Added route recalculation plus persisted baseline route ordering
- Added faction-aware filters, condition-gated step handling, quest-chain progress tracking, and housing teleport or return actions where supported

### Changes
- Switched mount, step, and travel data loading to generated `MRPData` and `FarstriderLib` exports instead of the legacy hardcoded tables
- Expanded the step model to cover open-world mechanics, vendor costs, quest chains, targetable NPC names, and multi-flavor compatibility data
- Reworked the shared data and packaging flow so all supported flavors ship from one common source of truth

### Improvements
- Improved Classic and Anniversary compatibility with safer mount collection fallbacks, lazy route validation, and guards around newer APIs
- Improved tooltips and progress states for vendors, treasures, quests, helpful items, and difficulty guidance
- Improved world map rendering by using native map pin pooling and dedicated route art assets

### Bug Fixes
- Fixed Classic clients returning nil mount collection data and hiding valid route steps
- Fixed waypoint and travel export gaps across non-Standard flavors
- Fixed stale saved route orders after data updates by recalculating invalid baselines automatically

## [v1.2.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.2.1) (2026-01-24)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.2.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Bug Fixes
- Fixed several smaller issues with the Midnight pre-patch

## [v1.2.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.2.0) (2026-01-23)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.2.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added Reset Instances button for repeatable instances

### Changes
- Updated to support the Midnight pre-patch
- Various fixes and improvements
- Overall data updates

## [v1.1.6](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.6) (2025-08-26)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.6) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added chinese (China/Taiwan) translation (thanks to fang2hou)

### Changes
- Updated russian translation (thanks to ZamestoTV)

## [v1.1.5](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.5) (2025-08-12)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.5) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added more items

## [v1.1.4](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.4) (2025-08-05)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.4) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Bug Fixes
- Fixed an issue when TomTom is enabled, rendering the pathfinding unusable

## [v1.1.3](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.3) (2025-08-04)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.3) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added support for patch 11.2.0
- Added option to ignore specific helpful items
- Action options are now using ingame tooltips for spells and items

### Bug Fixes
- Fixed an edge case when pathfinding was not available
- Fixed an issue when the mount icon was not available
- Fixed an issue with 'Ultrasafe Transporter: Gadgetzan'
- Clicking info icons will no longer close the main frame

### Changes
- Mount notes are now having a clear indicator and display at the bottom of the tooltip

## [v1.1.2](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.2) (2025-08-02)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.2) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- AutoSkip and AutoAdvance are now saved per character
- Added option to filter out all LFR content
- Added Kirin Tor teleport items (#7, thanks to @Kebabpizza)

### Bug Fixes
- Fixed an issue while being inside pvp content (#8)
- Fixed issues with cooldowns of items
- Fixed an issue with the hearthstone
- Fixed location marker for Rukhmar
- Fixed entrance detection for Ny'alotha

## [v1.1.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.1) (2025-07-27)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added more hearthstone locations for main cities

### Bug Fixes
- Fixed an issue with the minimap button and main frame to reset with each UI reload
- Fixed an issue with minimap button not being shown in some cases
- Fixed an issue with item names and buttons

## [v1.1.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.1.0) (2025-07-27)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.1.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Added support for Mists of Pandaria Classic
- Added support for over a dozen of teleportation items
- Added support for showing missing teleport items from the inventory

![Helpful Items Warning](Screenshots/Gallery_6.png)

### Bug Fixes
- Fixed an issue with Blizzard waypoints not being drawn on some maps (i.e. Dalaran)
- Fixed an issue with buttons while being in combat
- Fixed an issue with the usability of items (i.e. Hearthstone charges)
- Fixed an issue with world boss steps advancing without the need of completion
- Fixed an issue with pathfinding in Shadowlands
- Fixed an issue with pathfinding using Tol Barad for Eastern Kingdom routes
- Fixed an issue with many waypoints not having correct conditions

## [v1.0.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.0.1) (2025-07-23)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.0.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Bug Fixes
- Fixed an issue with unresolvable Binding Locations for the Hearthstone
- Fixed an issue with referencing developer tools

## [v1.0.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v1.0.0) (2025-07-23)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v1.0.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Added
- Full removal of dependency on Simple Armory.
  - The addon now independently checks for missing mounts from the user's account.
  - Introduced dynamic filtering and step tracking.
- New dynamic navigation system:
  - Utilizes a Dijkstra algorithm to determine the most efficient route to the next objective.
  - Supports travel abilities including hearthstones and mage teleports/portals.
  - Initial implementation; edge cases are still being refined.
- Full localization support (still localization missing so)

### Changed
- Step display now includes all difficulties a mount can drop on.
- Added warnings for incorrect difficulty settings during step progression.

### Improved
- Major "backend" refactor to improve scalability and stability.

## [v0.3.2](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v0.3.2) (2025-07-16)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v0.3.2) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Bug Fixes
- Added missing Zandalar Teleporter for Horde characters

## [v0.3.1](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v0.3.1) (2025-07-16)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v0.3.1) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Bug Fixes
- Fixed issues related to importing the new content format

## [v0.3.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v0.3.0) (2025-07-07)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v0.3.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Waypoints are now saved only within the session, applies to both TomTom and Blizzard's waypoint system.
- TomTom will no longer print out debug messages about waypoints.
- TomTom is now enabled by default. You can disable it in the settings.

### Bug Fixes
- Player's TomTom waypoints will no longer be removed by Mount Route Planner in some cases.

## [v0.2.0](https://github.com/Deathwing/Mount-Route-Planner/releases/tag/v0.2.0) (2025-07-07)
[Full Changelog](https://github.com/Deathwing/Mount-Route-Planner/commits/v0.2.0) [Previous Releases](https://github.com/Deathwing/Mount-Route-Planner/releases)

### Changes
- Added russian translation (thanks to ZamestoTV)
- Added german translation
- Overall clean up of the project (removed a lot of global vars…)

### Bug Fixes
- Fixed an issue preventing data from Firefox to be imported correctly
- Fixed an issue where Boss names didn't match correctly (i.e. ‘Spine of Deathwing’ for ‘Deathwing’)
- Fixed multiple issues related to clients not running the English locale (no icons shown, item actions were not working, mounts not found, etc.)
