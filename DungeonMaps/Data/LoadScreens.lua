-- Dungeon Maps: imagen de cada instancia, su pantalla de carga (generado por tools/make_loadscreens.py).
-- LoadScreens[mapa] = { archivo, proporción real (ancho/alto), {u0, v0, u1, v1} parte con dibujo };
-- el addon recorta el centro de esa parte (sin el logo de WoW ni las franjas vacías).
local _, ns = ...
ns.LoadScreens = {
  [30] = { 131861, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Alterac Valley
  [33] = { 131869, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Shadowfang Keep
  [34] = { 131870, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Stormwind Stockade
  [36] = { 131833, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Deadmines
  [43] = { 131882, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Wailing Caverns
  [47] = { 131865, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Razorfen Kraul
  [48] = { 131823, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Blackfathom Deeps
  [70] = { 131876, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Uldaman
  [90] = { 131841, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Gnomeregan
  [109] = { 131872, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Sunken Temple
  [129] = { 131864, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Razorfen Downs
  [189] = { 131852, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Scarlet Monastery
  [209] = { 131885, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Zul'Farrak
  [229] = { 131825, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Blackrock Spire
  [230] = { 131824, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Blackrock Depths
  [249] = { 131863, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Onyxia's Lair
  [269] = { 7963776, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Caverns of Time
  [289] = { 131868, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Scholomance
  [309] = { 131886, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Zul'Gurub
  [329] = { 131871, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Stratholme
  [349] = { 131850, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Maraudon
  [389] = { 131862, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Ragefire Chasm
  [409] = { 131851, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Molten Core
  [429] = { 131835, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Dire Maul
  [469] = { 131827, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Blackwing Lair
  [489] = { 131883, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Warsong Gulch
  [509] = { 131818, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Ruins of Ahn'Qiraj
  [529] = { 131820, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Arathi Basin
  [531] = { 131819, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Ahn'Qiraj Temple
  [533] = { 131854, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Naxxramas
  [2720] = { 7963776, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- The Searing Basin
  [2806] = { 7963779, 16 / 9, { 0.000, 0.165, 1.000, 0.835 } },   -- Shadow Hold
  [2807] = { 131866, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Burning of Andorhal
  [2817] = { 7963779, 16 / 9, { 0.000, 0.165, 1.000, 0.835 } },   -- Starfall Barrow Den
  [2853] = { 7963776, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Deadwind Pass
  [2921] = { 131854, 4 / 3, { 0.000, 0.235, 1.000, 0.795 } },   -- Naxxramas
  [2959] = { 7963775, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- City of Dalaran
  [2970] = { 7963741, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- The Drowned City
  [2974] = { 7963784, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Blackmaw Hold
  [2981] = { 7963778, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Hyjal Summit
  [2994] = { 7963734, 16 / 9, { 0.000, 0.165, 1.000, 0.835 } },   -- Alcaz Prison
  [2997] = { 8423398, 16 / 9, { 0.000, 0.165, 1.000, 0.835 } },   -- Darkspear Islands
  [2998] = { 7963777, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Excavation Site: Wetlands
  [2999] = { 7963782, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Ruins of Lordaeron
  [3001] = { 7963783, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- The Shaper's Terrace
  [3039] = { 7963780, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- Krol'dok Stronghold
  [3052] = { 7963774, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- The Barrow Deeps
  [3065] = { 7963781, 16 / 9, { 0.000, 0.164, 1.000, 0.836 } },   -- The Hall of Thanes
}

-- instancias que constan en WoW Forever y se pueden visitar (diario de mazmorras, colas de campos
-- de batalla, las mazmorras clásicas y las bandas abiertas); las demás llevan candado en el atlas
ns.ForeverConfirmed = {
  [30] = true,   -- Alterac Valley
  [33] = true,   -- Shadowfang Keep
  [34] = true,   -- Stormwind Stockade
  [36] = true,   -- Deadmines
  [43] = true,   -- Wailing Caverns
  [47] = true,   -- Razorfen Kraul
  [48] = true,   -- Blackfathom Deeps
  [70] = true,   -- Uldaman
  [90] = true,   -- Gnomeregan
  [109] = true,   -- Sunken Temple
  [129] = true,   -- Razorfen Downs
  [189] = true,   -- Scarlet Monastery
  [209] = true,   -- Zul'Farrak
  [229] = true,   -- Blackrock Spire
  [230] = true,   -- Blackrock Depths
  [249] = true,   -- Onyxia's Lair
  [289] = true,   -- Scholomance
  [329] = true,   -- Stratholme
  [349] = true,   -- Maraudon
  [389] = true,   -- Ragefire Chasm
  [429] = true,   -- Dire Maul
  [489] = true,   -- Warsong Gulch
  [529] = true,   -- Arathi Basin
  [2959] = true,   -- City of Dalaran
  [2970] = true,   -- The Drowned City
  [2974] = true,   -- Blackmaw Hold
  [2981] = true,   -- Hyjal Summit
  [2994] = true,   -- Alcaz Prison
  [2997] = true,   -- Darkspear Islands
  [2998] = true,   -- Excavation Site: Wetlands
  [2999] = true,   -- Ruins of Lordaeron
  [3001] = true,   -- The Shaper's Terrace
  [3039] = true,   -- Krol'dok Stronghold
  [3052] = true,   -- The Barrow Deeps
  [3065] = true,   -- The Hall of Thanes
}

-- abiertas en Forever pero sin plano todavía (sus archivos van cifrados en el cliente)
ns.PendingMaps = {
}
