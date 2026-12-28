-- Dungeon Maps: conjuntos de tier clásicos, cadena del T0.5 y llave de Onyxia.
-- Generado por tools/find_tier_sets.py; no se toca a mano. Para regenerar:  python -I tools/find_tier_sets.py
-- Fuentes (abiertas):
--   cMaNGOS classic-db (GPL-3): https://github.com/cmangos/classic-db  (item_template.itemset, botín, misiones, sitios)
--   cliente de Forever 1.60.1.71139 en wago.tools: Item, ItemSparse y QuestV2 (que el objeto o la misión
--   existe), Map (Naxxramas 533), ItemSet, DungeonEncounter, AreaTable, UiMap y UiMapAssignment. https://wago.tools/db2/<Tabla>/csv?build=1.60.1.71139
--   Wowhead Forever, solo tooltips, para lo que no está en esas tablas (lista al final).
-- Nombres: los objetos los da el juego por id; los de PNJ, objetos del mundo, misiones y zonas en texto van en
-- TierSets.names (npc/go/quest = { [id] = {inglés, {idioma = nombre}} }, zone = { [inglés] = {idioma = nombre} }).
--
-- TierSets.tiers: los tiers que hay. TierSets.sets[CLASE][tier] = { set = ItemSet, items = { pieza, ... } }
--   CLASE: token de UnitClass (WARRIOR PALADIN HUNTER ROGUE PRIEST SHAMAN MAGE WARLOCK DRUID)
--   pieza: { id = objeto, slot = HEAD SHOULDER CHEST WRIST HANDS WAIST LEGS FEET RING, from = { fuente, ... } }
--   fuente (kind):
--     "boss"   npc = criatura, map = mapa de instancia del cliente, chance = % (botín de cMaNGOS, con grupos y referencias).
--              Sin map: criatura que saca un guion y no se pudo situar con los datos.
--     "object" go = objeto del mundo (cofre), map, chance
--     "trash"  bichos (no jefes) de la instancia: map, chance = % más alto, n = cuántos distintos (npc si es uno)
--     "world"  fuera de las instancias: npc (o go) y chance; si son 4 o más criaturas, chance más alto y n
--     "quest"  quest = misión que la da de premio, npc = quien la da, side = 0 los dos, 1 Alianza, 2 Horda
--     "token"  item = ficha, n = cuántas, quest = misión que la cambia, npc = quien la da,
--              needs = { {item, n}, ... } lo demás que pide, drops = { {criatura, %}, ... } quién suelta la ficha en 533 (negativo = objeto del mundo, cofre)
--   Jefe = criatura de un encuentro (instance_encounters o DungeonEncounter del cliente) o de rango jefe.
--   No se ponen fuentes de menos del 0.05 %.
--   Las piezas de T0, T1 y T2 están en Item e ItemSet del cliente pero no en el ItemSparse de wago (Forever las manda aparte).
--   extra = { objetos } piezas que Forever añade al conjunto (ItemSet del cliente) y cMaNGOS no tiene: sin fuente.
--
-- Pasos de misión (t05chain y onyxia), en orden:
--   quest, side (0/1/2), npc = quien la da (go = objeto del mundo, startItem = objeto que la empieza),
--   zone = UiMap de la zona de quien la da (o nombre en inglés de la zona de la misión si no está fuera),
--   w = {UiMap, x, y} punto (0-1) de quien la da, inst = mapa de instancia si está dentro,
--   turnin = quien la recoge si es otro (negativo = objeto del mundo), tw / tinst = su punto o instancia,
--   lvl = nivel mínimo, prev = PrevQuestId de cMaNGOS (negativo = tenerla activa), ex = ExclusiveGroup,
--   gives = objeto que da al aceptarla, money = cobre (negativo = lo cuesta),
--   next = la que se abre después (NextQuestInChain o NextQuestId),
--   needs = { {item, n} } objetos que pide, kill = { {npc, n} } criaturas que matar o con las que hablar
--   (negativo = objeto del mundo que usar),
--   rew = objetos premio, choice = objetos a elegir,
--   alt = { {quest, zone/w/inst, prev, next, gives, needs, kill, choice}, ... } otras ramas del mismo paso (se hace
--   una; con prev/next se ve qué rama sigue a cuál: cada Components of Importance lleva a su Left Piece).
--   t05chain.common: los pasos que hace todo el mundo; t05chain[CLASE]: las 4 misiones de piezas de la clase,
--   con prev = el paso común tras el que se puede hacer y next = el que abre (An Earnest Proposition va antes de
--   A Supernatural Device). onyxia[1] Alianza, onyxia[2] Horda.

local _, ns = ...

