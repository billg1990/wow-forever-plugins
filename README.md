# wow-forever-plugins

Small addons for **World of Warcraft: Forever** (interface `16001`).

| Addon | What it does |
|---|---|
| **WayCommand** | `/way 45.2 67.8` puts a map pin at those coordinates on your current map. No TomTom needed. |
| **EnglishLinks** | Shift-clicking an item or quest into chat inserts its **English** name, even if your game is in another language. Hold **Alt** as well (Shift+Alt+click) to keep your own language. `/englinks` turns it on/off. |
| **ItemLevelTooltip** | Adds an "Item Level N" line to the tooltip of gear, so you see the item level and not just the required level. |
| **Dungeon Maps** *(by KullThran, not ours)* | Dungeon and raid floor plans on the world map (M) and minimap, with your position and the bosses. `/dmaps` opens its atlas. |
| **SquareMap** | Makes the minimap square with a thin dark border, so you see the corners the round one cuts off. `/squaremap` switches between square and round. |
| **MyAddons** | `/myaddons` lists your addons, one per line, with their main command. |
| **Rares** | Silver stars on zone maps wherever a rare can spawn (hover one for its name and level), and an alert with a sound when a rare is actually near you. `/rares` lists the rares in your zone. |
| **SellJunk** | Sells all your grey (junk) items when you talk to a merchant, and tells you how much you got. `/selljunk` turns it on/off. |
| **Gathering** | `/gt mining silver` shows on the world map every spot where silver can spawn in the zone you're in, so you can plan a route. `/gt` lists what you can look for, `/gt mining` lists the ores here, `/gt clear` removes the spots. |
| **EasyFishing** | One key to fish. `/ef` (or `/easyfishing`) turns it on: press **F** to cast, press it again to reel in. Turn it off and F goes back to your normal spell. |

Forgot a command? `/myaddons` (the **MyAddons** addon) lists all your addons with their main command.

Forgot how one works? Every addon has a help command that says what it does and lists its commands:
`/way help`, `/englinks help`, `/ilvl help`, `/ef help`, `/gt help`, `/selljunk help`, `/rares help`, `/squaremap help`.

## Install

Copy the `WayCommand`, `EnglishLinks`, `ItemLevelTooltip`, `EasyFishing`, `Gathering`, `SellJunk`, `Rares`, `MyAddons`, `SquareMap` and `DungeonMaps` folders into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

Then restart the game (or `/reload`) and make sure they're enabled in the AddOns list.

## Notes

- **Dungeon Maps** is a third-party addon by KullThran ([GitHub](https://github.com/KullThran/DungeonMaps), [CurseForge](https://www.curseforge.com/wow/addons/dungeon-maps)), included here as an unmodified copy of version 1.8.2 so everything installs from one place. Its own license is in `DungeonMaps/LICENSE` and allows unmodified copies with the license and folder structure kept, so **don't edit anything in that folder**.
  - To update it to a newer release: `tools/update_dungeon_maps.sh v1.8.3` (use the new version's tag).
  - By default it shares the boss positions it learns in Forever's own dungeons with other players of the addon; a checkbox on its welcome screen turns that off. Party members who also have it see each other on the map.
- **SquareMap**
  - The game's header bar (tracking button, zone name, clock, calendar) stays and sits just above the square; the mail icon shows in the map's top-left corner. The zoom buttons are hidden: zoom with the mouse wheel over the map.
  - It works with the game's Edit Mode settings for the minimap (size, header underneath, rotate, coordinates). With "rotate minimap" on there is no north arrow, because that's part of the round frame.
  - Addons that put buttons around the minimap are told it's square, so they follow its edge.
- **Rares**
  - Stars only appear on zone maps (like Elwynn Forest), never on continent or world maps. They show where a rare *can* spawn, from [QuestieDB](https://github.com/Questie/QuestieDB)'s Forever data, not whether it's up right now.
  - Alerts come from the game itself, so there are no false alarms, but the game only shows a rare when its nameplate appears or you target or mouse over it. Turn on enemy nameplates (V) for the best range; Rares raises the nameplate range while alerts are on and puts it back when you turn them off. Each rare alerts once.
  - `/rares map` and `/rares alerts` turn each part on or off. `/rares test` plays a test alert.
  - To refresh the data: `python3 tools/generate_rare_data.py`
- **Gathering**
  - Works for Mining and Herbalism. `/gathering` is the same as `/gt`. You can leave out the category (`/gt silver`), type just the start of a name (`/gt thor`), and use English names or your game's language.
  - Only one thing is shown at a time: a new command replaces the last one. The spots are for the zone you're in, and go away when you leave it.
  - The spots are every place a node *can* spawn (from [QuestieDB](https://github.com/Questie/QuestieDB)'s Forever data), not where one is right now. The game spreads a few nodes over many spots, and rare ores like silver and gold share their spots with other ores, so most spots are empty or hold something else at any moment. Use them to see the pattern and plan a route.
  - To refresh the data: `python3 tools/generate_gathering_data.py`
- **EasyFishing**
  - `/ef` turns it on or off. `/ef key G` changes the key (default F). `/ef sound 80` sets how loud sound effects get while fishing (default 100%, the game's maximum). `/ef help` lists the commands.
  - While it's on, the key is taken over on top of your normal binding; your saved key bindings aren't changed. Turning it off, `/reload`ing or logging out gives the key back.
  - The second press uses the game's Interact key to reel in, so it needs a client that has the Interact key ("Interact with Target" in Key Bindings).
  - When combat starts, the key goes back to normal straight away, and returns to fishing when combat ends. Your fishing pole stays equipped during combat; WoW doesn't let addons swap weapons then.
  - Turning it on equips your fishing pole and turns up sound effects. Turning it off puts your weapons and sound settings back. If you log out or the game closes while it's on, they're put back on your next login.

- **EnglishLinks** keeps its English names in `EnglishLinks/Data/`. If an item or quest isn't in that data, the link is sent unchanged.
  - Item names: the Forever client's own item table (English), exported from [wago.tools](https://wago.tools).
  - Quest names: [QuestieDB](https://github.com/Questie/QuestieDB)'s Forever quest data. It currently only has the original (vanilla) quests, so quests new in Forever stay in your language.
  - Items whose name has an extra part, such as "of the Bear", are left unchanged rather than sent with the wrong name.
  - To refresh the data after a patch: `python3 tools/generate_english_names.py`
- If Blizzard bumps the interface number in a patch, the addons show as "out of date". Check the new number in game with `/dump select(4, GetBuildInfo())` and update the `## Interface:` line in each `.toc` file.
