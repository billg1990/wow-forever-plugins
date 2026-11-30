# wow-forever-plugins

Small addons for **World of Warcraft: Forever** (interface `16001`).

| Addon | What it does |
|---|---|
| **WayCommand** | `/way 45.2 67.8` puts a map pin at those coordinates on your current map. No TomTom needed. |
| **EnglishLinks** | Shift-clicking an item or quest into chat inserts its **English** name, even if your game is in another language. Hold **Alt** as well (Shift+Alt+click) to keep your own language. `/englinks` turns it on/off. |
| **ItemLevelTooltip** | Adds an "Item Level N" line to the tooltip of gear, so you see the item level and not just the required level. |

## Install

Copy the `WayCommand`, `EnglishLinks` and `ItemLevelTooltip` folders into:

```
World of Warcraft\_forever_\Interface\AddOns\
```

Then restart the game (or `/reload`) and make sure they're enabled in the AddOns list.

## Notes

- **EnglishLinks** keeps its English names in `EnglishLinks/Data/`. If an item or quest isn't in that data, the link is sent unchanged.
  - Item names: the Forever client's own item table (English), exported from [wago.tools](https://wago.tools).
  - Quest names: [QuestieDB](https://github.com/Questie/QuestieDB)'s Forever quest data. It currently only has the original (vanilla) quests, so quests new in Forever stay in your language.
  - Items whose name has an extra part, such as "of the Bear", are left unchanged rather than sent with the wrong name.
  - To refresh the data after a patch: `python3 tools/generate_english_names.py`
- If Blizzard bumps the interface number in a patch, the addons show as "out of date". Check the new number in game with `/dump select(4, GetBuildInfo())` and update the `## Interface:` line in each `.toc` file.
