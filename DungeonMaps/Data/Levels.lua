-- Dungeon Maps: rango de nivel de cada instancia (generado por tools/find_levels.py; no se toca a mano).
-- Mínimo: el nivel para el que el cliente de Forever ajusta la instancia (ContentTuning de wowf 1.60.1.71427).
-- Máximo: el nivel de sus misiones, acotado a mínimo + 5 .. mínimo + 10 (el cliente no lo trae).
-- Levels[mapa] = { mínimo, máximo }; sin entrada, no se sabe (campos de batalla e instancias sin dato).

local _, ns = ...
ns.Levels = {
  [33] = {18, 27},  -- Shadowfang Keep
  [34] = {23, 29},  -- Stormwind Stockade
  [36] = {16, 26},  -- Deadmines
  [43] = {17, 27},  -- Wailing Caverns
  [47] = {24, 34},  -- Razorfen Kraul
  [48] = {22, 28},  -- Blackfathom Deeps
  [70] = {35, 45},  -- Uldaman
  [90] = {25, 35},  -- Gnomeregan
  [109] = {45, 55},  -- Sunken Temple
  [129] = {34, 44},  -- Razorfen Downs
  [189] = {30, 40},  -- Scarlet Monastery
  [209] = {42, 50},  -- Zul'Farrak
  [229] = {53, 60},  -- Blackrock Spire
  [230] = {48, 58},  -- Blackrock Depths
  [249] = {60, 60},  -- Onyxia's Lair
  [289] = {57, 60},  -- Scholomance
  [309] = {60, 60},  -- Zul'Gurub
  [329] = {55, 60},  -- Stratholme
  [349] = {42, 52},  -- Maraudon
  [389] = {13, 18},  -- Ragefire Chasm
  [409] = {60, 60},  -- Molten Core
  [429] = {54, 60},  -- Dire Maul
  [469] = {60, 60},  -- Blackwing Lair
  [509] = {60, 60},  -- Ruins of Ahn'Qiraj
  [531] = {60, 60},  -- Ahn'Qiraj Temple
  [533] = {60, 60},  -- Naxxramas
  [2959] = {28, 38},  -- City of Dalaran
  [2970] = {35, 40},  -- The Drowned City
  [2974] = {55, 60},  -- Blackmaw Hold
  [2981] = {60, 60},  -- Hyjal Summit
  [2994] = {48, 53},  -- Alcaz Prison
  [2998] = {26, 31},  -- Excavation Site: Wetlands
  [2999] = {15, 22},  -- Ruins of Lordaeron
  [3001] = {60, 60},  -- The Shaper's Terrace
  [3039] = {40, 45},  -- Krol'dok Stronghold
  [3052] = {60, 60},  -- The Barrow Deeps
  [3065] = {13, 18},  -- The Hall of Thanes
}