ns.TierSets = {
  tiers = {"T0", "T05", "T1", "T2", "T3"},
  -- src: https://github.com/cmangos/classic-db
  sets = {
    WARRIOR = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 189, items = {
        { id = 16731, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Helm of Valor
        { id = 16733, slot = "SHOULDER", from = { {kind = "boss", npc = 10429, map = 229, chance = 19.8} } },  -- Spaulders of Valor
        { id = 16730, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Breastplate of Valor
        { id = 16735, slot = "WRIST", from = { {kind = "trash", map = 229, chance = 6.7, n = 6} } },  -- Bracers of Valor
        { id = 16737, slot = "HANDS", from = { {kind = "boss", npc = 10439, map = 329, chance = 12} } },  -- Gauntlets of Valor
        { id = 16736, slot = "WAIST", from = { {kind = "trash", npc = 9268, map = 229, chance = 2, n = 1}, {kind = "trash", map = 329, chance = 3.3, n = 3} } },  -- Belt of Valor
        { id = 16732, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Legplates of Valor
        { id = 16734, slot = "FEET", from = { {kind = "boss", npc = 10506, map = 289, chance = 11.1} } },  -- Boots of Valor
      } },
      T05 = { set = 511, items = {
        { id = 21999, slot = "HEAD", from = { {kind = "quest", quest = 9006, npc = 16013, side = 1}, {kind = "quest", quest = 9013, npc = 16012, side = 2} } },  -- Helm of Heroism
        { id = 22001, slot = "SHOULDER", from = { {kind = "quest", quest = 8959, npc = 16016, side = 1}, {kind = "quest", quest = 9022, npc = 16016, side = 2} } },  -- Spaulders of Heroism
        { id = 21997, slot = "CHEST", from = { {kind = "quest", quest = 9006, npc = 16013, side = 1}, {kind = "quest", quest = 9013, npc = 16012, side = 2} } },  -- Breastplate of Heroism
        { id = 21996, slot = "WRIST", from = { {kind = "quest", quest = 8912, npc = 16013, side = 1}, {kind = "quest", quest = 8920, npc = 16012, side = 2} } },  -- Bracers of Heroism
        { id = 21998, slot = "HANDS", from = { {kind = "quest", quest = 8937, npc = 16013, side = 1}, {kind = "quest", quest = 8944, npc = 16012, side = 2} } },  -- Gauntlets of Heroism
        { id = 21994, slot = "WAIST", from = { {kind = "quest", quest = 8937, npc = 16013, side = 1}, {kind = "quest", quest = 8944, npc = 16012, side = 2} } },  -- Belt of Heroism
        { id = 22000, slot = "LEGS", from = { {kind = "quest", quest = 8959, npc = 16016, side = 1}, {kind = "quest", quest = 9022, npc = 16016, side = 2} } },  -- Legplates of Heroism
        { id = 21995, slot = "FEET", from = { {kind = "quest", quest = 8959, npc = 16016, side = 1}, {kind = "quest", quest = 9022, npc = 16016, side = 2} } },  -- Boots of Heroism
      } },
      T1 = { set = 209, items = {
        { id = 16866, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 16.7} } },  -- Helm of Might
        { id = 16868, slot = "SHOULDER", from = { {kind = "boss", npc = 12098, map = 409, chance = 33} } },  -- Pauldrons of Might
        { id = 16865, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 20} } },  -- Breastplate of Might
        { id = 16861, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Bracers of Might
        { id = 16863, slot = "HANDS", from = { {kind = "boss", npc = 12118, map = 409, chance = 33} } },  -- Gauntlets of Might
        { id = 16864, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Belt of Might
        { id = 16867, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 16.7} } },  -- Legplates of Might
        { id = 16862, slot = "FEET", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Sabatons of Might
      } },
      T2 = { set = 218, items = {
        { id = 16963, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Helm of Wrath
        { id = 16961, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Pauldrons of Wrath
        { id = 16966, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Breastplate of Wrath
        { id = 16959, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Bracelets of Wrath
        { id = 16964, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Gauntlets of Wrath
        { id = 16960, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Waistband of Wrath
        { id = 16962, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Legplates of Wrath
        { id = 16965, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Sabatons of Wrath
      } },
      T3 = { set = 523, items = {
        { id = 22418, slot = "HEAD", from = { {kind = "token", item = 22353, n = 1, quest = 9037, npc = 16112, needs = {{item = 22375, n = 15}, {item = 12360, n = 5}, {item = 20725, n = 1}}, drops = {{15928, 33.3}}} } },  -- Dreadnaught Helmet
        { id = 22419, slot = "SHOULDER", from = { {kind = "token", item = 22354, n = 1, quest = 9038, npc = 16112, needs = {{item = 22375, n = 12}, {item = 12360, n = 2}, {item = 15407, n = 3}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Dreadnaught Pauldrons
        { id = 22416, slot = "CHEST", from = { {kind = "token", item = 22349, n = 1, quest = 9034, npc = 16112, needs = {{item = 22375, n = 25}, {item = 12360, n = 4}, {item = 20725, n = 2}}, drops = {{-181366, 33.3}}} } },  -- Dreadnaught Breastplate
        { id = 22423, slot = "WRIST", from = { {kind = "token", item = 22355, n = 1, quest = 9042, npc = 16112, needs = {{item = 22375, n = 6}, {item = 12360, n = 1}, {item = 20725, n = 1}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Dreadnaught Bracers
        { id = 22421, slot = "HANDS", from = { {kind = "token", item = 22357, n = 1, quest = 9040, npc = 16112, needs = {{item = 22375, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15952, 33.3}}} } },  -- Dreadnaught Gauntlets
        { id = 22422, slot = "WAIST", from = { {kind = "token", item = 22356, n = 1, quest = 9041, npc = 16112, needs = {{item = 22375, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Dreadnaught Waistguard
        { id = 22417, slot = "LEGS", from = { {kind = "token", item = 22352, n = 1, quest = 9036, npc = 16112, needs = {{item = 22375, n = 20}, {item = 12360, n = 4}, {item = 15407, n = 3}}, drops = {{16011, 33.3}}} } },  -- Dreadnaught Legplates
        { id = 22420, slot = "FEET", from = { {kind = "token", item = 22358, n = 1, quest = 9039, npc = 16112, needs = {{item = 22375, n = 12}, {item = 12360, n = 2}, {item = 15407, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Dreadnaught Sabatons
        { id = 23059, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of the Dreadnaught
      } },
    },
    PALADIN = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 188, items = {
        { id = 16727, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Lightforge Helm
        { id = 16729, slot = "SHOULDER", from = { {kind = "boss", npc = 10430, map = 229, chance = 20} } },  -- Lightforge Spaulders
        { id = 16726, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Lightforge Breastplate
        { id = 16722, slot = "WRIST", from = { {kind = "boss", npc = 10504, map = 289, chance = 5}, {kind = "trash", map = 289, chance = 3.7, n = 2}, {kind = "trash", map = 329, chance = 0.7, n = 2} } },  -- Lightforge Bracers
        { id = 16724, slot = "HANDS", from = { {kind = "boss", npc = 10808, map = 329, chance = 20} } },  -- Lightforge Gauntlets
        { id = 16723, slot = "WAIST", from = { {kind = "trash", map = 329, chance = 4.6, n = 5} } },  -- Lightforge Belt
        { id = 16728, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Lightforge Legplates
        { id = 16725, slot = "FEET", from = { {kind = "boss", npc = 10813, map = 329, chance = 19.8} } },  -- Lightforge Boots
      } },
      T05 = { set = 516, items = {
        { id = 22091, slot = "HEAD", from = { {kind = "quest", quest = 9002, npc = 16013, side = 1} } },  -- Soulforge Helm
        { id = 22093, slot = "SHOULDER", from = { {kind = "quest", quest = 8954, npc = 16016, side = 1} } },  -- Soulforge Spaulders
        { id = 22089, slot = "CHEST", from = { {kind = "quest", quest = 9002, npc = 16013, side = 1} } },  -- Soulforge Breastplate
        { id = 22088, slot = "WRIST", from = { {kind = "quest", quest = 8908, npc = 16013, side = 1} } },  -- Soulforge Bracers
        { id = 22090, slot = "HANDS", from = { {kind = "quest", quest = 8933, npc = 16013, side = 1} } },  -- Soulforge Gauntlets
        { id = 22086, slot = "WAIST", from = { {kind = "quest", quest = 8933, npc = 16013, side = 1} } },  -- Soulforge Belt
        { id = 22092, slot = "LEGS", from = { {kind = "quest", quest = 8954, npc = 16016, side = 1} } },  -- Soulforge Legplates
        { id = 22087, slot = "FEET", from = { {kind = "quest", quest = 8954, npc = 16016, side = 1} } },  -- Soulforge Boots
      } },
      T1 = { set = 208, items = {
        { id = 16854, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 16.7} } },  -- Lawbringer Helm
        { id = 16856, slot = "SHOULDER", from = { {kind = "boss", npc = 12056, map = 409, chance = 30} } },  -- Lawbringer Spaulders
        { id = 16853, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 20} } },  -- Lawbringer Chestguard
        { id = 16857, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Lawbringer Bracers
        { id = 16860, slot = "HANDS", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Lawbringer Gauntlets
        { id = 16858, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Lawbringer Belt
        { id = 16855, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 16.7} } },  -- Lawbringer Legplates
        { id = 16859, slot = "FEET", from = { {kind = "boss", npc = 12118, map = 409, chance = 20} } },  -- Lawbringer Boots
      } },
      T2 = { set = 217, items = {
        { id = 16955, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Judgement Crown
        { id = 16953, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Judgement Spaulders
        { id = 16958, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Judgement Breastplate
        { id = 16951, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Judgement Bindings
        { id = 16956, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Judgement Gauntlets
        { id = 16952, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Judgement Belt
        { id = 16954, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Judgement Legplates
        { id = 16957, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Judgement Sabatons
      } },
      T3 = { set = 528, items = {
        { id = 22428, slot = "HEAD", from = { {kind = "token", item = 22360, n = 1, quest = 9045, npc = 16115, needs = {{item = 22375, n = 15}, {item = 12360, n = 5}, {item = 15407, n = 2}}, drops = {{15928, 33.3}}} } },  -- Redemption Headpiece
        { id = 22429, slot = "SHOULDER", from = { {kind = "token", item = 22361, n = 1, quest = 9046, npc = 16115, needs = {{item = 22375, n = 12}, {item = 12360, n = 2}, {item = 20725, n = 2}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Redemption Spaulders
        { id = 22425, slot = "CHEST", from = { {kind = "token", item = 22350, n = 1, quest = 9043, npc = 16115, needs = {{item = 22375, n = 25}, {item = 12360, n = 4}, {item = 15407, n = 3}}, drops = {{-181366, 33.3}}} } },  -- Redemption Tunic
        { id = 22424, slot = "WRIST", from = { {kind = "token", item = 22362, n = 1, quest = 9050, npc = 16115, needs = {{item = 22375, n = 6}, {item = 12360, n = 1}, {item = 15407, n = 2}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Redemption Wristguards
        { id = 22426, slot = "HANDS", from = { {kind = "token", item = 22364, n = 1, quest = 9048, npc = 16115, needs = {{item = 22375, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15952, 33.3}}} } },  -- Redemption Handguards
        { id = 22431, slot = "WAIST", from = { {kind = "token", item = 22363, n = 1, quest = 9049, npc = 16115, needs = {{item = 22375, n = 8}, {item = 12360, n = 1}, {item = 20725, n = 3}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Redemption Girdle
        { id = 22427, slot = "LEGS", from = { {kind = "token", item = 22359, n = 1, quest = 9044, npc = 16115, needs = {{item = 22375, n = 20}, {item = 12360, n = 4}, {item = 20725, n = 2}}, drops = {{16011, 33.3}}} } },  -- Redemption Legguards
        { id = 22430, slot = "FEET", from = { {kind = "token", item = 22365, n = 1, quest = 9047, npc = 16115, needs = {{item = 22375, n = 12}, {item = 12360, n = 2}, {item = 15407, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Redemption Boots
        { id = 23066, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of Redemption
      } },
    },
    HUNTER = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 186, items = {
        { id = 16677, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Beaststalker's Cap
        { id = 16679, slot = "SHOULDER", from = { {kind = "boss", npc = 9568, map = 229, chance = 20} } },  -- Beaststalker's Mantle
        { id = 16674, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Beaststalker's Tunic
        { id = 16681, slot = "WRIST", from = { {kind = "trash", npc = 9096, map = 229, chance = 1.7, n = 1}, {kind = "trash", map = 329, chance = 4.3, n = 3} } },  -- Beaststalker's Bindings
        { id = 16676, slot = "HANDS", from = { {kind = "boss", npc = 9237, map = 229, chance = 20} } },  -- Beaststalker's Gloves
        { id = 16680, slot = "WAIST", from = { {kind = "trash", map = 229, chance = 4.2, n = 6} } },  -- Beaststalker's Belt
        { id = 16678, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Beaststalker's Pants
        { id = 16675, slot = "FEET", from = { {kind = "boss", npc = 10437, map = 329, chance = 20} } },  -- Beaststalker's Boots
      } },
      T05 = { set = 515, items = {
        { id = 22013, slot = "HEAD", from = { {kind = "quest", quest = 9000, npc = 16013, side = 1}, {kind = "quest", quest = 9008, npc = 16012, side = 2} } },  -- Beastmaster's Cap
        { id = 22016, slot = "SHOULDER", from = { {kind = "quest", quest = 8952, npc = 16016, side = 1}, {kind = "quest", quest = 9017, npc = 16016, side = 2} } },  -- Beastmaster's Mantle
        { id = 22060, slot = "CHEST", from = { {kind = "quest", quest = 9000, npc = 16013, side = 1}, {kind = "quest", quest = 9008, npc = 16012, side = 2} } },  -- Beastmaster's Tunic
        { id = 22011, slot = "WRIST", from = { {kind = "quest", quest = 8906, npc = 16013, side = 1}, {kind = "quest", quest = 8914, npc = 16012, side = 2} } },  -- Beastmaster's Bindings
        { id = 22015, slot = "HANDS", from = { {kind = "quest", quest = 8931, npc = 16013, side = 1}, {kind = "quest", quest = 8938, npc = 16012, side = 2} } },  -- Beastmaster's Gloves
        { id = 22010, slot = "WAIST", from = { {kind = "quest", quest = 8931, npc = 16013, side = 1}, {kind = "quest", quest = 8938, npc = 16012, side = 2} } },  -- Beastmaster's Belt
        { id = 22017, slot = "LEGS", from = { {kind = "quest", quest = 8952, npc = 16016, side = 1}, {kind = "quest", quest = 9017, npc = 16016, side = 2} } },  -- Beastmaster's Pants
        { id = 22061, slot = "FEET", from = { {kind = "quest", quest = 8952, npc = 16016, side = 1}, {kind = "quest", quest = 9017, npc = 16016, side = 2} } },  -- Beastmaster's Boots
      } },
      T1 = { set = 206, items = {
        { id = 16846, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 16.7} } },  -- Giantstalker's Helmet
        { id = 16848, slot = "SHOULDER", from = { {kind = "boss", npc = 12098, map = 409, chance = 33.3} } },  -- Giantstalker's Epaulets
        { id = 16845, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 20} } },  -- Giantstalker's Breastplate
        { id = 16850, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Giantstalker's Bracers
        { id = 16852, slot = "HANDS", from = { {kind = "boss", npc = 12264, map = 409, chance = 33.3} } },  -- Giantstalker's Gloves
        { id = 16851, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Giantstalker's Belt
        { id = 16847, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 16.7} } },  -- Giantstalker's Leggings
        { id = 16849, slot = "FEET", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Giantstalker's Boots
      } },
      T2 = { set = 215, items = {
        { id = 16939, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Dragonstalker's Helm
        { id = 16937, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Dragonstalker's Spaulders
        { id = 16942, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Dragonstalker's Breastplate
        { id = 16935, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Dragonstalker's Bracers
        { id = 16940, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Dragonstalker's Gauntlets
        { id = 16936, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Dragonstalker's Belt
        { id = 16938, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Dragonstalker's Legguards
        { id = 16941, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Dragonstalker's Greaves
      } },
      T3 = { set = 530, items = {
        { id = 22438, slot = "HEAD", from = { {kind = "token", item = 22360, n = 1, quest = 9056, npc = 16132, needs = {{item = 22374, n = 15}, {item = 12360, n = 4}, {item = 20725, n = 2}}, drops = {{15928, 33.3}}} } },  -- Cryptstalker Headpiece
        { id = 22439, slot = "SHOULDER", from = { {kind = "token", item = 22361, n = 1, quest = 9057, npc = 16132, needs = {{item = 22374, n = 12}, {item = 12360, n = 2}, {item = 15407, n = 3}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Cryptstalker Spaulders
        { id = 22436, slot = "CHEST", from = { {kind = "token", item = 22350, n = 1, quest = 9054, npc = 16132, needs = {{item = 22374, n = 25}, {item = 12360, n = 4}, {item = 15407, n = 3}}, drops = {{-181366, 33.3}}} } },  -- Cryptstalker Tunic
        { id = 22443, slot = "WRIST", from = { {kind = "token", item = 22362, n = 1, quest = 9061, npc = 16132, needs = {{item = 22374, n = 6}, {item = 12360, n = 1}, {item = 15407, n = 2}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Cryptstalker Wristguards
        { id = 22441, slot = "HANDS", from = { {kind = "token", item = 22364, n = 1, quest = 9059, npc = 16132, needs = {{item = 22374, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15952, 33.3}}} } },  -- Cryptstalker Handguards
        { id = 22442, slot = "WAIST", from = { {kind = "token", item = 22363, n = 1, quest = 9060, npc = 16132, needs = {{item = 22374, n = 8}, {item = 12360, n = 1}, {item = 20725, n = 3}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Cryptstalker Girdle
        { id = 22437, slot = "LEGS", from = { {kind = "token", item = 22359, n = 1, quest = 9055, npc = 16132, needs = {{item = 22374, n = 20}, {item = 12360, n = 3}, {item = 15407, n = 5}}, drops = {{16011, 33.3}}} } },  -- Cryptstalker Legguards
        { id = 22440, slot = "FEET", from = { {kind = "token", item = 22365, n = 1, quest = 9058, npc = 16132, needs = {{item = 22374, n = 12}, {item = 12360, n = 1}, {item = 20725, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Cryptstalker Boots
        { id = 23067, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of  the Cryptstalker
      } },
    },
    ROGUE = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 184, items = {
        { id = 16707, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Shadowcraft Cap
        { id = 16708, slot = "SHOULDER", from = { {kind = "boss", npc = 10997, map = 329, chance = 20} } },  -- Shadowcraft Spaulders
        { id = 16721, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Shadowcraft Tunic
        { id = 16710, slot = "WRIST", from = { {kind = "trash", npc = 9265, map = 229, chance = 1.2, n = 1}, {kind = "boss", npc = 10505, map = 289, chance = 5}, {kind = "trash", map = 289, chance = 6.3, n = 2}, {kind = "trash", npc = 10405, map = 329, chance = 1.4, n = 1}, {kind = "boss", npc = 11284, chance = 3.8} } },  -- Shadowcraft Bracers
        { id = 16712, slot = "HANDS", from = { {kind = "boss", npc = 9236, map = 229, chance = 21} } },  -- Shadowcraft Gloves
        { id = 16713, slot = "WAIST", from = { {kind = "trash", map = 229, chance = 7, n = 6} } },  -- Shadowcraft Belt
        { id = 16709, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Shadowcraft Pants
        { id = 16711, slot = "FEET", from = { {kind = "boss", npc = 11622, map = 289, chance = 16} } },  -- Shadowcraft Boots
      } },
      T05 = { set = 512, items = {
        { id = 22005, slot = "HEAD", from = { {kind = "quest", quest = 9004, npc = 16013, side = 1}, {kind = "quest", quest = 9010, npc = 16012, side = 2} } },  -- Darkmantle Cap
        { id = 22008, slot = "SHOULDER", from = { {kind = "quest", quest = 8956, npc = 16016, side = 1}, {kind = "quest", quest = 9020, npc = 16016, side = 2} } },  -- Darkmantle Spaulders
        { id = 22009, slot = "CHEST", from = { {kind = "quest", quest = 9004, npc = 16013, side = 1}, {kind = "quest", quest = 9010, npc = 16012, side = 2} } },  -- Darkmantle Tunic
        { id = 22004, slot = "WRIST", from = { {kind = "quest", quest = 8910, npc = 16013, side = 1}, {kind = "quest", quest = 8917, npc = 16012, side = 2} } },  -- Darkmantle Bracers
        { id = 22006, slot = "HANDS", from = { {kind = "quest", quest = 8935, npc = 16013, side = 1}, {kind = "quest", quest = 8941, npc = 16012, side = 2} } },  -- Darkmantle Gloves
        { id = 22002, slot = "WAIST", from = { {kind = "quest", quest = 8935, npc = 16013, side = 1}, {kind = "quest", quest = 8941, npc = 16012, side = 2} } },  -- Darkmantle Belt
        { id = 22007, slot = "LEGS", from = { {kind = "quest", quest = 8956, npc = 16016, side = 1}, {kind = "quest", quest = 9020, npc = 16016, side = 2} } },  -- Darkmantle Pants
        { id = 22003, slot = "FEET", from = { {kind = "quest", quest = 8956, npc = 16016, side = 1}, {kind = "quest", quest = 9020, npc = 16016, side = 2} } },  -- Darkmantle Boots
      } },
      T1 = { set = 204, items = {
        { id = 16821, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 20} } },  -- Nightslayer Cover
        { id = 16823, slot = "SHOULDER", from = { {kind = "boss", npc = 12098, map = 409, chance = 33} } },  -- Nightslayer Shoulder Pads
        { id = 16820, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 25} } },  -- Nightslayer Chestpiece
        { id = 16825, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Nightslayer Bracelets
        { id = 16826, slot = "HANDS", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Nightslayer Gloves
        { id = 16827, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Nightslayer Belt
        { id = 16822, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 20} } },  -- Nightslayer Pants
        { id = 16824, slot = "FEET", from = { {kind = "boss", npc = 12264, map = 409, chance = 25} } },  -- Nightslayer Boots
      } },
      T2 = { set = 213, items = {
        { id = 16908, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Bloodfang Hood
        { id = 16832, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Bloodfang Spaulders
        { id = 16905, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Bloodfang Chestpiece
        { id = 16911, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Bloodfang Bracers
        { id = 16907, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Bloodfang Gloves
        { id = 16910, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Bloodfang Belt
        { id = 16909, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Bloodfang Pants
        { id = 16906, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Bloodfang Boots
      } },
      T3 = { set = 524, items = {
        { id = 22478, slot = "HEAD", from = { {kind = "token", item = 22353, n = 1, quest = 9079, npc = 16131, needs = {{item = 22373, n = 15}, {item = 15407, n = 8}, {item = 20725, n = 1}}, drops = {{15928, 33.3}}} } },  -- Bonescythe Helmet
        { id = 22479, slot = "SHOULDER", from = { {kind = "token", item = 22354, n = 1, quest = 9080, npc = 16131, needs = {{item = 22373, n = 12}, {item = 15407, n = 5}, {item = 20725, n = 1}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Bonescythe Pauldrons
        { id = 22476, slot = "CHEST", from = { {kind = "token", item = 22349, n = 1, quest = 9077, npc = 16131, needs = {{item = 22373, n = 25}, {item = 12360, n = 2}, {item = 15407, n = 6}}, drops = {{-181366, 33.3}}} } },  -- Bonescythe Breastplate
        { id = 22483, slot = "WRIST", from = { {kind = "token", item = 22355, n = 1, quest = 9084, npc = 16131, needs = {{item = 22373, n = 6}, {item = 12360, n = 1}, {item = 15407, n = 2}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Bonescythe Bracers
        { id = 22481, slot = "HANDS", from = { {kind = "token", item = 22357, n = 1, quest = 9082, npc = 16131, needs = {{item = 22373, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15952, 33.3}}} } },  -- Bonescythe Gauntlets
        { id = 22482, slot = "WAIST", from = { {kind = "token", item = 22356, n = 1, quest = 9083, npc = 16131, needs = {{item = 22373, n = 8}, {item = 15407, n = 5}, {item = 20725, n = 1}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Bonescythe Waistguard
        { id = 22477, slot = "LEGS", from = { {kind = "token", item = 22352, n = 1, quest = 9078, npc = 16131, needs = {{item = 22373, n = 20}, {item = 12360, n = 1}, {item = 15407, n = 8}}, drops = {{16011, 33.3}}} } },  -- Bonescythe Legplates
        { id = 22480, slot = "FEET", from = { {kind = "token", item = 22358, n = 1, quest = 9081, npc = 16131, needs = {{item = 22373, n = 12}, {item = 15407, n = 3}, {item = 20725, n = 2}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Bonescythe Sabatons
        { id = 23060, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Bonescythe Ring
      } },
    },
    PRIEST = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 182, items = {
        { id = 16693, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Devout Crown
        { id = 16695, slot = "SHOULDER", from = { {kind = "boss", npc = 10264, chance = 20} } },  -- Devout Mantle
        { id = 16690, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Devout Robe
        { id = 16697, slot = "WRIST", from = { {kind = "trash", map = 329, chance = 3.7, n = 5} } },  -- Devout Bracers
        { id = 16692, slot = "HANDS", from = { {kind = "boss", npc = 10811, map = 329, chance = 22} } },  -- Devout Gloves
        { id = 16696, slot = "WAIST", from = { {kind = "trash", map = 229, chance = 7.6, n = 6} } },  -- Devout Belt
        { id = 16694, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Devout Skirt
        { id = 16691, slot = "FEET", from = { {kind = "boss", npc = 10438, map = 329, chance = 20} } },  -- Devout Sandals
      } },
      T05 = { set = 514, items = {
        { id = 22080, slot = "HEAD", from = { {kind = "quest", quest = 9003, npc = 16013, side = 1}, {kind = "quest", quest = 9009, npc = 16012, side = 2} } },  -- Virtuous Crown
        { id = 22082, slot = "SHOULDER", from = { {kind = "quest", quest = 8955, npc = 16016, side = 1}, {kind = "quest", quest = 9019, npc = 16016, side = 2} } },  -- Virtuous Mantle
        { id = 22083, slot = "CHEST", from = { {kind = "quest", quest = 9003, npc = 16013, side = 1}, {kind = "quest", quest = 9009, npc = 16012, side = 2} } },  -- Virtuous Robe
        { id = 22079, slot = "WRIST", from = { {kind = "quest", quest = 8909, npc = 16013, side = 1}, {kind = "quest", quest = 8916, npc = 16012, side = 2} } },  -- Virtuous Bracers
        { id = 22081, slot = "HANDS", from = { {kind = "quest", quest = 8934, npc = 16013, side = 1}, {kind = "quest", quest = 8940, npc = 16012, side = 2} } },  -- Virtuous Gloves
        { id = 22078, slot = "WAIST", from = { {kind = "quest", quest = 8934, npc = 16013, side = 1}, {kind = "quest", quest = 8940, npc = 16012, side = 2} } },  -- Virtuous Belt
        { id = 22085, slot = "LEGS", from = { {kind = "quest", quest = 8955, npc = 16016, side = 1}, {kind = "quest", quest = 9019, npc = 16016, side = 2} } },  -- Virtuous Skirt
        { id = 22084, slot = "FEET", from = { {kind = "quest", quest = 8955, npc = 16016, side = 1}, {kind = "quest", quest = 9019, npc = 16016, side = 2} } },  -- Virtuous Sandals
      } },
      T1 = { set = 202, items = {
        { id = 16813, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 20} } },  -- Circlet of Prophecy
        { id = 16816, slot = "SHOULDER", from = { {kind = "boss", npc = 12098, map = 409, chance = 33.3} } },  -- Mantle of Prophecy
        { id = 16815, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 25} } },  -- Robes of Prophecy
        { id = 16819, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Vambraces of Prophecy
        { id = 16812, slot = "HANDS", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Gloves of Prophecy
        { id = 16817, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Girdle of Prophecy
        { id = 16814, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 20} } },  -- Pants of Prophecy
        { id = 16811, slot = "FEET", from = { {kind = "boss", npc = 12264, map = 409, chance = 25} } },  -- Boots of Prophecy
      } },
      T2 = { set = 211, items = {
        { id = 16921, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Halo of Transcendence
        { id = 16924, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Pauldrons of Transcendence
        { id = 16923, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Robes of Transcendence
        { id = 16926, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Bindings of Transcendence
        { id = 16920, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Handguards of Transcendence
        { id = 16925, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Belt of Transcendence
        { id = 16922, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Leggings of Transcendence
        { id = 16919, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Boots of Transcendence
      } },
      T3 = { set = 525, items = {
        { id = 22514, slot = "HEAD", from = { {kind = "token", item = 22367, n = 1, quest = 9113, npc = 16113, needs = {{item = 22376, n = 15}, {item = 14342, n = 3}, {item = 20725, n = 3}}, drops = {{15928, 33.3}}} } },  -- Circlet of Faith
        { id = 22515, slot = "SHOULDER", from = { {kind = "token", item = 22368, n = 1, quest = 9114, npc = 16113, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Shoulderpads of Faith
        { id = 22512, slot = "CHEST", from = { {kind = "token", item = 22351, n = 1, quest = 9111, npc = 16113, needs = {{item = 22376, n = 25}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{-181366, 33.3}}} } },  -- Robe of Faith
        { id = 22519, slot = "WRIST", from = { {kind = "token", item = 22369, n = 1, quest = 9118, npc = 16113, needs = {{item = 22376, n = 6}, {item = 12363, n = 1}, {item = 20725, n = 1}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Bindings of Faith
        { id = 22517, slot = "HANDS", from = { {kind = "token", item = 22371, n = 1, quest = 9116, npc = 16113, needs = {{item = 22376, n = 8}, {item = 14342, n = 4}}, drops = {{15952, 33.3}}} } },  -- Gloves of Faith
        { id = 22518, slot = "WAIST", from = { {kind = "token", item = 22370, n = 1, quest = 9117, npc = 16113, needs = {{item = 22376, n = 8}, {item = 12363, n = 2}, {item = 14342, n = 2}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Belt of Faith
        { id = 22513, slot = "LEGS", from = { {kind = "token", item = 22366, n = 1, quest = 9112, npc = 16113, needs = {{item = 22376, n = 20}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{16011, 33.3}}} } },  -- Leggings of Faith
        { id = 22516, slot = "FEET", from = { {kind = "token", item = 22372, n = 1, quest = 9115, npc = 16113, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Sandals of Faith
        { id = 23061, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of Faith
      } },
    },
    SHAMAN = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 187, items = {
        { id = 16667, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Coif of Elements
        { id = 16669, slot = "SHOULDER", from = { {kind = "boss", npc = 10339, chance = 20} } },  -- Pauldrons of Elements
        { id = 16666, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Vest of Elements
        { id = 16671, slot = "WRIST", from = { {kind = "trash", npc = 10478, map = 289, chance = 1.5, n = 1}, {kind = "trash", map = 329, chance = 4.8, n = 3} } },  -- Bindings of Elements
        { id = 16672, slot = "HANDS", from = { {kind = "boss", npc = 9816, map = 229, chance = 20} } },  -- Gauntlets of Elements
        { id = 16673, slot = "WAIST", from = { {kind = "trash", map = 229, chance = 4.4, n = 6} } },  -- Cord of Elements
        { id = 16668, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Kilt of Elements
        { id = 16670, slot = "FEET", from = { {kind = "boss", npc = 9196, map = 229, chance = 16.7} } },  -- Boots of Elements
      } },
      T05 = { set = 519, items = {
        { id = 22097, slot = "HEAD", from = { {kind = "quest", quest = 9011, npc = 16012, side = 2} } },  -- Coif of The Five Thunders
        { id = 22101, slot = "SHOULDER", from = { {kind = "quest", quest = 8957, npc = 16016, side = 2} } },  -- Pauldrons of The Five Thunders
        { id = 22102, slot = "CHEST", from = { {kind = "quest", quest = 9011, npc = 16012, side = 2} } },  -- Vest of The Five Thunders
        { id = 22095, slot = "WRIST", from = { {kind = "quest", quest = 8918, npc = 16012, side = 2} } },  -- Bindings of The Five Thunders
        { id = 22099, slot = "HANDS", from = { {kind = "quest", quest = 8942, npc = 16012, side = 2} } },  -- Gauntlets of The Five Thunders
        { id = 22098, slot = "WAIST", from = { {kind = "quest", quest = 8942, npc = 16012, side = 2} } },  -- Cord of The Five Thunders
        { id = 22100, slot = "LEGS", from = { {kind = "quest", quest = 8957, npc = 16016, side = 2} } },  -- Kilt of The Five Thunders
        { id = 22096, slot = "FEET", from = { {kind = "quest", quest = 8957, npc = 16016, side = 2} } },  -- Boots of The Five Thunders
      } },
      T1 = { set = 207, items = {
        { id = 16842, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 16.7} } },  -- Earthfury Helmet
        { id = 16844, slot = "SHOULDER", from = { {kind = "boss", npc = 12056, map = 409, chance = 30} } },  -- Earthfury Epaulets
        { id = 16841, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 20} } },  -- Earthfury Vestments
        { id = 16840, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Earthfury Bracers
        { id = 16839, slot = "HANDS", from = { {kind = "boss", npc = 12259, map = 409, chance = 25} } },  -- Earthfury Gauntlets
        { id = 16838, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Earthfury Belt
        { id = 16843, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 16.7} } },  -- Earthfury Legguards
        { id = 16837, slot = "FEET", from = { {kind = "boss", npc = 12118, map = 409, chance = 20} } },  -- Earthfury Boots
      } },
      T2 = { set = 216, items = {
        { id = 16947, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Helmet of Ten Storms
        { id = 16945, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Epaulets of Ten Storms
        { id = 16950, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Breastplate of Ten Storms
        { id = 16943, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Bracers of Ten Storms
        { id = 16948, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Gauntlets of Ten Storms
        { id = 16944, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Belt of Ten Storms
        { id = 16946, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Legplates of Ten Storms
        { id = 16949, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Greaves of Ten Storms
      } },
      T3 = { set = 527, items = {
        { id = 22466, slot = "HEAD", from = { {kind = "token", item = 22360, n = 1, quest = 9070, npc = 16134, needs = {{item = 22374, n = 15}, {item = 12360, n = 4}, {item = 20725, n = 2}}, drops = {{15928, 33.3}}} } },  -- Earthshatter Headpiece
        { id = 22467, slot = "SHOULDER", from = { {kind = "token", item = 22361, n = 1, quest = 9071, npc = 16134, needs = {{item = 22374, n = 12}, {item = 12360, n = 2}, {item = 14342, n = 2}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Earthshatter Spaulders
        { id = 22464, slot = "CHEST", from = { {kind = "token", item = 22350, n = 1, quest = 9068, npc = 16134, needs = {{item = 22374, n = 25}, {item = 12360, n = 4}, {item = 15407, n = 3}}, drops = {{-181366, 33.3}}} } },  -- Earthshatter Tunic
        { id = 22471, slot = "WRIST", from = { {kind = "token", item = 22362, n = 1, quest = 9075, npc = 16134, needs = {{item = 22374, n = 6}, {item = 12360, n = 1}, {item = 15407, n = 2}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Earthshatter Wristguards
        { id = 22469, slot = "HANDS", from = { {kind = "token", item = 22364, n = 1, quest = 9073, npc = 16134, needs = {{item = 22374, n = 8}, {item = 12360, n = 1}, {item = 15407, n = 5}}, drops = {{15952, 33.3}}} } },  -- Earthshatter Handguards
        { id = 22470, slot = "WAIST", from = { {kind = "token", item = 22363, n = 1, quest = 9074, npc = 16134, needs = {{item = 22374, n = 8}, {item = 12360, n = 1}, {item = 20725, n = 3}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Earthshatter Girdle
        { id = 22465, slot = "LEGS", from = { {kind = "token", item = 22359, n = 1, quest = 9069, npc = 16134, needs = {{item = 22374, n = 20}, {item = 12360, n = 3}, {item = 15407, n = 5}}, drops = {{16011, 33.3}}} } },  -- Earthshatter Legguards
        { id = 22468, slot = "FEET", from = { {kind = "token", item = 22365, n = 1, quest = 9072, npc = 16134, needs = {{item = 22374, n = 12}, {item = 12360, n = 1}, {item = 20725, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Earthshatter Boots
        { id = 23065, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of the Earthshatterer
      } },
    },
    MAGE = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 181, items = {
        { id = 16686, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Magister's Crown
        { id = 16689, slot = "SHOULDER", from = { {kind = "boss", npc = 10508, map = 289, chance = 16.7} } },  -- Magister's Mantle
        { id = 16688, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Magister's Robes
        { id = 16683, slot = "WRIST", from = { {kind = "trash", map = 229, chance = 3.5, n = 5} } },  -- Magister's Bindings
        { id = 16684, slot = "HANDS", from = { {kind = "boss", npc = 11261, map = 289, chance = 14}, {kind = "trash", npc = 10469, map = 289, chance = 4.6, n = 1} } },  -- Magister's Gloves
        { id = 16685, slot = "WAIST", from = { {kind = "trash", npc = 9239, map = 229, chance = 2.2, n = 1}, {kind = "trash", npc = 10469, map = 289, chance = 1.6, n = 1}, {kind = "trash", map = 329, chance = 2.6, n = 5} } },  -- Magister's Belt
        { id = 16687, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Magister's Leggings
        { id = 16682, slot = "FEET", from = { {kind = "boss", npc = 10558, map = 329, chance = 20} } },  -- Magister's Boots
      } },
      T05 = { set = 517, items = {
        { id = 22065, slot = "HEAD", from = { {kind = "quest", quest = 9001, npc = 16013, side = 1}, {kind = "quest", quest = 9014, npc = 16012, side = 2} } },  -- Sorcerer's Crown
        { id = 22068, slot = "SHOULDER", from = { {kind = "quest", quest = 8953, npc = 16016, side = 1}, {kind = "quest", quest = 9018, npc = 16016, side = 2} } },  -- Sorcerer's Mantle
        { id = 22069, slot = "CHEST", from = { {kind = "quest", quest = 9001, npc = 16013, side = 1}, {kind = "quest", quest = 9014, npc = 16012, side = 2} } },  -- Sorcerer's Robes
        { id = 22063, slot = "WRIST", from = { {kind = "quest", quest = 8907, npc = 16013, side = 1}, {kind = "quest", quest = 8915, npc = 16012, side = 2} } },  -- Sorcerer's Bindings
        { id = 22066, slot = "HANDS", from = { {kind = "quest", quest = 8932, npc = 16013, side = 1}, {kind = "quest", quest = 8939, npc = 16012, side = 2} } },  -- Sorcerer's Gloves
        { id = 22062, slot = "WAIST", from = { {kind = "quest", quest = 8932, npc = 16013, side = 1}, {kind = "quest", quest = 8939, npc = 16012, side = 2} } },  -- Sorcerer's Belt
        { id = 22067, slot = "LEGS", from = { {kind = "quest", quest = 8953, npc = 16016, side = 1}, {kind = "quest", quest = 9018, npc = 16016, side = 2} } },  -- Sorcerer's Leggings
        { id = 22064, slot = "FEET", from = { {kind = "quest", quest = 8953, npc = 16016, side = 1}, {kind = "quest", quest = 9018, npc = 16016, side = 2} } },  -- Sorcerer's Boots
      } },
      T1 = { set = 201, items = {
        { id = 16795, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 20} } },  -- Arcanist Crown
        { id = 16797, slot = "SHOULDER", from = { {kind = "boss", npc = 12056, map = 409, chance = 33.3} } },  -- Arcanist Mantle
        { id = 16798, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 25} } },  -- Arcanist Robes
        { id = 16799, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Arcanist Bindings
        { id = 16801, slot = "HANDS", from = { {kind = "boss", npc = 12264, map = 409, chance = 33.3} } },  -- Arcanist Gloves
        { id = 16802, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Arcanist Belt
        { id = 16796, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 20} } },  -- Arcanist Leggings
        { id = 16800, slot = "FEET", from = { {kind = "boss", npc = 12118, map = 409, chance = 20} } },  -- Arcanist Boots
      } },
      T2 = { set = 210, items = {
        { id = 16914, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Netherwind Crown
        { id = 16917, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Netherwind Mantle
        { id = 16916, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Netherwind Robes
        { id = 16918, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Netherwind Bindings
        { id = 16913, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Netherwind Gloves
        { id = 16818, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Netherwind Belt
        { id = 16915, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Netherwind Pants
        { id = 16912, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Netherwind Boots
      } },
      T3 = { set = 526, items = {
        { id = 22498, slot = "HEAD", from = { {kind = "token", item = 22367, n = 1, quest = 9097, npc = 16116, needs = {{item = 22376, n = 15}, {item = 14342, n = 3}, {item = 20725, n = 3}}, drops = {{15928, 33.3}}} } },  -- Frostfire Circlet
        { id = 22499, slot = "SHOULDER", from = { {kind = "token", item = 22368, n = 1, quest = 9098, npc = 16116, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Frostfire Shoulderpads
        { id = 22496, slot = "CHEST", from = { {kind = "token", item = 22351, n = 1, quest = 9095, npc = 16116, needs = {{item = 22376, n = 25}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{-181366, 33.3}}} } },  -- Frostfire Robe
        { id = 22503, slot = "WRIST", from = { {kind = "token", item = 22369, n = 1, quest = 9102, npc = 16116, needs = {{item = 22376, n = 6}, {item = 12363, n = 1}, {item = 20725, n = 1}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Frostfire Bindings
        { id = 22501, slot = "HANDS", from = { {kind = "token", item = 22371, n = 1, quest = 9100, npc = 16116, needs = {{item = 22376, n = 8}, {item = 14342, n = 4}}, drops = {{15952, 33.3}}} } },  -- Frostfire Gloves
        { id = 22502, slot = "WAIST", from = { {kind = "token", item = 22370, n = 1, quest = 9101, npc = 16116, needs = {{item = 22376, n = 8}, {item = 12363, n = 2}, {item = 14342, n = 2}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Frostfire Belt
        { id = 22497, slot = "LEGS", from = { {kind = "token", item = 22366, n = 1, quest = 9096, npc = 16116, needs = {{item = 22376, n = 20}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{16011, 33.3}}} } },  -- Frostfire Leggings
        { id = 22500, slot = "FEET", from = { {kind = "token", item = 22372, n = 1, quest = 9099, npc = 16116, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Frostfire Sandals
        { id = 23062, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Frostfire Ring
      } },
    },
    WARLOCK = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 183, items = {
        { id = 16698, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Dreadmist Mask
        { id = 16701, slot = "SHOULDER", from = { {kind = "boss", npc = 10503, map = 289, chance = 17} } },  -- Dreadmist Mantle
        { id = 16700, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Dreadmist Robe
        { id = 16703, slot = "WRIST", from = { {kind = "trash", map = 229, chance = 3.5, n = 7} } },  -- Dreadmist Bracers
        { id = 16705, slot = "HANDS", from = { {kind = "boss", npc = 10901, map = 289, chance = 17} } },  -- Dreadmist Wraps
        { id = 16702, slot = "WAIST", from = { {kind = "trash", npc = 10477, map = 289, chance = 1.7, n = 1}, {kind = "trash", map = 329, chance = 1.3, n = 3} } },  -- Dreadmist Belt
        { id = 16699, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Dreadmist Leggings
        { id = 16704, slot = "FEET", from = { {kind = "boss", npc = 10436, map = 329, chance = 20} } },  -- Dreadmist Sandals
      } },
      T05 = { set = 518, items = {
        { id = 22074, slot = "HEAD", from = { {kind = "quest", quest = 9005, npc = 16013, side = 1}, {kind = "quest", quest = 9012, npc = 16012, side = 2} } },  -- Deathmist Mask
        { id = 22073, slot = "SHOULDER", from = { {kind = "quest", quest = 8958, npc = 16016, side = 1}, {kind = "quest", quest = 9021, npc = 16016, side = 2} } },  -- Deathmist Mantle
        { id = 22075, slot = "CHEST", from = { {kind = "quest", quest = 9005, npc = 16013, side = 1}, {kind = "quest", quest = 9012, npc = 16012, side = 2} } },  -- Deathmist Robe
        { id = 22071, slot = "WRIST", from = { {kind = "quest", quest = 8911, npc = 16013, side = 1}, {kind = "quest", quest = 8919, npc = 16012, side = 2} } },  -- Deathmist Bracers
        { id = 22077, slot = "HANDS", from = { {kind = "quest", quest = 8936, npc = 16013, side = 1}, {kind = "quest", quest = 8943, npc = 16012, side = 2} } },  -- Deathmist Wraps
        { id = 22070, slot = "WAIST", from = { {kind = "quest", quest = 8936, npc = 16013, side = 1}, {kind = "quest", quest = 8943, npc = 16012, side = 2} } },  -- Deathmist Belt
        { id = 22072, slot = "LEGS", from = { {kind = "quest", quest = 8958, npc = 16016, side = 1}, {kind = "quest", quest = 9021, npc = 16016, side = 2} } },  -- Deathmist Leggings
        { id = 22076, slot = "FEET", from = { {kind = "quest", quest = 8958, npc = 16016, side = 1}, {kind = "quest", quest = 9021, npc = 16016, side = 2} } },  -- Deathmist Sandals
      } },
      T1 = { set = 203, items = {
        { id = 16808, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 20} } },  -- Felheart Horns
        { id = 16807, slot = "SHOULDER", from = { {kind = "boss", npc = 12056, map = 409, chance = 33.3} } },  -- Felheart Shoulder Pads
        { id = 16809, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 25} } },  -- Felheart Robes
        { id = 16804, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Felheart Bracers
        { id = 16805, slot = "HANDS", from = { {kind = "boss", npc = 12118, map = 409, chance = 33} } },  -- Felheart Gloves
        { id = 16806, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Felheart Belt
        { id = 16810, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 20} } },  -- Felheart Pants
        { id = 16803, slot = "FEET", from = { {kind = "boss", npc = 12264, map = 409, chance = 25} } },  -- Felheart Slippers
      } },
      T2 = { set = 212, items = {
        { id = 16929, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Nemesis Skullcap
        { id = 16932, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Nemesis Spaulders
        { id = 16931, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Nemesis Robes
        { id = 16934, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Nemesis Bracers
        { id = 16928, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Nemesis Gloves
        { id = 16933, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Nemesis Belt
        { id = 16930, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Nemesis Leggings
        { id = 16927, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Nemesis Boots
      } },
      T3 = { set = 529, items = {
        { id = 22506, slot = "HEAD", from = { {kind = "token", item = 22367, n = 1, quest = 9105, npc = 16133, needs = {{item = 22376, n = 15}, {item = 14342, n = 3}, {item = 20725, n = 3}}, drops = {{15928, 33.3}}} } },  -- Plagueheart Circlet
        { id = 22507, slot = "SHOULDER", from = { {kind = "token", item = 22368, n = 1, quest = 9106, npc = 16133, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Plagueheart Shoulderpads
        { id = 22504, slot = "CHEST", from = { {kind = "token", item = 22351, n = 1, quest = 9103, npc = 16133, needs = {{item = 22376, n = 25}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{-181366, 33.3}}} } },  -- Plagueheart Robe
        { id = 22511, slot = "WRIST", from = { {kind = "token", item = 22369, n = 1, quest = 9110, npc = 16133, needs = {{item = 22376, n = 6}, {item = 12363, n = 1}, {item = 20725, n = 1}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Plagueheart Bindings
        { id = 22509, slot = "HANDS", from = { {kind = "token", item = 22371, n = 1, quest = 9108, npc = 16133, needs = {{item = 22376, n = 8}, {item = 14342, n = 4}}, drops = {{15952, 33.3}}} } },  -- Plagueheart Gloves
        { id = 22510, slot = "WAIST", from = { {kind = "token", item = 22370, n = 1, quest = 9109, npc = 16133, needs = {{item = 22376, n = 8}, {item = 12363, n = 2}, {item = 14342, n = 2}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Plagueheart Belt
        { id = 22505, slot = "LEGS", from = { {kind = "token", item = 22366, n = 1, quest = 9104, npc = 16133, needs = {{item = 22376, n = 20}, {item = 14342, n = 4}, {item = 20725, n = 2}}, drops = {{16011, 33.3}}} } },  -- Plagueheart Leggings
        { id = 22508, slot = "FEET", from = { {kind = "token", item = 22372, n = 1, quest = 9107, npc = 16133, needs = {{item = 22376, n = 12}, {item = 14342, n = 2}, {item = 15407, n = 3}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Plagueheart Sandals
        { id = 23063, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Plagueheart Ring
      } },
    },
    DRUID = {  -- src: https://github.com/cmangos/classic-db
      T0 = { set = 185, items = {
        { id = 16720, slot = "HEAD", from = { {kind = "boss", npc = 1853, map = 289, chance = 11.1} } },  -- Wildheart Cowl
        { id = 16718, slot = "SHOULDER", from = { {kind = "boss", npc = 10268, map = 229, chance = 15} } },  -- Wildheart Spaulders
        { id = 16706, slot = "CHEST", from = { {kind = "boss", npc = 10363, map = 229, chance = 11.1} } },  -- Wildheart Vest
        { id = 16714, slot = "WRIST", from = { {kind = "trash", npc = 10495, map = 289, chance = 1.4, n = 1}, {kind = "trash", map = 329, chance = 4.6, n = 3} } },  -- Wildheart Bracers
        { id = 16717, slot = "HANDS", from = { {kind = "trash", map = 229, chance = 4.5, n = 7}, {kind = "boss", npc = 10516, map = 329, chance = 20} } },  -- Wildheart Gloves
        { id = 16716, slot = "WAIST", from = { {kind = "trash", map = 229, chance = 1.1, n = 2}, {kind = "boss", npc = 10507, map = 289, chance = 4}, {kind = "trash", map = 289, chance = 5.2, n = 3}, {kind = "trash", map = 329, chance = 0.48, n = 2} } },  -- Wildheart Belt
        { id = 16719, slot = "LEGS", from = { {kind = "boss", npc = 10440, map = 329, chance = 11.1} } },  -- Wildheart Kilt
        { id = 16715, slot = "FEET", from = { {kind = "boss", npc = 10596, map = 229, chance = 15} } },  -- Wildheart Boots
      } },
      T05 = { set = 513, items = {
        { id = 22109, slot = "HEAD", from = { {kind = "quest", quest = 8999, npc = 16013, side = 1}, {kind = "quest", quest = 9007, npc = 16012, side = 2} } },  -- Feralheart Cowl
        { id = 22112, slot = "SHOULDER", from = { {kind = "quest", quest = 8951, npc = 16016, side = 1}, {kind = "quest", quest = 9016, npc = 16016, side = 2} } },  -- Feralheart Spaulders
        { id = 22113, slot = "CHEST", from = { {kind = "quest", quest = 8999, npc = 16013, side = 1}, {kind = "quest", quest = 9007, npc = 16012, side = 2} } },  -- Feralheart Vest
        { id = 22108, slot = "WRIST", from = { {kind = "quest", quest = 8905, npc = 16013, side = 1}, {kind = "quest", quest = 8913, npc = 16012, side = 2} } },  -- Feralheart Bracers
        { id = 22110, slot = "HANDS", from = { {kind = "quest", quest = 8926, npc = 16013, side = 1}, {kind = "quest", quest = 8927, npc = 16012, side = 2} } },  -- Feralheart Gloves
        { id = 22106, slot = "WAIST", from = { {kind = "quest", quest = 8926, npc = 16013, side = 1}, {kind = "quest", quest = 8927, npc = 16012, side = 2} } },  -- Feralheart Belt
        { id = 22111, slot = "LEGS", from = { {kind = "quest", quest = 8951, npc = 16016, side = 1}, {kind = "quest", quest = 9016, npc = 16016, side = 2} } },  -- Feralheart Kilt
        { id = 22107, slot = "FEET", from = { {kind = "quest", quest = 8951, npc = 16016, side = 1}, {kind = "quest", quest = 9016, npc = 16016, side = 2} } },  -- Feralheart Boots
      } },
      T1 = { set = 205, items = {
        { id = 16834, slot = "HEAD", from = { {kind = "boss", npc = 12057, map = 409, chance = 16.7} } },  -- Cenarion Helm
        { id = 16836, slot = "SHOULDER", from = { {kind = "boss", npc = 12056, map = 409, chance = 30} } },  -- Cenarion Spaulders
        { id = 16833, slot = "CHEST", from = { {kind = "boss", npc = 11988, map = 409, chance = 20} } },  -- Cenarion Vestments
        { id = 16830, slot = "WRIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Cenarion Bracers
        { id = 16831, slot = "HANDS", from = { {kind = "boss", npc = 12264, map = 409, chance = 33.3} } },  -- Cenarion Gloves
        { id = 16828, slot = "WAIST", from = { {kind = "trash", map = 409, chance = 1, n = 15} } },  -- Cenarion Belt
        { id = 16835, slot = "LEGS", from = { {kind = "boss", npc = 11982, map = 409, chance = 16.7} } },  -- Cenarion Leggings
        { id = 16829, slot = "FEET", from = { {kind = "boss", npc = 12118, map = 409, chance = 20} } },  -- Cenarion Boots
      } },
      T2 = { set = 214, items = {
        { id = 16900, slot = "HEAD", from = { {kind = "boss", npc = 10184, map = 249, chance = 11.1} } },  -- Stormrage Cover
        { id = 16902, slot = "SHOULDER", from = { {kind = "boss", npc = 14020, map = 469, chance = 11.1} } },  -- Stormrage Pauldrons
        { id = 16897, slot = "CHEST", from = { {kind = "boss", npc = 11583, map = 469, chance = 11.1} } },  -- Stormrage Chestguard
        { id = 16904, slot = "WRIST", from = { {kind = "boss", npc = 12435, map = 469, chance = 11.1} } },  -- Stormrage Bracers
        { id = 16899, slot = "HANDS", from = { {kind = "boss", npc = 11981, map = 469, chance = 4}, {kind = "boss", npc = 11983, map = 469, chance = 4}, {kind = "boss", npc = 14601, map = 469, chance = 4} } },  -- Stormrage Handguards
        { id = 16903, slot = "WAIST", from = { {kind = "boss", npc = 13020, map = 469, chance = 11.1} } },  -- Stormrage Belt
        { id = 16901, slot = "LEGS", from = { {kind = "boss", npc = 11502, map = 409, chance = 11.1} } },  -- Stormrage Legguards
        { id = 16898, slot = "FEET", from = { {kind = "boss", npc = 12017, map = 469, chance = 11.1} } },  -- Stormrage Boots
      } },
      T3 = { set = 521, items = {
        { id = 22490, slot = "HEAD", from = { {kind = "token", item = 22360, n = 1, quest = 9088, npc = 16135, needs = {{item = 22373, n = 15}, {item = 15407, n = 6}, {item = 20725, n = 2}}, drops = {{15928, 33.3}}} } },  -- Dreamwalker Headpiece
        { id = 22491, slot = "SHOULDER", from = { {kind = "token", item = 22361, n = 1, quest = 9089, npc = 16135, needs = {{item = 22373, n = 12}, {item = 15407, n = 5}, {item = 20725, n = 1}}, drops = {{15931, 33.3}, {16028, 33.3}, {15932, 8.3}}} } },  -- Dreamwalker Spaulders
        { id = 22488, slot = "CHEST", from = { {kind = "token", item = 22350, n = 1, quest = 9086, npc = 16135, needs = {{item = 22373, n = 25}, {item = 15407, n = 6}, {item = 20725, n = 2}}, drops = {{-181366, 33.3}}} } },  -- Dreamwalker Tunic
        { id = 22495, slot = "WRIST", from = { {kind = "token", item = 22362, n = 1, quest = 9093, npc = 16135, needs = {{item = 22373, n = 6}, {item = 12363, n = 1}, {item = 15407, n = 2}}, drops = {{15953, 33.3}, {15956, 33.3}, {15932, 8.3}}} } },  -- Dreamwalker Wristguards
        { id = 22493, slot = "HANDS", from = { {kind = "token", item = 22364, n = 1, quest = 9091, npc = 16135, needs = {{item = 22373, n = 8}, {item = 15407, n = 5}, {item = 20725, n = 1}}, drops = {{15952, 33.3}}} } },  -- Dreamwalker Handguards
        { id = 22494, slot = "WAIST", from = { {kind = "token", item = 22363, n = 1, quest = 9092, npc = 16135, needs = {{item = 22373, n = 8}, {item = 14342, n = 3}, {item = 15407, n = 2}}, drops = {{15936, 33.3}, {15954, 33.3}, {15932, 8.3}}} } },  -- Dreamwalker Girdle
        { id = 22489, slot = "LEGS", from = { {kind = "token", item = 22359, n = 1, quest = 9087, npc = 16135, needs = {{item = 22373, n = 20}, {item = 15407, n = 8}, {item = 20725, n = 1}}, drops = {{16011, 33.3}}} } },  -- Dreamwalker Legguards
        { id = 22492, slot = "FEET", from = { {kind = "token", item = 22365, n = 1, quest = 9090, npc = 16135, needs = {{item = 22373, n = 12}, {item = 14342, n = 3}, {item = 15407, n = 2}}, drops = {{16060, 33.3}, {16061, 33.3}, {15932, 8.3}}} } },  -- Dreamwalker Boots
        { id = 23064, slot = "RING", from = { {kind = "boss", npc = 15990, map = 533, chance = 11.1} } },  -- Ring of The Dreamwalker
      } },
    },
  },
  -- cadena del T0.5 (Dungeon Set 2). src: https://github.com/cmangos/classic-db
  t05chain = {
    common = {
      {quest = 8922, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, turnin = 16014, tw = {1446, 0.5247, 0.2723}, lvl = 58, next = 8921, gives = 21985, needs = {{item = 21985, n = 1}}},  -- A Supernatural Device
      {quest = 8923, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, turnin = 16014, tw = {1446, 0.5247, 0.2723}, lvl = 58, next = 8921, gives = 22382, needs = {{item = 22382, n = 1}}},  -- A Supernatural Device
      {quest = 8921, side = 0, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, lvl = 58, next = 8924, money = -400000, needs = {{item = 16006, n = 1}, {item = 16203, n = 4}, {item = 13423, n = 10}, {item = 22338, n = 25}}, rew = {22320}},  -- The Ectoplasmic Distiller
      {quest = 8924, side = 0, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, lvl = 58, prev = 8921, next = 8925, gives = 21946, money = 9000, needs = {{item = 21937, n = 12}, {item = 21936, n = 12}, {item = 21935, n = 12}, {item = 21946, n = 1}}},  -- Hunting for Ectoplasm
      {quest = 8925, side = 0, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, lvl = 58, prev = 8924, next = 8928, money = 9000, needs = {{item = 21938, n = 1}}},  -- A Portable Power Source
      {quest = 8928, side = 0, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, lvl = 58, prev = 8925, needs = {{item = 21939, n = 1}}},  -- A Shifty Merchant
      {quest = 8977, side = 1, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8928, gives = 22115, needs = {{item = 22115, n = 1}}},  -- Return to Deliana
      {quest = 8978, side = 2, npc = 16014, zone = 1446, w = {1446, 0.5247, 0.2723}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8928, gives = 22115, needs = {{item = 22115, n = 1}}},  -- Return to Mokvar
      {quest = 8929, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, turnin = 16016, tw = {1423, 0.2612, 0.113}, lvl = 58, next = 8945, gives = 22115},  -- In Search of Anthion
      {quest = 8930, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, turnin = 16016, tw = {1423, 0.2612, 0.113}, lvl = 58, next = 8945, gives = 22115},  -- In Search of Anthion
      {quest = 8945, side = 0, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16031, lvl = 58, next = 8946, kill = {{npc = 16031, n = 1}}, rew = {22137}},  -- Dead Man's Plea
      {quest = 8946, side = 0, npc = 16031, zone = "Eastern Plaguelands", turnin = 16016, tw = {1423, 0.2612, 0.113}, lvl = 58, prev = 8945, next = 8947, gives = 22139, needs = {{item = 22139, n = 1}}},  -- Proof of Life
      {quest = 8947, side = 0, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, lvl = 58, prev = 8946, next = 8948, needs = {{item = 11371, n = 3}, {item = 12810, n = 20}, {item = 14342, n = 3}, {item = 15407, n = 4}}},  -- Anthion's Strange Request
      {quest = 8948, side = 0, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16032, tinst = 429, lvl = 58, prev = 8947, next = 8949, gives = 21983, needs = {{item = 21983, n = 1}}},  -- Anthion's Old Friend
      {quest = 8949, side = 0, npc = 16032, zone = "Dire Maul", inst = 429, lvl = 58, prev = 8948, next = 8950, needs = {{item = 21982, n = 25}}, choice = {22150, 22149}},  -- Falrin's Vendetta
      {quest = 8950, side = 0, npc = 16032, zone = "Dire Maul", inst = 429, lvl = 58, prev = 8949, needs = {{item = 22224, n = 1}, {item = 20520, n = 4}, {item = 14344, n = 8}}},  -- The Instigator's Enchantment
      {quest = 9015, side = 0, npc = 16032, zone = "Dire Maul", inst = 429, turnin = 16016, tw = {1423, 0.2612, 0.113}, lvl = 58, prev = 8950, gives = 21986, needs = {{item = 22047, n = 1}}},  -- The Challenge
      {quest = 8960, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, turnin = 16033, tw = {1427, 0.3987, 0.9646}, lvl = 58, next = 8961},  -- Bodley's Unfortunate Fate
      {quest = 9032, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, turnin = 16033, tw = {1427, 0.3987, 0.9646}, lvl = 58, next = 8961},  -- Bodley's Unfortunate Fate
      {quest = 8961, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, needs = {{item = 21987, n = 1}, {item = 21988, n = 1}, {item = 21989, n = 1}, {item = 22014, n = 1}}},  -- Three Kings of Flame
      {quest = 8962, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, prev = 8961, next = 8966, ex = 8962, needs = {{item = 22226, n = 1}}, alt = {{quest = 8963, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8961, next = 8967, needs = {{item = 22227, n = 1}}}, {quest = 8964, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8961, next = 8968, needs = {{item = 22228, n = 1}}}, {quest = 8965, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8961, next = 8969, needs = {{item = 22229, n = 1}}}}},  -- Components of Importance
      {quest = 8966, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, prev = 8962, next = 8970, gives = 22049, needs = {{item = 21984, n = 1}, {item = 22049, n = 1}}, kill = {{npc = 16080, n = 1}}, alt = {{quest = 8967, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8963, next = 8970, gives = 22050, needs = {{item = 21984, n = 1}, {item = 22050, n = 1}}, kill = {{npc = 16097, n = 1}}}, {quest = 8968, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8964, next = 8970, gives = 22051, needs = {{item = 21984, n = 1}, {item = 22051, n = 1}}, kill = {{npc = 16101, n = 1}, {npc = 16102, n = 1}}}, {quest = 8969, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8965, next = 8970, gives = 22052, needs = {{item = 21984, n = 1}, {item = 22052, n = 1}}, kill = {{npc = 16118, n = 1}}}}},  -- The Left Piece of Lord Valthalak's Amulet
      {quest = 8970, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, gives = 21984, needs = {{item = 22094, n = 20}}},  -- I See Alcaz Island In Your Future...
      {quest = 8985, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, prev = 8970, next = 8990, needs = {{item = 22227, n = 1}}, choice = {22192, 22193}, alt = {{quest = 8986, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8970, next = 8989, needs = {{item = 22226, n = 1}}, choice = {22192, 22193}}, {quest = 8987, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8970, next = 8991, needs = {{item = 22228, n = 1}}, choice = {22192, 22193}}, {quest = 8988, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8970, next = 8992, needs = {{item = 22229, n = 1}}, choice = {22192, 22193}}}},  -- More Components of Importance
      {quest = 8989, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, prev = 8986, next = 8994, gives = 22049, needs = {{item = 22048, n = 1}, {item = 22049, n = 1}}, kill = {{npc = 16080, n = 1}}, alt = {{quest = 8990, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8985, next = 8994, gives = 22050, needs = {{item = 22048, n = 1}, {item = 22050, n = 1}}, kill = {{npc = 16097, n = 1}}}, {quest = 8991, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8987, next = 8994, gives = 22051, needs = {{item = 22048, n = 1}, {item = 22051, n = 1}}, kill = {{npc = 16101, n = 1}, {npc = 16102, n = 1}}}, {quest = 8992, zone = 1427, w = {1427, 0.3987, 0.9646}, prev = 8988, next = 8994, gives = 22052, needs = {{item = 22048, n = 1}, {item = 22052, n = 1}}, kill = {{npc = 16118, n = 1}}}}},  -- The Right Piece of Lord Valthalak's Amulet
      {quest = 8994, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, lvl = 58, next = 8995, gives = 22048, needs = {{item = 22138, n = 40}, {item = 13512, n = 1}}},  -- Final Preparations
      {quest = 8995, side = 0, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, turnin = 16073, lvl = 58, prev = 8994, next = 8996, gives = 22056, needs = {{item = 22048, n = 1}}, kill = {{npc = 16042, n = 1}}},  -- Mea Culpa, Lord Valthalak
      {quest = 8996, side = 0, npc = 16073, zone = "Blackrock Mountain", turnin = 16033, tw = {1427, 0.3987, 0.9646}, lvl = 58, prev = 8995, needs = {{item = 22056, n = 1}}, rew = {22057, 22344}},  -- Return to Bodley
      {quest = 8997, side = 1, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8996},  -- Back to the Beginning
      {quest = 8998, side = 2, npc = 16033, zone = 1427, w = {1427, 0.3987, 0.9646}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8996},  -- Back to the Beginning
    },
    WARRIOR = {
      {quest = 8912, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16735, n = 1}}, rew = {21996}},  -- An Earnest Proposition
      {quest = 8920, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16735, n = 1}}, rew = {21996}},  -- An Earnest Proposition
      {quest = 8937, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16736, n = 1}, {item = 16737, n = 1}}, rew = {21994, 21998}},  -- Just Compensation
      {quest = 8944, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16736, n = 1}, {item = 16737, n = 1}}, rew = {21994, 21998}},  -- Just Compensation
      {quest = 8959, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16734, n = 1}, {item = 16732, n = 1}, {item = 16733, n = 1}}, rew = {21995, 22000, 22001}},  -- Anthion's Parting Words
      {quest = 9022, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16734, n = 1}, {item = 16732, n = 1}, {item = 16733, n = 1}}, rew = {21995, 22000, 22001}},  -- Anthion's Parting Words
      {quest = 9006, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16731, n = 1}, {item = 16730, n = 1}}, rew = {21999, 21997}},  -- Saving the Best for Last
      {quest = 9013, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16731, n = 1}, {item = 16730, n = 1}}, rew = {21999, 21997}},  -- Saving the Best for Last
    },
    PALADIN = {
      {quest = 8908, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16722, n = 1}}, rew = {22088}},  -- An Earnest Proposition
      {quest = 8933, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16723, n = 1}, {item = 16724, n = 1}}, rew = {22086, 22090}},  -- Just Compensation
      {quest = 8954, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16725, n = 1}, {item = 16728, n = 1}, {item = 16729, n = 1}}, rew = {22087, 22092, 22093}},  -- Anthion's Parting Words
      {quest = 9002, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16727, n = 1}, {item = 16726, n = 1}}, rew = {22091, 22089}},  -- Saving the Best for Last
    },
    HUNTER = {
      {quest = 8906, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16681, n = 1}}, rew = {22011}},  -- An Earnest Proposition
      {quest = 8914, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16681, n = 1}}, rew = {22011}},  -- An Earnest Proposition
      {quest = 8931, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16680, n = 1}, {item = 16676, n = 1}}, rew = {22010, 22015}},  -- Just Compensation
      {quest = 8938, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16680, n = 1}, {item = 16676, n = 1}}, rew = {22010, 22015}},  -- Just Compensation
      {quest = 8952, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16675, n = 1}, {item = 16678, n = 1}, {item = 16679, n = 1}}, rew = {22061, 22017, 22016}},  -- Anthion's Parting Words
      {quest = 9017, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16675, n = 1}, {item = 16678, n = 1}, {item = 16679, n = 1}}, rew = {22061, 22017, 22016}},  -- Anthion's Parting Words
      {quest = 9000, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16677, n = 1}, {item = 16674, n = 1}}, rew = {22013, 22060}},  -- Saving the Best for Last
      {quest = 9008, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16677, n = 1}, {item = 16674, n = 1}}, rew = {22013, 22060}},  -- Saving the Best for Last
    },
    ROGUE = {
      {quest = 8910, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16710, n = 1}}, rew = {22004}},  -- An Earnest Proposition
      {quest = 8917, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16710, n = 1}}, rew = {22004}},  -- An Earnest Proposition
      {quest = 8935, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16713, n = 1}, {item = 16712, n = 1}}, rew = {22002, 22006}},  -- Just Compensation
      {quest = 8941, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16713, n = 1}, {item = 16712, n = 1}}, rew = {22006, 22002}},  -- Just Compensation
      {quest = 8956, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16711, n = 1}, {item = 16709, n = 1}, {item = 16708, n = 1}}, rew = {22003, 22007, 22008}},  -- Anthion's Parting Words
      {quest = 9020, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16711, n = 1}, {item = 16709, n = 1}, {item = 16708, n = 1}}, rew = {22003, 22007, 22008}},  -- Anthion's Parting Words
      {quest = 9004, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16707, n = 1}, {item = 16721, n = 1}}, rew = {22005, 22009}},  -- Saving the Best for Last
      {quest = 9010, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16707, n = 1}, {item = 16721, n = 1}}, rew = {22005, 22009}},  -- Saving the Best for Last
    },
    PRIEST = {
      {quest = 8909, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16697, n = 1}}, rew = {22079}},  -- An Earnest Proposition
      {quest = 8916, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16697, n = 1}}, rew = {22079}},  -- An Earnest Proposition
      {quest = 8934, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16696, n = 1}, {item = 16692, n = 1}}, rew = {22078, 22081}},  -- Just Compensation
      {quest = 8940, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16696, n = 1}, {item = 16692, n = 1}}, rew = {22078, 22081}},  -- Just Compensation
      {quest = 8955, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16691, n = 1}, {item = 16694, n = 1}, {item = 16695, n = 1}}, rew = {22084, 22085, 22082}},  -- Anthion's Parting Words
      {quest = 9019, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16691, n = 1}, {item = 16694, n = 1}, {item = 16695, n = 1}}, rew = {22084, 22085, 22082}},  -- Anthion's Parting Words
      {quest = 9003, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16693, n = 1}, {item = 16690, n = 1}}, rew = {22080, 22083}},  -- Saving the Best for Last
      {quest = 9009, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16693, n = 1}, {item = 16690, n = 1}}, rew = {22080, 22083}},  -- Saving the Best for Last
    },
    SHAMAN = {
      {quest = 8918, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16671, n = 1}}, rew = {22095}},  -- An Earnest Proposition
      {quest = 8942, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16673, n = 1}, {item = 16672, n = 1}}, rew = {22098, 22099}},  -- Just Compensation
      {quest = 8957, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16670, n = 1}, {item = 16668, n = 1}, {item = 16669, n = 1}}, rew = {22096, 22100, 22101}},  -- Anthion's Parting Words
      {quest = 9011, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16667, n = 1}, {item = 16666, n = 1}}, rew = {22097, 22102}},  -- Saving the Best for Last
    },
    MAGE = {
      {quest = 8907, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16683, n = 1}}, rew = {22063}},  -- An Earnest Proposition
      {quest = 8915, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16683, n = 1}}, rew = {22063}},  -- An Earnest Proposition
      {quest = 8932, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16685, n = 1}, {item = 16684, n = 1}}, rew = {22062, 22066}},  -- Just Compensation
      {quest = 8939, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16685, n = 1}, {item = 16684, n = 1}}, rew = {22062, 22066}},  -- Just Compensation
      {quest = 8953, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16682, n = 1}, {item = 16687, n = 1}, {item = 16689, n = 1}}, rew = {22064, 22067, 22068}},  -- Anthion's Parting Words
      {quest = 9018, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 21986, needs = {{item = 16682, n = 1}, {item = 16687, n = 1}, {item = 16689, n = 1}}, rew = {22064, 22067, 22068}},  -- Anthion's Parting Words
      {quest = 9001, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16686, n = 1}, {item = 16688, n = 1}}, rew = {22065, 22069}},  -- Saving the Best for Last
      {quest = 9014, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16686, n = 1}, {item = 16688, n = 1}}, rew = {22065, 22069}},  -- Saving the Best for Last
    },
    WARLOCK = {
      {quest = 8911, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16703, n = 1}}, rew = {22071}},  -- An Earnest Proposition
      {quest = 8919, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16703, n = 1}}, rew = {22071}},  -- An Earnest Proposition
      {quest = 8936, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16702, n = 1}, {item = 16705, n = 1}}, rew = {22070, 22077}},  -- Just Compensation
      {quest = 8943, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16702, n = 1}, {item = 16705, n = 1}}, rew = {22070, 22077}},  -- Just Compensation
      {quest = 8958, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16704, n = 1}, {item = 16699, n = 1}, {item = 16701, n = 1}}, rew = {22076, 22072, 22073}},  -- Anthion's Parting Words
      {quest = 9021, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16704, n = 1}, {item = 16699, n = 1}, {item = 16701, n = 1}}, rew = {22076, 22072, 22073}},  -- Anthion's Parting Words
      {quest = 9005, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16698, n = 1}, {item = 16700, n = 1}}, rew = {22074, 22075}},  -- Saving the Best for Last
      {quest = 9012, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16698, n = 1}, {item = 16700, n = 1}}, rew = {22074, 22075}},  -- Saving the Best for Last
    },
    DRUID = {
      {quest = 8905, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, next = 8922, money = -200000, needs = {{item = 21928, n = 15}, {item = 16714, n = 1}}, rew = {22108}},  -- An Earnest Proposition
      {quest = 8913, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, next = 8923, money = -200000, needs = {{item = 22381, n = 15}, {item = 16714, n = 1}}, rew = {22108}},  -- An Earnest Proposition
      {quest = 8926, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8977, next = 8929, needs = {{item = 16716, n = 1}, {item = 16717, n = 1}}, rew = {22106, 22110}},  -- Just Compensation
      {quest = 8927, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8978, next = 8930, needs = {{item = 16716, n = 1}, {item = 16717, n = 1}}, rew = {22106, 22110}},  -- Just Compensation
      {quest = 8951, side = 1, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16013, tw = {1455, 0.4353, 0.5264}, lvl = 58, prev = 9015, next = 8960, gives = 22047, needs = {{item = 16715, n = 1}, {item = 16719, n = 1}, {item = 16718, n = 1}}, rew = {22107, 22111, 22112}},  -- Anthion's Parting Words
      {quest = 9016, side = 2, npc = 16016, zone = 1423, w = {1423, 0.2612, 0.113}, turnin = 16012, tw = {1454, 0.3495, 0.3829}, lvl = 58, prev = 9015, next = 9032, gives = 22047, needs = {{item = 16715, n = 1}, {item = 16719, n = 1}, {item = 16718, n = 1}}, rew = {22107, 22111, 22112}},  -- Anthion's Parting Words
      {quest = 8999, side = 1, npc = 16013, zone = 1455, w = {1455, 0.4353, 0.5264}, lvl = 58, prev = 8997, needs = {{item = 16720, n = 1}, {item = 16706, n = 1}}, rew = {22109, 22113}},  -- Saving the Best for Last
      {quest = 9007, side = 2, npc = 16012, zone = 1454, w = {1454, 0.3495, 0.3829}, lvl = 58, prev = 8998, needs = {{item = 16720, n = 1}, {item = 16706, n = 1}}, rew = {22109, 22113}},  -- Saving the Best for Last
    },
  },
  -- llave de Onyxia (Drakefire Amulet 16309). src: https://github.com/cmangos/classic-db
  onyxia = {
    [1] = {
      {quest = 4182, side = 1, npc = 9562, zone = 1428, w = {1428, 0.8582, 0.6895}, lvl = 48, next = 4183, money = 16500, kill = {{npc = 7047, n = 15}, {npc = 7040, n = 10}, {npc = 7044, n = 1}, {npc = 7041, n = 4}}},  -- Dragonkin Menace
      {quest = 4183, side = 1, npc = 9562, zone = 1428, w = {1428, 0.8582, 0.6895}, turnin = 344, tw = {1433, 0.249, 0.4445}, lvl = 48, prev = 4182, next = 4184, gives = 11366, needs = {{item = 11366, n = 1}}},  -- The True Masters
      {quest = 4184, side = 1, npc = 344, zone = 1433, w = {1433, 0.249, 0.4445}, turnin = 1748, tw = {1453, 0.802, 0.3834}, lvl = 48, prev = 4183, next = 4185, gives = 11367, needs = {{item = 11367, n = 1}}},  -- The True Masters
      {quest = 4185, side = 1, npc = 1748, zone = 1453, w = {1453, 0.802, 0.3834}, lvl = 48, prev = 4184, next = 4186},  -- The True Masters
      {quest = 4186, side = 1, npc = 1748, zone = 1453, w = {1453, 0.802, 0.3834}, turnin = 344, tw = {1433, 0.249, 0.4445}, lvl = 48, prev = 4185, next = 4223, gives = 11368, needs = {{item = 11368, n = 1}}},  -- The True Masters
      {quest = 4223, side = 1, npc = 344, zone = 1433, w = {1433, 0.249, 0.4445}, turnin = 9560, tw = {1428, 0.8474, 0.6902}, lvl = 48, prev = 4186, next = 4224},  -- The True Masters
      {quest = 4224, side = 1, npc = 9560, zone = 1428, w = {1428, 0.8474, 0.6902}, lvl = 48, prev = 4223, next = 4241},  -- The True Masters
      {quest = 4241, side = 1, npc = 9560, zone = 1428, w = {1428, 0.8474, 0.6902}, turnin = 9023, tinst = 230, lvl = 48, prev = 4224, next = 4242},  -- Marshal Windsor
      {quest = 4242, side = 1, npc = 9023, zone = "Blackrock Depths", inst = 230, turnin = 9560, tw = {1428, 0.8474, 0.6902}, lvl = 48, prev = 4241, choice = {12018, 12021, 12041}},  -- Abandoned Hope
      {quest = 4264, side = 1, startItem = 11446, zone = "Blackrock Depths", turnin = 9023, tinst = 230, lvl = 50, prev = 4242, next = 4282, gives = 11446, needs = {{item = 11446, n = 1}}},  -- A Crumpled Up Note
      {quest = 4282, side = 1, npc = 9023, zone = "Blackrock Depths", inst = 230, lvl = 50, prev = 4264, money = 9000, needs = {{item = 11464, n = 1}, {item = 11465, n = 1}}},  -- A Shred of Hope
      {quest = 4322, side = 1, npc = 9023, zone = "Blackrock Depths", inst = 230, turnin = 9560, tw = {1428, 0.8474, 0.6902}, lvl = 50, prev = 4282, next = 6402, money = 17500, rew = {12065}, choice = {12061, 12062}},  -- Jail Break!
      {quest = 6402, side = 1, npc = 9560, zone = 1428, w = {1428, 0.8474, 0.6902}, turnin = 12580, lvl = 50, prev = 4322, next = 6403},  -- Stormwind Rendezvous
      {quest = 6403, side = 1, npc = 12580, zone = "Stormwind City", turnin = 1748, tw = {1453, 0.802, 0.3834}, lvl = 50, prev = 6402, next = 6501},  -- The Great Masquerade
      {quest = 6501, side = 1, npc = 1748, zone = 1453, w = {1453, 0.802, 0.3834}, turnin = 10929, tw = {2482, 0.9406, 0.084}, lvl = 50, prev = 6403, next = 6502, gives = 16662, needs = {{item = 16662, n = 1}}},  -- The Dragon's Eye
      {quest = 6502, side = 1, npc = 10929, zone = 2482, w = {2482, 0.9406, 0.084}, lvl = 50, prev = 6501, needs = {{item = 16663, n = 1}}, rew = {16309}},  -- Drakefire Amulet
    },
    [2] = {
      {quest = 4903, side = 2, startItem = 12563, zone = "Blackrock Spire", turnin = 9077, tw = {1427, 0.8519, 0.3883}, lvl = 55, next = 4941, money = 18000, needs = {{item = 12562, n = 1}}, kill = {{npc = 9568, n = 1}, {npc = 9196, n = 1}, {npc = 9237, n = 1}}, choice = {13958, 13959, 13961, 13962, 13963}},  -- Warlord's Command
      {quest = 4941, side = 2, npc = 9077, zone = 1427, w = {1427, 0.8519, 0.3883}, turnin = 4949, tw = {1454, 0.3173, 0.3782}, lvl = 55, prev = 4903, next = 4974},  -- Eitrigg's Wisdom
      {quest = 4974, side = 2, npc = 4949, zone = 1454, w = {1454, 0.3173, 0.3782}, lvl = 55, prev = 4941, money = 27000, needs = {{item = 12630, n = 1}}, choice = {13966, 13968, 13965}},  -- For The Horde!
      {quest = 6566, side = 2, npc = 4949, zone = 1454, w = {1454, 0.3173, 0.3782}, lvl = 55, prev = 4974, next = 6567},  -- What the Wind Carries
      {quest = 6567, side = 2, npc = 4949, zone = 1454, w = {1454, 0.3173, 0.3782}, turnin = 10182, tw = {1412, 0.0425, 0.848}, lvl = 55, prev = 6566, next = 6568},  -- The Champion of the Horde
      {quest = 6568, side = 2, npc = 10182, zone = 1412, w = {1412, 0.0425, 0.848}, turnin = 11872, tw = {1416, 0.911, 0.1956}, lvl = 55, prev = 6567, next = 6569, gives = 16785, needs = {{item = 16785, n = 1}}},  -- The Testament of Rexxar
      {quest = 6569, side = 2, npc = 11872, zone = 1416, w = {1416, 0.911, 0.1956}, lvl = 55, prev = 6568, next = 6570, needs = {{item = 16786, n = 20}}},  -- Oculus Illusions
      {quest = 6570, side = 2, npc = 11872, zone = 1416, w = {1416, 0.911, 0.1956}, turnin = 10321, tw = {1441, 0.7991, 0.3875}, lvl = 55, prev = 6569, gives = 16787},  -- Emberstrife
      {quest = 6582, side = 2, npc = 10321, zone = 1441, w = {1441, 0.7991, 0.3875}, lvl = 55, prev = 6570, next = 6585, ex = -6582, needs = {{item = 16869, n = 1}}},  -- The Test of Skulls, Scryer
      {quest = 6583, side = 2, npc = 10321, zone = 1441, w = {1441, 0.7991, 0.3875}, lvl = 55, prev = 6570, next = 6585, ex = -6582, needs = {{item = 16870, n = 1}}},  -- The Test of Skulls, Somnus
      {quest = 6584, side = 2, npc = 10321, zone = 1441, w = {1441, 0.7991, 0.3875}, lvl = 55, prev = 6570, next = 6585, ex = -6582, needs = {{item = 16871, n = 1}}},  -- The Test of Skulls, Chronalis
      {quest = 6585, side = 2, npc = 10321, zone = 1441, w = {1441, 0.7991, 0.3875}, lvl = 55, next = 6601, needs = {{item = 16872, n = 1}}},  -- The Test of Skulls, Axtroz
      {quest = 6601, side = 2, npc = 10321, zone = 1441, w = {1441, 0.7991, 0.3875}, turnin = 10182, tw = {1412, 0.0425, 0.848}, lvl = 55, prev = 6585, next = 6602, gives = 16888, needs = {{item = 16888, n = 1}}},  -- Ascension...
      {quest = 6602, side = 2, npc = 10182, zone = 1412, w = {1412, 0.0425, 0.848}, lvl = 55, prev = 6601, needs = {{item = 16663, n = 1}}, rew = {16309}},  -- Blood of the Black Dragon Champion
    },
  },
  -- nombres de lo que se nombra por id: inglés de cMaNGOS (creature_template, gameobject_template, quest_template);
  -- alemán, chino simplificado y ruso de sus traducciones (locales_*); lo que falta, de los tooltips de
  -- Wowhead (Forever y, si no, Classic). Solo los idiomas distintos del inglés; sin itIT ni ptBR (usan el inglés).
  -- zone: los nombres de zona que van en texto, de AreaTable.<idioma> y Map.<idioma> del cliente de Forever.
  -- src: https://github.com/cmangos/classic-db + https://raw.githubusercontent.com/cmangos/classic-db/master/locales/<Idioma>/locales_*.sql
  -- src: https://nether.wowhead.com/tooltip/<npc|object|quest>/<id>?dataEnv=16|4&locale=<n>
  -- src: https://wago.tools/db2/AreaTable/csv?build=1.60.1.71139&locale=<idioma> (y Map)
  names = {
    npc = {
      [344] = {"Magistrate Solomon", {deDE = "Magistrat Solomon", esES = "Magistrado Salomón", esMX = "Magistrado Solomon", frFR = "Magistrat Solomon", koKR = "집정관 솔로몬", ruRU = "Мировой судья Соломон", zhCN = "所罗门镇长", zhTW = "所羅門鎮長"}},
      [1748] = {"Highlord Bolvar Fordragon", {deDE = "Hochlord Bolvar Fordragon", esES = "Alto Señor Bolvar Fordragon", esMX = "Alto señor Bolvar Fordragón", frFR = "Généralissime Bolvar Fordragon", koKR = "대영주 볼바르 폴드라곤", ruRU = "Верховный лорд Болвар Фордрагон", zhCN = "伯瓦尔·弗塔根公爵", zhTW = "伯瓦爾·弗塔根公爵"}},
      [1853] = {"Darkmaster Gandling", {deDE = "Dunkelmeister Gandling", esES = "Maestro oscuro Gandling", esMX = "Maestro oscuro Gandling", frFR = "Sombre Maître Gandling", koKR = "암흑스승 간들링", ruRU = "Темный магистр Гандлинг", zhCN = "黑暗院长加丁", zhTW = "黑暗院長加丁"}},
      [4949] = {"Thrall", {koKR = "스랄", ruRU = "Тралл", zhCN = "萨尔", zhTW = "索爾"}},
      [7040] = {"Black Dragonspawn", {deDE = "Schwarze Großdrachenbrut", esES = "Dragauro negro", esMX = "Dragauro negro", frFR = "Draconide noir", koKR = "검은용혈족", ruRU = "Черный драконоид", zhCN = "黑色龙人", zhTW = "黑色龍人"}},
      [7041] = {"Black Wyrmkin", {deDE = "Schwarzwyrmkin", esES = "Vermis negro", esMX = "Verminte negro", frFR = "Wyrmide noir", koKR = "검은고룡족", ruRU = "Черная драконида", zhCN = "黑色龙人", zhTW = "火鱗龍人"}},
      [7044] = {"Black Drake", {deDE = "Schwarzdrache", esES = "Draco negro", esMX = "Draco negro", frFR = "Drake noir", koKR = "검은 비룡", ruRU = "Черный дракон", zhCN = "黑色幼龙", zhTW = "黑色幼龍"}},
      [7047] = {"Black Broodling", {deDE = "Schwarzer Brutling", esES = "Cachorrillo negro", esMX = "Estirpe negra", frFR = "Rejeton noir", koKR = "검은 새끼용", ruRU = "Детеныш черного дракона", zhCN = "黑色小龙", zhTW = "黑色小龍"}},
      [9023] = {"Marshal Windsor", {esES = "Alguacil Windsor", esMX = "Mariscal Windsor", frFR = "Maréchal Windsor", koKR = "치안대장 윈저", ruRU = "Маршал Винздор", zhCN = "温德索尔元帅", zhTW = "溫德索爾元帥"}},
      [9077] = {"Warlord Goretooth", {deDE = "Kriegsherr Goretooth", esES = "Señor de la guerra Dientegore", esMX = "Señor de la guerra Dientegore", frFR = "Chef de guerre Goretooth", koKR = "장군 고어투스", ruRU = "Полководец Клинозуб", zhCN = "军官高图斯", zhTW = "軍官高圖斯"}},
      [9096] = {"Rage Talon Dragonspawn", {deDE = "Drachenbrut der Zornkrallen", esES = "Dragauro Garra de Furia", esMX = "Dragauro Garra de Furia", frFR = "Draconide de la Griffe enragée", koKR = "성난발톱용혈족", ruRU = "Драконоид Когтя Ярости", zhCN = "狂爪龙人", zhTW = "狂爪龍人"}},
      [9196] = {"Highlord Omokk", {deDE = "Hochlord Omokk", esES = "Alto Señor Omokk", esMX = "Alto señor Omokk", frFR = "Généralissime Omokk", koKR = "대군주 오모크", ruRU = "Вождь Омокк", zhCN = "欧莫克大王", zhTW = "歐莫克大王"}},
      [9236] = {"Shadow Hunter Vosh'gajin", {deDE = "Schattenjägerin Vosh'gajin", esES = "Cazador de las Sombras Vosh'gajin", esMX = "Cazadora de las Sombras Vosh'gajin", frFR = "Chasseresse des ombres Vosh'gajin", koKR = "어둠사냥꾼 보쉬가진", ruRU = "Темная охотница Вос'гаджин", zhCN = "暗影猎手沃什加斯", zhTW = "暗影獵手沃許加斯"}},
      [9237] = {"War Master Voone", {deDE = "Kriegsmeister Voone", esES = "Maestro de guerra Voone", esMX = "Maestro de guerra Voone", frFR = "Maître de guerre Voone", koKR = "대장군 부네", ruRU = "Воевода Вун", zhCN = "指挥官沃恩", zhTW = "指揮官沃恩"}},
      [9239] = {"Smolderthorn Mystic", {deDE = "Mystiker der Gluthauer", esES = "Místico Espina Ahumada", esMX = "Místico Espina Ahumada", frFR = "Mystique Smolderthorn", koKR = "가시불꽃부족 비술사", ruRU = "Мистик из племени Тлеющего Терновника", zhCN = "燃棘秘法师", zhTW = "燃棘秘法師"}},
      [9265] = {"Smolderthorn Shadow Hunter", {deDE = "Schattenjäger der Gluthauer", esES = "Cazador de las Sombras Espina Ahumada", esMX = "Cazador de las Sombras Espina Ahumada", frFR = "Chasseur d'ombre Smolderthorn", koKR = "가시불꽃부족 어둠사냥꾼", ruRU = "Темный охотник из племени Тлеющего Терновника", zhCN = "燃棘暗影猎手", zhTW = "燃棘暗影獵手"}},
      [9268] = {"Smolderthorn Berserker", {deDE = "Berserker der Gluthauer", esES = "Rabioso Espina Ahumada", esMX = "Rabioso Espina Ahumada", frFR = "Berserker Smolderthorn", koKR = "가시불꽃부족 광전사", ruRU = "Берсерк из племени Тлеющего Терновника", zhCN = "燃棘狂战士", zhTW = "燃棘狂戰士"}},
      [9560] = {"Marshal Maxwell", {esES = "Alguacil Maxwell", esMX = "Mariscal Maxwell", frFR = "Maréchal Maxwell", koKR = "치안대장 맥스웰", ruRU = "Маршал Максвелл", zhCN = "麦克斯韦尔元帅", zhTW = "麥克斯韋爾元帥"}},
      [9562] = {"Helendis Riverhorn", {esES = "Helendis Rivacuerno", esMX = "Helendis Rivacuerno", koKR = "헬렌디스 리버혼", ruRU = "Хелендис Речной Мыс", zhCN = "赫林迪斯·河角", zhTW = "赫林迪斯·河角"}},
      [9568] = {"Overlord Wyrmthalak", {deDE = "Oberanführer Wyrmthalak", esES = "Señor supremo Vermiothalak", esMX = "Señor supremo Vermiothalak", frFR = "Seigneur Wyrmthalak", koKR = "대군주 웜타라크", ruRU = "Властитель Змейталак", zhCN = "维姆萨拉克", zhTW = "維姆薩拉克"}},
      [9816] = {"Pyroguard Emberseer", {deDE = "Feuerwache Glutseher", esES = "Piroguardián brasadivino", esMX = "Piroguardia Brasadivino", frFR = "Pyrogarde Prophète ardent", koKR = "불의수호자 엠버시어", ruRU = "Пиростраж Углевзор", zhCN = "烈焰卫士艾博希尔", zhTW = "烈焰衛士艾博希爾"}},
      [10182] = {"Rexxar", {koKR = "렉사르", ruRU = "Рокаро", zhCN = "罗卡鲁", zhTW = "雷克薩"}},
      [10184] = {"Onyxia", {koKR = "오닉시아", ruRU = "Ониксия", zhCN = "奥妮克希亚", zhTW = "奧妮克希亞"}},
      [10264] = {"Solakar Flamewreath", {deDE = "Solakar Feuerkrone", esES = "Solakar Corona de Fuego", esMX = "Solakar Corona de Fuego", frFR = "Solakar Voluteflamme", koKR = "화염고리 솔라카르", ruRU = "Солакар Пламя Гнева", zhCN = "索拉卡·火冠", zhTW = "索拉卡·火冠"}},
      [10268] = {"Gizrul the Slavener", {deDE = "Gizrul der Geifernde", esES = "Gizrul el esclavista", esMX = "Gizrul el Esclavista", frFR = "Gizrul l'esclavagiste", koKR = "흉포한 기즈룰", ruRU = "Гизрул Поработитель", zhCN = "奴役者基兹鲁尔", zhTW = "奴役者基茲盧爾"}},
      [10321] = {"Emberstrife", {deDE = "Aschenschwinge", esES = "Brasaliza", esMX = "Brasaliza", frFR = "Brandeguerre", koKR = "엠버스트라이프", ruRU = "Огнебор", zhCN = "埃博斯塔夫", zhTW = "艾博斯塔夫"}},
      [10339] = {"Gyth", {koKR = "기스", ruRU = "Гит", zhCN = "盖斯", zhTW = "蓋斯"}},
      [10363] = {"General Drakkisath", {frFR = "Général Drakkisath", koKR = "사령관 드라키사스", ruRU = "Генерал Драккисат", zhCN = "达基萨斯将军", zhTW = "達基薩斯將軍"}},
      [10405] = {"Plague Ghoul", {deDE = "Seuchenghul", esES = "Necrófago de la Peste", esMX = "Necrófago de peste", frFR = "Goule pestilentielle", koKR = "역병 구울", ruRU = "Чумной вурдалак", zhCN = "恶疫食尸鬼", zhTW = "惡疫食屍鬼"}},
      [10429] = {"Warchief Rend Blackhand", {deDE = "Kriegshäuptling Rend Schwarzfaust", esES = "Jefe de Guerra Desgarro Puño Negro", esMX = "Jefe de Guerra Rend Puño Negro", frFR = "Chef de guerre Rend Blackhand", koKR = "대족장 렌드 블랙핸드", ruRU = "Вождь Ренд Чернорук", zhCN = "大酋长雷德·黑手", zhTW = "大酋長雷德·黑手"}},
      [10430] = {"The Beast", {deDE = "Die Bestie", esES = "La Bestia", esMX = "La Bestia", frFR = "La Bête", koKR = "괴수", ruRU = "Чудовище", zhCN = "比斯巨兽", zhTW = "比斯巨獸"}},
      [10436] = {"Baroness Anastari", {esES = "Baronesa Anastari", esMX = "Baronesa Anastari", frFR = "Baronne Anastari", koKR = "남작부인 아나스타리", ruRU = "Баронесса Анастари", zhCN = "安娜丝塔丽男爵夫人", zhTW = "安娜絲塔麗男爵夫人"}},
      [10437] = {"Nerub'enkan", {koKR = "네룹엔칸", ruRU = "Неруб'энкан", zhCN = "奈鲁布恩坎", zhTW = "奈幽布恩坎"}},
      [10438] = {"Maleki the Pallid", {deDE = "Maleki der Leichenblasse", esES = "Maleki el Pálido", esMX = "Maleki el Pálido", frFR = "Maleki le Blafard", koKR = "냉혈한 말레키", ruRU = "Малекай Бледный", zhCN = "苍白的玛勒基", zhTW = "蒼白的瑪勒基"}},
      [10439] = {"Ramstein the Gorger", {deDE = "Ramstein der Verschlinger", esES = "Ramstein el Empachador", esMX = "Ramstein el Empachador", frFR = "Ramstein Grandgosier", koKR = "먹보 람스타인", ruRU = "Рамштайн Ненасытный", zhCN = "吞咽者拉姆斯登", zhTW = "吞嚥者拉姆斯登"}},
      [10440] = {"Baron Rivendare", {esES = "Barón Osahendido", esMX = "Barón Osahendido", koKR = "남작 리븐데어", ruRU = "Барон Ривендер", zhCN = "瑞文戴尔男爵", zhTW = "瑞文戴爾男爵"}},
      [10469] = {"Scholomance Adept", {deDE = "Adept aus Scholomance", esES = "Adepto de Scholomance", esMX = "Adepto de Scholomance", frFR = "Adepte Scholomance", koKR = "스칼로맨스 숙련사제", ruRU = "Адепт из Некроситета", zhCN = "通灵学院专家", zhTW = "通靈學院專家"}},
      [10477] = {"Scholomance Necromancer", {deDE = "Totenbeschwörer aus Scholomance", esES = "Necromántico de Scholomance", esMX = "Nigromante de Scholomance", frFR = "Nécromancien Scholomance", koKR = "스칼로맨스 강령술사", ruRU = "Некромант из Некроситета", zhCN = "通灵学院亡灵法师", zhTW = "通靈學院死靈法師"}},
      [10478] = {"Splintered Skeleton", {deDE = "Abgesplittertes Skelett", esES = "Esqueleto astillado", esMX = "Esqueleto astillado", frFR = "Squelette brisé", koKR = "조각난 해골", ruRU = "Раздробленный скелет", zhCN = "碎裂的骷髅", zhTW = "碎裂的骷髏"}},
      [10495] = {"Diseased Ghoul", {deDE = "Kranker Ghul", esES = "Necrófago malsano", esMX = "Necrófago malsano", frFR = "Goule infectée", koKR = "역병 걸린 구울", ruRU = "Болезненный вурдалак", zhCN = "生病的食尸鬼", zhTW = "生病的食屍鬼"}},
      [10503] = {"Jandice Barov", {koKR = "잔다이스 바로브", ruRU = "Джандис Барова", zhCN = "詹迪斯·巴罗夫", zhTW = "詹迪斯·巴羅夫"}},
      [10504] = {"Lord Alexei Barov", {frFR = "Seigneur Alexei Barov", koKR = "군주 알렉세이 바로브", ruRU = "Лорд Алексей Баров", zhCN = "阿雷克斯·巴罗夫领主", zhTW = "阿萊克斯·巴羅夫"}},
      [10505] = {"Instructor Malicia", {deDE = "Instrukteurin Malicia", esMX = "Instructora Malicia", frFR = "Instructeur Malicia", koKR = "조교 말리시아", ruRU = "Инструктор Коварнесса", zhCN = "讲师玛丽希亚", zhTW = "講師瑪麗希亞"}},
      [10506] = {"Kirtonos the Herald", {deDE = "Kirtonos der Herold", esES = "Kirtonos el Heraldo", esMX = "Kirtonos el Heraldo", frFR = "Kirtonos le Héraut", koKR = "사자 키르토노스", ruRU = "Киртонос Глашатай", zhCN = "传令官基尔图诺斯", zhTW = "傳令官基爾圖諾斯"}},
      [10507] = {"The Ravenian", {deDE = "Der Ravenier", esES = "El Devorador", esMX = "El Devorador", frFR = "Le Voracien", koKR = "라베니안", ruRU = "Равениан", zhCN = "拉文尼亚", zhTW = "拉文尼亞"}},
      [10508] = {"Ras Frostwhisper", {deDE = "Ras Frostraunen", esES = "Ras Levescarcha", esMX = "Ras Murmuhielo", frFR = "Ras Murmegivre", koKR = "라스 프로스트위스퍼", ruRU = "Рас Ледяной Шепот", zhCN = "莱斯·霜语", zhTW = "萊斯·霜語"}},
      [10516] = {"The Unforgiven", {deDE = "Der Unverziehene", esES = "El imperdonable", esMX = "El Imperdonable", frFR = "Le Condamné", koKR = "용서받지 못한 자", ruRU = "Непрощенный", zhCN = "不可宽恕者", zhTW = "不可寬恕者"}},
      [10558] = {"Hearthsinger Forresten", {deDE = "Herdsinger Forresten", esES = "Escupezones Foreste", esMX = "Cantachimeneas Forresten", koKR = "하스싱어 포레스턴", ruRU = "Певчий Форрестен", zhCN = "弗雷斯特恩", zhTW = "弗雷斯特恩"}},
      [10596] = {"Mother Smolderweb", {deDE = "Mutter Glimmernetz", esES = "Madre Telabrasada", esMX = "Madre Telabrasada", frFR = "Matriarche Couveuse", koKR = "여왕 불그물거미", ruRU = "Мать Дымная Паутина", zhCN = "烟网蛛后", zhTW = "煙網蛛后"}},
      [10808] = {"Timmy the Cruel", {deDE = "Timmy der Grausame", esES = "Timmy el Cruel", esMX = "Timmy el Cruel", frFR = "Timmy le Cruel", koKR = "잔혹한 티미", ruRU = "Тимми Беспощадный", zhCN = "悲惨的提米", zhTW = "悲慘的提米"}},
      [10811] = {"Archivist Galford", {deDE = "Archivar Galford", esES = "Archivista Galford", esMX = "Archivista Galford", frFR = "Archiviste Galford", koKR = "기록관 갈포드", ruRU = "Архивариус Галфорд", zhCN = "档案管理员加尔福特", zhTW = "檔案管理員加爾福特"}},
      [10813] = {"Balnazzar", {koKR = "발나자르", ruRU = "Балназзар", zhCN = "巴纳扎尔", zhTW = "巴納札爾"}},
      [10901] = {"Lorekeeper Polkelt", {deDE = "Hüter des Wissens Polkelt", esES = "Tradicionalista Polkelt", esMX = "Tradicionalista Polkelt", frFR = "Gardien du savoir Polkelt", koKR = "현자 폴켈트", ruRU = "Хранитель знаний Полкелт", zhCN = "博学者普克尔特", zhTW = "博學者普克爾特"}},
      [10929] = {"Haleh", {koKR = "헬레", ruRU = "Хале", zhCN = "哈尔琳", zhTW = "哈爾琳"}},
      [10997] = {"Cannon Master Willey", {deDE = "Kanonenmeister Willey", esES = "Cañonero Jefe Willey", esMX = "Maestro cañonero Willey", frFR = "Maître canonnier Willey", koKR = "포병대장 윌리", ruRU = "Мастер-канонир Вилли", zhCN = "希望破坏者威利", zhTW = "炮手威利"}},
      [11261] = {"Doctor Theolen Krastinov", {deDE = "Doktor Theolen Krastinov", frFR = "Docteur Theolen Krastinov", koKR = "학자 테올렌 크라스티노브", ruRU = "Доктор Теолен Крастинов", zhCN = "瑟尔林·卡斯迪诺夫教授", zhTW = "瑟爾林·卡斯迪諾夫教授"}},
      [11284] = {"Dark Shade", {deDE = "Dunkler Schatten", esES = "Sombra oscura", frFR = "Ombre noire", koKR = "암흑의 망령", ruRU = "Черная тень", zhCN = "黑暗之影", zhTW = "黑暗之影"}},
      [11502] = {"Ragnaros", {deDE = "Lavaexplosion", koKR = "라그나로스", ruRU = "Рагнарос", zhCN = "拉格纳罗斯", zhTW = "拉格納羅斯"}},
      [11583] = {"Nefarian", {koKR = "네파리안", ruRU = "Нефариан", zhCN = "奈法利安", zhTW = "奈法利安"}},
      [11622] = {"Rattlegore", {deDE = "Blutrippe", esES = "Traquesangre", esMX = "Traquesangre", frFR = "Cliquettripes", koKR = "들창어금니", ruRU = "Громоклин", zhCN = "血骨傀儡", zhTW = "血骨傀儡"}},
      [11872] = {"Myranda the Hag", {deDE = "Myranda die Vettel", esES = "Myranda la Fada", esMX = "Myranda la Fada", frFR = "Myranda la Mégère", koKR = "노파 미란다", ruRU = "Миранда Колдунья", zhCN = "巫女麦兰达", zhTW = "巫女米蘭達"}},
      [11981] = {"Flamegor", {deDE = "Flammenmaul", esES = "Flamagor", koKR = "플레임고르", ruRU = "Пламегор", zhCN = "弗莱格尔", zhTW = "弗萊格爾"}},
      [11982] = {"Magmadar", {koKR = "마그마다르", ruRU = "Магмадар", zhCN = "玛格曼达", zhTW = "瑪格曼達"}},
      [11983] = {"Firemaw", {deDE = "Feuerschwinge", esES = "Faucefogo", frFR = "Gueule-de-feu", koKR = "화염아귀", ruRU = "Огнечрев", zhCN = "费尔默", zhTW = "費爾默"}},
      [11988] = {"Golemagg the Incinerator", {deDE = "Golemagg der Verbrenner", esES = "Golemagg el Incinerador", esMX = "Golemagg el Incinerador", frFR = "Golemagg l'Incinérateur", koKR = "초열의 골레마그", ruRU = "Големагг Испепелитель", zhCN = "焚化者古雷曼格", zhTW = "焚化者古雷曼格"}},
      [12017] = {"Broodlord Lashlayer", {deDE = "Brutwächter Dreschbringer", esES = "Señor de prole Capazote", frFR = "Seigneur des couvées Lashlayer", koKR = "용기대장 래쉬레이어", ruRU = "Предводитель драконов Разящий Бич", zhCN = "勒什雷尔", zhTW = "勒西雷爾"}},
      [12056] = {"Baron Geddon", {esES = "Barón Geddon", esMX = "Barón Geddon", koKR = "남작 게돈", ruRU = "Барон Геддон", zhCN = "迦顿男爵", zhTW = "迦頓男爵"}},
      [12057] = {"Garr", {koKR = "가르", ruRU = "Гарр", zhCN = "加尔", zhTW = "加爾"}},
      [12098] = {"Sulfuron Harbinger", {deDE = "Sulfuronherold", esES = "Sulfuron Presagista", esMX = "Sulfuron Presagista", frFR = "Messager de Sulfuron", koKR = "설퍼론 사자", ruRU = "Предвестник Сульфурон", zhCN = "萨弗隆先驱者", zhTW = "薩弗隆先驅者"}},
      [12118] = {"Lucifron", {koKR = "루시프론", ruRU = "Люцифрон", zhCN = "鲁西弗隆", zhTW = "魯西弗隆"}},
      [12259] = {"Gehennas", {koKR = "게헨나스", ruRU = "Гееннас", zhCN = "基赫纳斯", zhTW = "基赫納斯"}},
      [12264] = {"Shazzrah", {koKR = "샤즈라", ruRU = "Шаззрах", zhCN = "沙斯拉尔", zhTW = "沙斯拉爾"}},
      [12435] = {"Razorgore the Untamed", {deDE = "Razorgore der Ungezähmte", esES = "Sangrevaja el Indomable", esMX = "Sangrevaja el Indomable", frFR = "Tranchetripe l'Indompté", koKR = "폭군 서슬송곳니", ruRU = "Бритвосмерт Неукротимый", zhCN = "狂野的拉佐格尔", zhTW = "狂野的拉佐格爾"}},
      [12580] = {"Reginald Windsor", {koKR = "레지널드 윈저", ruRU = "Реджинальд Винздор", zhCN = "雷吉纳德·温德索尔", zhTW = "雷吉納德·溫德索爾"}},
      [13020] = {"Vaelastrasz the Corrupt", {deDE = "Vaelastrasz der Verdorbene", esES = "Vaelastrasz el Corrupto", esMX = "Vaelastrasz el Corrupto", frFR = "Vaelastrasz le Corrompu", koKR = "타락한 밸라스트라즈", ruRU = "Валестраз Порочный", zhCN = "堕落的瓦拉斯塔兹", zhTW = "墮落的瓦拉斯塔茲"}},
      [14020] = {"Chromaggus", {koKR = "크로마구스", ruRU = "Хромаггус", zhCN = "克洛玛古斯", zhTW = "克洛瑪古斯"}},
      [14601] = {"Ebonroc", {deDE = "Schattenschwinge", esES = "Ebanorroca", frFR = "Rochébène", koKR = "에본로크", ruRU = "Черноскал", zhCN = "埃博诺克", zhTW = "埃博諾克"}},
      [15928] = {"Thaddius", {koKR = "타디우스", ruRU = "Таддиус", zhCN = "塔迪乌斯", zhTW = "泰迪斯"}},
      [15931] = {"Grobbulus", {koKR = "그라불루스", ruRU = "Гроббулус", zhCN = "格罗布鲁斯", zhTW = "葛羅巴斯"}},
      [15932] = {"Gluth", {koKR = "글루스", ruRU = "Глут", zhCN = "格拉斯", zhTW = "古魯斯"}},
      [15936] = {"Heigan the Unclean", {deDE = "Heigan der Unreine", esES = "Heigan el Impuro", frFR = "Heigan l'Impur", koKR = "부정의 헤이건", ruRU = "Хейган Нечестивый", zhCN = "肮脏的希尔盖", zhTW = "骯髒者海根"}},
      [15952] = {"Maexxna", {koKR = "맥스나", ruRU = "Мексна", zhCN = "迈克斯纳", zhTW = "梅克絲娜"}},
      [15953] = {"Grand Widow Faerlina", {deDE = "Großwitwe Faerlina", esES = "Gran Viuda Faerlina", frFR = "Grande veuve Faerlina", koKR = "귀부인 팰리나", ruRU = "Великая вдова Фарлина", zhCN = "黑女巫法琳娜", zhTW = "大寡婦費琳娜"}},
      [15954] = {"Noth the Plaguebringer", {deDE = "Noth der Seuchenfürst", esES = "Noth el Pesteador", frFR = "Noth le Porte-peste", koKR = "역병술사 노스", ruRU = "Нот Чумной", zhCN = "药剂师诺斯", zhTW = "瘟疫者諾斯"}},
      [15956] = {"Anub'Rekhan", {koKR = "아눕레칸", ruRU = "Ануб'Рекан", zhCN = "阿努布雷坎", zhTW = "阿努比瑞克漢"}},
      [15990] = {"Kel'Thuzad", {koKR = "켈투자드", ruRU = "Кел'Тузад", zhCN = "克尔苏加德", zhTW = "科爾蘇加德"}},
      [16011] = {"Loatheb", {frFR = "Horreb", koKR = "로데브", ruRU = "Лотхиб", zhCN = "洛欧塞布", zhTW = "洛斯伯"}},
      [16012] = {"Mokvar", {koKR = "모크바르", ruRU = "Моквар", zhCN = "莫克瓦尔", zhTW = "莫克瓦"}},
      [16013] = {"Deliana", {koKR = "델리아나", ruRU = "Делиана", zhCN = "德莉亚娜", zhTW = "德莉娜"}},
      [16014] = {"Mux Manascrambler", {esES = "Mux Montamaná", esMX = "Mux Cazamaná", koKR = "먹스 마나스크램블러", ruRU = "Мукс Маноскреб", zhCN = "穆克斯·玛纳斯卡波", zhTW = "莫克斯·施法者"}},
      [16016] = {"Anthion Harmon", {koKR = "안시온 하몬", ruRU = "Антион Хармон", zhCN = "安泰恩·哈尔蒙", zhTW = "安希恩·哈莫"}},
      [16028] = {"Patchwerk", {deDE = "Flickwerk", esES = "Remendejo", frFR = "Le Recousu", koKR = "패치워크", ruRU = "Лоскутик", zhCN = "帕奇维克", zhTW = "縫補者"}},
      [16031] = {"Ysida Harmon", {koKR = "이시다 하몬", ruRU = "Исида Хармон", zhCN = "伊思达·哈尔蒙", zhTW = "亞希達·哈莫"}},
      [16032] = {"Falrin Treeshaper", {esES = "Falrin Tallarbol", esMX = "Falrin Tallarbol", koKR = "팔린 트리셰이퍼", ruRU = "Фалрин Садовник", zhCN = "法尔林·树影", zhTW = "法琳·樹形者"}},
      [16033] = {"Bodley", {koKR = "보들리", ruRU = "Бодли", zhCN = "伯德雷", zhTW = "布德利"}},
      [16042] = {"Lord Valthalak", {frFR = "Seigneur Valthalak", koKR = "군주 발타라크", ruRU = "Лорд Вальтхалак", zhCN = "瓦塔拉克公爵", zhTW = "瓦薩拉克"}},
      [16060] = {"Gothik the Harvester", {deDE = "Gothik der Seelenjäger", esES = "Gothik el Cosechador", frFR = "Gothik le Moissonneur", koKR = "영혼의 착취자 고딕", ruRU = "Готик Жнец", zhCN = "收割者戈提克", zhTW = "收割者高希"}},
      [16061] = {"Instructor Razuvious", {deDE = "Instrukteur Razuvious", frFR = "Instructeur Razuvious", koKR = "훈련교관 라주비어스", ruRU = "Инструктор Разувий", zhCN = "教官拉苏维奥斯", zhTW = "講師拉祖維斯"}},
      [16073] = {"Spirit of Lord Valthalak", {deDE = "Geist von Lord Valthalak", esES = "Espíritu de Lord Valthalak", esMX = "Espíritu de Lord Valthalak", frFR = "Esprit du seigneur Valthalak", koKR = "군주 발타라크의 영혼", ruRU = "Дух Лорда Вальтхалака", zhCN = "瓦塔拉克公爵之魂", zhTW = "瓦薩拉克的靈魂"}},
      [16080] = {"Mor Grayhoof", {deDE = "Mor Grauhuf", esES = "Mor Ruciapezuña", esMX = "Mor Pezuña Gris", koKR = "모르 그레이후프", ruRU = "Мор Серое Копыто", zhCN = "莫尔·灰蹄", zhTW = "莫爾·灰蹄"}},
      [16097] = {"Isalien", {koKR = "이살리엔", ruRU = "Изалиен", zhCN = "伊萨利恩", zhTW = "依薩利恩"}},
      [16101] = {"Jarien", {koKR = "자리엔", ruRU = "Джариен", zhCN = "亚雷恩", zhTW = "賈林"}},
      [16102] = {"Sothos", {koKR = "소도스", ruRU = "Сотос", zhCN = "索托斯", zhTW = "索索斯"}},
      [16112] = {"Korfax, Champion of the Light", {deDE = "Korfax der Held des Lichts", esES = "Korfax, Campeón de la Luz", esMX = "Korfax, Campeón de la Luz", frFR = "Korfax, Champion de la Lumière", koKR = "빛의 용사 코팩스", ruRU = "Корфакс, Воитель Света", zhCN = "十字军指挥官科尔法克斯", zhTW = "柯菲斯，聖光勇士"}},
      [16113] = {"Father Inigo Montoy", {deDE = "Vater Inigo Montoy", esES = "Padre Íñigo Montoya", esMX = "Padre Íñigo Montoya", frFR = "Père Inigo Montoy", koKR = "신부 이니고 몬토이", ruRU = "Отец Иниго Монтой", zhCN = "英尼戈·蒙托尔神父", zhTW = "神父伊尼哥·蒙托"}},
      [16115] = {"Commander Eligor Dawnbringer", {deDE = "Kommandant Eligor Dawnbringer", esES = "Comandante Eligor Albar", esMX = "Comandante Eligor Albar", frFR = "Commandant Eligor Dawnbringer", koKR = "사령관 엘리고르 돈브링어", ruRU = "Командор Элигор Вестник Рассвета", zhCN = "十字军指挥官埃里戈尔·黎明使者", zhTW = "指揮官艾利格·攜晨者"}},
      [16116] = {"Archmage Angela Dosantos", {deDE = "Erzmagierin Angela Dosantos", esES = "Archimaga Ángela Dosantos", esMX = "Archimaga Angela Dosantos", frFR = "Archimage Angela Dosantos", koKR = "대마법사 안젤라 도산토스", ruRU = "Верховный маг Анжела Досантос", zhCN = "大法师安吉拉·杜萨图斯", zhTW = "大法師安琪拉·多桑杜"}},
      [16118] = {"Kormok", {koKR = "코르모크", ruRU = "Кормок", zhCN = "库尔莫克", zhTW = "科爾莫克"}},
      [16131] = {"Rohan the Assassin", {deDE = "Rohan der Assassine", esES = "Rohan el Asesino", esMX = "Rohan el Asesino", frFR = "Rohan l'Assassin", koKR = "암살자 로한", ruRU = "Рохан Убийца", zhCN = "杀手洛汗", zhTW = "刺客羅漢"}},
      [16132] = {"Huntsman Leopold", {deDE = "Jäger Leopold", esES = "Cazador Leopold", esMX = "Montero Leopold", frFR = "Veneur Leopold", koKR = "사냥꾼 레오폴드", ruRU = "Охотник Леопольд", zhCN = "猎手雷奥普德", zhTW = "獵人里歐波"}},
      [16133] = {"Mataus the Wrathcaster", {deDE = "Mataus der Zornwirker", esES = "Mataus el Colérico", esMX = "Mataus el Colérico", frFR = "Mataus la Voix du courroux", koKR = "분노의 마타우스", ruRU = "Матеус Обрушивающий Гнев", zhCN = "愤怒者玛塔乌斯", zhTW = "施怒者麥特斯"}},
      [16134] = {"Rimblat Earthshatter", {deDE = "Rimblat Erdspalter", esES = "Rimblat Rompeterra", esMX = "Rimblat Rompeterra", frFR = "Rimblat Brise-terre", koKR = "림블랫 어스쉐터", ruRU = "Римблат Землекрушитель", zhCN = "雷布拉特·碎地者", zhTW = "林布拉特·大地粉碎者"}},
      [16135] = {"Rayne", {koKR = "레이네", ruRU = "Райн", zhCN = "莱茵", zhTW = "瑞恩"}},
    },
    go = {
      [181366] = {"Four Horsemen Chest", {deDE = "Truhe der vier Reiter", esES = "Cofre de los Cuatro Jinetes", frFR = "Coffre des quatre cavaliers", koKR = "기사의 궤짝", ruRU = "Сундук четырех всадников", zhCN = "四骑士之箱"}},
    },
    quest = {
      [4182] = {"Dragonkin Menace", {deDE = "Drachkin-Bedrohung", esES = "La amenaza de los dragonantes", esMX = "La amenaza de los dragonantes", frFR = "La menace des draconiens", koKR = "용혈족의 위협", ruRU = "Драконья угроза", zhCN = "黑龙的威胁", zhTW = "黑龍的威脅"}},
      [4183] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4184] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4185] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4186] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4223] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4224] = {"The True Masters", {deDE = "Die wahren Meister", esES = "Los verdaderos maestros", esMX = "Los verdaderos maestros", frFR = "Les véritables maîtres", koKR = "진정한 지도자", ruRU = "Подлинные хозяева", zhCN = "真正的主人", zhTW = "真正的主人"}},
      [4241] = {"Marshal Windsor", {esES = "El alguacil Windsor", esMX = "El mariscal Windsor", frFR = "Maréchal Windsor", koKR = "치안대장 윈저", ruRU = "Маршал Винздор", zhCN = "温德索尔元帅", zhTW = "溫德索爾元帥"}},
      [4242] = {"Abandoned Hope", {deDE = "Verlorene Hoffnung", esES = "Esperanza perdida", esMX = "Esperanza perdida", frFR = "Espoir abandonné", koKR = "실망", ruRU = "Утраченная надежда", zhCN = "被遗弃的希望", zhTW = "被遺棄的希望"}},
      [4264] = {"A Crumpled Up Note", {deDE = "Eine zusammengeknüllte Notiz", esES = "Una nota arrugada", esMX = "Una nota arrugada", frFR = "Une Note chiffonnée", koKR = "꼬깃꼬깃한 쪽지", ruRU = "Измятая записка", zhCN = "弄皱的便笺", zhTW = "弄皺的便箋"}},
      [4282] = {"A Shred of Hope", {deDE = "Ein Funken Hoffnung", esES = "Una esperanza hecha trizas", esMX = "Una brizna de esperanza", frFR = "Un espoir en lambeaux", koKR = "잔존하는 희망", ruRU = "Проблеск надежды", zhCN = "一丝希望", zhTW = "一絲希望"}},
      [4322] = {"Jail Break!", {deDE = "Gefängnisausbruch!", esES = "La fuga de la prisión", esMX = "La fuga de la prisión", frFR = "Evasion !", koKR = "탈옥!", ruRU = "Побег!", zhCN = "冲破牢笼！", zhTW = "衝破牢籠！"}},
      [4903] = {"Warlord's Command", {deDE = "Befehl des Kriegsherrn", esES = "La orden del Señor de la Guerra", esMX = "La orden del Señor de la Guerra", frFR = "Ordre du chef de guerre", koKR = "장군의 명령", ruRU = "Приказ полководца", zhCN = "高图斯的命令", zhTW = "高圖斯的命令"}},
      [4941] = {"Eitrigg's Wisdom", {deDE = "Eitriggs Weisheit", esES = "La sabiduría de Eitrigg", esMX = "La sabiduría de Eitrigg", frFR = "Sagesse d'Eitrigg", koKR = "아이트리그의 지혜", ruRU = "Мудрость Эйтригга", zhCN = "伊崔格的智慧", zhTW = "伊崔格的智慧"}},
      [4974] = {"For The Horde!", {deDE = "Für die Horde!", esES = "¡Por la Horda!", esMX = "¡Por la Horda!", frFR = "Pour la Horde !", koKR = "호드를 위하여!", ruRU = "За Орду!", zhCN = "为部落而战！", zhTW = "為部落而戰！"}},
      [6402] = {"Stormwind Rendezvous", {deDE = "Treffen in Stormwind", esES = "Tienes un cita en Ventormenta", esMX = "Tienes una cita en Ventormenta", frFR = "Le rendez-vous à Hurlevent", koKR = "스톰윈드 회합", ruRU = "Встреча в Штормграде", zhCN = "集合在暴风城", zhTW = "暴風城在集合"}},
      [6403] = {"The Great Masquerade", {deDE = "Die große Maskerade", esES = "La gran farsa", esMX = "La gran farsa", frFR = "La grande mascarade", koKR = "대단한 가장무도회", ruRU = "Великий Маскарад", zhCN = "潜藏者", zhTW = "潛藏者"}},
      [6501] = {"The Dragon's Eye", {deDE = "Das Großdrachenauge", esES = "El Ojo del dragón", esMX = "El Ojo del Dragón", frFR = "L'Œil de dragon", koKR = "용의 눈", ruRU = "Око дракона", zhCN = "巨龙之眼", zhTW = "巨龍之眼"}},
      [6502] = {"Drakefire Amulet", {deDE = "Drachenfeueramulett", esES = "Amuleto Pirodraco", esMX = "Amuleto Pirodraco", frFR = "Amulette drakefeu", koKR = "비룡불꽃 아뮬렛", ruRU = "Амулет Пламени дракона", zhCN = "龙火护符", zhTW = "龍火護符"}},
      [6566] = {"What the Wind Carries", {deDE = "Was der Wind erzählt", esES = "Lo que trae el viento", esMX = "Lo que trae el viento", frFR = "Ce que le vent apporte", koKR = "바람이 전해 온 소식", ruRU = "Что принес ветер", zhCN = "风吹来的消息", zhTW = "風吹來的消息"}},
      [6567] = {"The Champion of the Horde", {deDE = "Der Champion der Horde", esES = "El Campeón de la Horda", esMX = "El Campeón de la Horda", frFR = "Le Champion de la Horde", koKR = "호드의 용사", ruRU = "Герой Орды", zhCN = "部落的勇士", zhTW = "部落的勇士"}},
      [6568] = {"The Testament of Rexxar", {deDE = "Nachricht von Rexxar", esES = "El testamento de Rexxar", esMX = "El testimonio de Rexxar", frFR = "Le testament de Rexxar", koKR = "렉사르의 유언", ruRU = "Мастерица обмана", zhCN = "幻术的欺诈", zhTW = "雷克薩的證明"}},
      [6569] = {"Oculus Illusions", {deDE = "Oculus-Illusionen", esES = "Ilusiones oculares", esMX = "Ilusiones oculares", frFR = "Illusions d'Occulus", koKR = "눈동자의 환영", ruRU = "Иллюзии Ока", zhCN = "黑龙幻象", zhTW = "黑龍幻象"}},
      [6570] = {"Emberstrife", {deDE = "Aschenschwinge", esES = "Brasaliza", esMX = "Brasaliza", frFR = "Brandeguerre", koKR = "엠버스트라이프", ruRU = "Огнебор", zhCN = "埃博斯塔夫", zhTW = "艾博斯塔夫"}},
      [6582] = {"The Test of Skulls, Scryer", {deDE = "Die Prüfung der Schädel, Scryer", esES = "La prueba de las calaveras, Arúspice", esMX = "La prueba de los cráneos, Arúspice", frFR = "L'épreuve des crânes, Clairvoyant", koKR = "해골 시험 - 스크라이어", ruRU = "Черепа: Провидец", zhCN = "龙骨试炼，斯克利尔", zhTW = "龍骨試煉，斯克利爾"}},
      [6583] = {"The Test of Skulls, Somnus", {deDE = "Die Prüfung der Schädel, Somnus", esES = "La prueba de las calaveras, Somnus", esMX = "La prueba de los cráneos, Somnus", frFR = "L'épreuve des crânes, Somnus", koKR = "해골 시험 - 솜누스", ruRU = "Черепа: Сомнус", zhCN = "龙骨试炼，索姆努斯", zhTW = "龍骨試煉，索姆努斯"}},
      [6584] = {"The Test of Skulls, Chronalis", {deDE = "Die Prüfung der Schädel, Chronalis", esES = "La prueba de las calaveras, Chronalis", esMX = "La prueba de los cráneos, Chronalis", frFR = "L'épreuve des crânes, Chronalis", koKR = "해골 시험 - 크로날리스", ruRU = "Черепа: Хроналис", zhCN = "龙骨试炼，克鲁纳里斯", zhTW = "龍骨試煉，克魯里裡斯"}},
      [6585] = {"The Test of Skulls, Axtroz", {deDE = "Die Prüfung der Schädel, Axtroz", esES = "La prueba de las calaveras, Axtroz", esMX = "La prueba de los cráneos, Axtroz", frFR = "L'épreuve des crânes, Axtroz", koKR = "해골 시험 - 악트로즈", ruRU = "Черепа: Акстроз", zhCN = "龙骨试炼，埃克托兹", zhTW = "龍骨試煉，埃克托茲"}},
      [6601] = {"Ascension...", {deDE = "Aufstieg...", esES = "El ascenso", esMX = "El ascenso", koKR = "진급", ruRU = "Вознесение", zhCN = "晋升……", zhTW = "晉升……"}},
      [6602] = {"Blood of the Black Dragon Champion", {deDE = "Blut des schwarzen Großdrachen-Helden", esES = "La sangre de dragón Negro Campeón", esMX = "La sangre de dragón Negro Campeón", frFR = "Le sang du champion des dragons noirs", koKR = "검은용 용사의 피", ruRU = "Кровь могучего черного дракона", zhCN = "黑龙勇士之血", zhTW = "黑龍勇士之血"}},
      [8905] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8906] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8907] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8908] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8909] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8910] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8911] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8912] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8913] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8914] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8915] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8916] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8917] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8918] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8919] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8920] = {"An Earnest Proposition", {deDE = "Ein aufrichtiges Angebot", esES = "Una propuesta seria", esMX = "Una propuesta seria", frFR = "Une proposition sérieuse", koKR = "진지한 제안", ruRU = "Серьезное предложение", zhCN = "热心的建议", zhTW = "誠摯的建議"}},
      [8921] = {"The Ectoplasmic Distiller", {deDE = "Der Ektoplasmadestillierer", esES = "El destilador ectoplásmico", esMX = "El destilador ectoplásmico", frFR = "L'alambic ectoplasmique", koKR = "심령체 추출기", ruRU = "Эктоплазматический дистиллятор", zhCN = "灵质提纯器", zhTW = "外膜蒸餾器"}},
      [8922] = {"A Supernatural Device", {deDE = "Ein übernatürlicher Apparat", esES = "Un artefacto sobrenatural", esMX = "Un artefacto sobrenatural", frFR = "Un objet surnaturel", koKR = "초자연적 장치", ruRU = "Сверхъестественное устройство", zhCN = "超自然的设备", zhTW = "超自然儀器"}},
      [8923] = {"A Supernatural Device", {deDE = "Ein übernatürlicher Apparat", esES = "Un artefacto sobrenatural", esMX = "Un artefacto sobrenatural", frFR = "Un objet surnaturel", koKR = "초자연적 장치", ruRU = "Сверхъестественное устройство", zhCN = "超自然的设备", zhTW = "超自然儀器"}},
      [8924] = {"Hunting for Ectoplasm", {deDE = "Ektoplasmajagd", esES = "Caza de ectoplasmas", esMX = "Caza de ectoplasmas", frFR = "La chasse aux ectoplasmes", koKR = "심령체 수집", ruRU = "В поисках эктоплазмы", zhCN = "猎取灵质", zhTW = "尋找外膜"}},
      [8925] = {"A Portable Power Source", {deDE = "Eine portable Energiequelle", esES = "Fuente de energía portátil", esMX = "Fuente de energía portátil", frFR = "Une source d’énergie portable", koKR = "휴대용 에너지원", ruRU = "Портативный источник энергии", zhCN = "便携的能量源", zhTW = "攜帶式能量泉源"}},
      [8926] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8927] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8928] = {"A Shifty Merchant", {deDE = "Ein verschlagener Händler", esES = "Un mercader sospechoso", esMX = "Un mercader sospechoso", frFR = "Un marchand à éclipses", koKR = "별난 상인", ruRU = "Сомнительный торговец", zhCN = "小巧的商人", zhTW = "狡猾的商人"}},
      [8929] = {"In Search of Anthion", {deDE = "Suche nach Anthion", esES = "Buscando a Anthion", esMX = "Buscando a Anthion", frFR = "À la recherche d'Anthion", koKR = "안시온 찾기", ruRU = "В поисках Антиона", zhCN = "寻找安泰恩", zhTW = "尋找安希恩"}},
      [8930] = {"In Search of Anthion", {deDE = "Suche nach Anthion", esES = "Buscando a Anthion", esMX = "Buscando a Anthion", frFR = "À la recherche d'Anthion", koKR = "안시온을 찾아서", ruRU = "В поисках Антиона", zhCN = "寻找安泰恩", zhTW = "尋找安希恩"}},
      [8931] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8932] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8933] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8934] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8935] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8936] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8937] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8938] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8939] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8940] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8941] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8942] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8943] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿"}},
      [8944] = {"Just Compensation", {deDE = "Die angemessene Entlohnung", esES = "Una compensación justa", esMX = "Una compensación justa", frFR = "Une juste compensation", koKR = "정당한 보상", ruRU = "Справедливое вознаграждение", zhCN = "小小的补偿", zhTW = "公平的補償"}},
      [8945] = {"Dead Man's Plea", {deDE = "Die letzte Bitte eines toten Mannes", esES = "La súplica de un muerto", esMX = "La súplica de un muerto", frFR = "La supplique du mort", koKR = "죽은 자의 부탁", ruRU = "Просьба мертвеца", zhCN = "死人的请求", zhTW = "逝者的請求"}},
      [8946] = {"Proof of Life", {deDE = "Lebensbeweis", esES = "Prueba de vida", esMX = "Prueba de vida", frFR = "Une preuve de vie", koKR = "생존의 증거", ruRU = "Доказательство жизни", zhCN = "生命的证据", zhTW = "生命的證據"}},
      [8947] = {"Anthion's Strange Request", {deDE = "Anthions merkwürdige Anforderung", esES = "La extraña petición de Anthion", esMX = "La extraña petición de Anthion", frFR = "L'étonnante requête d'Anthion", koKR = "안시온의 이상한 부탁", ruRU = "Странная просьба Антиона", zhCN = "安泰恩的奇怪请求", zhTW = "安希恩奇怪的要求"}},
      [8948] = {"Anthion's Old Friend", {deDE = "Anthions alter Freund", esES = "Un viejo amigo de Anthion", esMX = "Un viejo amigo de Anthion", frFR = "Le vieil ami d'Anthion", koKR = "안시온의 오랜 친구", ruRU = "Старый приятель Антиона", zhCN = "安泰恩的老朋友", zhTW = "安希恩的老朋友"}},
      [8949] = {"Falrin's Vendetta", {deDE = "Falrins Rachefeldzug", esES = "La vendetta de Falrin", esMX = "La vendetta de Falrin", frFR = "La vendetta de Falrin", koKR = "팔린의 피의 복수", ruRU = "Кровная месть Фарлина", zhCN = "法尔林的复仇", zhTW = "法琳的仇恨"}},
      [8950] = {"The Instigator's Enchantment", {deDE = "Die Verzauberung des Aufhetzers", esES = "El encantamiento del provocador", esMX = "El encantamiento del provocador", frFR = "L'enchantement du provocateur", koKR = "주동자의 마법", ruRU = "Чары подстрекателя", zhCN = "旗帜上的附魔", zhTW = "教唆者的附魔"}},
      [8951] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [8952] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8953] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8954] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [8955] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8956] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [8957] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8958] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8959] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [8960] = {"Bodley's Unfortunate Fate", {deDE = "Bodleys trauriges Schicksal", esES = "El triste destino de Bodley", esMX = "El triste destino de Bodley", frFR = "Le triste destin de Bodley", koKR = "보들리의 불행한 운명", ruRU = "Злосчастная доля Бодли", zhCN = "伯德雷的不幸", zhTW = "布德利之不幸命運"}},
      [8961] = {"Three Kings of Flame", {deDE = "Die drei Könige der Flammen", esES = "Tres reyes de Fuego", esMX = "Tres reyes de Fuego", frFR = "Les trois rois des flammes", koKR = "세 고위 정령의 불꽃", ruRU = "Три властелина огня", zhCN = "烈焰之王", zhTW = "烈焰三巨頭"}},
      [8962] = {"Components of Importance", {deDE = "Komponenten von großer Wichtigkeit", esES = "Componentes importantes", esMX = "Componentes importantes", frFR = "Des composants importants", koKR = "중요한 요소", ruRU = "Важная составляющая заклинания", zhCN = "重要的材料", zhTW = "重要的材料"}},
      [8963] = {"Components of Importance", {deDE = "Komponenten von großer Wichtigkeit", esES = "Componentes importantes", frFR = "Des composants importants", koKR = "중요한 요소", ruRU = "Важная составляющая заклинания", zhCN = "重要的材料", zhTW = "重要的材料"}},
      [8964] = {"Components of Importance", {deDE = "Komponenten von großer Wichtigkeit", esES = "Componentes importantes", esMX = "Componentes importantes", frFR = "Des composants importants", koKR = "중요한 요소", ruRU = "Важная составляющая заклинания", zhCN = "重要的材料", zhTW = "重要的材料"}},
      [8965] = {"Components of Importance", {deDE = "Komponenten von großer Wichtigkeit", esES = "Componentes importantes", esMX = "Componentes importantes", frFR = "Des composants importants", ruRU = "Важная составляющая заклинания", zhCN = "重要的材料", zhTW = "重要的材料"}},
      [8966] = {"The Left Piece of Lord Valthalak's Amulet", {deDE = "Das linke Stück von Lord Valthalaks Amulett", esES = "La parte izquierda del amuleto de Lord Valthalak", esMX = "La parte izquierda del amuleto de Lord Valthalak", frFR = "Le morceau gauche de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 왼쪽 조각", ruRU = "Левая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的左瓣", zhTW = "瓦薩拉克護符的左半塊"}},
      [8967] = {"The Left Piece of Lord Valthalak's Amulet", {deDE = "Das linke Stück von Lord Valthalaks Amulett", esES = "La parte izquierda del amuleto de Lord Valthalak", esMX = "La parte izquierda del amuleto de Lord Valthalak", frFR = "Le morceau gauche de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 왼쪽 조각", ruRU = "Левая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的左瓣", zhTW = "瓦薩拉克護符的左半塊"}},
      [8968] = {"The Left Piece of Lord Valthalak's Amulet", {deDE = "Das linke Stück von Lord Valthalaks Amulett", esES = "La parte izquierda del amuleto de Lord Valthalak", esMX = "La parte izquierda del amuleto de Lord Valthalak", frFR = "Le morceau gauche de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 왼쪽 조각", ruRU = "Левая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的左瓣", zhTW = "瓦薩拉克護符的左半塊"}},
      [8969] = {"The Left Piece of Lord Valthalak's Amulet", {deDE = "Das linke Stück von Lord Valthalaks Amulett", esES = "La parte izquierda del amuleto de Lord Valthalak", esMX = "La parte izquierda del amuleto de Lord Valthalak", frFR = "Le morceau gauche de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 왼쪽 조각", ruRU = "Левая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的左瓣"}},
      [8970] = {"I See Alcaz Island In Your Future...", {deDE = "Ich sehe die Insel Alcaz in Eurer Zukunft", esES = "En tu destino veo la Isla de Alcaz...", esMX = "En tu destino veo la Isla de Alcaz...", frFR = "Votre avenir passe par l'île d'Alcaz", koKR = "예언 속의 알카즈 섬", ruRU = "Я вижу в твоем будущем остров Алькац...", zhCN = "奥卡兹岛在你前方……", zhTW = "我看見你的未來有奧卡茲島……"}},
      [8977] = {"Return to Deliana", {deDE = "Rückkehr zu Deliana", esES = "Vuelve con Deliana", esMX = "Regresa junto a Deliana", frFR = "Retourner voir Deliana", koKR = "델리아나에게 돌아가기", ruRU = "Возвращение к Делиане", zhCN = "向德莉亚娜回复", zhTW = "回到德莉娜那裡"}},
      [8978] = {"Return to Mokvar", {deDE = "Rückkehr zu Mokvar", esES = "Vuelve con Mokvar", esMX = "Regresa junto a Mokvar", frFR = "Retourner voir Mokvar", koKR = "모크바르에게 돌아가기", ruRU = "Возвращение к Моквару", zhCN = "向莫克瓦尔回复", zhTW = "回到莫克瓦那裡"}},
      [8985] = {"More Components of Importance", {deDE = "Mehr Komponenten von großer Wichtigkeit", esES = "Más componentes importantes", esMX = "Más componentes importantes", frFR = "D'autres composants importants", koKR = "또 다른 중요한 요소", ruRU = "Еще одна важная составляющая заклинания", zhCN = "更多重要的材料", zhTW = "更多重要的材料"}},
      [8986] = {"More Components of Importance", {deDE = "Mehr Komponenten von großer Wichtigkeit", esES = "Más componentes importantes", esMX = "Más componentes importantes", frFR = "D'autres composants importants", koKR = "또 다른 중요한 요소", ruRU = "Еще одна важная составляющая заклинания", zhCN = "更多重要的材料", zhTW = "更多重要的材料"}},
      [8987] = {"More Components of Importance", {deDE = "Mehr Komponenten von großer Wichtigkeit", esES = "Más componentes importantes", frFR = "D'autres composants importants", ruRU = "Еще одна важная составляющая заклинания", zhCN = "更多重要的材料", zhTW = "更多重要的材料"}},
      [8988] = {"More Components of Importance", {deDE = "Mehr Komponenten von großer Wichtigkeit", esES = "Más componentes importantes", frFR = "D'autres composants importants", ruRU = "Еще одна важная составляющая заклинания", zhCN = "更多重要的材料", zhTW = "更多重要的材料"}},
      [8989] = {"The Right Piece of Lord Valthalak's Amulet", {deDE = "Das rechte Stück von Lord Valthalaks Amulett", esES = "La parte derecha del amuleto de Lord Valthalak", esMX = "La parte derecha del amuleto de Lord Valthalak", frFR = "Le morceau droit de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 오른쪽 조각", ruRU = "Правая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的右瓣", zhTW = "瓦薩拉克護符的右半塊"}},
      [8990] = {"The Right Piece of Lord Valthalak's Amulet", {deDE = "Das rechte Stück von Lord Valthalaks Amulett", esES = "La parte derecha del amuleto de Lord Valthalak", esMX = "La parte derecha del amuleto de Lord Valthalak", frFR = "Le morceau droit de l'amulette du seigneur Valthalak", koKR = "군주 발타라크의 아뮬렛 오른쪽 조각", ruRU = "Правая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的右瓣", zhTW = "瓦薩拉克護符的右半塊"}},
      [8991] = {"The Right Piece of Lord Valthalak's Amulet", {deDE = "Das rechte Stück von Lord Valthalaks Amulett", esES = "La parte derecha del amuleto de Lord Valthalak", frFR = "Le morceau droit de l'amulette du seigneur Valthalak", ruRU = "Правая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的右瓣", zhTW = "瓦薩拉克護符的右半塊"}},
      [8992] = {"The Right Piece of Lord Valthalak's Amulet", {deDE = "Das rechte Stück von Lord Valthalaks Amulett", esES = "La parte derecha del amuleto de Lord Valthalak", frFR = "Le morceau droit de l'amulette du seigneur Valthalak", ruRU = "Правая часть амулета Лорда Вальтхалака", zhCN = "瓦塔拉克饰品的右瓣"}},
      [8994] = {"Final Preparations", {deDE = "Letzte Vorbereitungen", esES = "Últimos preparativos", esMX = "Últimos preparativos", frFR = "Derniers préparatifs", koKR = "마지막 준비", ruRU = "Последние приготовления", zhCN = "最后的准备", zhTW = "最後的準備"}},
      [8995] = {"Mea Culpa, Lord Valthalak", {frFR = "Mea culpa, seigneur Valthalak", koKR = "군주 발타라크여, 내 탓이오.", ruRU = "Mea Culpa, Лорд Вальтхалак", zhCN = "瓦塔拉克公爵", zhTW = "認錯，瓦薩拉克"}},
      [8996] = {"Return to Bodley", {deDE = "Rückkehr zu Bodley", esES = "Vuelve con Bodley", esMX = "Regresa junto a Bodley", frFR = "Retourner voir Bodley", koKR = "보들리에게 돌아가기", ruRU = "Возвращение к Бодли", zhCN = "向伯德雷回复", zhTW = "回到布德利那裡"}},
      [8997] = {"Back to the Beginning", {deDE = "Zurück zum Anfang", esES = "Regreso al principio", esMX = "Regreso al principio", frFR = "Retour au commencement", ruRU = "Круг замкнулся", zhCN = "回到起点"}},
      [8998] = {"Back to the Beginning", {deDE = "Zurück zum Anfang", esES = "Regreso al principio", esMX = "Regreso al principio", frFR = "Retour au commencement", koKR = "다시 출발점으로", ruRU = "Круг замкнулся", zhCN = "回到起点", zhTW = "回到原點"}},
      [8999] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", koKR = "은혜의 보답", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9000] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9001] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", esMX = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9002] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9003] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9004] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", esMX = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", koKR = "은혜의 보답", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9005] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9006] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", esMX = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9007] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", koKR = "마지막 보은", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9008] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9009] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9010] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", esMX = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", koKR = "마지막 보은", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9011] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9012] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9013] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", esES = "Guardar lo mejor para el final", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏", zhTW = "最後的獎賞"}},
      [9014] = {"Saving the Best for Last", {deDE = "Das Beste gibt's zum Schluss", frFR = "Garder le meilleur pour la fin", ruRU = "Сладкое – на закуску", zhCN = "最后的奖赏"}},
      [9015] = {"The Challenge", {deDE = "Die Herausforderung", esES = "El reto", esMX = "El reto", frFR = "Le défi", koKR = "도전", ruRU = "Вызов", zhCN = "挑战", zhTW = "挑戰"}},
      [9016] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9017] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9018] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩"}},
      [9019] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9020] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9021] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", frFR = "Les adieux d'Anthion", koKR = "안시온의 작별 인사", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9022] = {"Anthion's Parting Words", {deDE = "Anthions Abschiedsworte", esES = "La despedida de Anthion", esMX = "La despedida de Anthion", frFR = "Les adieux d'Anthion", ruRU = "Прощальные слова Антиона", zhCN = "告别安泰恩", zhTW = "安希恩的離別感言"}},
      [9032] = {"Bodley's Unfortunate Fate", {deDE = "Bodleys trauriges Schicksal", esES = "El triste destino de Bodley", esMX = "El triste destino de Bodley", frFR = "Le triste destin de Bodley", koKR = "보들리의 불행한 운명", ruRU = "Злосчастная доля Бодли", zhCN = "伯德雷的不幸", zhTW = "布德利不幸之命運"}},
      [9034] = {"Dreadnaught Breastplate", {deDE = "Brustplatte des Schreckenspanzers", esES = "El peto Acorator", esMX = "La coraza acorator", frFR = "Cuirasse de cuirassier", koKR = "무쌍의 흉갑", ruRU = "Кираса неустрашимости", zhCN = "无畏胸甲", zhTW = "無畏胸甲"}},
      [9036] = {"Dreadnaught Legplates", {deDE = "Beinplatten des Schreckenspanzers", esES = "Las musleras Acorator", esMX = "Los quijotes acorator", frFR = "Cuissards de cuirassier", koKR = "무쌍의 다리갑옷", ruRU = "Ножные латы неустрашимости", zhCN = "无畏腿铠", zhTW = "無畏腿鎧"}},
      [9037] = {"Dreadnaught Helmet", {deDE = "Helm des Schreckenspanzers", esES = "El casco Acorator", esMX = "El casco acorator", frFR = "Casque de cuirassier", koKR = "무쌍의 투구", ruRU = "Полный шлем неустрашимости", zhCN = "无畏头盔", zhTW = "無畏頭盔"}},
      [9038] = {"Dreadnaught Pauldrons", {deDE = "Schulterstücke des Schreckenspanzers", esES = "Los espaldares Acorator", esMX = "Los espaldares acorator", frFR = "Espauliers de cuirassier", koKR = "무쌍의 어깨갑옷", ruRU = "Наплечье неустрашимости", zhCN = "无畏肩铠", zhTW = "無畏肩鎧"}},
      [9039] = {"Dreadnaught Sabatons", {deDE = "Sabatons des Schreckenspanzers", esES = "Los escarpines Acorator", esMX = "Los escarpes acorator", frFR = "Solerets de cuirassier", koKR = "무쌍의 발덮개", ruRU = "Башмаки неустрашимости", zhCN = "无畏马靴", zhTW = "無畏馬靴"}},
      [9040] = {"Dreadnaught Gauntlets", {deDE = "Stulpen des Schreckenspanzers", esES = "Los guanteletes Acorator", esMX = "Los guanteletes acorator", frFR = "Gantelets de cuirassier", koKR = "무쌍의 건틀릿", ruRU = "Рукавицы неустрашимости", zhCN = "无畏护手", zhTW = "無畏護手"}},
      [9041] = {"Dreadnaught Waistguard", {deDE = "Taillenschutz des Schreckenspanzers", esES = "El guardarrenes Acorator", esMX = "Los guardarrenes acorator", frFR = "Sangle de cuirassier", koKR = "무쌍의 허리보호대", ruRU = "Воинский пояс неустрашимости", zhCN = "无畏腰带", zhTW = "無畏腰帶"}},
      [9042] = {"Dreadnaught Bracers", {deDE = "Armschienen des Schreckenspanzers", esES = "Los brazales Acorator", esMX = "Los brazales acorator", frFR = "Brassards de cuirassier", koKR = "무쌍의 팔보호구", ruRU = "Наручи неустрашимости", zhCN = "无畏护腕", zhTW = "無畏護腕"}},
      [9043] = {"Redemption Tunic", {deDE = "Tunika der Erlösung", esES = "La túnica Redención", esMX = "La guerrera de redención", frFR = "La tunique de rédemption", koKR = "구원의 튜닉", ruRU = "Мундир Искупления", zhCN = "救赎外套", zhTW = "救贖外套"}},
      [9044] = {"Redemption Legguards", {deDE = "Beinschützer der Erlösung", esES = "Las grebas Redención", esMX = "Las musleras de redención", frFR = "Les cuissards de rédemption", koKR = "구원의 다리보호대", ruRU = "Набедренники Искупления", zhCN = "救赎腿甲", zhTW = "救贖護腿"}},
      [9045] = {"Redemption Headpiece", {deDE = "Kopfstück der Erlösung", esES = "La celada Redención", esMX = "La celada de redención", frFR = "Le couvre-chef de rédemption", koKR = "구원의 투구", ruRU = "Головной убор Искупления", zhCN = "救赎头饰", zhTW = "救贖頭盔"}},
      [9046] = {"Redemption Spaulders", {deDE = "Schiftung der Erlösung", esES = "Las hombreras Redención", esMX = "Las bufas de redención", frFR = "Les spallières de rédemption", koKR = "구원의 어깨갑옷", ruRU = "Наплеч Искупления", zhCN = "救赎肩铠", zhTW = "救贖肩甲"}},
      [9047] = {"Redemption Boots", {deDE = "Stiefel der Erlösung", esES = "Las botas Redención", esMX = "Las botas de redención", frFR = "Les bottes de rédemption", koKR = "구원의 장화", ruRU = "Сапоги Искупления", zhCN = "救赎长靴", zhTW = "救贖長靴"}},
      [9048] = {"Redemption Handguards", {deDE = "Handschützer der Erlösung", esES = "Las manoplas Redención", esMX = "Las manoplas de redención", frFR = "Les garde-mains de rédemption", koKR = "구원의 장갑", ruRU = "Боевые рукавицы Искупления", zhCN = "救赎护手", zhTW = "救贖護手"}},
      [9049] = {"Redemption Girdle", {deDE = "Gurt der Erlösung", esES = "La faja Redención", esMX = "La faja de redención", frFR = "Le ceinturon de rédemption", koKR = "구원의 벨트", ruRU = "Ремень Искупления", zhCN = "救赎束带", zhTW = "救贖腰帶"}},
      [9050] = {"Redemption Wristguards", {deDE = "Handgelenksschutz der Erlösung", esES = "Las muñequeras Redención", esMX = "Los guardamuñecas de redención", frFR = "Les protège-poignets de rédemption", koKR = "구원의 손목보호구", ruRU = "Накулачники Искупления", zhCN = "救赎护腕", zhTW = "救贖護腕"}},
      [9054] = {"Cryptstalker Tunic", {deDE = "Tunika des Gruftpirschers", esES = "Las túnica Acechacriptas", esMX = "La guerrera de acechacriptas", frFR = "La tunique de traqueur des cryptes", koKR = "지하추적자 튜닉", ruRU = "Мундир расхитителя гробниц", zhCN = "地穴追猎者外套", zhTW = "地穴行者外套"}},
      [9055] = {"Cryptstalker Legguards", {deDE = "Beinschützer des Gruftpirschers", esES = "Las grebas Acechacriptas", esMX = "Las musleras de acechacriptas", frFR = "Les cuissards de traqueur des cryptes", koKR = "지하추적자 다리보호대", ruRU = "Набедренники расхитителя гробниц", zhCN = "地穴追猎者腿甲", zhTW = "地穴行者護腿"}},
      [9056] = {"Cryptstalker Headpiece", {deDE = "Kopfstück des Gruftpirschers", esES = "La celada Acechacriptas", esMX = "La celada de acechacriptas", frFR = "Le couvre-chef de traqueur des cryptes", koKR = "지하추적자 투구", ruRU = "Головной убор расхитителя гробниц", zhCN = "地穴追猎者头饰", zhTW = "地穴行者頭盔"}},
      [9057] = {"Cryptstalker Spaulders", {deDE = "Schiftung des Gruftpirschers", esES = "Las hombreras Acechacriptas", esMX = "Las bufas de acechacriptas", frFR = "Les spallières de traqueur des cryptes", koKR = "지하추적자 어깨보호대", ruRU = "Наплеч расхитителя гробниц", zhCN = "地穴追猎者肩饰", zhTW = "地穴行者肩甲"}},
      [9058] = {"Cryptstalker Boots", {deDE = "Stiefel des Gruftpirschers", esES = "Las botas Acechacriptas", esMX = "Las botas de acechacriptas", frFR = "Les bottes de traqueur des cryptes", koKR = "지하추적자 장화", ruRU = "Сапоги расхитителя гробниц", zhCN = "地穴追猎者长靴", zhTW = "地穴行者長靴"}},
      [9059] = {"Cryptstalker Handguards", {deDE = "Handschützer des Gruftpirschers", esES = "Las manoplas Acechacriptas", esMX = "Las manoplas de acechacriptas", frFR = "Les garde-mains de traqueur des cryptes", koKR = "지하추적자 장갑", ruRU = "Боевые рукавицы Расхитителя гробниц", zhCN = "地穴追猎者护手", zhTW = "地穴行者護手"}},
      [9060] = {"Cryptstalker Girdle", {deDE = "Gurt des Gruftpirschers", esES = "La faja Acechacriptas", esMX = "La faja de acechacriptas", frFR = "Le ceinturon de traqueur des cryptes", koKR = "지하추적자 벨트", ruRU = "Ремень расхитителя гробниц", zhCN = "地穴追猎者束带", zhTW = "地穴行者束腰"}},
      [9061] = {"Cryptstalker Wristguards", {deDE = "Handgelenksschutz des Gruftpirschers", esES = "Las muñequeras Acechacriptas", esMX = "Los guardamuñecas de acechacriptas", frFR = "Les protège-poignets de traqueur des cryptes", koKR = "지하추적자 손목보호대", ruRU = "Накулачники расхитителя гробниц", zhCN = "地穴追猎者腕甲", zhTW = "地穴行者護腕"}},
      [9068] = {"Earthshatter Tunic", {deDE = "Tunika des Erdspalters", esES = "La túnica Fatalidad", esMX = "La guerrera Rompeterra", frFR = "La tunique de Brise-terre", koKR = "지축이동의 튜닉", ruRU = "Мундир Землекрушителя", zhCN = "碎地者外套", zhTW = "粉碎大地外套"}},
      [9069] = {"Earthshatter Legguards", {deDE = "Beinschützer des Erdspalters", esES = "Las grebas Fatalidad", esMX = "Las musleras Rompeterra", frFR = "Le kilt de Brise-terre", koKR = "지축이동의 다리갑옷", ruRU = "Набедренники Землекрушителя", zhCN = "碎地者腿甲", zhTW = "粉碎大地護腿"}},
      [9070] = {"Earthshatter Headpiece", {deDE = "Kopfstück des Erdspalters", esES = "La celada Fatalidad", esMX = "La celada Rompeterra", frFR = "Le couvre-chef de Brise-terre", koKR = "지축이동의 투구", ruRU = "Головной убор Землекрушителя", zhCN = "碎地者头饰", zhTW = "粉碎大地頭盔"}},
      [9071] = {"Earthshatter Spaulders", {deDE = "Schiftung des Erdspalters", esES = "Las hombreras Fatalidad", esMX = "Las bufas Rompeterra", frFR = "Les spallières de Brise-terre", koKR = "지축이동의 어깨갑옷", ruRU = "Наплеч Землекрушителя", zhCN = "碎地者肩饰", zhTW = "粉碎大地肩甲"}},
      [9072] = {"Earthshatter Boots", {deDE = "Stiefel des Erdspalters", esES = "Las botas Fatalidad", esMX = "Las botas Rompeterra", frFR = "Les bottes de Brise-terre", koKR = "지축이동의 장화", ruRU = "Сапоги Землекрушителя", zhCN = "碎地者长靴", zhTW = "粉碎大地長靴"}},
      [9073] = {"Earthshatter Handguards", {deDE = "Handschützer des Erdspalters", esES = "Las manoplas Fatalidad", esMX = "Las manoplas Rompeterra", frFR = "Les garde-mains de Brise-terre", koKR = "지축이동의 장갑", ruRU = "Боевые рукавицы Землекрушителя", zhCN = "碎地者护手", zhTW = "粉碎大地護手"}},
      [9074] = {"Earthshatter Girdle", {deDE = "Gurt des Erdspalters", esES = "La faja Fatalidad", esMX = "La faja Rompeterra", frFR = "Le ceinturon de Brise-terre", koKR = "지축이동의 벨트", ruRU = "Ремень Землекрушителя", zhCN = "碎地者束带", zhTW = "粉碎大地束腰"}},
      [9075] = {"Earthshatter Wristguards", {deDE = "Handgelenksschutz des Erdspalters", esES = "Las muñequeras Fatalidad", esMX = "Los guardamuñecas Rompeterra", frFR = "Les protège-poignets de Brise-terre", koKR = "지축이동의 손목보호구", ruRU = "Накулачники Землекрушителя", zhCN = "碎地者护腕", zhTW = "粉碎大地護腕"}},
      [9077] = {"Bonescythe Breastplate", {deDE = "Brustplatte der Knochensense", esES = "El peto Segahuesos", esMX = "La coraza Segahuesos", frFR = "La cuirasse de la faucheuse d'os", koKR = "해골사신의 흉갑", ruRU = "Кираса костяной косы", zhCN = "骨镰胸甲", zhTW = "骨鐮胸甲"}},
      [9078] = {"Bonescythe Legplates", {deDE = "Beinplatten der Knochensense", esES = "Las musleras Segahuesos", esMX = "Los quijotes Segahuesos", frFR = "Les cuissots de la faucheuse d'os", koKR = "해골사신의 다리갑옷", ruRU = "Ножные латы костяной косы", zhCN = "骨镰腿铠", zhTW = "骨鐮腿甲"}},
      [9079] = {"Bonescythe Helmet", {deDE = "Helm der Knochensense", esES = "El casco Segahuesos", esMX = "El casco Segahuesos", frFR = "Le casque de la faucheuse d'os", koKR = "해골사신의 투구", ruRU = "Полный шлем костяной косы", zhCN = "骨镰头盔", zhTW = "骨鐮頭盔"}},
      [9080] = {"Bonescythe Pauldrons", {deDE = "Schulterstücke der Knochensense", esES = "Los espaldares Segahuesos", esMX = "Los espaldares Segahuesos", frFR = "Les espauliers de la faucheuse d'os", koKR = "해골사신의 어깨갑옷", ruRU = "Наплечье костяной косы", zhCN = "骨镰肩铠", zhTW = "骨鐮肩鎧"}},
      [9081] = {"Bonescythe Sabatons", {deDE = "Sabatons der Knochensense", esES = "Los escarpines Segahuesos", esMX = "Los escarpes Segahuesos", frFR = "Les solerets de la fauchese d'os", koKR = "해골사신의 발덮개", ruRU = "Башмаки костяной косы", zhCN = "骨镰马靴", zhTW = "骨鐮重靴"}},
      [9082] = {"Bonescythe Gauntlets", {deDE = "Stulpen der Knochensense", esES = "Los guanteletes Segahuesos", esMX = "Los guanteletes Segahuesos", frFR = "Les gantelets de la faucheuse d'os", koKR = "해골사신의 건틀릿", ruRU = "Рукавицы костяной косы", zhCN = "骨镰护手", zhTW = "骨鐮護手"}},
      [9083] = {"Bonescythe Waistguard", {deDE = "Taillenschutz der Knochensense", esES = "El guardarrenes Segahuesos", esMX = "Los guardarrenes Segahuesos", frFR = "La sangle de la faucheuse d'os", koKR = "해골사신의 허리보호대", ruRU = "Воинский пояс костяной косы", zhCN = "骨镰护腰", zhTW = "骨鐮腰帶"}},
      [9084] = {"Bonescythe Bracers", {deDE = "Armschienen der Knochensense", esES = "Los brazales Segahuesos", esMX = "Los brazales Segahuesos", frFR = "Les brassards de la faucheuse d'os", koKR = "해골사신의 팔보호구", ruRU = "Наручи костяной косы", zhCN = "骨镰护腕", zhTW = "骨鐮護腕"}},
      [9086] = {"Dreamwalker Tunic", {deDE = "Tunika des Traumwandlers", esES = "La túnica Caminasueños", esMX = "La guerrera Caminasueños", frFR = "La tunique de marcherêve", koKR = "꿈의감시자 튜닉", ruRU = "Мундир сновидца", zhCN = "梦游者外套", zhTW = "夢行者外套"}},
      [9087] = {"Dreamwalker Legguards", {deDE = "Beinschützer des Traumwandlers", esES = "Las grebas Caminasueños", esMX = "Las musleras Caminasueños", frFR = "Les cuissards de marcherêve", koKR = "꿈의감시자 다리갑옷", ruRU = "Набедренники сновидца", zhCN = "梦游者腿甲", zhTW = "夢行者護腿"}},
      [9088] = {"Dreamwalker Headpiece", {deDE = "Kopfstück des Traumwandlers", esES = "El casco Caminasueños", esMX = "La celada Caminasueños", frFR = "Le couvre-chef de marcherêve", koKR = "꿈의감시자 투구", ruRU = "Головной убор сновидца", zhCN = "梦游者头饰", zhTW = "夢行者頭盔"}},
      [9089] = {"Dreamwalker Spaulders", {deDE = "Schiftung des Traumwandlers", esES = "Las hombreras Caminasueños", esMX = "Las bufas Caminasueños", frFR = "Les spallières de marcherêve", koKR = "꿈의감시자 어깨갑옷", ruRU = "Наплеч сновидца", zhCN = "梦游者肩饰", zhTW = "夢行者肩甲"}},
      [9090] = {"Dreamwalker Boots", {deDE = "Stiefel des Traumwandlers", esES = "Los botas Caminasueños", esMX = "Las botas Caminasueños", frFR = "Les bottes de marcherêve", koKR = "꿈의감시자 장화", ruRU = "Сапоги сновидца", zhCN = "梦游者长靴", zhTW = "夢行者長靴"}},
      [9091] = {"Dreamwalker Handguards", {deDE = "Handschützer des Traumwandlers", esES = "Las manoplas Caminasueños", esMX = "Las manoplas Caminasueños", frFR = "Les garde-mains de marcherêve", koKR = "꿈의감시자 장갑", ruRU = "Боевые рукавицы сновидца", zhCN = "梦游者护手", zhTW = "夢行者護手"}},
      [9092] = {"Dreamwalker Girdle", {deDE = "Gurt des Traumwandlers", esES = "La faja Caminasueños", esMX = "La faja Caminasueños", frFR = "Le ceinturon de marcherêve", koKR = "꿈의감시자 벨트", ruRU = "Ремень сновидца", zhCN = "梦游者束带", zhTW = "夢行者束腰"}},
      [9093] = {"Dreamwalker Wristguards", {deDE = "Handgelenksschutz des Traumwandlers", esES = "Las muñequeras Caminasueños", esMX = "Los guardamuñecas Caminasueños", frFR = "Les protège-poignets de marcherêve", koKR = "꿈의감시자 손목보호구", ruRU = "Накулачники сновидца", zhCN = "梦游者腕甲", zhTW = "夢行者護腕"}},
      [9095] = {"Frostfire Robe", {deDE = "Frostfeuerrobe", esES = "La toga Escarchafuego", esMX = "La toga de Fuego de Escarcha", frFR = "La robe de givrefeu", koKR = "얼음불꽃 로브", ruRU = "Одеяние ледяного огня", zhCN = "霜火长袍", zhTW = "霜火長袍"}},
      [9096] = {"Frostfire Leggings", {deDE = "Frostfeuergamaschen", esES = "Los leotardos Escarchafuego", esMX = "Los leotardos de Fuego de Escarcha", frFR = "Les jambières de givrefeu", koKR = "얼음불꽃 다리보호구", ruRU = "Поножи ледяного огня", zhCN = "霜火护腿", zhTW = "霜火護腿"}},
      [9097] = {"Frostfire Circlet", {deDE = "Frostfeuerreif", esES = "El aro Escarchafuego", esMX = "El aro de Fuego de Escarcha", frFR = "Le diadème de givrefeu", koKR = "얼음불꽃 관", ruRU = "Венец ледяного огня", zhCN = "霜火头饰", zhTW = "霜火頭環"}},
      [9098] = {"Frostfire Shoulderpads", {deDE = "Frostfeuerschulterpolster", esES = "Las hombreras Escarchafuego", esMX = "Las hombreras de Fuego de Escarcha", frFR = "Les protège-épaules de givrefeu", koKR = "얼음불꽃 어깨보호대", ruRU = "Наплечные пластины ледяного огня", zhCN = "霜火肩垫", zhTW = "霜火護肩"}},
      [9099] = {"Frostfire Sandals", {deDE = "Frostfeuersandalen", esES = "Las sandalias Escarchafuego", esMX = "Los botines de Fuego de Escarcha", frFR = "Les sandales de givrefeu", koKR = "얼음불꽃 덧신", ruRU = "Сандалии ледяного огня", zhCN = "霜火便鞋", zhTW = "霜火便鞋"}},
      [9100] = {"Frostfire Gloves", {deDE = "Frostfeuerhandschuhe", esES = "Los guantes Escarchafuego", esMX = "Los guantes de Fuego de Escarcha", frFR = "Les gants de givrefeu", koKR = "얼음불꽃 장갑", ruRU = "Перчатки ледяного огня", zhCN = "霜火手套", zhTW = "霜火手套"}},
      [9101] = {"Frostfire Belt", {deDE = "Frostfeuergürtel", esES = "El cinturón Escarchafuego", esMX = "El cinturón de Fuego de Escarcha", frFR = "La ceinture de givrefeu", koKR = "얼음불꽃 허리띠", ruRU = "Пояс ледяного огня", zhCN = "霜火腰带", zhTW = "霜火腰帶"}},
      [9102] = {"Frostfire Bindings", {deDE = "Frostfeuerbindungen", esES = "Las ataduras Escarchafuego", esMX = "Las ataduras de Fuego de Escarcha", frFR = "Les manchettes de givrefeu", koKR = "얼음불꽃 팔보호구", ruRU = "Наручники ледяного огня", zhCN = "霜火腕轮", zhTW = "霜火護腕"}},
      [9103] = {"Plagueheart Robe", {deDE = "Robe des verseuchten Herzens", esES = "La toga Corazón de la Peste", esMX = "La toga corazón de la peste", frFR = "La robe de pestecoeur", koKR = "역병의심장 로브", ruRU = "Одеяние Проклятого Сердца", zhCN = "瘟疫之心长袍", zhTW = "瘟疫之心長袍"}},
      [9104] = {"Plagueheart Leggings", {deDE = "Gamaschen des verseuchten Herzens", esES = "Los leotardos Corazón de la Peste", esMX = "Los leotardos corazón de la peste", frFR = "Les jambières de pestecoeur", koKR = "역병의심장 다리보호구", ruRU = "Поножи Проклятого Сердца", zhCN = "瘟疫之心护腿", zhTW = "瘟疫之心護腿"}},
      [9105] = {"Plagueheart Circlet", {deDE = "Reif des verseuchten Herzens", esES = "El aro Corazón de la Peste", esMX = "El aro corazón de la peste", frFR = "Le diadème de pestecoeur", koKR = "역병의심장 관", ruRU = "Венец Проклятого Сердца", zhCN = "瘟疫之心头饰", zhTW = "瘟疫之心頭環"}},
      [9106] = {"Plagueheart Shoulderpads", {deDE = "Schulterpolster des verseuchten Herzens", esES = "Las hombreras Corazón de la Peste", esMX = "Las hombreras corazón de la peste", frFR = "Les protège-épaules de pestecoeur", koKR = "역병의심장 어깨보호대", ruRU = "Наплечные пластины Проклятого Сердца", zhCN = "瘟疫之心肩垫", zhTW = "瘟疫之心護肩"}},
      [9107] = {"Plagueheart Sandals", {deDE = "Sandalen des verseuchten Herzens", esES = "Las sandalias Corazón de la Peste", esMX = "Los botines corazón de peste", frFR = "Les sandales de pestecoeur", koKR = "역병의심장 덧신", ruRU = "Сандалии Проклятого Сердца", zhCN = "瘟疫之心便鞋", zhTW = "瘟疫之心便鞋"}},
      [9108] = {"Plagueheart Gloves", {deDE = "Handschuhe des verseuchten Herzens", esES = "Los guantes Corazón de la Peste", esMX = "Los guantes corazón de la peste", frFR = "Les gants de pestecoeur", koKR = "역병의심장 장갑", ruRU = "Перчатки Проклятого Сердца", zhCN = "瘟疫之心手套", zhTW = "瘟疫之心手套"}},
      [9109] = {"Plagueheart Belt", {deDE = "Gürtel des verseuchten Herzens", esES = "El cinturón Corazón de la Peste", esMX = "El cinturón corazón de la peste", frFR = "La ceinture de pestecoeur", koKR = "역병의심장 허리띠", ruRU = "Пояс Проклятого Сердца", zhCN = "瘟疫之心腰带", zhTW = "瘟疫之心腰帶"}},
      [9110] = {"Plagueheart Bindings", {deDE = "Bindungen des verseuchten Herzens", esES = "Las ataduras Corazón de la Peste", esMX = "Las ataduras corazón de la peste", frFR = "Les manchettes de pestecoeur", koKR = "역병의심장 팔보호구", ruRU = "Наручники Проклятого Сердца", zhCN = "瘟疫之心腕轮", zhTW = "瘟疫之心束腕"}},
      [9111] = {"Robe of Faith", {deDE = "Robe des Glaubens", esES = "La toga de Fe", esMX = "La toga de fe", frFR = "La robe de foi", koKR = "신념의 로브", ruRU = "Одеяние веры", zhCN = "信仰长袍", zhTW = "信仰長袍"}},
      [9112] = {"Leggings of Faith", {deDE = "Gamaschen des Glaubens", esES = "Los leotardos de Fe", esMX = "Los leotardos de fe", frFR = "Les jambières de foi", koKR = "신념의 다리보호구", ruRU = "Поножи веры", zhCN = "信仰护腿", zhTW = "信仰護腿"}},
      [9113] = {"Circlet of Faith", {deDE = "Reif des Glaubens", esES = "El aro de Fe", esMX = "El aro de fe", frFR = "Le diadème de foi", koKR = "신념의 관", ruRU = "Венец веры", zhCN = "信仰头环", zhTW = "信仰頭環"}},
      [9114] = {"Shoulderpads of Faith", {deDE = "Schulterpolster des Glaubens", esES = "Las hombreras de Fe", esMX = "Las hombreras de fe", frFR = "Le protège-épaules de foi", koKR = "신념의 어깨보호대", ruRU = "Наплечные пластины веры", zhCN = "信仰肩垫", zhTW = "信仰護肩"}},
      [9115] = {"Sandals of Faith", {deDE = "Sandalen des Glaubens", esES = "Las sandalias de Fe", esMX = "Los botines de fe", frFR = "Les sandales de foi", koKR = "신념의 덧신", ruRU = "Сандалии веры", zhCN = "信仰便鞋", zhTW = "信仰便鞋"}},
      [9116] = {"Gloves of Faith", {deDE = "Handschuhe des Glaubens", esES = "Los guantes de Fe", esMX = "Los guantes de fe", frFR = "Les gants de foi", koKR = "신념의 장갑", ruRU = "Перчатки веры", zhCN = "信仰手套", zhTW = "信仰手套"}},
      [9117] = {"Belt of Faith", {deDE = "Gürtel des Glaubens", esES = "El cinturón de Fe", esMX = "El cinturón de fe", frFR = "La ceinture de foi", koKR = "신념의 허리띠", ruRU = "Пояс веры", zhCN = "信仰腰带", zhTW = "信仰腰帶"}},
      [9118] = {"Bindings of Faith", {deDE = "Bindungen des Glaubens", esES = "Las ataduras de Fe", esMX = "Las ataduras de fe", frFR = "Les manchettes de foi", koKR = "신념의 팔보호구", ruRU = "Наручники веры", zhCN = "信仰腕轮", zhTW = "信仰束腕"}},
    },
    zone = {
      ["Blackrock Depths"] = {deDE = "Blackrocktiefen", esES = "Profundidades de Roca Negra", esMX = "Profundidades de Roca Negra", frFR = "Profondeurs de Rochenoire", koKR = "검은바위 나락", ruRU = "Глубины Черной горы", zhCN = "黑石深渊", zhTW = "黑石深淵"},
      ["Blackrock Mountain"] = {deDE = "Der Blackrock", esES = "Montaña Roca Negra", esMX = "Montaña Roca Negra", frFR = "Mont Rochenoire", koKR = "검은바위 산", ruRU = "Черная гора", zhCN = "黑石山", zhTW = "黑石山"},
      ["Blackrock Spire"] = {deDE = "Blackrockspitze", esES = "Cumbre de Roca Negra", esMX = "Cumbre de Roca Negra", frFR = "Pic Rochenoire", koKR = "검은바위 첨탑", ruRU = "Вершина Черной горы", zhCN = "黑石塔", zhTW = "黑石塔"},
      ["Dire Maul"] = {deDE = "Düsterbruch", esES = "La Masacre", esMX = "La Masacre", frFR = "Hache-tripes", koKR = "혈투의 전장", ruRU = "Забытый Город", zhCN = "厄运之槌", zhTW = "厄運之槌"},
      ["Eastern Plaguelands"] = {deDE = "Östliche Pestländer", esES = "Tierras de la Peste del Este", esMX = "Tierras de la Peste del Este", frFR = "Maleterres de l'est (Eastern Plaguelands)", koKR = "동부 역병지대", ruRU = "Восточные Чумные земли", zhCN = "东瘟疫之地", zhTW = "東瘟疫之地"},
      ["Stormwind City"] = {deDE = "Sturmwind", esES = "Ciudad de Ventormenta", esMX = "Ciudad de Ventormenta", frFR = "Hurlevent", koKR = "스톰윈드", ruRU = "Штормград", zhCN = "暴风城", zhTW = "暴風城"},
    },
  },
}
-- No están en las tablas del cliente (Item/ItemSparse, QuestV2) pero sí en Wowhead Forever (src: https://nether.wowhead.com/tooltip/<tipo>/<id>?dataEnv=16): 
--   quest 9034, 9036, 9037, 9038, 9039, 9040, 9041, 9042, 9043, 9044, 9045, 9046, 9047, 9048, 9049, 9050, 9054, 9055, 9056, 9057
--   quest 9058, 9059, 9060, 9061, 9068, 9069, 9070, 9071, 9072, 9073, 9074, 9075, 9077, 9078, 9079, 9080, 9081, 9082, 9083, 9084
--   quest 9086, 9087, 9088, 9089, 9090, 9091, 9092, 9093, 9095, 9096, 9097, 9098, 9099, 9100, 9101, 9102, 9103, 9104, 9105, 9106
--   quest 9107, 9108, 9109, 9110, 9111, 9112, 9113, 9114, 9115, 9116, 9117, 9118
