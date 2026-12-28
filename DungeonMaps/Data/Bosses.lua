-- Dungeon Maps: bosses, raros y patrullas (generado por tools/find_bosses.py).
-- Posiciones: base de datos abierta de cMaNGOS (classic-db, GPL-3). Nombres de los bosses:
-- tabla DungeonEncounter de WoW Forever. Coordenadas en yardas de pantalla (x este, y sur).
-- boss = { encuentro, orden, nombre, {idioma = nombre}, {{x, y, z}, ...}, patrulla, modelo, flags }
--   {} sin sitio; flags: bit 1 = posición aproximada (subzona o estimación contrastada con el suelo), bit 2 = sin localizar,
--   bit 4 = encuentro de una criatura rara (va aparte de los bosses y no cuenta en el total),
--   bit 8 = número provisional: el de la criatura (el cliente aún no trae el del encuentro);
--   el addon lo enlaza con el de verdad por el nombre al empezar el combate
-- raro = { criatura, nombre, {idioma = nombre}, {{x, y, z}, ...}, patrulla, modelo }
-- modelo = CreatureDisplayInfo de la criatura, para su retrato (0 = sin retrato)
-- patrulla = { x1, y1, z1, x2, y2, z2, ... } o false
-- portraits = { [encuentro] = modelo } de los bosses sin sitio fijo (el addon los aprende en el juego)
local _, ns = ...
ns.BossData = {}
local B = ns.BossData
-- encuentros de las instancias de Forever, en orden fijo: índice de bits de los mensajes Q:
ns.ForeverEncounters = {3023, 3028, 3029, 3030, 3024, 3031, 3080, 3026, 3027, 3079, 3111, 3112, 3113, 3114, 3185, 3187, 3196, 3186, 3197, 3188, 3190, 3189, 3141, 3146, 3144, 3145, 3143, 3152, 3168, 3169, 3170, 3171, 3172, 3296, 3298, 3299, 3300, 3301, 3302, 3310, 3311, 3312, 3303, 3474, 3475, 3476, 3478, 3511, 3479, 3315, 3316, 3327, 3322, 3334, 3323, 3336, 3403, 3410, 3418, 3415, 3409, 3480, 3481, 3644, 3482, 3353, 3357, 3355, 3408, 3411, 3412, 3354, 3498, 3499, 3500, 3501, 3507, 3503, 3504, 3597, 3505, 3600, 3502, 3450, 3452, 3453, 3449, 3451, 3493, 3495, 3494, 3496}
B[33] = {
  bosses = {
    {2748, 1, "Rethilgore", {deDE = "Rotkralle", frFR = "Rethiltripe", koKR = "레실고어", ruRU = "Ретилгор", zhCN = "雷希戈尔", zhTW = "雷希戈爾"}, {{-2123.1,252.1,81.2}}, false, 524, 0},
    {2749, 2, "Razorclaw the Butcher", {deDE = "Klingenklaue der Metzger", esES = "Zarpador el Carnicero", esMX = "Zarpador el Carnicero", frFR = "Tranchegriffe le Boucher", koKR = "도살자 칼날발톱", ptBR = "Garraguda, o Açougueiro", ruRU = "Остроклык Мясник", zhCN = "屠夫拉佐克劳", zhTW = "『屠夫』銳爪"}, {{-2258,202.6,76.3}}, false, 524, 0},
    {2750, 3, "Baron Silverlaine", {deDE = "Baron Silberlein", esES = "Barón Filargenta", esMX = "Barón Filargenta", frFR = "Baron d’Argelaine", koKR = "남작 실버레인", ptBR = "Barão Silverlaine", ruRU = "Барон Сильверлейн", zhCN = "席瓦莱恩男爵", zhTW = "席瓦萊恩男爵"}, {{-2297.3,275.3,76.2}}, false, 3222, 0},
    {2751, 4, "Commander Springvale", {deDE = "Kommandant Grüntal", esES = "Comandante Vallefont", esMX = "Comandante Vallefont", frFR = "Commandant Printeval", koKR = "사령관 스프링베일", ptBR = "Comandante Floraval", ruRU = "Командир Спрингвейл", zhCN = "指挥官斯普林瓦尔", zhTW = "指揮官斯普林瓦爾"}, {{-2259.4,222.6,102.8}}, false, 3223, 0},
    {2752, 5, "Odo the Blindwatcher", {deDE = "Odo der Blindseher", esES = "Odo el vigía ciego", esMX = "Odo el Vigía Ciego", frFR = "Odo l’Aveugle", koKR = "눈먼감시자 오도", ptBR = "Odo, o Vigia Cego", ruRU = "Одо Слепой Страж", zhCN = "盲眼守卫奥杜", zhTW = "『盲眼守衛』奧杜"}, {{-2146.1,236.7,100.1}}, false, 522, 0},
    {2753, 6, "Fenrus the Devourer", {deDE = "Fenrus der Verschlinger", esES = "Fenrus el Devorador", esMX = "Fenrus el Devorador", frFR = "Fenrus le Dévoreur", koKR = "파멸의 펜루스", ptBR = "Fenrus, o Devorador", ruRU = "Фенрус Пожиратель", zhCN = "吞噬者芬鲁斯", zhTW = "『吞噬者』芬魯斯"}, {{-2168.7,135.6,128.8}}, false, 2352, 0},
    {2754, 7, "Wolf Master Nandos", {deDE = "Wolfmeister Nandos", esES = "Maestro de lobos Nandos", esMX = "Maestro de lobos Nandos", frFR = "Maître-loup Nandos", koKR = "늑대왕 난도스", ptBR = "Nandos, o Mestre de Lobos", ruRU = "Командир воргенов Нандос", zhCN = "狼王南杜斯", zhTW = "狼王南杜斯"}, {{-2162,120.7,155.8}}, false, 11179, 0},
    {2755, 8, "Archmage Arugal", {deDE = "Erzmagier Arugal", esES = "Archimago Arugal", esMX = "Archimago Arugal", frFR = "Archimage Arugal", koKR = "대마법사 아루갈", ptBR = "Arquimago Arugal", ruRU = "Верховный маг Аругал", zhCN = "大法师阿鲁高", zhTW = "大法師阿魯高"}, {{-2152.4,76.8,155.8}}, false, 2353, 0},
  },
  rares = {
    {3872, "Deathsworn Captain", {}, {{-2124.5,192,97.4}}, {-2124.7,191.9,97.4,-2100.5,203.3,97.4,-2098,213.8,97.4,-2108.1,239.9,97.4,-2110.5,245.8,100,-2107.8,239.8,97.4,-2097.5,212.2,97.4,-2102.7,202.2,97.4,-2133.9,187.1,97.4,-2128.5,190,97.4}, 3224},
  },
}
B[34] = {
  bosses = {
    {2756, 1, "Targorr the Dread", {deDE = "Targorr der Schreckliche", esES = "Targor el Pavoroso", esMX = "Targorr el Pavoroso", frFR = "Targorr le Terrifiant", koKR = "흉악범 타고르", ptBR = "Targorr, o Horror", ruRU = "Таргорр Ужасный", zhCN = "可怕的塔格尔", zhTW = "可怕的塔高爾"}, {{-1.3,-159.6,-25.6}, {-29.5,-103.7,-26.5}, {28.9,-81.5,-26.4}, {-71.5,-118.4,-34.9}}, false, 517, 0},
    {2757, 2, "Kam Deepfury", {deDE = "Kam Tiefenzorn", esES = "Kam Furiahonda", esMX = "Kam Furiahonda", frFR = "Kam Furie-du-fond", koKR = "캄 딥퓨리", ptBR = "Kam Fundafúria", ruRU = "Кам Гневливый", zhCN = "卡姆·深怒", zhTW = "卡姆·深怒"}, {{71.9,-142.6,-34.9}}, false, 825, 0},
    {2758, 3, "Hamhock", {koKR = "햄혹", ptBR = "Ramoque", ruRU = "Хрупконог", zhCN = "哈姆霍克", zhTW = "哈姆霍克"}, {{105.8,-105.5,-35.1}}, false, 3250, 0},
    {2759, 4, "Dextren Ward", {koKR = "덱스트렌 워드", ptBR = "Flávio Lúcio", ruRU = "Декстрен Вард", zhCN = "迪克斯特·瓦德", zhTW = "迪克斯特·瓦德"}, {{-134.8,-166.8,-33.9}, {-95.4,-179,-33.9}, {-123.8,-115.4,-33.9}}, false, 2149, 0},
    {2760, 5, "Bazil Thredd", {koKR = "바질 스레드", ptBR = "Basílio Taborda", ruRU = "Базиль Тредд", zhCN = "巴吉尔·特雷德", zhTW = "巴基爾·斯瑞德"}, {{134.4,-92,-33.9}}, false, 1621, 0},
  },
  rares = {
    {1720, "Bruegal Ironknuckle", {}, {{-45.7,-160.1,-34.8}, {-67.1,-116.9,-34.8}, {43.3,-98.9,-34.8}, {42.6,-157.3,-34.8}}, false, 2142},
  },
}
B[36] = {
  bosses = {
    {2741, 1, "Rhahk'Zor", {frFR = "Rhahk’Zor", koKR = "라크조르", ruRU = "Рак'Зор", zhCN = "拉克佐", zhTW = "拉克佐"}, {{453.2,191.7,54.5}}, {440.4,191.9,53.5,446.5,192.6,54.3,453.2,191.7,54.5,445.6,193.2,54.1}, 14403, 0},
    {2742, 2, "Sneed", {koKR = "스니드", ruRU = "Снид", zhCN = "斯尼德", zhTW = "斯尼德"}, {{508.9,309.3,57.3}}, {508.9,309.3,57.3,514.6,310.9,54.4,516.4,300.5,51.4,517.7,294.9,49,525.1,295.6,49.3,525.9,287.8,49.6,524.8,295,49.1,515.9,296,49.5,514.6,310.8,54.4}, 7125, 0},
    {3676, 3, "Miner Johnson", {deDE = "Minenarbeiter Johnson", esES = "Minero Johnson", esMX = "Minero Johnson", frFR = "Mineur Johnson", koKR = "광부 존슨", ptBR = "Minerador João", ruRU = "Шахтер Джонсон", zhCN = "矿工约翰森", zhTW = "礦工強森"}, {{532.1,153.1,49.7}}, false, 556, 4},
    {2743, 4, "Gilnid", {koKR = "길니드", ruRU = "Гилнид", zhCN = "基尔尼格", zhTW = "基爾尼格"}, {{576.7,178,19.3}}, false, 7124, 0},
    {2744, 5, "Captain Greenskin", {deDE = "Kapitän Grünhaut", esES = "Capitán Verdetez", esMX = "Capitán Verdetez", frFR = "Capitaine Vertepeau", koKR = "선장 그린스킨", ptBR = "Capitão Peleverde", ruRU = "Капитан Зеленямс", zhCN = "绿皮船长", zhTW = "綠皮隊長"}, {{832.9,64.1,41.2}}, {831,56.6,41.9,826.1,56.5,41.9,812.3,55.8,42,809.1,50.2,42.5,808.3,63.8,41.2,807.6,79.5,39.8,808.3,92,38.8,814.2,103.6,38,824.1,103,38,831.1,92.6,38.8,835.9,76.6,40.1,836.7,65.5,41.1,832.9,64.1,41.2}, 7113, 0},
    {2745, 6, "Mr. Smite", {deDE = "Handlanger Pein", esES = "Don Mamporro", esMX = "Don Mamporro", frFR = "M. Châtiment", koKR = "미스터 스마이트", ptBR = "Sr. Castiga", ruRU = "Мистер Каюк", zhCN = "重拳先生", zhTW = "重拳先生"}, {{797.3,22.8,20.4}}, false, 2026, 0},
    {2746, 7, "Cookie", {deDE = "Krümel", esES = "Cocinitas", esMX = "Cocinitas", frFR = "Macaron", koKR = "쿠키", ptBR = "Cuca", ruRU = "Пирожок", zhCN = "曲奇", zhTW = "餅乾"}, {{850.1,69.3,16.9}}, {850.1,69.3,16.9,855.5,67,17.1,857.2,59.5,17.4,855.7,50.3,18.3,851.6,35.3,19,842.4,27.4,19.3,832.8,21.1,19.6,829.1,18.8,19.8,833.7,20.7,19.7,843.6,26.8,19.4,850.1,36.8,18.9,857,50.3,18.3,855.6,59.6,17.3,856.5,77.5,16.9,853.8,91.1,17.2,848.8,104,17,842.3,113.2,16.9,832.8,123.8,16.9,822.9,126.5,16.8,832.3,122.7,16.9,843.3,114.2,16.9,847.6,103.3,17,852.5,90.7,17.2,858,78.4,17.4}, 1305, 0},
    {2747, 8, "Edwin VanCleef", {deDE = "Edwin van Cleef", koKR = "에드윈 밴클리프", ruRU = "Эдвин ван Клиф", zhCN = "艾德温·范克里夫", zhTW = "艾德溫‧范克里夫"}, {{819.9,87.4,39.3}}, false, 2029, 0},
  },
  rares = {
  },
}
B[43] = {
  bosses = {
    {585, 1, "Lady Anacondra", {frFR = "Dame Anacondra", koKR = "여군주 아나콘드라", ptBR = "Lady Sucurina", ruRU = "Леди Анакондра", zhCN = "安娜科德拉", zhTW = "安娜科德拉"}, {{-274.7,55.3,-92.8}, {-297.2,-15.3,-87.7}, {-120.1,70.8,-89.7}, {-183.3,-43.2,-88.7}}, false, 4313, 0},
    {586, 2, "Lord Cobrahn", {deDE = "Lord Kobrahn", frFR = "Seigneur Cobrahn", koKR = "군주 코브란", ptBR = "Lorde Cobrahn", ruRU = "Лорд Кобран", zhCN = "考布莱恩", zhTW = "考布萊恩"}, {{-414.4,151.1,-72.6}}, false, 4213, 0},
    {587, 3, "Kresh", {koKR = "크레쉬", ptBR = "Cresh", ruRU = "Криг", zhCN = "克雷什", zhTW = "克雷什"}, {{-319.1,64.4,-106.7}}, {-305.3,44.8,-106.4,-290.8,32.5,-106.4,-273,20.9,-106.4,-247.9,11.3,-106.3,-223.4,8.2,-106.2,-202.1,7.6,-106.2,-181.1,8.9,-106.2,-163.9,11.4,-106.2,-149.4,16.1,-106.2,-128.3,28.4,-106.2,-102.6,46.7,-106.2,-90.7,52.9,-106.2,-83.5,55.1,-106.2,-76.4,58.7,-106.2,-72.3,63,-106.2,-71.6,76,-106.2,-69.3,84.2,-106.2,-65.9,92.3,-106.2,-66.2,100.4,-106.3,-71.9,120.7,-106.4,-71.1,139.2,-106.2,-65.7,150.1,-106.3,-58.2,155.9,-106.4,-32.4,154.7,-106.6,-12.5,154.8,-105.7,-2.8,159,-106.2,6.6,173.1,-106.4,9.4,190.1,-106.2,5.1,169.3,-106.4,-6.1,157,-106,-21.7,153.5,-105.5,-51.3,154.7,-106.4,-65,149.8,-106.3,-71.2,139.1,-106.2,-72.1,120.4,-106.4,-70.1,109.1,-106.4,-66.1,97.6,-106.2,-66.2,88.6,-106.2,-71.6,80.5,-106.2,-72.4,63.4,-106.2,-77.2,56.9,-106.2,-90.3,53,-106.2,-103.7,45.6,-106.2,-127.7,28.8,-106.2,-141.5,19.1,-106.2,-158,12.3,-106.2,-172,9,-106.2,-201.7,7.6,-106.2,-222.9,7.9,-106.2,-247.6,11.2,-106.3,-265.4,16.4,-106.4,-282.5,26.3,-106.4,-301.6,40,-106.4,-309.3,50.4,-106.4,-323.8,72.5,-106.2,-329.2,76.9,-106.2,-335.8,77.1,-106.2,-353.7,72,-106.2,-374.3,70.9,-105.2,-401.3,75.8,-107.9,-417.6,72.2,-107,-427.6,57.6,-106,-416.5,71.9,-107.1,-400.8,76.9,-107.9,-388.5,75.5,-106.4,-368.6,69.7,-105.3,-352.6,72,-106.2,-330.3,77.3,-106.2,-323.8,73.5,-106.2,-318.3,66.2,-106.6}, 5126, 0},
    {588, 4, "Lord Pythas", {frFR = "Seigneur Pythas", koKR = "군주 피타스", ptBR = "Lorde Pítias", ruRU = "Лорд Питонас", zhCN = "皮萨斯", zhTW = "皮薩斯"}, {{241.1,-36.8,-79.5}}, false, 4214, 0},
    {589, 5, "Skum", {koKR = "스컴", ptBR = "Skória", ruRU = "Шкам", zhCN = "斯卡姆", zhTW = "斯卡姆"}, {{310.9,283.6,-69.2}}, false, 4203, 0},
    {590, 6, "Lord Serpentis", {frFR = "Seigneur Serpentis", koKR = "군주 서펜티스", ptBR = "Lorde Serpentis", ruRU = "Лорд Серпентис", zhCN = "瑟芬迪斯", zhTW = "瑟芬迪斯"}, {{25.1,118.8,-28.5}}, false, 4215, 0},
    {591, 7, "Verdan the Everliving", {deDE = "Verdan der Ewiglebende", esES = "Verdan el Eterno", esMX = "Verdan el Eterno", frFR = "Verdan l’Immortel", koKR = "영생의 베르단", ptBR = "Verdan, o Sempre-vivo", ruRU = "Вердан Вечноживущий", zhCN = "永生者沃尔丹", zhTW = "永生的沃爾丹"}, {{-32.3,81.9,-31}}, false, 4256, 0},
    {592, 8, "Mutanus the Devourer", {deDE = "Mutanus der Verschlinger", esES = "Mutanus el Devorador", esMX = "Mutanus el Devorador", frFR = "Mutanus le Dévoreur", koKR = "걸신들린 무타누스", ptBR = "Mutanus, o Devorador", ruRU = "Мутанус Пожиратель", zhCN = "吞噬者穆坦努斯", zhTW = "吞噬者穆坦努斯"}, {{-240,-115.4,-94}}, false, 4088, 0},
  },
  rares = {
    {5912, "Deviate Faerie Dragon", {}, {{48.8,-4,-66}}, false, 1267},
  },
}
B[47] = {
  bosses = {
    {2773, 1, "Roogug", {koKR = "루구그", ptBR = "Rugug", ruRU = "Ругуг", zhCN = "鲁古格", zhTW = "魯古格"}, {{-1581.6,-2143,80.4}}, false, 6110, 0},
    {2774, 2, "Aggem Thorncurse", {deDE = "Aggem Dornfluch", esES = "Aggem Malaespina", esMX = "Aggem Malaespina", frFR = "Aggem Malépine", koKR = "저주의가시 아겜", ptBR = "Aggem Pragacardo", ruRU = "Аггем Терновое Проклятие", zhCN = "阿格姆", zhTW = "阿葛金‧棘咒"}, {{-1463.5,-2082.3,73.2}}, false, 6097, 0},
    {2775, 3, "Death Speaker Jargba", {deDE = "Todessprecher Jargba", esES = "Portavoz de la muerte Jargba", esMX = "Portavoz de la muerte Jargba", frFR = "Nécrorateur Jargba", koKR = "죽음의예언자 잘그바", ptBR = "Morta-voz Jargba", ruRU = "Вестник смерти Джаргба", zhCN = "亡语者贾格巴", zhTW = "亡語者賈格巴"}, {{-1411.2,-2146.4,74}}, false, 4644, 0},
    {2776, 4, "Overlord Ramtusk", {deDE = "Oberanführer Rammhauer", esES = "Señor Supremo Colmicarnero", esMX = "Señor supremo Colmicarnero", frFR = "Seigneur Brusquebroche", koKR = "대군주 램터스크", ptBR = "Lorde Supremo Marretusco", ruRU = "Властитель Злоклык", zhCN = "主宰拉姆塔斯", zhTW = "拉姆塔斯主宰"}, {{-1640,-2203.1,85.9}}, false, 4652, 0},
    {2777, 5, "Agathelos the Raging", {deDE = "Agathelos der Tobende", esES = "Agathelos el Furioso", esMX = "Agathelos el Furioso", frFR = "Agathelos le Déchaîné", koKR = "흉포한 아가테로스", ptBR = "Agathelos, o Furioso", ruRU = "Агателос Свирепый", zhCN = "暴怒的阿迦赛罗斯", zhTW = "暴怒的阿迦賽羅斯"}, {{-1976.4,-1994.4,63.3}}, {-1976.4,-1994.4,63.3,-2002.9,-2017.4,61.7}, 2450, 0},
    {2778, 6, "Charlga Razorflank", {deDE = "Charlga Klingenflanke", esES = "Charlga Filonavaja", esMX = "Charlga Filonavaja", frFR = "Charlga Trancheflanc", koKR = "서슬깃 차를가", ptBR = "Charlga Talhaflanco", ruRU = "Чарлга Остробок", zhCN = "卡尔加·刺肋", zhTW = "卡爾加‧刺肋"}, {{-1864.3,-2190.4,79.1}}, false, 4642, 0},
  },
  rares = {
    {4425, "Blind Hunter", {}, {{-1978.2,-2200.8,56.7}}, false, 4735},
    {4438, "Razorfen Spearhide", {}, {{-1644.8,-2206,85.9}, {-1642.1,-2198.4,86.1}}, false, 6078},
    {4842, "Earthcaller Halmgar", {}, {{-1695.3,-2118.6,80.3}}, false, 6102},
  },
}
B[48] = {
  bosses = {
    {2916, 1, "Ghamoo-ra", {esES = "Ghamoo-Ra", frFR = "Ghamoo-Ra", koKR = "가무라", ruRU = "Гхаму-ра", zhCN = "加摩拉", zhTW = "加摩拉"}, {{-211.8,442.4,-52.6}}, false, 5027, 0},
    {2915, 2, "Lady Sarevess", {frFR = "Dame Sarevess", koKR = "여왕 사레베스", ruRU = "Леди Саревесс", zhCN = "萨利维丝", zhTW = "薩利維絲女士"}, {{-413.8,299.9,-57.1}}, false, 4979, 0},
    {2914, 3, "Geilhast", {deDE = "Gelihast", esMX = "Gelihast", frFR = "Gelihast", koKR = "겔리하스트", ruRU = "Гелихаст", zhCN = "格里哈斯特", zhTW = "格里哈斯特"}, {{-40.9,412.7,-48.1}}, false, 1773, 0},
    {2913, 4, "Lorgus Jett", {koKR = "로구스 제트", ruRU = "Лоргус Джетт", zhCN = "洛古斯·杰特", zhTW = "洛古斯·傑特"}, {{40.3,455.8,-32.3}, {87.1,475.5,-40}, {10.4,622.4,-22.8}, {-4.2,764,-28.8}}, false, 12822, 0},
    {2912, 5, "Old Serra'kis", {deDE = "Alter Serra'kis", esES = "Viejo Serra'kis", esMX = "Viejo Serra'kis", frFR = "Vieux Serra’kis", koKR = "늙은 세라키스", ptBR = "Velho Serra'kis", ruRU = "Старина Серракис", zhCN = "瑟拉吉斯", zhTW = "老瑟拉吉斯"}, {{169.4,746.7,-50.6}}, {169.4,746.7,-50.6,188.3,774.7,-43.2,170.2,791.5,-38.9,157.1,762.8,-46.5}, 1816, 0},
    {2911, 6, "Twilight Lord Kelris", {deDE = "Twilight-Lord Kelris", esES = "Señor Crepuscular Kelris", esMX = "Señor Crepuscular Kelris", frFR = "Seigneur du Crépuscule Kelris", koKR = "황혼의 군주 켈리스", ptBR = "Senhor do Crepúsculo Kelris", ruRU = "Повелитель сумрака Келрис", zhCN = "暮光领主克尔里斯", zhTW = "暮光領主克爾里斯"}, {{155.6,818.8,-25.8}}, false, 4939, 0},
    {2694, 7, "Baron Aquanis", {esES = "Barón Aquanis", esMX = "Barón Aquanis", koKR = "군주 아쿠아니스", ptBR = "Barão Aquanis", ruRU = "Барон Акванис", zhCN = "阿奎尼斯男爵", zhTW = "阿奎尼斯男爵"}, {{63.6,782,-45.1}}, false, 110, 0},
    {2910, 8, "Aku'mai", {frFR = "Aku’mai", koKR = "아쿠마이", ruRU = "Аку'май", zhCN = "阿库麦尔", zhTW = "阿庫麥爾"}, {{453.9,848.4,-33.9}}, {419.5,835.9,-33.9,394.7,833.5,-33.9,419.5,835.9,-33.9,461.4,832.6,-34.1,467.7,850.5,-34,453.9,848.4,-33.9}, 2837, 0},
  },
  rares = {
  },
}
B[70] = {
  bosses = {
    {547, 1, "Revelosh", {koKR = "레벨로쉬", ruRU = "Ревелош", zhCN = "鲁维罗什", zhTW = "魯維羅什"}, {{-161.2,225.6,-44.5}}, false, 5945, 0},
    {548, 2, "The Lost Dwarves", {deDE = "Die verschollenen Zwerge", esES = "Los enanos desaparecidos", esMX = "Los enanos desaparecidos", frFR = "Les nains perdus", koKR = "길 잃은 드워프", ptBR = "Os Anões Perdidos", ruRU = "Потерянные дворфы", zhCN = "失踪的矮人", zhTW = "失蹤的矮人"}, {{-117.2,353,-44.4}}, false, 5710, 0},
    {549, 3, "Ironaya", {esES = "Hierraya", esMX = "Hierraya", koKR = "아이로나야", ptBR = "Ferronaya", ruRU = "Иронайа", zhCN = "艾隆纳亚", zhTW = "艾隆納亞"}, {{-309.6,235.7,-47.6}}, false, 6089, 0},
    {1887, 4, "Obsidian Sentinel", {deDE = "Obsidianschildwache", esES = "Centinela Obsidiano", esMX = "Centinela obsidiana", frFR = "Sentinelle d’obsidienne", koKR = "흑요석 파수꾼", ptBR = "Sentinela de Obsidiana", ruRU = "Обсидиановый часовой", zhCN = "黑曜石哨兵", zhTW = "黑曜石哨兵"}, {{-388,163.8,-36.4}}, false, 5285, 0},
    {551, 5, "Ancient Stone Keeper", {deDE = "Uralter Steinbewahrer", esES = "Vigilante pétreo anciano", esMX = "Vigilante de piedra anciano", frFR = "Ancien gardien en pierre", koKR = "고대 바위 문지기", ptBR = "Antigo Protetor de Pedra", ruRU = "Древний каменный хранитель", zhCN = "古代的石头看守者", zhTW = "古代的石頭看守者"}, {{-221.3,38.4,-48.4}}, false, 10798, 0},
    {552, 6, "Galgann Firehammer", {deDE = "Galgann Feuerhammer", esES = "Galgann Flamartillo", esMX = "Galgann Flamartillo", frFR = "Galgann Martel-de-Feu", koKR = "갈간 파이어해머", ptBR = "Galnann Martelígneo", ruRU = "Галганн Огнемолот", zhCN = "加加恩·火锤", zhTW = "加加恩·火錘"}, {{-414.7,10.4,-46.9}}, false, 6059, 0},
    {553, 7, "Grimlok", {frFR = "Grimelok", koKR = "그림로크", ruRU = "Гримлок", zhCN = "格瑞姆洛克", zhTW = "格瑞姆洛克"}, {{-455.3,-56.7,-41}}, false, 11165, 0},
    {554, 8, "Archaedas", {koKR = "아카에다스", ptBR = "Arkhaedas", ruRU = "Аркедас", zhCN = "阿扎达斯", zhTW = "阿札達斯"}, {{-272.3,-104.3,-51.7}}, false, 5988, 0},
  },
  rares = {
  },
}
B[90] = {
  bosses = {
    {2768, 1, "Grubbis", {koKR = "그루비스", ptBR = "Grúdio", ruRU = "Грязнюк", zhCN = "格鲁比斯", zhTW = "格魯比斯"}, {{138.5,514.9,-152.4}}, false, 6533, 0},
    {2769, 2, "Viscous Fallout", {deDE = "Verflüssigte Ablagerung", esES = "Radiactivo viscoso", esMX = "Radiactivo viscoso", frFR = "Retombée visqueuse", koKR = "방사성 폐기물", ptBR = "Precipitação Radioativa Viscosa", ruRU = "Липкая муть", zhCN = "粘性辐射尘", zhTW = "粘性輻射塵"}, {{-48.5,471.4,-208}}, {-40.5,440,-208.5,-48.2,403.4,-208.9,-63.6,393.5,-209.7,-75.9,406.7,-211,-82.6,421.5,-210,-100.2,428.8,-209.6,-109.5,409.1,-210.5,-112.1,393.3,-209.8,-95.3,380.8,-210.6,-112.4,372.1,-209.2,-137.8,372.7,-208.8,-139.5,396.7,-210.4,-137.8,372.7,-208.8,-139.5,396.7,-210.4,-137.8,372.7,-208.8,-112.4,372.1,-209.2,-95.3,380.8,-210.6,-112.1,393.3,-209.8,-109.5,409.1,-210.5,-100.2,428.8,-209.6,-82.6,421.5,-210,-75.9,406.7,-211,-63.6,393.5,-209.7,-48.2,403.4,-208.9,-40.5,440,-208.5,-47.9,471.3,-208.1}, 5497, 0},
    {2770, 3, "Electrocutioner 6000", {deDE = "Elektrokutor 6000", esES = "Electrocutor 6000", esMX = "Electrocutor 6000", frFR = "Électrocuteur 6000", koKR = "기계화 문지기 6000", ptBR = "Eletrocutor 6000", ruRU = "\"Электрошокер-6000\"", zhCN = "电刑器6000型", zhTW = "電刑器6000型"}, {{-500.9,549.4,-216.8}}, false, 6915, 0},
    {2771, 4, "Crowd Pummeler 9-60", {deDE = "Meuteverprügler 9-60", esES = "Golpeamasa 9-60", esMX = "Golpeamasa 9-60", frFR = "Disperseur de foule 9-60", koKR = "고철 압축기 9-60", ptBR = "Espanca-gente 9-60", ruRU = "\"Толпогон 9-60\"", zhCN = "群体打击者9-60", zhTW = "群體打擊者9-60"}, {{-360.7,889.1,-272.5}}, false, 6774, 0},
    {2772, 5, "Mekgineer Thermaplugg", {deDE = "Robogenieur Thermaplugg", esES = "Mekigeniero Termochufe", esMX = "Mekigeniero Termochufe", frFR = "Mekgénieur Thermojoncteur", koKR = "기계박사 텔마플러그", ptBR = "Mecangenheiro Termaplugue", ruRU = "Анжинер Термоштепсель", zhCN = "机械师瑟玛普拉格", zhTW = "機電師瑟瑪普拉格"}, {{-670.2,531.3,-325.2}}, false, 6980, 0},
    {2935, 6, "Mechanical Menagerie", {deDE = "Mechanische Menagerie", esES = "Animalario mecánico", esMX = "Sala de fieras mecánicas", frFR = "Ménagerie mécanique", koKR = "기계 동물원", ptBR = "Viveiro Mecânico", ruRU = "Механический зверинец", zhCN = "机械博览馆", zhTW = "機械展示廳"}, {}, false, 0, 2},
  },
  rares = {
    {6228, "Dark Iron Ambassador", {}, {{-686.1,670.9,-326.8}}, {-691.2,690.7,-318.1,-694.5,705,-318.1,-687.8,716.4,-318.1,-673.1,720.5,-318.1,-652.8,726,-309.1,-624.6,733,-300.1,-596.7,740,-291.2,-581.7,743.5,-291.1,-570.4,736.8,-291.1,-566.4,722.6,-291.1,-561,701.5,-282.1,-559.5,694,-282.1,-561,701.5,-282.1,-566.4,722.6,-291.1,-570.4,736.8,-291.1,-581.7,743.5,-291.1,-596.7,740,-291.2,-624.4,733.1,-300.1,-652.8,726,-309.1,-673.1,720.5,-318.1,-687.8,716.4,-318.1,-694.5,705,-318.1,-691.2,690.7,-318.1,-685.4,669.5,-327.1}, 6669},
  },
}
B[109] = {
  bosses = {
    {492, 1, "Avatar of Hakkar", {deDE = "Avatar von Hakkar", esES = "Avatar de Hakkar", esMX = "Avatar de Hakkar", frFR = "Avatar d’Hakkar", koKR = "학카르의 화신", ptBR = "Avatar de Hakkar", ruRU = "Аватара Хаккара", zhCN = "哈卡的化身", zhTW = "哈卡的化身"}, {{-94.7,420.8,-174.2}}, false, 8053, 0},
    {2952, 2, "Atal'alarion", {frFR = "Atal’alarion", koKR = "아탈알라리온", ruRU = "Атал'аларион", zhCN = "阿塔拉利恩", zhTW = "阿塔拉利恩"}, {}, false, 7873, 2},
    {488, 3, "Jammal'an the Prophet", {deDE = "Jammal'an der Prophet", esES = "Jammal'an el Profeta", esMX = "Jammal'an el Profeta", frFR = "Jammal’an le Prophète", koKR = "예언자 잠말란", ptBR = "Jammal'an, o Profeta", ruRU = "Джаммал'ан Пророк", zhCN = "预言者迦玛兰", zhTW = "預言者迦瑪蘭"}, {{85.7,426.7,-88.1}}, false, 6708, 0},
    {486, 4, "Dreamscythe", {deDE = "Traumsense", esES = "Guadañasueños", esMX = "Segasueños", frFR = "Fauche-rêve", koKR = "드림사이드", ptBR = "Darquimeros", ruRU = "Жнец Снов", zhCN = "德姆塞卡尔", zhTW = "德姆塞卡爾"}, {{-69,422.6,-57.8}}, false, 7553, 0},
    {2953, 5, "Festering Rotslime", {deDE = "Schwärender Faulschleim", esES = "Baba putrefacta purulenta", esMX = "Putrilimo purulento", frFR = "Pourriture gélatineuse purulente", koKR = "곪아가는 부식수액", ptBR = "Podridão Supurante", ruRU = "Гнойная гнилослизь", zhCN = "腐溃烂泥", zhTW = "潰爛腐泥"}, {}, false, 119351, 2},
    {487, 6, "Weaver", {deDE = "Wirker", esES = "Sastrón", esMX = "Sastrón", frFR = "Tisserand", koKR = "위버", ptBR = "Tecelão", ruRU = "Ткачик", zhCN = "德拉维沃尔", zhTW = "德拉維沃爾"}, {{-117.5,428.5,-58.2}}, false, 6375, 0},
    {2954, 7, "Atal'ai Defenders", {deDE = "Verteidiger der Atal'ai", esES = "Defensores Atal'ai", esMX = "Defensores de Atal'ai", frFR = "Défenseurs atal’ai", koKR = "아탈라이 파수병", ptBR = "Defensores Atal'ai", ruRU = "Защитники Атал'ай", zhCN = "阿塔莱防御者", zhTW = "阿塔萊防衛者"}, {}, false, 6698, 2},
    {3584, 8, "Shade of Eranikus", {deDE = "Eranikus' Schemen", esES = "Sombra de Eranikus", esMX = "Sombra de Eranikus", frFR = "Ombre d’Eranikus", koKR = "에라니쿠스의 사령", ptBR = "Vulto de Erânicos", ruRU = "Тень Эраникуса", zhCN = "伊兰尼库斯的阴影", zhTW = "伊蘭尼庫斯之影"}, {{34,660,-90.8}}, false, 7806, 0},
    {3585, 9, "Hazzas", {koKR = "하자스", ruRU = "Хаззас", zhCN = "哈扎斯", zhTW = "哈札斯"}, {{-131.6,649.7,-90.8}}, {-131.6,649.7,-90.8,-131.5,665.8,-90.8,-107.9,673.3,-90.8,-84,673.4,-90.8,-60.2,665.7,-90.8,-60,649.8,-90.8,-84,641.7,-90.8,-107.9,641.7,-90.8}, 9584, 0},
    {3586, 10, "Morphaz", {koKR = "몰파즈", ruRU = "Морфаз", zhCN = "摩弗拉斯", zhTW = "摩弗拉斯"}, {{-122.1,646.5,-90.8}}, {-131.6,649.7,-90.8,-131.5,665.8,-90.8,-107.9,673.3,-90.8,-84,673.4,-90.8,-60.2,665.7,-90.8,-60,649.8,-90.8,-84,641.7,-90.8,-107.9,641.7,-90.8}, 7975, 0},
  },
  rares = {
  },
  portraits = {[2952] = 7873, [2953] = 119351, [2954] = 6698},
}
B[129] = {
  bosses = {
    {2780, 1, "Tuten'kash", {frFR = "Tuten’kash", koKR = "투텐카쉬", ptBR = "Tutan'kash", ruRU = "Тутен'каш", zhCN = "图特卡什", zhTW = "圖特卡什"}, {{-857,-2552.4,51.5}}, false, 7845, 0},
    {2781, 2, "Plaguemaw the Rotting", {deDE = "Plaguemaw der Faulende", esES = "Faucepeste el Podrido", esMX = "Faucepeste el Podrido", frFR = "Pestegueule le Pourrissant", koKR = "썩어가는 역병아귀", ptBR = "Pragorja, o Podre", ruRU = "Чумобрюх Гнилой", zhCN = "腐烂的普雷莫尔", zhTW = "腐爛的普雷莫爾"}, {}, false, 6124, 2},
    {2782, 3, "Mordresh Fire Eye", {deDE = "Mordresh Feuerauge", esES = "Mordresh Ojo de Fuego", esMX = "Mordresh Ojo de Fuego", frFR = "Mordresh Œil-de-Feu", koKR = "불꽃눈 모드레쉬", ptBR = "Mordresh Olho-de-Fogo", ruRU = "Мордреш Огненный Глаз", zhCN = "火眼莫德雷斯", zhTW = "火眼莫德雷斯"}, {{-671.4,-2466.6,63.5}}, false, 8055, 0},
    {2783, 4, "Ragglesnout", {deDE = "Struppmähne", esES = "Morrandrajos", esMX = "Morrandrajos", frFR = "Groinfendu", koKR = "너덜주둥이", ptBR = "Trombarrão", ruRU = "Круглорыл", zhCN = "拉戈斯诺特", zhTW = "拉戈斯諾特"}, {{-904.5,-2364.8,28.8}}, false, 11382, 0},
    {2784, 5, "Glutton", {deDE = "Nimmersatt", esES = "Glotón", esMX = "Glotón", frFR = "Glouton", koKR = "게걸먹보", ptBR = "Glutão", ruRU = "Обжора", zhCN = "暴食者", zhTW = "暴食者"}, {{-1006.8,-2468.7,23.8}}, {-1006.8,-2468.7,23.8,-1034.4,-2446.7,24.5,-1043.1,-2419.9,25,-1042.5,-2374.9,25.2,-1007.4,-2337.2,25.8,-977,-2324,26.4,-1007.4,-2337.2,25.8,-1042.5,-2374.9,25.2,-1043.1,-2419.9,25,-1034.4,-2446.7,24.5}, 7864, 0},
    {2785, 6, "Amnennar the Coldbringer", {deDE = "Amnennar der Kältebringer", esES = "Amnennar el Gélido", esMX = "Amnennar el Gélido", frFR = "Amnennar le Porte-Froid", koKR = "혹한의 암네나르", ptBR = "Amnennar, o Frigífero", ruRU = "Амненнар Хладовей", zhCN = "寒冰之王亚门纳尔", zhTW = "『寒冰使者』亞門納爾"}, {{-960.9,-2403.4,55.1}}, false, 7971, 0},
  },
  rares = {
  },
  portraits = {[2781] = 6124},
}
B[189] = {
  bosses = {
    {444, 1, "Interrogator Vishas", {deDE = "Befrager Vishas", esES = "Interrogador Vishas", esMX = "Interrogador Vishas", frFR = "Interrogateur Vislar", koKR = "심문관 비샤스", ptBR = "Interrogador Vishas", ruRU = "Дознаватель Вишас", zhCN = "审讯员韦沙斯", zhTW = "審訊員韋沙斯"}, {{-1124.4,-1786.5,7.6}}, false, 2044, 0},
    {2779, 2, "Bloodmage Thalnos", {deDE = "Blutmagier Thalnos", esES = "Mago sangriento Thalnos", esMX = "Mago sangriento Thalnos", frFR = "Mage de sang Thalnos", koKR = "혈법사 탈노스", ptBR = "Mago Sangrento Thalnos", ruRU = "Волшебник крови Талнос", zhCN = "血法师萨尔诺斯", zhTW = "血法師薩爾諾斯"}, {{-1416.7,-1820.3,-7.9}}, false, 11396, 0},
    {446, 3, "Houndmaster Loksey", {deDE = "Hundemeister Loksey", esES = "Domador de jaurías Loksey", esMX = "Maestro de canes Loksey", frFR = "Maître-chien Loksey", koKR = "사냥개조련사 록시", ptBR = "Mestre de Matilha Lobato", ruRU = "Псарь Локси", zhCN = "驯犬者洛克希", zhTW = "馴犬者洛克希"}, {{260.9,-119.9,18.6}}, false, 2040, 0},
    {447, 4, "Arcanist Doan", {deDE = "Arkanist Doan", esES = "Arcanista Doan", esMX = "Arcanista Doan", frFR = "Arcaniste Doan", koKR = "신비술사 도안", ptBR = "Arcanista Doan", ruRU = "Чародей Доан", zhCN = "奥法师杜安", zhTW = "秘法師杜安"}, {{428.7,-148.3,18.5}}, {428.7,-148.3,18.5,413.5,-142.1,18.5,428.7,-148.3,18.5,442.8,-147.2,18.5}, 5266, 0},
    {448, 5, "Herod", {frFR = "Hérode", koKR = "헤로드", ptBR = "Herodes", ruRU = "Ирод", zhCN = "赫洛德", zhTW = "赫洛德"}, {{431.6,-1965.1,6.3}}, false, 2041, 0},
    {449, 6, "High Inquisitor Fairbanks", {deDE = "Hochinquisitor Schönufer", esES = "Alto inquisidor Ribalimpia", esMX = "Alto inquisidor Ribalimpia", frFR = "Grand inquisiteur Fairbanks", koKR = "종교재판관 페어뱅크스", ptBR = "Alto-inquisidor Fairbanks", ruRU = "Верховный инквизитор Фэйрбанкс", zhCN = "大检察官法尔班克斯", zhTW = "高等審判官法爾班克斯"}, {{-1354.3,-1158.9,30.4}}, false, 2605, 0},
    {450, 7, "High Inquisitor Whitemane", {deDE = "Hochinquisitorin Weißsträhne", esES = "Alta inquisidora Melenablanca", esMX = "Alta inquisidora Melenablanca", frFR = "Grande inquisitrice Blanchetête", koKR = "종교재판관 화이트메인", ptBR = "Alta-inquisidora Cristalba", ruRU = "Верховный инквизитор Вайтмейн", zhCN = "大检察官怀特迈恩", zhTW = "高等審判官懷特邁恩"}, {{-1399.1,-1202.1,29.1}}, false, 2043, 0},
  },
  rares = {
    {6488, "Fallen Champion / Ironspine / Azshir the Sleepless", {}, {{-1309.9,-1749.6,18.5}, {-1314.6,-1837.6,19.1}, {-1340.4,-1848.6,18.6}, {-1347.8,-1755.7,19.5}, {-1405.7,-1744.5,21.7}, {-1418.1,-1812.3,8.5}}, false, 5230},
  },
}
B[209] = {
  bosses = {
    {593, 1, "Hydromancer Velratha", {deDE = "Wasserbeschwörerin Velratha", esES = "Hidromántica Velratha", esMX = "Hidromántica Velratha", frFR = "Hydromancienne Velratha", koKR = "유체술사 벨라타", ptBR = "Hidromante Velratha", ruRU = "Гидромантка Велрата", zhCN = "水占师维蕾萨", zhTW = "水占師維蕾薩"}, {{-1225.1,-1680.5,9}}, {-1225.1,-1680.5,9,-1205.1,-1660.3,9,-1229.2,-1681.2,9,-1201.2,-1707,9.1,-1177.7,-1680.1,9,-1200.3,-1707.2,9.3,-1214,-1692.9,9}, 6685, 0},
    {594, 2, "Gahz'rilla", {frFR = "Gahz’rilla", koKR = "가즈릴라", ruRU = "Газ'рилла", zhCN = "加兹瑞拉", zhTW = "加茲瑞拉"}, {{-1190.6,-1667.5,-2.8}}, false, 7271, 0},
    {595, 3, "Antu'sul", {frFR = "Antu’sul", koKR = "안투술", ruRU = "Анту'сул", zhCN = "安图苏尔", zhTW = "安圖蘇爾"}, {{-670.4,-1815.8,15}}, false, 7353, 0},
    {596, 4, "Theka the Martyr", {deDE = "Theka der Märtyrer", esES = "Theka el Mártir", esMX = "Theka el Mártir", frFR = "Theka le Martyr", koKR = "순교자 데카", ptBR = "Theka, o Mártir", ruRU = "Тека Мученик", zhCN = "殉教者塞卡", zhTW = "殉教者塞卡"}, {{-859,-1778.5,9}}, {-844.7,-1799.1,9,-849.2,-1815.5,9,-874.3,-1825.9,9,-889.9,-1815.6,9,-894.5,-1796.3,9,-880.4,-1785.4,9,-859,-1778.5,9}, 6696, 0},
    {597, 5, "Witch Doctor Zum'rah", {deDE = "Hexendoktor Zum'rah", esES = "Médico brujo Zum'rah", esMX = "Médico brujo Zum'rah", frFR = "Féticheur Zum’rah", koKR = "의술사 줌라", ptBR = "Mandingueiro Zum'rah", ruRU = "Знахарь Зум'рах", zhCN = "巫医祖穆拉恩", zhTW = "巫醫祖穆拉恩"}, {{-1016.1,-1912.2,11.6}}, false, 6434, 0},
    {598, 6, "Nekrum Gutchewer", {deDE = "Nekrum der Ausweider", esES = "Nekrum Cometripas", esMX = "Nekrum Cometripas", frFR = "Nekrum Mâchentrailles", koKR = "네크룸 거트츄어", ptBR = "Nekrum Cometripas", ruRU = "Некрум Кишкожуй", zhCN = "耐克鲁姆", zhTW = "耐克魯姆"}, {{-1201.5,-1882.3,9}}, false, 6690, 0},
    {599, 7, "Shadowpriest Sezz'ziz", {deDE = "Schattenpriester Sezz'ziz", esES = "Sacerdote oscuro Sezz'ziz", esMX = "Sacerdote oscuro Sezz'ziz", frFR = "Prêtre des ombres Sezz’ziz", koKR = "어둠의사제 세즈지즈", ptBR = "Sacerdote Sombrio Diz'ieh", ruRU = "Жрец Тьмы Шезз'зиз", zhCN = "暗影祭司塞瑟斯", zhTW = "暗影祭司塞瑟斯"}, {{-1201.7,-1884,9}}, false, 6441, 0},
    {600, 8, "Chief Ukorz Sandscalp", {deDE = "Häuptling Ukorz Sandskalp", esES = "Jefe Ukorz Cabellarena", esMX = "Jefe Ukorz Cabellarena", frFR = "Chef Ukorz Scalpessable", koKR = "족장 우코르즈 샌드스칼프", ptBR = "Chefe Ukorz Escalpareia", ruRU = "Вождь Укорз Песчаный Череп", zhCN = "乌克兹·沙顶", zhTW = "烏克茲·沙頂"}, {{-1018.3,-1726.7,55}}, false, 6439, 0},
  },
  rares = {
    {10080, "Sandarr Dunereaver", {}, {{-984.9,-1518.6,9.1}, {-900.5,-1661.5,8.9}}, {-966.3,-1534.3,9.3,-978.9,-1551.1,9.8,-992.6,-1558.8,9.4,-999.1,-1548,9,-994.4,-1551.9,9,-997,-1559.4,9,-1008.6,-1561.9,9,-1013.4,-1554.3,9,-1007.8,-1546,9,-1021.3,-1549.3,9,-1027.2,-1539,9.6,-1010.7,-1519.6,10.5}, 9291},
    {10081, "Dustwraith", {}, {{-1186.8,-1627.5,8.9}, {-943.1,-1812.8,9}, {-1195.9,-1912.2,9}, {-1013.3,-1912.3,11.5}}, false, 9292},
    {10082, "Zerillis", {}, {{-881.4,-1707.9,12}}, {-893,-1707.1,9,-899.4,-1707.2,9,-907.8,-1705.7,9,-911.8,-1702.2,9.1,-915.6,-1695.9,10.8,-917.7,-1690.2,11.8,-920.2,-1683,10.4,-923.5,-1674.1,10,-926.9,-1668.8,9.7,-929.7,-1661.1,9,-926.2,-1655.1,9,-919.4,-1652.6,9,-910.5,-1651.3,9,-904.8,-1647.6,9,-900.5,-1644.6,9.3,-893.3,-1643.3,9,-888.4,-1646.7,9,-885.5,-1652.9,9,-885.2,-1660.7,9.6,-886.1,-1666.7,10.8,-886.5,-1673.7,9.3,-881.3,-1681.5,9,-877.6,-1685.5,9,-874.3,-1691,9,-875.3,-1697.9,9,-884.6,-1701,9,-888.7,-1700.3,9,-894,-1697.7,9,-900,-1695.5,9,-905.2,-1691.5,9,-907.5,-1685.5,9,-912.3,-1676.9,9,-915.1,-1673,9,-918.3,-1663.2,9,-913,-1657.9,9,-905.3,-1655,9,-899.7,-1655.5,9,-895,-1659.6,9,-892.4,-1666.2,9,-893.2,-1671.2,9,-896.8,-1677.6,9,-897.2,-1682.1,9,-895,-1686.9,9,-891.9,-1691.2,9,-886.5,-1698.9,9}, 9293},
  },
}
B[229] = {
  bosses = {
    {267, 1, "Highlord Omokk", {deDE = "Hochlord Omokk", esES = "Alto Señor Omokk", esMX = "Alto señor Omokk", frFR = "Généralissime Omokk", koKR = "대군주 오모크", ptBR = "Grão-lorde Omokk", ruRU = "Вождь Омокк", zhCN = "欧莫克大王", zhTW = "歐莫克大王"}, {{300.7,22.8,31.8}}, false, 11565, 0},
    {268, 2, "Shadow Hunter Vosh'gajin", {deDE = "Schattenjägerin Vosh'gajin", esES = "Cazador de las Sombras Vosh'gajin", esMX = "Cazadora de las Sombras Vosh'gajin", frFR = "Chasseresse des ombres Vosh’gajin", koKR = "어둠사냥꾼 보쉬가진", ptBR = "Caçador Sombrio Vosh'gajin", ruRU = "Темная охотница Вос'гаджин", zhCN = "暗影猎手沃什加斯", zhTW = "暗影獵手沃許加斯"}, {{482.2,121.2,24.7}}, false, 9732, 0},
    {269, 3, "War Master Voone", {deDE = "Kriegsmeister Voone", esES = "Maestro de guerra Voone", esMX = "Maestro de guerra Voone", frFR = "Maître de guerre Voone", koKR = "대장군 부네", ptBR = "Senhor da Guerra Voone", ruRU = "Воевода Вун", zhCN = "指挥官沃恩", zhTW = "指揮官沃恩"}, {{458.6,10,-18.6}}, false, 9733, 0},
    {270, 4, "Mother Smolderweb", {deDE = "Mutter Glimmernetz", esES = "Madre Telabrasada", esMX = "Madre Telabrasada", frFR = "Matriarche Couveuse", koKR = "여왕 불그물거미", ptBR = "Mãe Queimateia", ruRU = "Мать Дымная Паутина", zhCN = "烟网蛛后", zhTW = "煙網蛛后"}, {{565.9,135.5,10.2}}, false, 9929, 0},
    {271, 5, "Urok Doomhowl", {deDE = "Urok Schreckensbote", esES = "Urok Aullapocalipsis", esMX = "Urok Aullasino", frFR = "Urok Hurleruine", koKR = "우로크 둠하울", ptBR = "Urok Uivo-da-ruína", ruRU = "Аррок Смертный Вопль", zhCN = "乌洛克", zhTW = "烏洛克"}, {{391.9,24,48.6}}, false, 11583, 0},
    {272, 6, "Quartermaster Zigris", {deDE = "Rüstmeister Zigris", esES = "Intendente Zigris", esMX = "Intendente Zigris", frFR = "Intendant Zigris", koKR = "병참장교 지그리스", ptBR = "Intendente Zigris", ruRU = "Интендант Зигрис", zhCN = "军需官兹格雷斯", zhTW = "軍需官茲格雷斯"}, {{475.6,191.1,87.4}}, {475.9,197.8,87.4,479.1,204.1,87.4,475.3,199.8,87.4,468.8,198.3,87.4,463.5,199.7,87.4,460.1,202.3,87.4,475.6,191.1,87.4}, 9738, 0},
    {274, 7, "Halycon", {koKR = "할리콘", ruRU = "Халикон", zhCN = "哈雷肯", zhTW = "哈雷肯"}, {{338.1,193.9,64.5}}, false, 9567, 0},
    {273, 8, "Gizrul the Slavener", {deDE = "Gizrul der Geifernde", esES = "Gizrul el esclavista", esMX = "Gizrul el Esclavista", frFR = "Gizrul l’esclavagiste", koKR = "흉포한 기즈룰", ptBR = "Gizrul, o Subjugador", ruRU = "Гизрул Поработитель", zhCN = "奴役者基兹鲁尔", zhTW = "奴役者基茲盧爾"}, {{415,167.5,76.1}}, false, 9564, 0},
    {275, 9, "Overlord Wyrmthalak", {deDE = "Oberanführer Wyrmthalak", esES = "Señor supremo Vermiothalak", esMX = "Señor supremo Vermiothalak", frFR = "Seigneur Wyrmthalak", koKR = "대군주 웜타라크", ptBR = "Lorde Supremo Wyrmthalak", ruRU = "Властитель Змейталак", zhCN = "维姆萨拉克", zhTW = "維姆薩拉克主宰"}, {{486.2,22.6,90.8}}, false, 8711, 0},
    {3062, 10, "Pyroguard Emberseer", {deDE = "Feuerwache Glutseher", esES = "Piroguardián brasadivino", esMX = "Piroguardia Brasadivino", frFR = "Pyrogarde Prophète ardent", koKR = "불의수호자 엠버시어", ptBR = "Piroguarda Mirabrasa", ruRU = "Пиростраж Углевзор", zhCN = "烈焰卫士艾博希尔", zhTW = "烈焰衛士艾博希爾"}, {{258.1,-144.6,96.5}}, false, 2172, 0},
    {3063, 11, "Warchief Rend Blackhand", {deDE = "Kriegshäuptling Rend Blackhand", esES = "Jefe de Guerra Rend Puño Negro", esMX = "Jefe de Guerra Rend Puño Negro", frFR = "Chef de guerre Rend Main-noire", koKR = "대족장 렌드 블랙핸드", ptBR = "Chefe Guerreiro Laceral Mão Negra", ruRU = "Вождь Ренд Чернорук", zhCN = "大酋长雷德·黑手", zhTW = "大酋長雷德·黑手"}, {{473,-273,124.4}}, false, 9778, 1},
    {3068, 12, "The Beast", {deDE = "Die Bestie", esES = "La Bestia", esMX = "La Bestia", frFR = "La Bête", koKR = "괴수", ptBR = "A Fera", ruRU = "Зверь", zhCN = "比斯巨兽", zhTW = "比斯巨獸"}, {{554.1,-87.4,111.1}}, false, 10193, 0},
    {3069, 13, "General Drakkisath", {frFR = "Général Drakkisath", koKR = "사령관 드라키사스", ruRU = "Генерал Драккисат", zhCN = "达基萨斯将军", zhTW = "達基薩斯將軍"}, {{286,-36.5,111}}, false, 10115, 0},
    {3070, 14, "Lord Valthalak", {frFR = "Seigneur Valthalak", koKR = "군주 발타라크", ptBR = "Lorde Valthalak", ruRU = "Лорд Вальтхалак", zhCN = "瓦塔拉克公爵", zhTW = "瓦薩拉克領主"}, {{536,-44.7,110.9}}, false, 14308, 0},
    {3761, 15, "Mor Grayhoof", {esES = "Mor Pezuña Gris", esMX = "Mor Pezuña Gris", frFR = "Mor Sabot-Gris", koKR = "모르 그레이후프", ptBR = "Mor Casco Gris", ruRU = "Мор Серое Копыто", zhCN = "莫尔·灰蹄", zhTW = "莫爾‧灰蹄"}, {{454.4,16.8,-18.6}, {454.4,16.8,-18.6}}, false, 15997, 0},
  },
  rares = {
    {9217, "Spirestone Lord Magus", {}, {{320.8,58.9,44.1}}, false, 11578},
    {9218, "Spirestone Battle Lord", {}, {{306.9,52.4,43.3}}, false, 11576},
    {9219, "Spirestone Butcher", {}, {{387.1,37,31.8}}, {387.1,37,31.8,478.7,36.5,30}, 11574},
    {9596, "Bannok Grimaxe", {}, {{405.2,74.7,-18.9}, {428.6,26.7,-18.9}}, false, 9668},
    {9718, "Ghok Bashguud", {}, {{298.1,50.3,70.9}, {339.8,94.9,71}}, false, 11809},
    {10376, "Crystal Fang", {}, {{469,138.3,13.9}}, false, 9755},
    {10509, "Jed Runewatcher", {}, {{257.9,-144.6,110.9}}, {262.7,-142.2,110.9,273,-139.3,110.9,292.4,-139.1,111,304.6,-138.4,111,318.2,-140.2,111,328.3,-141.6,111,339.2,-145.9,111,343.4,-152,111,340.6,-156.7,111,330.1,-161.3,110.9,321.4,-164.3,110.9,307.9,-164.1,110.9,295.3,-161.9,110.9,286.8,-161.5,110.9,276.2,-161.6,110.9,260.5,-162.6,110.9,251.1,-160.9,110.9,254.2,-153.3,110.8,256.9,-147.9,110.8,258.1,-144.4,110.9}, 9686},
  },
}
B[230] = {
  bosses = {
    {227, 1, "High Interrogator Gerstahn", {deDE = "Verhörmeisterin Gerstahn", esES = "Alta interrogadora Gerstahn", esMX = "Alta interrogadora Gerstahn", frFR = "Grande interrogatrice Gerstahn", koKR = "대심문관 게르스탄", ptBR = "Suprema Interrogadora Gerstahn", ruRU = "Верховный дознаватель Герштан", zhCN = "审讯官格斯塔恩", zhTW = "審訊官格斯塔恩"}, {{146.3,-310.6,-70.3}}, false, 8761, 0},
    {228, 2, "Lord Roccor", {frFR = "Seigneur Roccor", koKR = "불의군주 록코르", ptBR = "Lorde Pétror", ruRU = "Лорд Роккор", zhCN = "洛考尔", zhTW = "洛考爾"}, {{172.4,-654.6,-73.6}}, {180.7,-658,-74.7,196.5,-659,-76.6,216.1,-657.7,-80.3,245.6,-640.1,-83.6,267.4,-615.5,-83.6,274.5,-601,-83.1,274,-579,-80.1,263.6,-556.1,-73.3,274,-579,-80.1,274.5,-601,-83.1,267.4,-615.5,-83.6,245.6,-640,-83.6,216.1,-657.7,-80.3,196.5,-659,-76.6,180.7,-658,-74.7,164.6,-651.8,-72.6}, 5781, 0},
    {229, 3, "Houndmaster Grebmar", {deDE = "Hundemeister Grebmar", esES = "Domador de jaurías Grebmar", esMX = "Maestro de canes Grebmar", frFR = "Maître-chien Grebmar", koKR = "사냥개조련사 그렙마르", ptBR = "Mestre de Matilha Grebmar", ruRU = "Псарь Гребмар", zhCN = "驯犬者格雷布玛尔", zhTW = "馴犬者格雷布瑪爾"}, {{174.8,-607.7,-84.5}}, false, 9212, 0},
    {230, 4, "Ring of Law", {deDE = "Ring des Gesetzes", esES = "Círculo de la Ley", esMX = "Círculo de la Ley", frFR = "Cercle de la loi", koKR = "법의 심판장", ptBR = "Círculo da Lei", ruRU = "Зал Правосудия", zhCN = "秩序竞技场", zhTW = "秩序競技場"}, {{190,-634,-13}}, false, 9329, 1},
    {3758, 5, "Theldren", {koKR = "텔드렌", ruRU = "Телдрен", zhCN = "塞尔德林", zhTW = "瑟爾倫"}, {}, false, 15981, 2},
    {231, 6, "Pyromancer Loregrain", {deDE = "Pyromant Weisenkorn", esES = "Piromántico Cultugrano", esMX = "Piromántico Fruto del Saber", frFR = "Pyromancien Blé-du-savoir", koKR = "화염술사 로어그레인", ptBR = "Piromante Sábia Semente", ruRU = "Пиромант Зерно Мудрости", zhCN = "控火师罗格雷恩", zhTW = "控火師羅格雷恩"}, {{243.9,-530.2,-43}}, false, 8762, 0},
    {232, 7, "Lord Incendius", {frFR = "Seigneur Incendius", koKR = "불의군주 인센디우스", ptBR = "Lorde Incendius", ruRU = "Лорд Опалитель", zhCN = "伊森迪奥斯", zhTW = "伊森迪奧斯"}, {{267.1,-893.5,-71.9}}, {267,-888.8,-71.9,273.3,-886.4,-71.9,280,-888.9,-71.9,283.1,-895.1,-71.9,276.3,-904,-71.9,268.2,-902.5,-71.9,264.7,-893,-71.9}, 1204, 0},
    {233, 8, "Warder Stilgiss", {deDE = "Wärter Stilgiss", esES = "Guarda Stilgiss", esMX = "Depositario Stilgiss", frFR = "Gardien Stilgiss", koKR = "문지기 스틸기스", ptBR = "Carcereiro Stilgiss", ruRU = "Тюремщик Стилгисс", zhCN = "典狱官斯迪尔基斯", zhTW = "典獄官斯迪爾基斯"}, {{342.3,-823.4,-50.1}}, false, 9089, 0},
    {234, 9, "Fineous Darkvire", {deDE = "Fineous Dunkelader", esES = "Finoso Virunegro", esMX = "Finoso Virunegro", frFR = "Fineous Sombrevire", koKR = "파이너스 다크바이어", ptBR = "Fineous Forçanegra", ruRU = "Финий Темнострой", zhCN = "弗诺斯·达克维尔", zhTW = "弗諾斯·達克維爾"}, {{340.9,-960,-71.5}}, {354.2,-975.1,-69.1,363.9,-984.4,-65.9,372.8,-984.4,-66.4,381.2,-976.5,-63.9,395.4,-962.9,-60.8,408.6,-950.4,-57.1,417.3,-941.7,-55,413.3,-931.4,-55.4,404,-923.4,-51.1,394.2,-914.5,-49.4,403.5,-905.6,-48.7,392.9,-912.7,-49.3,398,-918.4,-49.6,407.3,-926.4,-52.6,418.4,-930,-55.4,424.8,-930.2,-55.9,433.7,-927.6,-56.5,427.9,-936.1,-56.1,426.6,-939.6,-55.8,426.7,-944.4,-55,428.1,-946.3,-54.6,418.1,-943.8,-54.9,410.4,-947,-56,403.4,-955.1,-59.5,396.6,-961.7,-60.8,389.1,-968.3,-60.8,379.6,-978,-64.6,370.8,-986.5,-66.6,355.6,-974,-69.2,349.5,-967.6,-71.4,343.7,-963.3,-71.7}, 8704, 0},
    {235, 10, "Bael'Gar", {frFR = "Bael’Gar", koKR = "밸가르", ptBR = "Bael'gar", ruRU = "Бейл'Гор", zhCN = "贝尔加", zhTW = "貝爾加"}, {{-184.5,-702.4,-72}}, false, 12162, 0},
    {236, 11, "General Angerforge", {deDE = "General Zornesschmied", esES = "General Forjira", esMX = "General Forjainquina", frFR = "Général Forgehargne", koKR = "사령관 앵거포지", ptBR = "General Forjaversa", ruRU = "Генерал Кузня Гнева", zhCN = "安格弗将军", zhTW = "安格弗將軍"}, {{-21.4,-652.4,-60}}, false, 8756, 0},
    {237, 12, "Golem Lord Argelmach", {deDE = "Golemlord Argelmach", esES = "Señor gólem Argelmach", esMX = "Señor Gólem Argelmach", frFR = "Seigneur golem Argelmach", koKR = "골렘 군주 아젤마크", ptBR = "Lorde Golem Argelmach", ruRU = "Повелитель големов Аргелмах", zhCN = "傀儡统帅阿格曼奇", zhTW = "傀儡統帥阿格曼奇"}, {{-16.3,-846.8,-53.6}}, false, 8759, 0},
    {238, 13, "Hurley Blackbreath", {deDE = "Hurley Pestatem", esES = "Hurley Negrálito", esMX = "Hurley Negrálito", frFR = "Hurley Soufflenoir", koKR = "헐레이 블랙브레스", ptBR = "Hurley Bafonegro", ruRU = "Харли Чернопых", zhCN = "霍尔雷·黑须", zhTW = "霍爾雷·黑鬚"}, {{178,-862,-49.8}}, false, 8658, 1},
    {239, 14, "Phalanx", {esES = "Falange", esMX = "Falange", frFR = "Phalange", koKR = "팔란스", ptBR = "Falange", ruRU = "Фаланг", zhCN = "法拉克斯", zhTW = "法拉克斯"}, {{230.1,-847.8,-43.6}}, false, 8177, 0},
    {240, 15, "Ribbly Screwspigot", {deDE = "Ribbly Schraubstutz", esES = "Ribbly Llavenrosca", esMX = "Ribbly Llavenrosca", frFR = "Ribbly Fermevanne", koKR = "리블리 스크류스피곳", ptBR = "Ribas Parafuseta", ruRU = "Риббли Крутипроб", zhCN = "雷布里·斯库比格特", zhTW = "雷布里·斯庫比格特"}, {{167.7,-878.5,-49.7}}, false, 8667, 0},
    {241, 16, "Plugger Spazzring", {deDE = "Stöpsel Zapfring", esES = "Plugger Aropatoso", esMX = "Plugger Aropatoso", frFR = "Lanfiche Brouillecircuit", koKR = "플러거 스파즈링", ptBR = "Birra Guardachave", ruRU = "Штоппор Наливалс", zhCN = "普拉格", zhTW = "普拉格"}, {{177.9,-888.5,-43}}, false, 8652, 0},
    {2791, 17, "The Vault", {deDE = "Das Gewölbe", esES = "Las Arcas", esMX = "Las Arcas", frFR = "Le Coffre", koKR = "아이언포지 은행", ptBR = "A Caixa-forte", ruRU = "Свод", zhCN = "银行", zhTW = "銀行"}, {{322,-840,-49.1}}, false, 8655, 1},
    {242, 18, "Ambassador Flamelash", {deDE = "Botschafter Flammenschlag", esES = "Embajador Latifuego", esMX = "Embajador Latifuego", frFR = "Ambassadeur Cinglefouet", koKR = "사자 화염채찍", ptBR = "Embaixador Fogaçoite", ruRU = "Посол Огнехлыст", zhCN = "弗莱拉斯大使", zhTW = "弗萊拉斯大使"}, {{239,-1009.8,-61.3}}, false, 8329, 0},
    {243, 19, "The Seven", {deDE = "Die Sieben", esES = "Los Siete", esMX = "Los siete", frFR = "Les Sept", koKR = "일곱 현자", ptBR = "Os Sete", ruRU = "Семеро", zhCN = "黑铁七贤", zhTW = "七賢"}, {{246.1,-1226.7,-85.6}}, false, 8686, 0},
    {244, 20, "Magmus", {koKR = "마그무스", ruRU = "Магмус", zhCN = "玛格姆斯", zhTW = "瑪格姆斯"}, {{659.3,-1380.7,-92}}, false, 12162, 0},
    {2789, 21, "Princess Moira Bronzebeard", {deDE = "Prinzessin Moira Bronzebeard", esES = "Princesa Moira Barbabronce", esMX = "Princesa Moira Barbabronce", frFR = "Princesse Moira Barbe-de-Bronze", koKR = "공주 모이라 브론즈비어드", ptBR = "Princesa Moira Barbabronze", ruRU = "Принцесса Мойра Бронзобород", zhCN = "铁炉堡公主茉艾拉·铜须", zhTW = "茉艾拉·銅鬚公主"}, {{831.5,-1384.6,-87.6}}, false, 8705, 0},
    {2790, 22, "Emperor Dagran Thaurissan", {deDE = "Imperator Dagran Thaurissan", esES = "Emperador Dagran Thaurissan", esMX = "Emperador Dagran Thaurissan", frFR = "Empereur Dagran Thaurissan", koKR = "제왕 다그란 타우릿산", ptBR = "Imperador Dagran Thaurissan", ruRU = "Император Дагран Тауриссан", zhCN = "达格兰·索瑞森大帝", zhTW = "達格蘭‧索瑞森大帝"}, {{831.6,-1380.2,-87.6}}, false, 8807, 0},
  },
  rares = {
    {8923, "Panzor the Invincible", {}, {{187.8,-1173.8,-65.5}}, {195.7,-1165.7,-65.5,205.9,-1150.4,-65.5,202.2,-1132,-65.5,184.8,-1112.2,-65.3,169,-1098.5,-65.3,152.8,-1097.1,-65.3,138.4,-1113.7,-74.4,134.7,-1145.1,-74.4,138.7,-1165.5,-74.4,160.5,-1190.1,-74.4,179.5,-1206.8,-74.3,160.5,-1190.1,-74.4,138.7,-1165.5,-74.4,134.7,-1145.1,-74.4,138.4,-1113.7,-74.4,152.8,-1097.1,-65.3,169,-1098.5,-65.3,184.8,-1112.2,-65.3,202.2,-1132,-65.5,205.9,-1150.4,-65.5,195.7,-1165.7,-65.5,186.4,-1175.7,-65.4}, 8270},
    {9042, "Verek", {}, {{340.4,-821.7,-50.1}}, false, 9019},
  },
  portraits = {[3758] = 15981},
}
B[249] = {
  bosses = {
    {1084, 1, "Onyxia", {koKR = "오닉시아", ruRU = "Ониксия", zhCN = "奥妮克希亚", zhTW = "奧妮克希亞"}, {{217.2,4.9,-86.7}}, false, 8570, 0},
  },
  rares = {
  },
}
B[289] = {
  bosses = {
    {2805, 1, "Kirtonos", {koKR = "키르토노스", ruRU = "Киртонос", zhCN = "基尔图诺斯", zhTW = "基爾圖諾斯"}, {{-93.6,-325.1,101.6}}, false, 7534, 0},
    {2804, 2, "Jandice Barov", {koKR = "잔다이스 바로브", ptBR = "Janice Barov", ruRU = "Джандис Барова", zhCN = "詹迪斯·巴罗夫", zhTW = "詹迪斯·巴羅夫"}, {{-73.6,-268.2,95.9}}, false, 11073, 0},
    {2811, 3, "Rattlegore", {deDE = "Blutrippe", esES = "Traquesangre", esMX = "Traquesangre", frFR = "Cliquettripes", koKR = "들창어금니", ptBR = "Ossorrange", ruRU = "Громоклин", zhCN = "血骨傀儡", zhTW = "血骨傀儡"}, {{-171.7,-137.1,96}}, false, 12073, 0},
    {2809, 4, "Marduk Blackpool", {deDE = "Marduk Schwarzborn", esES = "Marduk Pozonegro", esMX = "Marduk Pozonegro", frFR = "Marduk Noirétang", koKR = "마르두크 블랙풀", ptBR = "Marduque Lagonero", ruRU = "Мардук Блэкпул", zhCN = "马杜克·布莱克波尔", zhTW = "馬杜克·布萊克波爾"}, {{-116.2,-150.4,104.7}}, false, 10248, 0},
    {2813, 5, "Vectus", {koKR = "벡투스", ruRU = "Вектус", zhCN = "维克图斯", zhTW = "維克圖斯"}, {{-99.1,-143.5,104.7}}, false, 2606, 0},
    {3055, 6, "Kormok", {koKR = "코르모크", ruRU = "Кормок", zhCN = "库尔莫克", zhTW = "科爾莫克"}, {{-141.2,24.9,84}}, false, 16020, 0},
    {2810, 7, "Ras Frostwhisperer", {deDE = "Ras Frostraunen", esES = "Ras Murmuhielo", esMX = "Ras Murmuhielo", frFR = "Ras Murmegivre", koKR = "라스 프로스트위스퍼", ptBR = "Ras Friomúrmuro", ruRU = "Рас Ледяной Шепот", zhCN = "莱斯·霜语", zhTW = "萊斯‧霜語"}, {{-141.3,25.1,83.9}}, false, 7919, 0},
    {2803, 8, "Instructor Malicia", {deDE = "Instrukteurin Malicia", esES = "Instructora Malicia", esMX = "Instructora Malicia", frFR = "Instructrice Malicia", koKR = "조교 말리시아", ptBR = "Instrutora Malícia", ruRU = "Инструктор Коварнесса", zhCN = "讲师玛丽希亚", zhTW = "講師瑪麗希亞"}, {{2,-86.7,85.3}}, false, 11069, 0},
    {2802, 9, "Doctor Theolen Krastinov", {deDE = "Doktor Theolen Krastinov", frFR = "Docteur Theolen Krastinov", koKR = "학자 테올렌 크라스티노브", ptBR = "Doutor Theolen Krastinov", ruRU = "Доктор Теолен Крастинов", zhCN = "瑟尔林·卡斯迪诺夫教授", zhTW = "瑟爾林·卡斯迪諾夫教授"}, {{95.4,-182.2,85.3}}, false, 10901, 0},
    {2808, 10, "Lorekeeper Polkelt", {deDE = "Hüter des Wissens Polkelt", esES = "Tradicionalista Polkelt", esMX = "Tradicionalista Polkelt", frFR = "Gardien du savoir Polkelt", koKR = "현자 폴켈트", ptBR = "Erudito Pulquério", ruRU = "Хранитель знаний Полкелт", zhCN = "博学者普克尔特", zhTW = "博學者普克爾特"}, {{-1.3,-274.9,85.3}}, false, 11492, 0},
    {2812, 11, "The Ravenian", {deDE = "Der Ravenier", esES = "El Devorador", esMX = "El Devorador", frFR = "Le Voracien", koKR = "라베니안", ptBR = "O Corvino", ruRU = "Равениан", zhCN = "拉文尼亚", zhTW = "拉文尼亞"}, {{1.7,-103.3,75.2}}, false, 10433, 0},
    {2807, 12, "Lord Alexei Barov", {frFR = "Seigneur Alexei Barov", koKR = "군주 알렉세이 바로브", ptBR = "Lorde Alexei Barov", ruRU = "Лорд Алексей Баров", zhCN = "阿雷克斯·巴罗夫", zhTW = "阿萊克斯·巴羅夫領主"}, {{91,-178.7,70.9}}, false, 11072, 0},
    {2806, 13, "Lady Illucia Barov", {frFR = "Dame Illucia Barov", koKR = "여군주 일루시아 바로브", ptBR = "Lady Ilúcia Barov", ruRU = "Леди Иллюсия Барова", zhCN = "伊露希亚·巴罗夫", zhTW = "伊露希亞·巴羅夫女士"}, {{-0.9,-266,75.3}}, false, 11835, 0},
    {2801, 14, "Darkmaster Gandling", {deDE = "Dunkelmeister Gandling", esES = "Maestro oscuro Gandling", esMX = "Maestro oscuro Gandling", frFR = "Sombre Maître Gandling", koKR = "암흑스승 간들링", ptBR = "Umbromestre Gandling", ruRU = "Темный магистр Гандлинг", zhCN = "黑暗院长加丁", zhTW = "黑暗院長加丁"}, {{0,-182,75.5}}, false, 11070, 1},
  },
  rares = {
  },
}
B[309] = {
  bosses = {
    {785, 1, "High Priestess Jeklik", {deDE = "Hohepriesterin Jeklik", esES = "Suma Sacerdotisa Jeklik", esMX = "Suma sacerdotisa Jeklik", frFR = "Grande prêtresse Jeklik", koKR = "대여사제 제클릭", ptBR = "Alta-sacerdotisa Jeklik", ruRU = "Верховная жрица Джеклик", zhCN = "高阶祭司耶克里克", zhTW = "高階祭司耶克里克"}, {{1380.1,12291.9,144.9}}, false, 15219, 0},
    {784, 2, "High Priest Venoxis", {deDE = "Hohepriester Venoxis", esES = "Sumo Sacerdote Venoxis", esMX = "Sumo sacerdote Venoxis", frFR = "Grand prêtre Venoxis", koKR = "대사제 베녹시스", ptBR = "Sumo Sacerdote Venoxis", ruRU = "Верховный жрец Веноксис", zhCN = "高阶祭司温诺希斯", zhTW = "高階祭司溫諾希斯"}, {{1707.9,12029.8,39.4}}, false, 15217, 0},
    {786, 3, "High Priestess Mar'li", {deDE = "Hohepriesterin Mar'li", esES = "Suma Sacerdotisa Mar'li", esMX = "Suma sacerdotisa Mar'li", frFR = "Grande prêtresse Mar'li", koKR = "대여사제 말리", ptBR = "Alta-sacerdotisa Mar'li", ruRU = "Верховная жрица Мар'ли", zhCN = "高阶祭司玛尔里", zhTW = "高階祭司瑪俐"}, {{1577.1,12326.5,133.6}}, false, 15220, 0},
    {787, 4, "Bloodlord Mandokir", {deDE = "Blutfürst Mandokir", esES = "Señor sangriento Mandokir", esMX = "Señor sangriento Mandokir", frFR = "Seigneur sanglant Mandokir", koKR = "혈군주 만도키르", ptBR = "Sangrelorde Mandokir", ruRU = "Мандокир Повелитель Крови", zhCN = "血领主曼多基尔", zhTW = "血領主曼多基爾"}, {{1927.2,12167.8,153.7}}, false, 11288, 0},
    {788, 5, "Edge of Madness", {deDE = "Rand des Wahnsinns", esES = "Extremo de la Locura", esMX = "Cabo de la Locura", frFR = "Frontière de la folie", koKR = "광란의 경계", ptBR = "Beira da Loucura", ruRU = "Грань Безумия", zhCN = "疯狂之缘", zhTW = "瘋狂之緣"}, {{1889.8,11887.1,63.5}}, false, 15267, 0},
    {789, 6, "High Priest Thekal", {deDE = "Hohepriester Thekal", esES = "Sumo Sacerdote Thekal", esMX = "Sumo sacerdote Thekal", frFR = "Grand prêtre Thekal", koKR = "대사제 데칼", ptBR = "Sumo Sacerdote Thekal", ruRU = "Верховный жрец Текал", zhCN = "高阶祭司塞卡尔", zhTW = "高階祭司塞卡爾"}, {{1998.9,11700.8,62.4}}, false, 15216, 0},
    {790, 7, "Gahz'ranka", {koKR = "가즈란카", ruRU = "Газ'ранка", zhCN = "加兹兰卡", zhTW = "加茲蘭卡"}, {{1781.5,11685.9,12.6}}, false, 15288, 0},
    {791, 8, "High Priestess Arlokk", {deDE = "Hohepriesterin Arlokk", esES = "Suma Sacerdotisa Arlokk", esMX = "Suma sacerdotisa Arlokk", frFR = "Grande prêtresse Arlokk", koKR = "대여사제 알로크", ptBR = "Alta-sacerdotisa Arlokk", ruRU = "Верховная жрица Арлокк", zhCN = "高阶祭司娅尔罗", zhTW = "高階祭司阿洛克"}, {{1627.7,11540.7,41.3}}, false, 15218, 0},
    {792, 9, "Jin'do the Hexxer", {deDE = "Jin'do der Verhexer", esES = "Jin'do el Malhechor", esMX = "Jin'do el Aojador", frFR = "Jin'do le Maléficieur", koKR = "주술사 진도", ptBR = "Jin'do, o Bagateiro", ruRU = "Джин'до Проклинатель", zhCN = "妖术师金度", zhTW = "妖術師金度"}, {{1275.5,11515.8,79.7}}, false, 11311, 0},
    {793, 10, "Hakkar", {koKR = "학카르", ruRU = "Хаккар", zhCN = "哈卡", zhTW = "哈卡"}, {{1649.3,11787.4,54.1}}, false, 15295, 0},
  },
  rares = {
  },
}
B[329] = {
  bosses = {
    {473, 1, "Hearthsinger Forresten", {deDE = "Herdsinger Forresten", esES = "Escupezones Foreste", esMX = "Cantachimeneas Forresten", frFR = "Chanteloge Forrestin", koKR = "하스싱어 포레스턴", ptBR = "Cantalar Forresten", ruRU = "Певчий Форрестен", zhCN = "弗雷斯特恩", zhTW = "弗雷斯特恩"}, {{3509.9,-3595.8,137.5}, {3512.4,-3680.3,136.2}, {3363.2,-3692.9,130.8}, {3334.1,-3683.8,125.3}}, false, 10482, 4},
    {474, 2, "Timmy the Cruel", {deDE = "Timmy der Grausame", esES = "Timmy el Cruel", esMX = "Timmy el Cruel", frFR = "Timmy le Cruel", koKR = "잔혹한 티미", ptBR = "Tico, o Cruel", ruRU = "Тимми Беспощадный", zhCN = "残忍的提米", zhTW = "悲慘的提米"}, {}, false, 571, 2},
    {476, 3, "Malor the Zealous", {deDE = "Malor der Eifrige", esES = "Malor el Entusiasta", esMX = "Malor el Fanático", frFR = "Malor le Zélé", koKR = "광신자 말로", ptBR = "Malor, o Zeloso", ruRU = "Малор Ревностный", zhCN = "狂热的玛洛尔", zhTW = "狂熱的瑪洛爾"}, {{3126.8,-3621.1,135.7}}, false, 10458, 0},
    {475, 4, "Cannon Master Willey", {deDE = "Kanonenmeister Willey", esES = "Cañonero Jefe Willey", esMX = "Maestro cañonero Willey", frFR = "Maître canonnier Willey", koKR = "포병대장 윌리", ptBR = "Mestre de Canhões Gualter", ruRU = "Мастер-канонир Вилли", zhCN = "炮手威利", zhTW = "砲手威利"}, {{2937.3,-3573.6,125.1}}, false, 10674, 0},
    {477, 5, "Archivist Galford", {deDE = "Archivar Galford", esES = "Archivista Galford", esMX = "Archivista Galford", frFR = "Archiviste Galford", koKR = "기록관 갈포드", ptBR = "Arquivista Galford", ruRU = "Архивариус Галфорд", zhCN = "档案管理员加尔福特", zhTW = "檔案管理員加爾福特"}, {{3103.4,-3456,136.5}}, false, 10544, 0},
    {478, 6, "Balnazzar", {koKR = "발나자르", ruRU = "Балназзар", zhCN = "巴纳扎尔", zhTW = "巴納札爾"}, {{3044.5,-3415.8,136.8}}, false, 10691, 0},
    {472, 7, "The Unforgiven", {deDE = "Der Unverziehene", esES = "El imperdonable", esMX = "El Imperdonable", frFR = "Le Condamné", koKR = "용서받지 못한 자", ptBR = "O Imperdoável", ruRU = "Непрощенный", zhCN = "不可宽恕者", zhTW = "不可寬恕者"}, {{3426.7,-3718.5,131.8}}, false, 10771, 0},
    {479, 8, "Baroness Anastari", {esES = "Baronesa Anastari", esMX = "Baronesa Anastari", frFR = "Baronne Anastari", koKR = "남작부인 아나스타리", ptBR = "Baronesa Anastari", ruRU = "Баронесса Анастари", zhCN = "安娜丝塔丽男爵夫人", zhTW = "安娜絲塔麗男爵夫人"}, {{3715.8,-3855.3,148.2}}, false, 10698, 0},
    {480, 9, "Nerub'enkan", {frFR = "Nerub’enkan", koKR = "네룹엔칸", ruRU = "Неруб'энкан", zhCN = "奈鲁布恩坎", zhTW = "奈幽布恩坎"}, {{3528.8,-3855,144.3}}, false, 9793, 0},
    {481, 10, "Maleki the Pallid", {deDE = "Maleki der Leichenblasse", esES = "Maleki el Pálido", esMX = "Maleki el Pálido", frFR = "Maleki le Blafard", koKR = "냉혈한 말레키", ptBR = "Malaki, o Pálido", ruRU = "Малекай Бледный", zhCN = "苍白的玛勒基", zhTW = "蒼白的瑪勒基"}, {{3647.8,-4035.8,135.7}}, false, 10546, 0},
    {482, 11, "Magistrate Barthilas", {deDE = "Magistrat Barthilas", esES = "Magistrado Barthilas", esMX = "Magistrado Barthilas", frFR = "Magistrat Barthilas", koKR = "집정관 발실라스", ptBR = "Magistrado Barthilas", ruRU = "Мировой судья Бартилас", zhCN = "巴瑟拉斯镇长", zhTW = "巴瑟拉斯鎮長"}, {{3619.1,-3663.2,138}}, false, 10433, 0},
    {483, 12, "Ramstein the Gorger", {deDE = "Ramstein der Verschlinger", esES = "Ramstein el Empachador", esMX = "Ramstein el Empachador", frFR = "Ramstein Grandgosier", koKR = "먹보 람스타인", ptBR = "Ramstein, o Devorador", ruRU = "Рамштайн Ненасытный", zhCN = "吞咽者拉姆斯登", zhTW = "吞嚥者拉姆斯登"}, {{3384,-4040,166.6}}, false, 12818, 1},
    {484, 13, "Baron Rivendare", {esES = "Barón Osahendido", esMX = "Barón Osahendido", frFR = "Baron Vaillefendre", koKR = "남작 리븐데어", ptBR = "Barão Rivendare", ruRU = "Барон Ривендер", zhCN = "瑞文戴尔男爵", zhTW = "瑞文戴爾男爵"}, {{3336.3,-4035.8,115.1}}, false, 10729, 0},
    {2795, 14, "Black Guard Swordsmith", {deDE = "Schwertschmied der schwarzen Wache", esES = "Armero Guardia Negra", esMX = "Armero Guardia Negra", frFR = "Fabricant d’épées de la Garde noire", koKR = "검은호위대 검제작자", ptBR = "Cuteleiro da Guarda Negra", ruRU = "Оружейник Черной Стражи", zhCN = "黑衣守卫铸剑师", zhTW = "黑衣守衛劍類鍛造師"}, {{3706.2,-3820.7,143.5}}, false, 775, 0},
    {2796, 15, "Crimson Hammersmith", {deDE = "Purpurroter Hammerschmied", esES = "Forjamartillos Carmesí", esMX = "Forjador de martillos carmesí", frFR = "Forgeur de marteaux cramoisi", koKR = "진홍십자군 대장장이", ptBR = "Forjador de Martelos Carmesim", ruRU = "Молотобоец из Багрового легиона", zhCN = "红衣铸锤师", zhTW = "紅衣鑄錘師"}, {{3003.7,-3571.2,125}}, false, 10637, 0},
    {2797, 16, "Ezra Grimm", {koKR = "에즈라 그림", ptBR = "Ezra Carranca", ruRU = "Эзра Гримм", zhCN = "艾兹拉·格里姆", zhTW = "艾茲拉‧格里姆"}, {}, false, 10475, 2},
    {2798, 17, "Postmaster Malown", {deDE = "Postmeister Malown", esES = "Jefe de correos Gassol", esMX = "Jefe de correos Gassol", frFR = "Postier Malown", koKR = "우체국장 말로운", ptBR = "Chefe do Correio Malown", ruRU = "Почтальон Мэлоун", zhCN = "邮差马龙", zhTW = "郵政局長瑪羅恩"}, {}, false, 10669, 2},
    {2799, 18, "Skul", {frFR = "Krân", koKR = "스컬", ptBR = "Kranio", ruRU = "Череп", zhCN = "斯库尔", zhTW = "斯庫爾"}, {{3486.8,-3603.6,135.9}, {3318.1,-3481.7,130.7}}, false, 2606, 4},
    {2800, 19, "Stonespine", {deDE = "Steinbuckel", esES = "Pidrespina", esMX = "Pidrespina", frFR = "Échine-de-pierre", koKR = "뾰족바위", ptBR = "Petrespáduas", ruRU = "Каменный Гребень", zhCN = "石脊", zhTW = "石脊"}, {{3615,-3841.9,145.1}}, {3615,-3841.9,145.1,3623.7,-3833.6,145.4,3644.6,-3812.1,146.6,3623.7,-3833.6,145.4,3615.2,-3841.7,145.1,3602.3,-3849.2,143.6,3578.3,-3863.6,141.4,3543.3,-3877,137.9,3522.9,-3872,138.4,3543.3,-3877,138,3578.3,-3863.6,141.4,3602.1,-3849.3,143.6,3615,-3841.9,145.1}, 7856, 4},
    {3760, 20, "Jarien and Sothos", {deDE = "Jarien und Sothos", esES = "Jarien y Sothos", esMX = "Jarien y Sothos", frFR = "Jarien et Sothos", koKR = "자리엔과 소도스", ptBR = "Jil e Soeiro", ruRU = "Джариен и Сотос", zhCN = "亚雷恩和索托斯", zhTW = "賈林和索索斯"}, {}, false, 0, 2},
  },
  rares = {
  },
  portraits = {[474] = 571, [2797] = 10475, [2798] = 10669},
}
B[349] = {
  bosses = {
    {422, 1, "Noxxion", {frFR = "Noxcion", koKR = "녹시온", ptBR = "Tóxxico", ruRU = "Ноксион", zhCN = "诺克赛恩", zhTW = "諾克賽恩"}, {{191.3,-1130.4,-80}}, false, 11172, 0},
    {423, 2, "Razorlash", {deDE = "Schlingwurzler", esES = "Latisable", esMX = "Latisable", frFR = "Tranchefouet", koKR = "칼날채찍", ptBR = "Azorrague", ruRU = "Бритвохлест", zhCN = "锐刺鞭笞者", zhTW = "銳刺鞭笞者"}, {{10.2,-978.9,-62.5}}, false, 12389, 0},
    {427, 3, "Tinkerer Gizlock", {deDE = "Tüftler Gizlock", esES = "Manitas Gizlock", esMX = "Manitas Gizlock", frFR = "Bricoleur Kadenaz", koKR = "땜장이 기즐록", ptBR = "Engenhoqueiro Bugitranca", ruRU = "Ремонтник Гизлок", zhCN = "工匠吉兹洛克", zhTW = "技工吉茲洛克"}, {{313.7,-134.9,-173.6}}, false, 7125, 0},
    {424, 4, "Lord Vyletongue", {deDE = "Lord Schlangenzunge", esES = "Lord Lenguavil", esMX = "Lord Lenguavil", frFR = "Seigneur Vylelangue", koKR = "군주 바일텅", ptBR = "Lorde Torpelíngua", ruRU = "Лорд Злоязыкий", zhCN = "维利塔恩", zhTW = "維利塔恩領主"}, {{219.6,-748.9,-47.7}}, false, 12334, 0},
    {425, 5, "Celebras the Cursed", {deDE = "Celebras der Verfluchte", esES = "Celebras el Maldito", esMX = "Celebras el Maldito", frFR = "Celebras le Maudit", koKR = "저주받은 셀레브라스", ptBR = "Celebras, o Amaldiçoado", ruRU = "Келебрас Проклятый", zhCN = "被诅咒的塞雷布拉斯", zhTW = "被詛咒的塞雷布拉斯"}, {{-78,-726.1,-86.6}}, false, 12350, 0},
    {426, 6, "Landslide", {deDE = "Erdrutsch", esES = "Derrumblo", esMX = "Derrumblo", frFR = "Glissement de terrain", koKR = "산사태", ptBR = "Soterrador", ruRU = "Обвал", zhCN = "兰斯利德", zhTW = "蘭斯利德"}, {{185.5,-356.7,-59.8}}, false, 12293, 0},
    {428, 7, "Rotgrip", {deDE = "Faulschnapper", esES = "Escamapodrida", esMX = "Escamapodrida", frFR = "Grippe-charogne", koKR = "썩은아귀", ptBR = "Putrigarra", ruRU = "Гнилопасть", zhCN = "洛特格里普", zhTW = "洛特格里普"}, {{66,-42.1,-199.6}}, {66,-42.1,-199.6,141.9,-38.1,-203.2,232.8,-6.9,-207,287.1,-22.3,-204.1,232.8,-6.9,-207,141.9,-38.1,-203.2}, 13589, 0},
    {429, 8, "Princess Theradras", {deDE = "Prinzessin Theradras", esES = "Princesa Theradras", esMX = "Princesa Theradras", frFR = "Princesse Theradras", koKR = "공주 테라드라스", ptBR = "Princesa Theradras", ruRU = "Принцесса Терадрас", zhCN = "瑟莱德丝公主", zhTW = "瑟萊德絲公主"}, {{-83.2,-27.9,-124.5}}, {-83.2,-27.9,-124.5,-49.6,-54.4,-124.1,-34.7,-29.1,-125.8,-56.5,-5.6,-124.6}, 12292, 0},
  },
  rares = {
    {12237, "Meshlok the Harvester", {}, {{92.4,-632.1,-57.5}}, {92.4,-632.1,-57.5,89.2,-642.9,-57.5,88.5,-654.2,-57.5,91.8,-666.7,-57.5,93.9,-675.5,-57.5,89.8,-690.8,-57.5,84.8,-702.8,-57.5,83.8,-715.2,-57.1,84,-708.5,-57.3,86.6,-699.4,-57.5,93.5,-681.8,-57.5,93,-674.9,-57.5,90.6,-665.5,-57.5,87.7,-652.9,-57.5,92,-634.2,-57.5}, 9014},
  },
}
B[389] = {
  bosses = {
    {2732, 1, "Oggleflint", {deDE = "Flintauge", esES = "Ogglesílex", esMX = "Ogglesílex", frFR = "Lorgnesilex", koKR = "오글플린트", ptBR = "Pederneiro", ruRU = "Огглфлинт", zhCN = "奥格弗林特", zhTW = "奧格弗林特"}, {{-38.7,147.5,-38.8}}, false, 11611, 0},
    {2733, 2, "Taragaman the Hungerer", {deDE = "Taragaman der Hungerleider", esES = "Taragaman el Hambriento", esMX = "Taragaman el Hambriento", frFR = "Taragaman l’Affameur", koKR = "욕망의 타라가만", ptBR = "Taragaman, o Famélico", ruRU = "Тарагаман Ненасытный", zhCN = "饥饿者塔拉加曼", zhTW = "『飢餓者』塔拉加曼"}, {{-150.1,244.7,-18.7}}, false, 7970, 0},
    {2734, 3, "Jergosh the Invoker", {deDE = "Jergosh der Herbeirufer", esES = "Jergosh el Convocador", esMX = "Jergosh el Convocador", frFR = "Jergosh l’Invocateur", koKR = "기원사 제로쉬", ptBR = "Jergosh, o Invocador", ruRU = "Жергош Призыватель Духов", zhCN = "祈求者耶戈什", zhTW = "『塑能師』耶戈什"}, {{-209.2,376.8,-21.8}}, false, 11429, 0},
    {2735, 4, "Bazzalan", {koKR = "바잘란", ruRU = "Баззалан", zhCN = "巴扎兰", zhTW = "巴札蘭"}, {{-146,384.9,7.8}}, false, 2007, 0},
  },
  rares = {
  },
}
B[409] = {
  bosses = {
    {663, 1, "Lucifron", {koKR = "루시프론", ptBR = "Lúcifron", ruRU = "Люцифрон", zhCN = "鲁西弗隆", zhTW = "魯西弗隆"}, {{955.4,-1000.2,-179.6}}, {955.4,-1000.2,-179.6,958.1,-1007.8,-180.2,978.6,-1014.5,-181.2,986.3,-1037,-181.5,990.8,-1053.2,-182.7,1006.8,-1070.4,-185.5}, 13031, 0},
    {664, 2, "Magmadar", {koKR = "마그마다르", ruRU = "Магмадар", zhCN = "玛格曼达", zhTW = "瑪格曼達"}, {{1020.5,-1144.6,-185.7}}, false, 10193, 0},
    {665, 3, "Gehennas", {koKR = "게헨나스", ptBR = "Geena", ruRU = "Гееннас", zhCN = "基赫纳斯", zhTW = "基赫納斯"}, {{545.9,-898.1,-203.4}}, false, 13030, 0},
    {666, 4, "Garr", {koKR = "가르", ruRU = "Гарр", zhCN = "加尔", zhTW = "加爾"}, {{498,-679.8,-213.7}}, false, 12110, 0},
    {667, 5, "Shazzrah", {koKR = "샤즈라", ruRU = "Шаззрах", zhCN = "沙斯拉尔", zhTW = "沙斯拉爾"}, {{799.8,-583.5,-205.4}}, {799.3,-582.6,-205.4,801.7,-589,-205.3,807.1,-590.3,-205.2,811.9,-588.1,-205.2,813,-583.2,-205,810.6,-578.5,-205.5,805.5,-575.9,-205.7,800,-577.3,-205.7}, 13032, 0},
    {668, 6, "Baron Geddon", {esES = "Barón Geddon", esMX = "Barón Geddon", koKR = "남작 게돈", ptBR = "Barão Geddon", ruRU = "Барон Геддон", zhCN = "迦顿男爵", zhTW = "迦頓男爵"}, {{981.7,-747.5,-178.4}}, {953.2,-740,-185.8,910.9,-716.3,-193.2,887.8,-701.4,-199.5,847.8,-675.8,-208.3,830.6,-639.1,-208.4,828,-611.1,-207.4,811.5,-591.2,-205.4,787.7,-608.8,-207.5,778,-643.6,-208.7,786.4,-664.3,-209,816.7,-661.7,-208.7,847.1,-678.6,-208.3,878.1,-699.6,-201.5,907.5,-718.3,-193.3,949.4,-740.4,-186.3,966.6,-746.6,-181.6,981.7,-747.5,-178.4}, 12129, 0},
    {669, 7, "Sulfuron Harbinger", {deDE = "Sulfuronherold", esES = "Sulfuron Presagista", esMX = "Presagista de Sulfuron", frFR = "Messager de Sulfuron", koKR = "설퍼론 사자", ptBR = "Emissário de Sulfuron", ruRU = "Предвестник Сульфурон", zhCN = "萨弗隆先驱者", zhTW = "薩弗隆先驅者"}, {{1179.1,-601.1,-195.9}}, false, 13030, 0},
    {670, 8, "Golemagg the Incinerator", {deDE = "Golemagg der Verbrenner", esES = "Golemagg el Incinerador", esMX = "Golemagg el Incinerador", frFR = "Golemagg l'Incinérateur", koKR = "초열의 골레마그", ptBR = "Golemagg, o Incinerador", ruRU = "Големагг Испепелитель", zhCN = "焚化者古雷曼格", zhTW = "焚化者古雷曼格"}, {{998.3,-793.2,-206.8}}, false, 11986, 0},
    {671, 9, "Majordomo Executus", {deDE = "Majordomus Executus", esES = "Mayordomo Executus", esMX = "Mayordomo Executus", frFR = "Chambellan Executus", koKR = "청지기 이그젝큐투스", ptBR = "Senescal Executus", ruRU = "Мажордом Экзекутус", zhCN = "管理者埃克索图斯", zhTW = "管理者埃克索圖斯"}, {}, false, 12029, 2},
    {672, 10, "Ragnaros", {koKR = "라그나로스", ruRU = "Рагнарос", zhCN = "拉格纳罗斯", zhTW = "拉格納羅斯"}, {{838,-780,-230.9}}, false, 11121, 1},
    {3018, 11, "The Molten Core", {deDE = "Der Geschmolzene Kern", esES = "Núcleo de Magma", esMX = "El Núcleo de Magma", frFR = "Le Cœur du Magma", koKR = "화산 심장부", ptBR = "O Núcleo Derretido", ruRU = "Огненные Недра", zhCN = "熔火之心", zhTW = "熔火之心"}, {}, false, 0, 2},
  },
  rares = {
  },
  portraits = {[671] = 12029},
}
B[429] = {
  bosses = {
    {343, 1, "Zevrim Thornhoof", {deDE = "Zevrim Dornhuf", esES = "Zevrim Pezuñahendida", esMX = "Zevrim Pezuñahendida", frFR = "Zevrim Sabot-de-Ronce", koKR = "제브림 쏜후프", ptBR = "Zevrim Cascardo", ruRU = "Зеврим Терновое Копыто", zhCN = "瑟雷姆·刺蹄", zhTW = "瑟雷姆·刺蹄"}, {{448,35,-37.9}}, false, 11335, 0},
    {344, 2, "Hydrospawn", {deDE = "Hydrobrut", esES = "Hidromilecio", esMX = "Hidromilecio", frFR = "Hydrogénos", koKR = "히드로스폰", ptBR = "Rebentágua", ruRU = "Гидротварь", zhCN = "海多斯博恩", zhTW = "海多斯博恩"}, {{438.4,-4.6,-60}}, {438.4,-4.6,-60,415.9,33.7,-60,429.4,6.6,-60,416.8,-5,-60,429.4,6.6,-60,415.9,33.7,-60}, 5489, 0},
    {345, 3, "Lethtendris", {koKR = "레스텐드리스", ptBR = "Letendris", ruRU = "Лефтендрис", zhCN = "蕾瑟塔蒂丝", zhTW = "蕾瑟塔蒂絲"}, {{441.1,5.5,16.4}}, {441.1,5.5,16.4,445.4,-1.8,16.4,449.7,-5.3,16.4,456.3,-3.3,16.4,460,1.8,16.4,459.7,8,16.4,455.7,13.4,16.4,446.4,14.4,16.4}, 14378, 0},
    {2792, 4, "Pusillin", {esES = "Pusillín", esMX = "Pusillín", koKR = "푸실린", ruRU = "Пузиллин", zhCN = "普希林", zhTW = "普希林"}, {{197.9,-86.2,-4.1}}, {197.9,-86.2,-4.1,199.4,-34.1,-4.1,200.1,14.7,-4.1,200,60,-4.1,198.5,101.2,-4.1,196.3,145.7,-4.2,217,162.5,-4.2,248.7,154.3,-4.1,278.3,150.2,-4.1,296.8,153.9,-4.2,316.8,140.6,-4.1,347.6,152.9,-4.2,353.4,135,-4.1,354.2,111.2,-4.1,349,77.8,-4.1,356.9,36.1,-4.1,354.2,-2.7,-4.1,351.7,-41,-4.1,355.9,-107.9,-4.1,376.1,-110.3,-2.9,397.2,-111.2,-3.3,417.1,-111.6,-3.3,443.8,-112,-3.3,466.3,-112.2,-3.3,488.8,-112.2,-6.9,510.5,-111.8,-6.9,532.2,-111.7,-11.1,542,-102.9,-11.1,544.9,-85.3,-13.3,551.6,-62.4,-16.9,566.2,-50.5,-19.4,631,-50.4,-25.1,687.1,-32.7,-25.2,703.2,-2.2,-25.2,673.9,-2.2,-13.6,668.9,-12.3,-12.6,676.6,-21.8,-12.6,706.2,-12.8,-12.6}, 7552, 0},
    {346, 5, "Alzzin the Wildshaper", {deDE = "Alzzin der Wildformer", esES = "Alzzin el Formaferal", esMX = "Alzzin el Formaferal", frFR = "Alzzin le Modeleur", koKR = "칼날바람 알진", ptBR = "Azzin, o Selvamorfo", ruRU = "Алззин Перевертень", zhCN = "奥兹恩", zhTW = "奧茲恩"}, {{427.3,-274.8,-120}}, {427.3,-274.8,-120,445.6,-262.3,-120}, 14416, 0},
    {3759, 6, "Isalien", {koKR = "이살리엔", ruRU = "Изалиен", zhCN = "伊萨莉恩", zhTW = "依薩利恩"}, {{437.2,-261.1,-120}, {437.2,-261.1,-120}}, false, 16000, 0},
    {350, 7, "Tendris Warpwood", {deDE = "Tendris Wucherborke", esES = "Tendris Madeguerra", esMX = "Tendris Alabeo", frFR = "Tendris Crochebois", koKR = "굽이나무 텐드리스", ptBR = "Gavíneo Lenhatorta", ruRU = "Тендрис Криводрев", zhCN = "特迪斯·扭木", zhTW = "特迪斯·扭木"}, {{-475.8,-14.4,-23.3}}, false, 14383, 0},
    {347, 8, "Illyanna Ravenoak", {deDE = "Illyanna Rabeneiche", esES = "Illyanna Roblecuervo", esMX = "Illyanna Roblecuervo", frFR = "Illyanna Corvichêne", koKR = "일샨나 레이븐오크", ptBR = "Illyanna Corvalho", ruRU = "Иллиана Воронья Ольха", zhCN = "伊琳娜·暗木", zhTW = "伊琳娜·鴉橡"}, {{-544,84.3,28.6}}, false, 11270, 0},
    {348, 9, "Magister Kalendris", {esES = "Magíster Kalendris", frFR = "Magistère Kalendris", koKR = "마법학자 칼렌드리스", ptBR = "Magíster Kalendris", ruRU = "Магистр Календрис", zhCN = "卡雷迪斯镇长", zhTW = "博學者卡雷迪斯"}, {{-575.6,-33.1,-4.3}}, false, 14384, 0},
    {349, 10, "Immol'thar", {frFR = "Immol’thar", koKR = "이몰타르", ruRU = "Бессмер'тер", zhCN = "伊莫塔尔", zhTW = "伊莫塔爾"}, {{-812.4,38.1,-29.5}}, false, 14173, 0},
    {361, 11, "Prince Tortheldrin", {deDE = "Prinz Tortheldrin", esES = "Príncipe Tortheldrin", esMX = "Príncipe Tortheldrin", koKR = "왕자 토르텔드린", ptBR = "Príncipe Tortheldrin", ruRU = "Принц Тортелдрин", zhCN = "托塞德林王子", zhTW = "托塞德林王子"}, {{-625.9,-132.6,-48.4}}, false, 11256, 0},
    {362, 12, "Guard Mol'dar", {deDE = "Wache Mol'dar", esES = "Guardia Mol'dar", esMX = "Guardia Mol'dar", frFR = "Garde Mol’dar", koKR = "경비병 몰다르", ptBR = "Guarda Mol'dar", ruRU = "Стражник Мол'дар", zhCN = "卫兵摩尔达", zhTW = "衛兵摩爾達"}, {{3.2,-410.7,-24.6}}, false, 11561, 0},
    {363, 13, "Stomper Kreeg", {deDE = "Stampfer Kreeg", esES = "Vapuleador Kreeg", esMX = "Vapuleador Kreeg", frFR = "Kreeg le Marteleur", koKR = "천둥발 크리그", ptBR = "Pisoteador Kreeg", ruRU = "Топотун Криг", zhCN = "践踏者克雷格", zhTW = "踐踏者克雷格"}, {{-97.4,-491.2,-2.5}}, false, 11545, 0},
    {364, 14, "Guard Fengus", {deDE = "Wache Fengus", esES = "Guardia Fengus", esMX = "Guardia Fengus", frFR = "Garde Fengus", koKR = "경비병 펜구스", ptBR = "Guarda Fengus", ruRU = "Стражник Фенгус", zhCN = "卫兵芬古斯", zhTW = "衛兵芬古斯"}, {{-258.3,-356.8,11.7}}, {-258.3,-316.5,11.2,-260.7,-287.7,2.9,-280.1,-290.6,2.8,-310,-289.8,2.9,-328.7,-300,2.9,-290.1,-294.2,2.8,-260.1,-288.7,2.9,-258.1,-318.1,11.2,-259.9,-352.2,11.2,-259.9,-379.3,11.4,-280.4,-383.1,12.2,-315.2,-384.4,11.2,-342.5,-385.5,2.9,-341.2,-350.4,2.9,-338.9,-313.9,2.9,-342.2,-356,2.9,-340.5,-389,2.9,-340,-423.4,2.9,-336.8,-454.4,2.9,-339.7,-417.2,2.9,-340,-390.8,2.9,-316.9,-386.6,10.9,-281.1,-385.8,12.2,-260.2,-385.7,11.4,-256,-407.4,12.2,-255.4,-444.1,11.2,-258.5,-407.5,12.2,-256.4,-384.6,11.4,-258.3,-358.9,12.2}, 11561, 0},
    {365, 15, "Guard Slip'kik", {deDE = "Wache Slip'kik", esES = "Guardia Slip'kik", esMX = "Guardia Slip'kik", frFR = "Garde Slip’kik", koKR = "경비병 슬립킥", ptBR = "Guarda Kishutt", ruRU = "Стражник Слип'кик", zhCN = "卫兵斯里基克", zhTW = "衛兵斯里基克"}, {{-533.7,-550.4,-25.3}}, {-549.9,-558.6,-25.4,-563.2,-573.5,-25.4,-586.5,-573.2,-25.4,-587.1,-524.1,-25.4,-606.6,-510.4,-25.4,-606.5,-486.8,-25.4,-595,-478.2,-25.4,-579.6,-477.4,-25.4,-574.8,-504.8,-25.4,-579.6,-477.4,-25.4,-595,-478.2,-25.4,-606.5,-486.8,-25.4,-606.6,-510.4,-25.4,-587.1,-524.1,-25.4,-586.5,-573.2,-25.4,-563.2,-573.5,-25.4,-549.9,-558.6,-25.4,-528.1,-550.9,-25.4}, 11561, 0},
    {366, 16, "Captain Kromcrush", {deDE = "Hauptmann Krombruch", esES = "Capitán Kromcrush", esMX = "Capitán Kromcrush", frFR = "Capitaine Kromcrabouille", koKR = "대장 크롬크러쉬", ptBR = "Capitão Kebrapaw", ruRU = "Капитан Давигром", zhCN = "克罗卡斯", zhTW = "克羅卡斯"}, {{-481.7,-627.6,29.5}}, false, 11564, 0},
    {367, 17, "Cho'Rush the Observer", {deDE = "Cho'Rush der Beobachter", esES = "Cho'Rush el Observador", esMX = "Cho'Rush el Observador", frFR = "Cho’Rush l’Observateur", koKR = "정찰병 초루쉬", ptBR = "Ez'Magg, o Observador", ruRU = "Чо'Раш Наблюдатель", zhCN = "观察者克鲁什", zhTW = "觀察者克魯什"}, {{-489.5,-834,37.4}}, false, 11537, 0},
    {368, 18, "King Gordok", {deDE = "König Gordok", esES = "Rey Gordok", esMX = "Rey Gordok", frFR = "Roi Gordok", koKR = "왕 고르독", ptBR = "Rei Gordok", ruRU = "Король Гордок", zhCN = "戈多克大王", zhTW = "戈多克大王"}, {{-481.3,-829.7,37.4}}, false, 11583, 0},
    {2793, 19, "Lord Hel'nurath", {frFR = "Seigneur Hel’nurath", koKR = "군주 헬누라스", ptBR = "Lorde Hel'nurath", ruRU = "Лорд Хел'нурат", zhCN = "赫尔努拉斯", zhTW = "赫爾努拉斯領主"}, {}, false, 14556, 2},
    {2794, 20, "Tsu'zee", {frFR = "Tsu’zee", koKR = "츄지", ruRU = "Цу'зи", zhCN = "苏斯", zhTW = "蘇斯"}, {{-561.8,-128.6,-4.3}}, false, 11250, 4},
  },
  rares = {
  },
  portraits = {[2793] = 14556},
}
B[469] = {
  bosses = {
    {610, 1, "Razorgore the Untamed", {deDE = "Razorgore der Ungezähmte", esES = "Sangrevaja el Indomable", esMX = "Sangrevaja el Indomable", frFR = "Tranchetripe l'Indompté", koKR = "폭군 서슬송곳니", ptBR = "Violâminus, o Indomado", ruRU = "Бритвосмерт Неукротимый", zhCN = "狂野的拉佐格尔", zhTW = "狂野的拉佐格爾"}, {{1088.2,7571.7,413.5}}, false, 10115, 0},
    {611, 2, "Vaelastrasz the Corrupt", {deDE = "Vaelastrasz der Verdorbene", esES = "Vaelastrasz el Corrupto", esMX = "Vaelastrasz el Corrupto", frFR = "Vaelastrasz le Corrompu", koKR = "타락한 밸라스트라즈", ptBR = "Vaelastrasz, o Corrupto", ruRU = "Валестраз Порочный", zhCN = "堕落的瓦拉斯塔兹", zhTW = "墮落的瓦拉斯塔茲"}, {{1016,7483.8,408.7}}, false, 13992, 0},
    {612, 3, "Broodlord Lashlayer", {deDE = "Brutwächter Dreschbringer", esES = "Señor de prole Capazote", esMX = "Señor de linaje Capazote", frFR = "Seigneur des couvées Lashlayer", koKR = "용기대장 래쉬레이어", ptBR = "Prolemestre Flagelador", ruRU = "Предводитель драконов Разящий Бич", zhCN = "勒什雷尔", zhTW = "勒西雷爾"}, {{1035.2,7573.9,449.2}}, false, 14308, 0},
    {613, 4, "Firemaw", {deDE = "Feuerschwinge", esES = "Faucefogo", esMX = "Faucefogo", frFR = "Gueule-de-feu", koKR = "화염아귀", ptBR = "Fogorja", ruRU = "Огнечрев", zhCN = "费尔默", zhTW = "費爾默"}, {{923.8,7433.4,465.4}}, {908.3,7443.8,465.4,889.8,7458.1,465.2,906.6,7481.4,465.2,922.4,7507.2,457.9,939.5,7495.9,457.9,969.3,7475.2,449.8,998.1,7484,449.1,1020.5,7513.3,448.9,998.1,7484,449.1,969.3,7475.2,449.8,939.7,7495.8,457.9,922.4,7507.2,457.9,906.6,7481.4,465.2,889.8,7458.1,465.2,908.1,7443.9,465.3,947.7,7418.7,465}, 6377, 0},
    {614, 5, "Ebonroc", {deDE = "Schattenschwinge", esES = "Ebanorroca", esMX = "Ebanorroca", frFR = "Rochébène", koKR = "에본로크", ptBR = "Petrébano", ruRU = "Черноскал", zhCN = "埃博诺克", zhTW = "埃博諾克"}, {{994.3,7358.2,477.4}}, {994.3,7358.2,477.2,983.1,7368.8,477.2,977.8,7378.3,477.2,983.4,7392.4,476.9,987.8,7405.9,473.8,976.6,7418.1,469.9,963.3,7414.4,466.5,976.6,7418.1,469.9,987.8,7405.9,473.8,983.4,7392.4,476.9,977.8,7378.3,477.2,983.1,7368.8,477.2,994.3,7358.2,477.2}, 6377, 0},
    {615, 6, "Flamegor", {deDE = "Flammenmaul", esES = "Flamagor", esMX = "Flamagor", koKR = "플레임고르", ptBR = "Flamagor", ruRU = "Пламегор", zhCN = "弗莱格尔", zhTW = "弗萊格爾"}, {{1031,7407.9,477.4}}, false, 6377, 0},
    {616, 7, "Chromaggus", {koKR = "크로마구스", ptBR = "Cromaggus", ruRU = "Хроммагус", zhCN = "克洛玛古斯", zhTW = "克洛瑪古斯"}, {{1029.6,7515.3,476.7}}, false, 14367, 0},
    {617, 8, "Nefarian", {koKR = "네파리안", ruRU = "Нефариан", zhCN = "奈法利安", zhTW = "奈法利安"}, {{1261.9,7588.3,482}}, false, 11380, 0},
  },
  rares = {
  },
}
B[509] = {
  bosses = {
    {718, 1, "Kurinnaxx", {koKR = "쿠린낙스", ptBR = "Korinnaxx", ruRU = "Куриннакс", zhCN = "库林纳克斯", zhTW = "庫林納克斯"}, {{-1629.5,8824.5,20.4}}, false, 15742, 0},
    {719, 2, "General Rajaxx", {frFR = "Général Rajaxx", koKR = "장군 라작스", ruRU = "Генерал Раджакс", zhCN = "拉贾克斯将军", zhTW = "拉賈克斯將軍"}, {{-1602.5,9129.7,26.5}}, false, 15376, 0},
    {720, 3, "Moam", {koKR = "모암", ruRU = "Моам", zhCN = "莫阿姆", zhTW = "莫阿姆"}, {{-2260.1,8845.5,21.5}}, false, 15392, 0},
    {721, 4, "Buru the Gorger", {deDE = "Buru der Verschlinger", esES = "Buru el Manducador", esMX = "Buru el Manducador", frFR = "Buru Grandgosier", koKR = "먹보 부루", ptBR = "Buru, o Banqueteador", ruRU = "Буру Ненасытный", zhCN = "吞咽者布鲁", zhTW = "吞咽者布魯"}, {{-1234.1,9236,-63.7}}, false, 15654, 0},
    {722, 5, "Ayamiss the Hunter", {deDE = "Ayamiss der Jäger", esES = "Ayamiss el Cazador", esMX = "Ayamiss el Cazador", frFR = "Ayamiss le Chasseur", koKR = "사냥꾼 아야미스", ptBR = "Ayamiss, o Caçador", ruRU = "Аямисса Охотница", zhCN = "狩猎者阿亚米斯", zhTW = "狩獵者阿亞米斯"}, {{-1514.8,9719.6,27.6}}, false, 15431, 0},
    {723, 6, "Ossirian the Unscarred", {deDE = "Ossirian der Narbenlose", esES = "Osirio el Sinmarcas", esMX = "Osirio el Sinmarcas", frFR = "Ossirian l'Intouché", koKR = "무적의 오시리안", ptBR = "Ossirian, o Intocado", ruRU = "Оссириан Неуязвимый", zhCN = "无疤者奥斯里安", zhTW = "無疤者奧斯里安"}, {{-2030.3,9493.6,105.5}}, false, 15432, 0},
  },
  rares = {
  },
}
B[531] = {
  bosses = {
    {709, 1, "The Prophet Skeram", {deDE = "Der Prophet Skeram", esES = "El profeta Skeram", esMX = "El profeta Skeram", frFR = "Le Prophète Skeram", koKR = "예언자 스케람", ptBR = "Profeta Skeram", ruRU = "Пророк Скерам", zhCN = "预言者斯克拉姆", zhTW = "預言者斯克拉姆"}, {{-2081,8346,125.7}}, false, 15345, 0},
    {710, 2, "Silithid Royalty", {deDE = "Adel der Silithiden", esES = "Realeza silítida", esMX = "Realeza silítida", frFR = "Famille royale silithide", koKR = "실리시드 왕실", ptBR = "Realeza Silítidea", ruRU = "Силитидская знать", zhCN = "安其拉三宝", zhTW = "異種蠍皇族"}, {{-2165,8544.1,-3.5}}, {-2161.7,8549.5,-3.7,-2154.9,8558.2,-5.8,-2154,8571.6,-7.3,-2156.4,8589.8,-7,-2164.5,8599.4,-3.9,-2156.4,8589.8,-7,-2154,8571.6,-7.3,-2154.9,8558.2,-5.8,-2161.7,8549.5,-3.7,-2166.3,8550.4,-3.7,-2161.7,8557,-4.6,-2162.1,8581.1,-6.4,-2158.2,8585.2,-7.2,-2160.2,8591.8,-5.9,-2164.5,8599.4,-3.9,-2157.2,8597,-5.8,-2162.1,8581.1,-6.4,-2155.7,8577.7,-7.4,-2169.8,8576.2,-4.5,-2160.5,8567.2,-6.2,-2159.7,8556.4,-4.8,-2161.7,8549.5,-3.7,-2159.7,8556.4,-4.8,-2160.6,8571.5,-6.4,-2169.8,8576.2,-4.5,-2158.8,8579.5,-7,-2162.1,8586.6,-6.1,-2160.2,8591.8,-5.9,-2167.2,8594.5,-4.2,-2160.2,8591.8,-5.9,-2154.1,8584.9,-7.6,-2162.1,8581.1,-6.4,-2157.8,8566.1,-6.5,-2166.3,8550.4,-3.7}, 15658, 0},
    {711, 3, "Battleguard Sartura", {deDE = "Schlachtwache Sartura", esES = "Guardia de batalla Sartura", esMX = "Guardia de batalla Sartura", frFR = "Garde de guerre Sartura", koKR = "전투감시병 살투라", ptBR = "Guarda de Batalha Sartura", ruRU = "Боевой страж Сартура", zhCN = "沙尔图拉", zhTW = "沙爾圖拉"}, {{-1688.7,8281.9,-25.9}}, {-1688.7,8281.9,-24.9,-1719.2,8277.2,-18.8,-1744.9,8264.5,-14.9,-1706.1,8256.2,-25.6,-1661,8260.8,-30.6,-1630.6,8261.8,-35.8,-1643.9,8281.8,-32.5,-1657.7,8302.5,-29.6,-1681.2,8322.1,-23.7,-1695.3,8337.5,-20.6,-1705.1,8308.4,-20.4,-1706.5,8276.5,-21.7,-1708.8,8251.4,-25.7,-1711.2,8224.5,-27.3,-1684.3,8261.4,-28.2,-1662.7,8286.1,-29.6,-1634.7,8321,-32,-1670.9,8299.1,-27.8}, 15583, 0},
    {712, 4, "Fankriss the Unyielding", {deDE = "Fankriss der Unnachgiebige", esES = "Fankriss el Implacable", esMX = "Fankriss el Implacable", frFR = "Fankriss l'Inflexible", koKR = "불굴의 판크리스", ptBR = "Fankriss, o Obstinado", ruRU = "Фанкрисс Непреклонный", zhCN = "顽强的范克瑞斯", zhTW = "頑強的范克里斯"}, {{-1196.7,8085.4,-92}}, false, 15743, 0},
    {713, 5, "Viscidus", {koKR = "비시디우스", ruRU = "Нечистотон", zhCN = "维希度斯", zhTW = "維希度斯"}, {{-928.6,8000.2,-51.9}}, false, 15686, 0},
    {714, 6, "Princess Huhuran", {deDE = "Prinzessin Huhuran", esES = "Princesa Huhuran", esMX = "Princesa Huhuran", frFR = "Princesse Huhuran", koKR = "공주 후후란", ptBR = "Princesa Huhuran", ruRU = "Принцесса Хухуран", zhCN = "哈霍兰公主", zhTW = "哈霍蘭公主"}, {{-1696.5,8532.1,-90.3}}, {-1728.7,8513,-91.8,-1751.6,8514,-91.8,-1765.8,8535.5,-90.6,-1770.4,8555.3,-90.8,-1789,8575.8,-91.7,-1785,8605.9,-90,-1766.1,8631,-91,-1757.1,8656.3,-91.8,-1766.1,8631.1,-91,-1785,8605.9,-90,-1789,8575.8,-91.7,-1770.4,8555.3,-90.8,-1765.8,8535.5,-90.6,-1751.7,8514.1,-91.8,-1728.7,8513,-91.8,-1693.7,8515.8,-90.5}, 15739, 0},
    {715, 7, "Twin Emperors", {deDE = "Zwillingsimperatoren", esES = "Emperadores Gemelos", esMX = "Emperadores Gemelos", frFR = "Empereurs jumeaux", koKR = "쌍둥이 제왕", ptBR = "Imperadores Gêmeos", ruRU = "Императоры-близнецы", zhCN = "双子皇帝", zhTW = "雙子帝王"}, {{-1206,8868.3,-104.2}}, false, 15761, 0},
    {716, 8, "Ouro", {koKR = "아우로", ptBR = "Ouroboros", ruRU = "Оуро", zhCN = "奥罗", zhTW = "奧羅"}, {{-2103.8,9173.6,-64.8}}, false, 15509, 0},
    {717, 9, "C'thun", {deDE = "C'Thun", esES = "C'Thun", esMX = "C'Thun", frFR = "C'Thun", koKR = "크툰", ptBR = "C'Thun", ruRU = "К'Тун", zhCN = "克苏恩", zhTW = "克蘇恩"}, {{-1985.8,8578.6,100.3}}, false, 15787, 0},
  },
  rares = {
  },
}
B[533] = {
  bosses = {
    {1107, 1, "Anub'Rekhan", {koKR = "아눕레칸", ruRU = "Ануб'Рекан", zhCN = "阿努布雷坎", zhTW = "阿努比瑞克漢"}, {{3476.2,-3316.5,287.3}}, false, 15931, 0},
    {1110, 2, "Grand Widow Faerlina", {deDE = "Großwitwe Faerlina", esES = "Gran Viuda Faerlina", esMX = "Gran Viuda Faerlina", frFR = "Grande veuve Faerlina", koKR = "귀부인 팰리나", ptBR = "Grã-viúva Faerlina", ruRU = "Великая вдова Фарлина", zhCN = "黑女巫法琳娜", zhTW = "大寡婦費琳娜"}, {{3620.1,-3353.2,261.1}}, false, 15940, 0},
    {1116, 3, "Maexxna", {koKR = "맥스나", ruRU = "Мексна", zhCN = "迈克斯纳", zhTW = "梅克絲娜"}, {{3919.2,-3503,297.6}}, false, 15928, 0},
    {1117, 4, "Noth the Plaguebringer", {deDE = "Noth der Seuchenfürst", esES = "Noth el Pesteador", esMX = "Noth el Pesteador", frFR = "Noth le Porte-peste", koKR = "역병술사 노스", ptBR = "Noth, o Pestífero", ruRU = "Нот Чумной", zhCN = "瘟疫使者诺斯", zhTW = "瘟疫者諾斯"}, {{3485.1,-2678,261.3}}, {3489.1,-2671.7,261.3,3502.6,-2666.3,261.3,3514.2,-2670.3,261.2,3520.3,-2676.2,261.2,3514.2,-2670.3,261.2,3502.6,-2666.3,261.3,3489.1,-2671.7,261.3,3484.5,-2676.6,261.4}, 16590, 0},
    {1112, 5, "Heigan the Unclean", {deDE = "Heigan der Unreine", esES = "Heigan el Impuro", esMX = "Heigan el Impuro", frFR = "Heigan l'Impur", koKR = "부정의 헤이건", ptBR = "Heigan, o Sujo", ruRU = "Хейган Нечестивый", zhCN = "肮脏的希尔盖", zhTW = "骯髒者海根"}, {{3708.8,-2795.3,276.6}}, false, 16309, 0},
    {1115, 6, "Loatheb", {frFR = "Horreb", koKR = "로데브", ptBR = "Repugnaz", ruRU = "Мерзот", zhCN = "洛欧塞布", zhTW = "洛斯伯"}, {{3999.5,-2909.4,274.3}}, false, 16110, 0},
    {1113, 7, "Instructor Razuvious", {deDE = "Instrukteur Razuvious", frFR = "Instructeur Razuvious", koKR = "훈련교관 라주비어스", ptBR = "Instrutor Razúvio", ruRU = "Инструктор Разувиус", zhCN = "教官拉苏维奥斯", zhTW = "講師拉祖維斯"}, {{3098,-2755.6,267.9}}, {3088.5,-2765.2,267.7,3090.7,-2780,267.7,3100.9,-2783.6,267.7,3109.8,-2776.6,267.7,3110.8,-2765.4,267.7,3100.3,-2757.6,267.7,3090.2,-2760.9,267.7}, 16582, 0},
    {1109, 8, "Gothik the Harvester", {deDE = "Gothik der Seelenjäger", esES = "Gothik el Cosechador", esMX = "Gothik el Cosechador", frFR = "Gothik le Moissonneur", koKR = "영혼 착취자 고딕", ptBR = "Gothik, o Ceifador", ruRU = "Готик Жнец", zhCN = "收割者戈提克", zhTW = "收割者高希"}, {{3388.4,-2642.2,285.6}}, false, 16279, 0},
    {1121, 9, "The Four Horsemen", {deDE = "Die Vier Reiter", esES = "Los Cuatro Jinetes", esMX = "Los cuatro jinetes", frFR = "Les quatre cavaliers", koKR = "4인 기사단", ptBR = "Os Quatro Cavaleiros", ruRU = "Четыре всадника", zhCN = "天启四骑士", zhTW = "四騎士"}, {{2951.3,-2524.3,245.6}}, false, 16139, 0},
    {1118, 10, "Patchwerk", {deDE = "Flickwerk", esES = "Remendejo", esMX = "Remendejo", frFR = "Le Recousu", koKR = "패치워크", ptBR = "Retalhoso", ruRU = "Лоскутик", zhCN = "帕奇维克", zhTW = "縫補者"}, {{3232.1,-3308.5,294.2}}, {3231.8,-3305,294.1,3230.4,-3257.4,294.1,3211,-3232.6,294.1,3188.2,-3208.7,294.1,3163.6,-3182.3,294.1,3145.4,-3161.2,294.1,3140.9,-3134.1,294.1,3145.3,-3107.4,294.1,3140.3,-3134.2,294.1,3145.5,-3160.9,294.1,3162.5,-3182.9,294.1,3188.2,-3209,294.1,3210.7,-3233.3,294.1,3230.2,-3257.2,294.1}, 16174, 0},
    {1111, 11, "Grobbulus", {koKR = "그라불루스", ruRU = "Гроббулус", zhCN = "格罗布鲁斯", zhTW = "葛羅巴斯"}, {{3310.7,-3253.3,292.7}}, {3315.3,-3231,292.6,3330.2,-3229,292.6,3352.4,-3228.3,298.4,3367.9,-3228.8,306.6,3377.6,-3229.2,311.3,3389.2,-3223,311.3,3389.4,-3211.6,311.3,3380.8,-3205.1,311.3,3368.4,-3205.3,313.6,3346.6,-3205.2,319,3326.2,-3209.5,320.4,3314,-3209.1,320.3,3306.9,-3200.4,320.3,3306.8,-3186.1,320.3,3306.8,-3174.5,319.6,3306,-3188.4,320.3,3305.6,-3201.3,320.3,3314.2,-3208.8,320.3,3328.4,-3211.2,320.4,3342.5,-3203.9,320,3365.3,-3204.2,314.4,3382.1,-3204.9,311.3,3388.6,-3211.6,311.3,3387.9,-3223.6,311.3,3378.3,-3227.6,311.3,3363.9,-3228.7,304.5,3342.3,-3228.6,293.1,3327.9,-3228.2,292.6,3309.2,-3232.4,292.6,3310.2,-3252,292.6}, 16035, 0},
    {1108, 12, "Gluth", {koKR = "글루스", ruRU = "Глут", zhCN = "格拉斯", zhTW = "古魯斯"}, {{3157,-3283.1,297.8}}, false, 16064, 0},
    {1120, 13, "Thaddius", {koKR = "타디우스", ruRU = "Таддиус", zhCN = "塔迪乌斯", zhTW = "泰迪斯"}, {{2931.3,-3508,303}}, false, 16137, 0},
    {1119, 14, "Sapphiron", {deDE = "Saphiron", esES = "Safirón", frFR = "Saphiron", koKR = "사피론", ruRU = "Сапфирон", zhCN = "萨菲隆", zhTW = "薩菲隆"}, {{5236.8,-3522.6,137.6}}, false, 16033, 0},
    {1114, 15, "Kel'Thuzad", {koKR = "켈투자드", ruRU = "Кел'Тузад", zhCN = "克尔苏加德", zhTW = "科爾蘇加德"}, {{5113.4,-3746.4,142}}, false, 15945, 0},
  },
  rares = {
  },
}
B[2784] = {
  bosses = {
    {3023, 1, "Grimroot", {deDE = "Grimmwurzel", esES = "Sombrirraíz", esMX = "Sombraíz", frFR = "Tristeracine", koKR = "암울뿌리", ptBR = "Broterror", ruRU = "Мрачнокорень", zhCN = "晦根", zhTW = "獰根"}, {}, false, 121733, 2},
    {3028, 2, "Destructor's Wraith", {deDE = "Gespenst des Zerstörers", esES = "Ánima del Destructor", esMX = "Espectro del destructor", frFR = "Âme en peine du Destructeur", koKR = "파괴자의 망령", ptBR = "Aparição do Destruidor", ruRU = "Призрак Разрушителя", zhCN = "毁灭者的幻影", zhTW = "毀滅者的怨靈"}, {}, false, 121410, 2},
    {3029, 3, "Zilbagob", {koKR = "질바고브", ruRU = "Зилбагоб", zhCN = "吉尔巴格布", zhTW = "吉爾巴戈布"}, {}, false, 121882, 2},
    {3030, 4, "Pyranis", {koKR = "피라니스", ruRU = "Пиранис", zhCN = "派拉尼斯", zhTW = "派蘭尼斯"}, {}, false, 121845, 2},
    {3024, 5, "Diathorus the Seeker", {deDE = "Diathorus der Sucher", esES = "Diathorus el Buscador", esMX = "Diathorus el Buscador", frFR = "Diathorus le Chercheur", koKR = "수색자 디아토루스", ptBR = "Diathorus, o Inquisidor", ruRU = "Диатор Ищейка", zhCN = "搜寻者迪亚索鲁斯", zhTW = "『追尋者』迪亞索魯斯"}, {}, false, 348, 2},
    {3031, 6, "Hellscream's Phantom", {deDE = "Höllschreis Phantom", esES = "Espectro de Grito Infernal", esMX = "Fantasma Grito Infernal", frFR = "Fantôme de Hurlenfer", koKR = "헬스크림의 악령", ptBR = "Fantasma de Grito Infernal", ruRU = "Фантом Адского Крика", zhCN = "地狱咆哮的幻灵", zhTW = "地獄吼的幻影"}, {}, false, 121966, 2},
    {3080, 7, "Azgaloth", {koKR = "아즈갈로스", ruRU = "Азгалот", zhCN = "阿兹加洛斯", zhTW = "亞茲加洛斯"}, {}, false, 124018, 2},
  },
  rares = {
  },
}
B[2789] = {
  bosses = {
    {3026, 1, "Lord Kazzak", {frFR = "Seigneur Kazzak", koKR = "군주 카자크", ptBR = "Lorde Kazzak", ruRU = "Владыка Каззак", zhCN = "卡扎克", zhTW = "卡札克領主"}, {{2432.1,12241.3,2.9}}, false, 12449, 0},
  },
  rares = {
  },
}
B[2791] = {
  bosses = {
    {3027, 1, "Azuregos", {koKR = "아주어고스", ruRU = "Азурегос", zhCN = "艾索雷葛斯", zhTW = "艾索雷苟斯"}, {{5977.9,-2622.2,100.8}}, false, 11460, 0},
  },
  rares = {
  },
}
B[2804] = {
  bosses = {
    {3079, 1, "Prince Thunderaan", {deDE = "Prinz Donneraan", esES = "Príncipe Thunderaan", esMX = "Príncipe Thunderaan", frFR = "Prince Tonneraan", koKR = "왕자 썬더란", ptBR = "Príncipe Trovejardus", ruRU = "Принц Громораан", zhCN = "桑德兰王子", zhTW = "桑德蘭王子"}, {}, false, 14992, 2},
  },
  rares = {
  },
}
B[2832] = {
  bosses = {
    {3111, 1, "Emeriss", {koKR = "에메리스", ruRU = "Эмерисс", zhCN = "艾莫莉丝", zhTW = "艾莫莉絲"}, {}, false, 15366, 2},
    {3112, 2, "Lethon", {frFR = "Léthon", koKR = "레손", ruRU = "Летон", zhCN = "莱索恩", zhTW = "雷索"}, {}, false, 15365, 2},
    {3113, 3, "Taerar", {koKR = "타에라", ruRU = "Таэрар", zhCN = "泰拉尔", zhTW = "泰拉爾"}, {}, false, 15363, 2},
    {3114, 4, "Ysondre", {koKR = "이손드레", ptBR = "Ysondra", ruRU = "Исондра", zhCN = "伊森德雷", zhTW = "伊索德雷"}, {}, false, 15364, 2},
  },
  rares = {
  },
}
B[2856] = {
  bosses = {
    {3185, 1, "Balnazzar", {koKR = "발나자르", ruRU = "Балназзар", zhCN = "巴纳扎尔", zhTW = "巴納札爾"}, {}, false, 10691, 2},
    {3187, 2, "Beatrix", {koKR = "베아트릭스", ruRU = "Беатриса", zhCN = "碧阿崔克丝", zhTW = "碧翠絲"}, {}, false, 127686, 2},
    {3196, 3, "Beastmaster", {deDE = "Bestienmeister", esES = "Maestro de bestias", esMX = "Maestro de bestias", frFR = "Belluaire", koKR = "야수조련사", ptBR = "Senhor das Feras", ruRU = "Повелитель зверей", zhCN = "兽王", zhTW = "野獸大師"}, {}, false, 0, 2},
    {3186, 4, "Solistrasza", {koKR = "솔리스트라자", ruRU = "Солистраза", zhCN = "瑟莉斯塔萨", zhTW = "索利史卓莎"}, {}, false, 126697, 2},
    {3197, 5, "Mason", {esMX = "Mampostero", frFR = "Maçon", koKR = "석공", ptBR = "Alvano", ruRU = "Мейсон", zhCN = "梅森", zhTW = "梅森"}, {}, false, 127818, 2},
    {3188, 6, "Reborn Council", {deDE = "Wiedergeborener Rat", esES = "Consejo renacido", esMX = "Consejo renacido", frFR = "Le conseil ressuscité", koKR = "부활의 의회", ptBR = "Conselho Renascido", ruRU = "Возрожденный совет", zhCN = "复生议会", zhTW = "重生議會"}, {}, false, 0, 2},
    {3190, 7, "Lillian Voss", {deDE = "Lilian Voss", esES = "Lilian Voss", frFR = "Lilian Voss", koKR = "릴리안 보스", ptBR = "Lilian Voss", ruRU = "Лилиан Восс", zhCN = "莉莉安·沃斯", zhTW = "莉莉安‧佛斯"}, {}, false, 0, 2},
    {3189, 8, "Caldoran", {koKR = "칼도란", ruRU = "Калдоран", zhCN = "凯尔多兰", zhTW = "凱爾多蘭"}, {}, false, 126218, 2},
  },
  rares = {
  },
}
B[2875] = {
  bosses = {
    {3141, 1, "Harbinger of Sin", {deDE = "Herold der Sünde", esES = "Presagista del pecado", esMX = "Presagista del pecado", frFR = "Messager de péché", koKR = "죄악의 전령", ptBR = "Emissário do Pecado", ruRU = "Вестник Греха", zhCN = "罪业先驱", zhTW = "罪惡使者"}, {}, false, 126313, 2},
    {3146, 2, "Creeping Malison", {deDE = "Schleichender Fluch", esES = "Maldición insidiosa", esMX = "Maleficio acechante", frFR = "Maldicio perfide", koKR = "엄습하는 저주", ptBR = "Praga Sorrateira", ruRU = "Ползучая пагуба", zhCN = "蠕行诅咒", zhTW = "蔓延詛咒"}, {}, false, 126401, 2},
    {3144, 3, "Three Little Wolves", {deDE = "Drei kleine Wölfe", esES = "Los tres lobitos", esMX = "Los tres lobitos", frFR = "Les trois petits loups", koKR = "세 꼬마 늑대", ptBR = "Os Três Lobinhos", ruRU = "Три волчонка", zhCN = "三只小狼", zhTW = "三隻小狼"}, {}, false, 0, 2},
    {3145, 4, "Dark Rider", {deDE = "Dunkler Reiter", esES = "Jinete oscuro", esMX = "Jinete oscuro", frFR = "Cavalier noir", koKR = "암흑 기수", ptBR = "Cavalgante Negro", ruRU = "Темный всадник", zhCN = "黑暗骑士", zhTW = "黑騎兵"}, {}, false, 126912, 2},
    {3143, 5, "Kharon", {koKR = "카론", ruRU = "Харон", zhCN = "卡戎", zhTW = "卡隆"}, {}, false, 126124, 2},
    {3152, 6, "Unk'omon", {deDE = "Un'G'wöhnlich", esES = "Pok'o Kmun", frFR = "Peuk’ommun", koKR = "운코몬", ptBR = "Ink'omum", ruRU = "Унк'омон", zhCN = "昂克欧蒙", zhTW = "安克蒙"}, {}, false, 126627, 2},
    {3168, 7, "Hans and Greta", {deDE = "Hans und Greta", esES = "Hans y Greta", esMX = "Hans y Greta", frFR = "Hans et Greta", koKR = "한스와 그레타", ptBR = "Jão e Marieta", ruRU = "Ганс и Грета", zhCN = "汉斯和格雷塔", zhTW = "漢斯與格雷塔"}, {}, false, 0, 2},
    {3169, 8, "The Ugly Goblin", {deDE = "Das hässliche Goblein", esES = "El goblin feo", esMX = "El goblincito feo", frFR = "Le vilain petit Gobelin", koKR = "못생긴 고블린", ptBR = "O Goblin Feio", ruRU = "Гадкий гоблин", zhCN = "丑陋的地精", zhTW = "醜布林"}, {}, false, 0, 2},
    {3170, 9, "Kaigy Maryla", {koKR = "카이기 메릴라", ruRU = "Кайги Марила", zhCN = "凯基·玛丽拉", zhTW = "凱基‧馬里拉"}, {}, false, 11152, 2},
    {3171, 10, "Sairuh Maryla", {koKR = "사이루 메릴라", ruRU = "Сайру Марила", zhCN = "萨鲁·玛丽拉", zhTW = "莎露‧馬里拉"}, {}, false, 126430, 2},
    {3172, 11, "Barian Maryla", {koKR = "바리안 메릴라", ruRU = "Бариан Марила", zhCN = "巴利安·玛丽拉", zhTW = "巴里安‧馬里拉"}, {}, false, 126561, 2},
  },
  rares = {
  },
}
B[2921] = {
  bosses = {
    {3296, 1, "Spirit of Mograine", {deDE = "Geist von Mograine", esES = "Espíritu de Mograine", esMX = "Espíritu de Mograine", frFR = "Esprit de Mograine", koKR = "모그레인의 영혼", ptBR = "Espírito de Mograine", ruRU = "Дух Могрейна", zhCN = "莫格莱尼之魂", zhTW = "莫格萊尼之魂"}, {}, false, 16326, 2},
  },
  rares = {
  },
}
B[2959] = {
  bosses = {
    {3298, 1, "Arcane Anomaly", {deDE = "Arkananomalie", esES = "Anomalía Arcana", esMX = "Anomalía Arcana", frFR = "Anomalie arcanique", koKR = "비전 변형물", ptBR = "Anomalia Arcana", ruRU = "Волшебная аномалия", zhCN = "奥术畸体", zhTW = "秘法異象"}, {{-223.8,-104.8,106}}, false, 129891, 0},
    {3299, 2, "Fel Ancient", {deDE = "Teufelsurtum", esES = "Anciano vil", esMX = "Anciano vil", frFR = "Ancien gangrené", koKR = "지옥의 고대정령", ptBR = "Anciente Vil", ruRU = "Древень Скверны", zhCN = "邪能古树", zhTW = "魔化古樹"}, {{-320.1,-203.8,86}}, false, 129894, 0},
    {3300, 3, "Mana Devourer", {deDE = "Manaschlinger", esES = "Devorador de maná", esMX = "Devorador de maná", frFR = "Dévoreur de mana", koKR = "마나 포식자", ptBR = "Devorador de Mana", ruRU = "Пожиратель маны", zhCN = "法力吞噬者", zhTW = "法力吞噬者"}, {{-339.4,-139.4,98}}, false, 129895, 0},
    {3301, 4, "Mana Elemental", {deDE = "Manaelementar", esES = "Elemental de maná", esMX = "Elemental de maná", frFR = "Élémentaire de mana", koKR = "마나 정령", ptBR = "Elemental de Mana", ruRU = "Элементаль маны", zhCN = "法力元素", zhTW = "法力元素"}, {{-195,-303.8,93}}, false, 14253, 0},
    {3302, 5, "Unstable Sentinel", {deDE = "Instabile Schildwache", esES = "Centinela inestable", esMX = "Centinela inestable", frFR = "Sentinelle instable", koKR = "불안정한 파수꾼", ptBR = "Sentinela Oscilante", ruRU = "Нестабильный часовой", zhCN = "不稳定的哨兵", zhTW = "不穩定的哨兵"}, {{-247.9,-326.3,89}}, false, 129954, 0},
    {3310, 6, "Lyn the Ignored", {deDE = "Lyn der Ignorierte", esES = "Lyn el Ignorado", esMX = "Lyn, el Ignorado", frFR = "Lyn l’Ignoré", koKR = "외면받는 린", ptBR = "Lyn, o Ignorado", ruRU = "Лин Забытый", zhCN = "被无视的琳恩", zhTW = "『忽視者』林恩"}, {{-171.5,-221.9,59}}, false, 130235, 0},
    {3311, 7, "Atrexis the Grave Knight", {deDE = "Atrexis der Grabritter", esES = "Atrexis el Caballero de la Tumba", esMX = "Atrexis, el Caballero de la tumba", frFR = "Atrexis le Chevalier de la tombe", koKR = "무덤 기사 아트렉시스", ptBR = "Atrexis, o Cavaleiro da Sepultura", ruRU = "Атрексий Могильный Рыцарь", zhCN = "墓穴骑士阿特雷克斯", zhTW = "『墓地騎士』亞崔希斯"}, {{-336.9,-236,60.5}}, false, 145787, 0},
    {3312, 8, "Mana Wraith", {deDE = "Managespenst", esES = "Ánima de maná", esMX = "Ánima de maná", frFR = "Âme en peine de mana", koKR = "마나 망령", ptBR = "Aparição de Mana", ruRU = "Призрак магии", zhCN = "法力怨魂", zhTW = "法力怨靈"}, {}, false, 130220, 2},
    {3303, 9, "Shade of the Archmage", {deDE = "Schemen des Erzmagiers", esES = "Sombra del archimago", esMX = "Sombra del archimago", frFR = "Ombre de l’archimage", koKR = "대마법사의 망령", ptBR = "Vulto do Arquimago", ruRU = "Тень верховного мага", zhCN = "大法师之影", zhTW = "大法師之影"}, {{-351.2,-450.1,160}}, false, 130061, 0},
  },
  rares = {
  },
}
B[2970] = {
  bosses = {
    {3474, 1, "Zul'Alai", {frFR = "Zul’Alai", koKR = "줄알라이", ruRU = "Зул'алай", zhCN = "祖拉莱", zhTW = "祖爾阿萊"}, {{-2473.9,13313.7,-3.5}}, false, 144475, 0},
    {3475, 2, "Var'Taka", {frFR = "Var’Taka", koKR = "바르타카", ruRU = "Вар'така", zhCN = "瓦尔塔卡", zhTW = "伐塔卡"}, {{-2786.7,13528.4,-14}}, false, 144487, 0},
    {3476, 3, "Captain Dreadrise", {esES = "Capitán Alzapavor", esMX = "Capitán Alzapavor", frFR = "Capitaine Lèveffroi", koKR = "대장 드레드라이즈", ptBR = "Capitão Pavoral", ruRU = "Капитан Морожад", zhCN = "德雷德莱斯船长", zhTW = "懼湧船長"}, {{-2692.1,13104.9,-29}}, false, 142144, 0},
    {3478, 4, "Deathless Guardians", {deDE = "Unsterbliche Wächter", esES = "Guardianes inextinguibles", esMX = "Guardianes inextinguibles", frFR = "Gardiens impérissables", koKR = "죽지 않는 수호자", ptBR = "Guardiões Imorredouros", ruRU = "Неумирающие стражи", zhCN = "不死守护者", zhTW = "不滅的守護者"}, {{-3060.4,13324.2,-19}}, false, 0, 0},
    {3511, 5, "Primeval Elemental", {deDE = "Urtümlicher Elementar", esES = "Elemental primigenio", esMX = "Elemental primitivo", frFR = "Élémentaire primitif", koKR = "태고의 정령", ptBR = "Elemental Primevo", ruRU = "Первородный элементаль", zhCN = "原始元素", zhTW = "原初元素"}, {{-2615.7,13494.1,-58}}, false, 143898, 0},
    {3479, 6, "Min'loth the Serpent", {deDE = "Min'loth die Schlange", esES = "Min'loth la Serpiente", esMX = "Min'loth, la Serpiente", frFR = "Min’loth le Serpent", koKR = "독사 민로스", ptBR = "Min'loth, a Serpente", ruRU = "Мин'лот-Змей", zhCN = "毒蛇明洛斯", zhTW = "聖蛇米洛斯"}, {{-3316.1,13323.2,-5}}, false, 142322, 0},
  },
  rares = {
  },
}
B[2974] = {
  bosses = {
    {3315, 1, "Withermaw", {deDE = "Welkschlund", esES = "Faucemarchita", esMX = "Faucemarchita", frFR = "Flétrigueule", koKR = "마른아귀", ptBR = "Putrigórjeo", ruRU = "Сухозев", zhCN = "枯颌", zhTW = "枯萎之喉"}, {{-3479,-3705.5,299}}, false, 140708, 0},
    {3316, 2, "Impaan the Imprisoner", {deDE = "Impaan der Kerkermeister", esES = "Diapaan el Diabólico", esMX = "Diablaan, el Carcelero diabólico", frFR = "Diablaan l’Enfermeur", koKR = "간수 임판", ptBR = "Diabraan, o Diabrisionador", ruRU = "Бесаан Бесноватый", zhCN = "狱牢头鬼", zhTW = "『小鬼禁錮者』鬼潘"}, {{-3600,-3395.5,358}}, false, 130432, 0},
    {3327, 3, "Elder Shaman Bloodmane", {deDE = "Schamanenältester Bloodmane", esES = "Chamán anciano Melenasangre", esMX = "Anciano chamán Sangremelena", frFR = "Ancien chaman crin-de-sang", koKR = "장로 주술사 핏빛갈기", ptBR = "Xamã Ancião Jubassangue", ruRU = "Старейшина-шаман Кровогрив", zhCN = "长者萨满血鬃", zhTW = "薩滿長老血鬃"}, {{-2890.6,-3663.7,172}}, false, 130440, 0},
    {3322, 4, "Bonesnout the Unbroken", {deDE = "Knochenschnauze der Ungebrochene", esES = "Morrohueso el Inquebrantable", esMX = "Hocicóseo, el Irrompible", frFR = "Muflos l’Indompté", koKR = "꺾이지 않는 해골주둥이", ptBR = "Focinhosso, o Inquebrável", ruRU = "Костерыл Несломленный", zhCN = "不屈的白骨之吻", zhTW = "『不屈者』骨鼻"}, {{-3333.8,-3380.3,249}}, false, 130427, 0},
    {3334, 5, "Varrox Bleakhoof", {esES = "Varrox Pezuña Lúgubre", esMX = "Varrox Pezuñaumbría", frFR = "Varrox Mornesabot", koKR = "바록스 블릭후프", ptBR = "Varrox Execrasco", ruRU = "Варрокс Мутное Копыто", zhCN = "瓦罗克斯·暗蹄", zhTW = "瓦洛仕‧荒蹄"}, {{-2981.6,-3465.5,-57}}, false, 130447, 0},
    {3323, 6, "Blackmaw Behemoth", {deDE = "Behemoth des Schwarzschlunds", esES = "Behemoth Faucenegra", esMX = "Behemoth Faucenegra", frFR = "Béhémoth noiregueule", koKR = "검은아귀 거수", ptBR = "Beemote Bocanera", ruRU = "Исполин из клана Черночревов", zhCN = "黑喉巨兽", zhTW = "黑喉巨獸"}, {{-2966.2,-3495.9,141.5}}, false, 130436, 0},
    {3336, 7, "Unbound Spirit", {deDE = "Ungebundener Geist", esES = "Espíritu desvinculado", esMX = "Espíritu desligado", frFR = "Esprit délié", koKR = "속박 풀린 영혼", ptBR = "Espírito Desatado", ruRU = "Свободный дух", zhCN = "不羁之魂", zhTW = "無縛之靈"}, {{-2944,-3294.2,216.5}}, false, 131644, 0},
  },
  rares = {
  },
}
B[2981] = {
  bosses = {
    {3337, 1, "Bandalar, Summit Guardian", {deDE = "Bandalar, Hüter des Gipfels", esES = "Bandalar, Guardián de la Cima", esMX = "Bandalar, guardián de la cima", frFR = "Bandalar, gardien du sommet", koKR = "정상의 수호자 반달라", ptBR = "Bandalar, Guardião do Cume", ruRU = "Бандалар Страж Пика", zhCN = "班达拉尔，巅峰守卫", zhTW = "『峰頂守護者』邦達拉爾"}, {{-4843,5051,1194.6}}, false, 136071, 1},
    {3338, 2, "Old Gloomlurker", {deDE = "Alter Finsterlauerer", esES = "Viejo Acechapenumbras", esMX = "Antiguo acechador penumbroso", frFR = "Vieux Sombrerôdeur", koKR = "늙은 암울잠복자", ptBR = "Velho Espreitreva", ruRU = "Старый мглистый скрытень", zhCN = "老暮暗潜伏者", zhTW = "老幽潛者"}, {{-4611,4749,883.6}}, false, 140148, 1},
    {3339, 3, "Time-Lost Battalion", {deDE = "Zeitverlorenes Bataillon", esES = "Batallón Tiempo Perdido", esMX = "Batallón Perdido en el Tiempo", frFR = "Bataillon perdu dans le temps", koKR = "잃어버린 시간의 대대", ptBR = "Batalhão Perdido no Tempo", ruRU = "Затерянный во времени батальон", zhCN = "迷时军团", zhTW = "時光流逝軍團"}, {{-4147,5051,1145.6}}, false, 136165, 1},
    {3340, 4, "Sylvestris and Stormwraith", {deDE = "Sylvestris und Sturmgeist", esES = "Sylvestris y Tormentánima", esMX = "Sylvestris y Tempestánima", frFR = "Sylvestris et Voltombre", koKR = "실베스트리스와 폭풍망령", ptBR = "Sylvestris e Aparição da Tempestade", ruRU = "Сильвестра и Гиблошторм", zhCN = "希尔维斯翠丝与风暴怨灵", zhTW = "席兒維絲翠與暴風怨靈"}, {{-3851,5047,1190.6}}, false, 140306, 1},
    {3341, 5, "Priestess of the Eclipse", {deDE = "Priesterin der Finsternis", esES = "Sacerdotisa del Eclipse", esMX = "Sacerdotisa del Eclipse", frFR = "Prêtresse de l’éclipse", koKR = "월식의 여사제", ptBR = "Sacerdotisa do Eclipse", ruRU = "Жрица Затмения", zhCN = "月蚀女祭司", zhTW = "月蝕女祭司"}, {{-5009,5317,1251.7}}, false, 136065, 1},
    {3342, 6, "The Restoration of Ala'ro", {deDE = "Die Wiederherstellung von Ala'ro", esES = "El renacer de Ala'ro", esMX = "La restauración de Ala'ro", frFR = "La restauration d’Ala’ro", koKR = "알라로의 회복", ptBR = "A Restauração de Ala'ro", ruRU = "Восстановление Ала'ро", zhCN = "阿拉罗的复苏", zhTW = "阿萊洛的恢復"}, {{-5137,5607,1334.1}}, false, 138023, 1},
    {3343, 7, "Tracker Stillwind", {deDE = "Fährtenleser Stillwind", esES = "Rastreador Ventoleve", esMX = "Rastreador Ventoleve", frFR = "Pisteur Mortebrise", koKR = "추적자 스틸윈드", ptBR = "Rastreador Brisacalma", ruRU = "Следопыт Штиль", zhCN = "追踪者静风", zhTW = "追蹤者靜風"}, {{-5349,5531,1411.9}}, false, 136167, 1},
    {3344, 8, "Ancient of Decay", {deDE = "Urtum des Verfalls", esES = "Anciano de la Descomposición", esMX = "Anciano de la descomposición", frFR = "Ancien de la putréfaction", koKR = "부패의 고대정령", ptBR = "Anciente da Decomposição", ruRU = "Древо Гниения", zhCN = "腐朽古树", zhTW = "腐朽古樹"}, {{-4471,5053,1124.7}}, false, 137771, 1},
    {3345, 9, "Gharalis the Abyssal", {deDE = "Gharalis der Abgründige", esES = "Gharalis el Abisal", esMX = "Gharalis, el Abisal", frFR = "Gharalis l’Abyssal", koKR = "심연의 가랄리스", ptBR = "Gharalis, o Abissal", ruRU = "Гаралис Пучинный", zhCN = "深渊者加拉里斯", zhTW = "『深淵』嘉拉利斯"}, {{-4407,4907,446.6}}, false, 138177, 1},
    {3346, 10, "Kathris the Haunted", {deDE = "Kathris die Verwunschene", esES = "Kathris el Embrujado", esMX = "Kathris, la Atormentada", frFR = "Kathris la Hantée", koKR = "귀신 들린 카스리스", ptBR = "Kathris, a Assombrada", ruRU = "Катрис Одержимая", zhCN = "鬼影缠身的卡斯里斯", zhTW = "陰森的卡思莉絲"}, {{-3701,5365,373.4}}, false, 136184, 1},
    {3347, 11, "Council of Thorns", {deDE = "Rat der Dornen", esES = "Consejo de las Espinas", esMX = "Consejo de Espinas", frFR = "Conseil des Épines", koKR = "가시 의회", ptBR = "Concílio dos Espinhos", ruRU = "Совет Шипов", zhCN = "荆棘议会", zhTW = "荊棘議會"}, {{-5039,5049,1042}}, false, 136168, 1},
    {3348, 12, "Nythus the Dreambound", {deDE = "Nythus der Traumgebundene", esES = "Nythus el Vinculasueño", esMX = "Nythus, el Atasueños", frFR = "Nythus le Ligerêve", koKR = "꿈결속자 니투스", ptBR = "Nythus, o Atado aos Sonhos", ruRU = "Нифий Грань Сна", zhCN = "缚梦者尼苏斯", zhTW = "『夢縛者』奈瑟斯"}, {{-5059,5051,1022.8}}, false, 137726, 1},
    {3349, 13, "The Wild King", {deDE = "Der Wildniskönig", esES = "El Rey Salvaje", esMX = "El Rey Salvaje", frFR = "Le roi sauvage", koKR = "야생왕", ptBR = "O Rei Selvagem", ruRU = "Дикий Король", zhCN = "荒野之王", zhTW = "荒野之王"}, {}, false, 136172, 2},
  },
  rares = {
  },
}
B[2994] = {
  bosses = {
    {3403, 1, "Overseer Wrex", {deDE = "Aufseher Wrex", esES = "Sobrestante Wrex", esMX = "Sobrestante Wrex", frFR = "Surveillant Wrex", koKR = "감독관 렉스", ptBR = "Feitor Wrex", ruRU = "Надзиратель Рекс", zhCN = "狱监雷克斯", zhTW = "監督者瑞克斯"}, {{-2865.6,8883.9,15}}, false, 7914, 0},
    {3410, 2, "Tidemistress Ca'zass", {deDE = "Gezeitenherrin Ca'zass", esES = "Maestra de las mareas Ca'zass", esMX = "Ama de las mareas Ca'zass", frFR = "Maîtresse des marées Ca’zass", koKR = "해일여제 카자스", ptBR = "Senhora das Marés Ca'zass", ruRU = "Повелительница приливов Ка'засс", zhCN = "海潮主母卡扎斯", zhTW = "卡薩絲小姐"}, {{-2935.6,8797.4,20}}, false, 4973, 0},
    {3418, 3, "Katerina the Cleaner", {deDE = "Katerina die Aufräumerin", esES = "Katerina la Limpiadora", esMX = "Katerina, la Limpiadora", frFR = "Katerina la Nettoyeuse", koKR = "청소부 카테리나", ptBR = "Katerina, a Faxineira", ruRU = "Катерина Чистильщица", zhCN = "清道夫卡特琳娜", zhTW = "『清潔者』卡特莉娜"}, {{-2939.5,8807,8}}, false, 2317, 0},
    {3415, 4, "The Questioner", {deDE = "Der Verhörer", esES = "El Interrogador", esMX = "El interrogador", frFR = "L’Interrogateur", koKR = "심문관", ptBR = "O Questionador", ruRU = "Дознаватель", zhCN = "质问者", zhTW = "審問者"}, {{-2882.8,8762,15}}, false, 140092, 0},
    {3409, 5, "Blazeroar", {esES = "Rugellama", esMX = "Rugellamas", frFR = "Rugiflamme", koKR = "불길포효", ptBR = "Rugequeima", ruRU = "Пламеяра", zhCN = "烈焰咆哮者", zhTW = "燃吼"}, {{-2966.3,8863,8}}, false, 0, 0},
  },
  rares = {
  },
}
B[2998] = {
  bosses = {
    {3480, 1, "Saltspine", {deDE = "Salzrücken", esES = "Espinasal", esMX = "Salespina", frFR = "Seléchine", koKR = "소금가시", ptBR = "Salespino", ruRU = "Солеспин", zhCN = "盐脊", zhTW = "鹽脊"}, {{2083.3,3817.4,145}}, false, 144209, 0},
    {3481, 2, "Shadetooth", {deDE = "Schemenzahn", esES = "Sombradiente", esMX = "Dentumbra", frFR = "Dent-Sombre", koKR = "그늘이빨", ptBR = "Caninumbra", ruRU = "Тенезуб", zhCN = "暗齿", zhTW = "蔭牙"}, {{1969.3,3873.4,144}}, false, 144210, 0},
    {3644, 3, "Highland Horror", {deDE = "Hochlandschrecken", esES = "Horror de las Tierras Altas", esMX = "Horror de las Tierras Altas", frFR = "Horreur des hautes-terres", koKR = "고원 공포", ptBR = "Horror do Planalto", ruRU = "Ужас нагорья", zhCN = "高地恐魔", zhTW = "高地之懼"}, {}, false, 9010, 2},
    {3482, 4, "Relic Guardian", {deDE = "Reliktwächter", esES = "Guardián de reliquias", esMX = "Guardián de reliquias", frFR = "Gardien des reliques", koKR = "유물 수호자", ptBR = "Guardião da Relíquia", ruRU = "Страж реликвий", zhCN = "遗迹守卫者", zhTW = "聖物守護者"}, {{1902.8,4030.7,166}}, false, 144224, 0},
  },
  rares = {
  },
}
B[2999] = {
  bosses = {
    {3353, 1, "Witherfang", {deDE = "Welkzahn", esES = "Colmimarchito", esMX = "Marchitacolmillos", frFR = "Croc-Flétri", koKR = "쇠퇴송곳니", ptBR = "Sugapresa", ruRU = "Сухожвал", zhCN = "枯牙", zhTW = "枯萎之牙"}, {{-51,-1672.8,61}}, false, 144189, 0},
    {3357, 2, "The Abandoned", {deDE = "Der Verlassene", esES = "El Abandonado", esMX = "El Abandonado", frFR = "L’Abandonné", koKR = "버려진 자", ptBR = "O Abandonado", ruRU = "Покинутый", zhCN = "被遗弃者", zhTW = "被棄者"}, {{-357,-1596.2,62}}, false, 138667, 0},
    {3355, 3, "The Butcher", {deDE = "Der Schlächter", esES = "El Carnicero", esMX = "El Carnicero", frFR = "Le Boucher", koKR = "도살자", ptBR = "O Carniceiro", ruRU = "Мясник", zhCN = "屠夫", zhTW = "屠夫"}, {{-196.5,-1470.3,61}}, false, 144188, 0},
    {3408, 4, "Lordaeron Captain", {deDE = "Hauptmann von Lordaeron", esES = "Capitán de Lordaeron", esMX = "Capitán de Lordaeron", frFR = "Capitaine de Lordaeron", koKR = "로데론 부대장", ptBR = "Capitão de Lordaeron", ruRU = "Лордеронский капитан", zhCN = "洛丹伦上尉", zhTW = "羅德隆隊長"}, {{-415.8,-1767.2,63}}, false, 139050, 0},
    {3411, 5, "Viktor the Vile", {deDE = "Viktor der Üble", esES = "Viktor el Abyecto", esMX = "Viktor, el Vil", frFR = "Viktor le Vil", koKR = "비열한 빅토르", ptBR = "Viktor, o Vil", ruRU = "Виктор Вероломный", zhCN = "邪恶的维克多", zhTW = "邪惡的維多"}, {{-389.9,-1510,62}}, false, 139455, 0},
    {3412, 6, "Bjork", {koKR = "비요크", ruRU = "Бьорк", zhCN = "比约克", zhTW = "布喬克"}, {{-391.8,-1800,62}}, false, 144170, 0},
    {3354, 7, "Rath'mael", {frFR = "Rath’mael", koKR = "라스마엘", ruRU = "Рат'маэль", zhCN = "拉斯玛尔", zhTW = "拉斯梅爾"}, {{-310.9,-1547.5,62}}, false, 144175, 0},
  },
  rares = {
  },
}
B[3001] = {
  bosses = {
    {3498, 1, "Titanosaur", {deDE = "Titanosaurus", esES = "Titanosaurio", esMX = "Titanosaurio", frFR = "Titanosaure", koKR = "티타노사우루스", ptBR = "Titanossauro", ruRU = "Титанозавр", zhCN = "泰坦巨龙", zhTW = "泰坦龍"}, {{861,5657.1,21}}, false, 142989, 0},
    {3499, 2, "Ravasaur Hunters", {deDE = "Ravasaurusjäger", esES = "Ravasaurios cazadores", esMX = "Cazadores ravasaurios", frFR = "Ravasaures chasseurs", koKR = "갈퀴발톱 라바사우루스", ptBR = "Ravassauros Caçadores", ruRU = "Равазавры-охотники", zhCN = "暴掠龙猎手", zhTW = "狩獵暴掠龍"}, {{1655.7,5634.8,42}}, false, 0, 0},
    {3500, 3, "Thunderhoof", {esES = "Pezuñatrueno", esMX = "Pezuña Trueno", frFR = "Sabot-Tonnerre", koKR = "천둥발굽", ptBR = "Casco do Trovão", ruRU = "Громокопыт", zhCN = "雷蹄", zhTW = "雷蹄"}, {{1435.4,5919.5,7}}, false, 144514, 0},
    {3501, 4, "Venomridge", {deDE = "Giftkamm", esES = "Crestaveneno", esMX = "Cimaveneno", frFR = "Crête-venin", koKR = "맹독마루", ptBR = "Peçonhalta", ruRU = "Ядогорб", zhCN = "毒脊", zhTW = "毒脊"}, {{1240.4,5922.7,10}}, false, 144511, 0},
    {3507, 5, "Direhorn Matriarch", {deDE = "Terrorhornmatriarchin", esES = "Matriarca Cuernoatroz", esMX = "Matriarca cuernoatroz", frFR = "Matriarche navrecorne", koKR = "암컷 공포뿔", ptBR = "Matriarca Escornante", ruRU = "Дикорог-матриарх", zhCN = "恐角龙母", zhTW = "恐角龍族母"}, {{1721.5,5818.8,13}}, false, 144515, 0},
    {3503, 6, "Cinder", {deDE = "Zunder", esES = "Cenizas", esMX = "Ceniza", frFR = "Braise", koKR = "잉걸불", ptBR = "Brasa", ruRU = "Пепел", zhCN = "烈火", zhTW = "燼火"}, {{854.9,5901.9,112.5}}, false, 143035, 0},
    {3504, 7, "King Op", {deDE = "König Op", esES = "Rey Op", esMX = "Rey Op", frFR = "Roi Op", koKR = "왕 오프", ptBR = "Rei Op", ruRU = "Король Оп", zhCN = "奥普国王", zhTW = "歐普王"}, {}, false, 143129, 2},
    {3597, 8, "Snowtalon", {deDE = "Schneekralle", esES = "Garfanieve", esMX = "Garranieve", frFR = "Serre-neigeuse", koKR = "눈갈퀴", ptBR = "Garra-de-neve", ruRU = "Снежнокоготь", zhCN = "雪爪", zhTW = "雪爪"}, {{795.8,5440.2,21}}, false, 143122, 0},
    {3505, 9, "Bolt", {esES = "Rayo", esMX = "Rayo", frFR = "Fulguro", koKR = "쏜살", ptBR = "Seta", ruRU = "Электр", zhCN = "霹雳", zhTW = "螺栓"}, {{1215.3,5919.6,9}}, false, 143063, 0},
    {3600, 10, "Vitrix", {koKR = "비트릭스", ruRU = "Витрикс", zhCN = "翠鳞", zhTW = "維崔斯"}, {{1325.4,5552.1,34}}, false, 147098, 0},
    {3502, 11, "Nanaya", {koKR = "나나야", ruRU = "Нанайя", zhCN = "娜娜亚", zhTW = "娜娜雅"}, {{1583.8,5836.9,37}}, false, 143832, 0},
  },
  rares = {
  },
}
B[3039] = {
  bosses = {
    {3450, 1, "Slavecrusher Grox", {deDE = "Sklavenbrecher Grox", esES = "Machacaesclavos Grox", esMX = "Muelesclavos Grox", frFR = "Brise-esclave Grox", koKR = "노예파괴자 그록스", ptBR = "Grox Esmaga-escravos", ruRU = "Рабомучитель Грокс", zhCN = "碎奴者格罗克斯", zhTW = "碎奴者古羅斯"}, {{3860.4,7481,135}}, false, 141217, 0},
    {3452, 2, "Twilight Commander Zarmok", {deDE = "Twilight-Kommandant Zarmok", esES = "Comandante Crepuscular Zarmok", esMX = "Comandante Crepuscular Zarmok", frFR = "Commandant du Crépuscule Zarmok", koKR = "황혼의 사령관 자르모크", ptBR = "Comandante do Crepúsculo Zarmok", ruRU = "Сумеречный командир Зармок", zhCN = "暮光指挥官扎尔莫克", zhTW = "暮光指揮官札莫克"}, {{4059.8,7476.6,152}}, false, 141219, 0},
    {3453, 3, "Handler Ashka", {deDE = "Tierführerin Ashka", esES = "Cuidadora Ashka", esMX = "Líder bélica Ashka", frFR = "Dresseuse Ashka", koKR = "조련사 아쉬카", ptBR = "Domadora Ashka", ruRU = "Укротительница Ашка", zhCN = "驯兽师阿什卡", zhTW = "管理員艾絲卡"}, {{4453.5,7304.9,172.5}}, false, 141443, 0},
    {3449, 4, "Nar'gurk", {frFR = "Nar’gurk", koKR = "나르구르크", ruRU = "Нар'гурк", zhCN = "纳古克", zhTW = "納古克"}, {{4045.2,7305.4,262}}, false, 141215, 0},
    {3451, 5, "Overseer Mugg", {deDE = "Aufseher Mugg", esES = "Sobrestante Mugg", esMX = "Sobrestante Mugg", frFR = "Suzerain Mugg", koKR = "감독관 머그", ptBR = "Feitor Mugg", ruRU = "Надзиратель Магг", zhCN = "监工莫格", zhTW = "監督者馬戈"}, {{4573.1,6854.4,243}}, false, 141218, 0},
  },
  rares = {
  },
}
B[3052] = {
  bosses = {
    {3491, 1, "Chillhowl", {deDE = "Frostheuler", esES = "Aullido Gélido", esMX = "Aullahelada", frFR = "Froidhurle", koKR = "한기포효", ptBR = "Bradofrio", ruRU = "Хладовой", zhCN = "寒嚎", zhTW = "寒嘯"}, {{-247,-789,596.1}}, false, 141938, 1},
    {3483, 2, "Well of Sorrow", {deDE = "Brunnen des Kummers", esES = "Pozo de lamentos", esMX = "Pozo de lamento", frFR = "Puits du chagrin", koKR = "슬픔의 샘", ptBR = "Poço dos Lamentos", ruRU = "Купель скорби", zhCN = "悲伤之井", zhTW = "悲傷之井"}, {{-579,-1005,658.7}}, false, 144287, 1},
    {3484, 3, "Amethrax", {frFR = "Améthrax", koKR = "아메스랙스", ruRU = "Аметракс", zhCN = "阿梅斯拉克斯", zhTW = "紫晶雷克斯"}, {{-19,-779,639.4}}, false, 144670, 1},
    {3489, 4, "Khalith the Dreadspinner", {deDE = "Khalith die Schreckensspinnerin", esES = "Khalith la Tejepavor", esMX = "Khalith, la Hiladora de pavor", frFR = "Khalith la Tisseffroi", koKR = "공포직공 칼리스", ptBR = "Khalitha, a Girateia", ruRU = "Кхалит Ткачиха Ужаса", zhCN = "恐网者卡利斯", zhTW = "『驚懼紡織者』卡利斯"}, {{-285,-1219,529.3}}, false, 144154, 1},
    {3486, 5, "Elder Tangleclaw", {deDE = "Ältester Tangleclaw", esES = "Anciano Garranudo", esMX = "Anciano Zarpanudo", frFR = "Ancien Griffe-nouée", koKR = "장로 얽힌발톱", ptBR = "Ancião Garrosca", ruRU = "Старейшина Чащекоготь", zhCN = "长者纠爪", zhTW = "纏爪長者"}, {{23,-407,639.3}}, false, 145087, 1},
    {3485, 6, "Torment of the Sayaad", {deDE = "Qual der Sayaad", esES = "Tormento de los sayaad", esMX = "Tormento del sayaad", frFR = "Tourment des Sayaads", koKR = "세이야드의 고통", ptBR = "Tormento dos Sayaad", ruRU = "Мучения сайаадов", zhCN = "萨亚德的折磨", zhTW = "薩亞德的苦痛"}, {{113,-575,523.8}}, false, 105317, 1},
    {3487, 7, "Del'lynar Songwood", {deDE = "Del'lynar Sangholz", esES = "Del'lynar Melomadera", esMX = "Del'lynar Xilocanto", frFR = "Del’lynar Chantebois", koKR = "델리나르 송우드", ptBR = "Del'lynar Cantadeira", ruRU = "Дел'линар Лесная Песнь", zhCN = "德利纳尔·歌木", zhTW = "德萊納‧歌木"}, {{95,-983,523.9}}, false, 142070, 1},
    {3490, 8, "Sonya Darkhallow", {esES = "Sonya Sombrasanto", esMX = "Sonya Santoscuro", frFR = "Sonya Sanctombre", koKR = "소냐 다크할로우", ptBR = "Sonya Santumbra", ruRU = "Соня Священная Тьма", zhCN = "索尼娅·暗影之谷", zhTW = "宋雅‧暗聖"}, {{447,-1043,542.1}}, false, 142071, 1},
    {3488, 9, "Umbrinoth", {koKR = "움브리노스", ruRU = "Мраконот", zhCN = "翁布里诺斯", zhTW = "奧里諾斯"}, {{447,-1337,542.3}}, false, 144614, 1},
  },
  rares = {
  },
}
B[3065] = {
  bosses = {
    {3493, 1, "Faldrim Anvilmar", {esES = "Faldrim Yunquemar", esMX = "Faldrim Yunquemar", frFR = "Faldrim Courbenclume", koKR = "팔드림 앤빌마", ptBR = "Faldrim Sidermar", ruRU = "Фалдрим Старая Наковальня", zhCN = "法德林·安威玛尔", zhTW = "法爾椎‧安威瑪"}, {{-28.9,-46.4,500}}, false, 142826, 0},
    {3495, 2, "Infurnus", {koKR = "인퍼르누스", ruRU = "Инфурий", zhCN = "茵弗努斯", zhTW = "英弗努斯"}, {{165.5,-142.1,486}}, false, 0, 0},
    {3494, 3, "Plunder", {deDE = "Plünderung", esES = "Saqueo", esMX = "Saqueador", frFR = "Pillage", koKR = "약탈골렘", ptBR = "Butim", ruRU = "Крад", zhCN = "劫掠者", zhTW = "掠奪者"}, {{26.1,-160.4,500}}, false, 142840, 0},
    {3496, 4, "Durgen Dirgehammer", {esES = "Durgen Martillo Funesto", esMX = "Durgen Martillo de Endecha", frFR = "Durgen Mornemartel", koKR = "드루겐 더지해머", ptBR = "Durgen Martelúgubre", ruRU = "Дарген Сокрушающий Молот", zhCN = "杜根·挽锤", zhTW = "杜爾根‧戴格哈默"}, {{-0.2,-298,500}}, false, 142837, 0},
  },
  rares = {
  },
}
