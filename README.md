# wow-forever-plugins

Small addons for **World of Warcraft: Forever** (interface `16001`).

| Addon | What it does |
|---|---|
| **WayCommand** | `/way 45.2 67.8` puts a map pin at those coordinates on your current map. No TomTom needed. |
| **EnglishLinks** | Shift-clicking an item or quest into chat inserts its **English** name, even if your game is in another language. Hold **Alt** as well (Shift+Alt+click) to keep your own language. `/englinks` turns it on/off. |
| **ItemLevelTooltip** | Adds an "Item Level N" line to the tooltip of gear, so you see the item level and not just the required level. |
| **EasyFishing** | One key to fish. `/ef` (or `/easyfishing`) turns it on: press **F** to cast, press it again to reel in. Turn it off and F goes back to your normal spell. |

## Install

Copy the `WayCommand`, `EnglishLinks`, `ItemLevelTooltip` and `EasyFishing` folders into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

Then restart the game (or `/reload`) and make sure they're enabled in the AddOns list.

## Notes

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
