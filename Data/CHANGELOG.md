# Changelog

## 1.5.10

### Changes
- WoW Forever routes now cover Felsteed, Dreadsteed and the Venomhide Ravasaur.
- Lindormi lists 16 more mounts on Retail. Updated vendor prices and Brawler's Guild rank requirements.

## 1.5.9

### New Features
- Pet routes for Retail, MoP, Cata and Wrath Classic and WoW Forever
- Wild pet stops in Retail and MoP Classic group pets by zone and mark known spawn locations

### Changes
- More vendor prices for pets and toys
- `MRPData_API.origin` names the addon whose copy of the data is running

## 1.5.8

### New Features
- Toy routes for Retail, MoP, Cata and Wrath Classic and WoW Forever
- Steps list toys next to mounts, with their faction, holiday and profession requirements

## 1.5.7

### New Features
- Routes for Protoform mounts, boss-drop profession recipes and more rare and open-world mounts

### Fixes
- Racial mount reputation on Classic Era and TBC, MoP Classic trainers and tribute mounts, rare spawn spots

### Changes
- WoW Forever: raid mounts hidden until raids open

## 1.5.6

### New Features
- Routes for profession mounts, Warlock and Paladin class quests, and the Patch 12.1.7 mounts

### Fixes
- Per-version vendor prices, owned-mount items, and faction, class, race and reputation requirements
- Many more mounts routed in every game version, including Netherwing drakes and Forever vendor mounts

## 1.5.5

### Fixes
- The Hulking Deathroc (Violet Mistake) pin now sits at the Pool of Mixed Monstrosities in the House of Plagues, Maldraxxus 58.5, 74.2, instead of up by the House of Eyes. The step explains how to summon the rare (add 30 Oozing Ingredients, equal parts Viscous Oil and Mephitic Goo), and rare alerts now match it by its NPC ID
- Temple of Ahn'Qiraj: on Classic Era and WoW Forever the step is no longer named Ruins of Ahn'Qiraj
- Stratholme: the pin now marks the Service Entrance on Classic Era and TBC (it was about 200 yards off) and on WoW Forever (about 100 yards off)
- Classic Era, WoW Forever, TBC and Wrath: the pins for Veron Amberstill and Milli Featherwhistle in Dun Morogh (about 350 yards off) and Lelanai in Darnassus (about 130 yards off) now sit at the vendors. On WoW Forever the same goes for Harb Clawhoof in Mulgore and Lieutenant Karter in Stormwind (150 to 175 yards off), and on Wrath for Lieutenant Karter (about 150 yards off); on TBC and Wrath, Doomwalker and Historian Ma'di moved about 40 yards
- Wrath and Cataclysm Classic: The Culling of Stratholme, and Dragon Soul on Cataclysm Classic, are pinned on the Tanaris map; they pointed at a map those clients do not have

## 1.5.4

### Fixes
- Classic versions now point Pinto and Timber Wolf at the Pinto Bridle and Horn of the Timber Wolf sold by the vendors instead of old unobtainable items

### Changes
- Added support for Interface 120105 (Patch 12.1.5)
- Added support for World of Warcraft: Forever (Interface 16001) with Forever mount and step data, including the Galestrider vendor on Zephras Isle and the Pack Kodo quartermasters
- When more than one copy from this release or later is installed, the newest one is used; copies from before this release still take precedence

## 1.5.3

### Changes
- Added support for Interface 120100 (Patch 12.1.0) and updated all data to the 12.1.0 game build
- Added steps for the new 12.1 mounts: The Coiled Isle rares, Ral'kala (Prey), the Gnarldor Isle delve treasure, Zul'jarra's Forces and Captain Tokka vendors, the Spirit of Tok'jara questline, Altar of Fangs, and The Venomous Abyss
- Removed mounts that are no longer obtainable: Carcinized Zerethsteed, Spectral Hawkstrider, and Lucent Hawkstrider

## 1.5.2

### Changes
- Added support for Interface 11509

## 1.5.1

### Fixes
- Midnight open-world, treasure, vendor, and quest steps are now tagged with the Midnight expansion instead of The War Within, so they respect the expansion filter

### Changes
- Added support for Interface 20506
- Updated data sources

## 1.5.0

### Fixes
- The Confiscated Cultist's Bag (Void-Scarred Lynx) now resolves to the Nightfall daily turn-in in Hallowfall instead of Voidstorm
- Void-Scarred Gryphon, Void-Forged Stallion, Void-Scarred Pack Mother, and Void-Scarred Windrider now point to the correct Horrific Visions of Stormwind/Orgrimmar instead of Voidstorm
- Zul'Aman mounts and treasures (Magovu, Honored Warrior's Cache, Abandoned Ritual Skull) now use the Zul'Aman map instead of Harandar
- The Sun Festival's Painted Roc is now flagged as a Midnight mount so it respects the expansion filter

### Added
- Added how-to-obtain notes for the Vicious Saddle and Mark of Honor vendor mounts

### Changes
- Removed Brawler's Burly Basilisk and Bruce, which are no longer obtainable
- Updated data sources

## 1.4.3

### Changes
- Added support for Interface 120007

### Added
- Added Mists of Pandaria Phase 5 (Siege of Orgrimmar) mounts: Heavenly Onyx Cloud Serpent, Vicious Warsaber, Vicious Skeletal Warhorse, Ashhide Mushan Beast, and Thundering Onyx Cloud Serpent

## 1.4.2

### Changes
- Added support for Interface 50504

## 1.4.1

### Changes
- Updated for TBC Phase 2

## 1.4.0

### Fixes
- Fixed issues with timewalking steps
- Fixed issues with some alliance / horde specific steps showing for the wrong faction

## 1.3.0

### Changes
- Updated for build 12.0.5

## 1.2.0

### Fixes
- Wizard's Sanctum enter/exit edge is no longer incorrectly flagged as a hub transit skip, ensuring the step is visible in routes

### Added
- Added 7 missing holiday mounts: Love Witch's Sweeper, Spring Butterfly, Brewfest Bomber, Minion of Grumpus, The Headless Horseman's Ghoulish Charger, Illidari Doomhawk, and Azure Worldchiller
- Added Historian Ma'di (WoW Anniversary vendor) and Izzy Hollyfizzle (Feast of Winter Veil vendor) as new open-world step sources
- Added source name aliases for Doomwalker and Feast of Winter Veil to resolve mounts through alternative vendors

### Fixes
- Fixed 5 obtainable mounts being incorrectly filtered out by the legacy Flag 64 check in the export pipeline
- Corrected the generated Forbidden Reach UI map ID from `2107` to `2151` for the Storykeeper Ashekh vendor data and related step output

## 1.1.0

### Changes
- Introduced `MRPData_API` as a stable, versioned public API surface with UPPER_CASE keys (`DUNGEONS`, `RAIDS`, `WORLD_BOSSES`, `OPEN_WORLD`, `STEPS`)
- Moved version guard check from `_G.MRPData` to `MRPData_API`
- Added `MRPData~Types.lua` containing all type definitions previously located in MRP_Steps.lua and MRP_Data.lua

## 1.0.0

### Initial release
