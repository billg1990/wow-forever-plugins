-- Dungeon Maps · Misiones y botín de cada instancia
-- Un panel que se despliega sobre el lado derecho del mapa del atlas, con dos vistas:
--  · Misiones: un diario. A la izquierda, las de la mazmorra en tarjetas (de tu bando y tu clase);
--    a la derecha, la elegida en un pergamino: nivel, objetivo, previas, dónde empieza y dónde se
--    entrega (dentro: icono de la mazmorra que centra el plano; fuera: "Mostrar en el mapa", que
--    abre el mapa del juego con la marca y el punto de ruta), premios y el botón de compartir.
--    La elegida y las que llevas en el registro se marcan en los mapas (se puede quitar en opciones).
--  · Botín: lo que suelta cada jefe, en el orden de los encuentros, y lo mejor de los enemigos.
--    Nombre, icono y calidad los da el juego; Mayús+clic enlaza el objeto en el chat.
--
-- Datos: Data/Dungeons.lua (tools/find_quests_loot.py: cMaNGOS y Wowhead) para las
-- clásicas y las de Forever; lo que el addon aprende en el juego (QuestLearn.lua) se suma aquí.

local _, ns = ...
local Call, T = ns.Call, ns.T

local QL = {}
ns.QuestLoot = QL

-- ancho del panel: las misiones, una lista amplia; el botín, el diario entero sobre el mapa
local WIDTH = { quests = 690, loot = 640 }
local DONE = "Interface\\RaidFrame\\ReadyCheck-Ready"
-- hexágono de misión (PhotoCraft, Media/QuestHex.tga): fondo oscuro, filo amarillo con brillo azul
-- y el "!" (se coge) o el "?" (se entrega) de Blizzard; el "?" gris es el de una misión a medias
local HEX = "Interface\\AddOns\\DungeonMaps\\Media\\QuestHex"
local HEX_BANG, HEX_ASK = { 0, 0.5, 0, 1 }, { 0.5, 1, 0, 1 }
local FACTION_ICON = { "Interface\\FriendsFrame\\PlusManz-Alliance", "Interface\\FriendsFrame\\PlusManz-Horde" }
-- tono de las misiones y cadenas propias de Forever (las clásicas, sin tocar)
local FOREVER = { 0.45, 0.72, 1 }
local FOREVER_MIX = 0.38
local DISC = "Interface\\CHARACTERFRAME\\TempPortraitAlphaMask"
local AMBER = { 1, 0.74, 0.30 }
local GOLD = { 1, 0.82, 0.0 }
local QUALITY = {
  [0] = { 0.62, 0.62, 0.62 }, [1] = { 1, 1, 1 }, [2] = { 0.12, 1, 0 }, [3] = { 0, 0.44, 0.87 },
  [4] = { 0.64, 0.21, 0.93 }, [5] = { 1, 0.5, 0 },
}
local MARK = { world = 16, paper = 15, mini = 11 }
local HEX_MARK = { world = 26, paper = 24, mini = 16 }

QL.focus = {}           -- mapa -> misión elegida en el panel (se marca en todos los mapas)
local logSet = {}       -- misión -> true (en tu registro)
local logComplete = {}  -- misión -> true (lista para entregar)
local nextOf          -- misión -> { las que vienen detrás }, de todas las mazmorras (QL.Status)
local implied = {}    -- misión -> hecha por lo que vino después (se vacía con el registro)
local doneSet = {}      -- misión -> true/false (cache de completadas)
local drawers = {}      -- paneles abiertos (para repintar con los eventos)
local pools = {}        -- estilo -> { layer, pins }

---------------------------------------------------------------------------
-- Datos
---------------------------------------------------------------------------
-- Data/Dungeons.lua (tools/find_quests_loot.py) trae cada mazmorra con el esquema fijo
--   { name, mapID, levelRange, bosses = {{id, name, loot}}, quests = {{id, name, giverNPC, giverZone,
--     minLevel, prereqQuests, nextQuests}} } y sus campos de más; aquí se pasa una vez a las listas
-- cortas que usa el panel (las mismas que da QuestLearn con lo aprendido en el juego).
local EMPTY_LIST = {}
local function fromDungeons()
  if ns.QuestData or not ns.Dungeons then return end
  ns.QuestData, ns.LootData = {}, {}
  for mid, d in pairs(ns.Dungeons) do
    local qs = {}
    for i, q in ipairs(d.quests or EMPTY_LIST) do
      qs[i] = { q.id, q.level or q.minLevel or 0, q.minLevel or 0, q.side or 0, q.kind or "d",
        q.prereqQuests or EMPTY_LIST, q.name, q.lname or EMPTY_LIST,
        start = q.start, finish = q.finish, obj = q.obj, rew = q.rew, rewc = q.rewc, money = q.money, xp = q.xp,
        cls = q.cls, nextQuests = q.nextQuests,
        fv = q.fv, ev = q.ev }
    end
    if #qs > 0 then ns.QuestData[mid] = qs end
    local lo = { bosses = {}, trash = d.trash or {}, names = d.names or {} }
    local any = #lo.trash > 0
    for _, b in ipairs(d.bosses or EMPTY_LIST) do
      local rows = {}
      for k, item in ipairs(b.loot or EMPTY_LIST) do
        local pct = b.chance and b.chance[k] or nil
        rows[k] = { item, pct or nil, b.count and b.count[k] ~= 0 and b.count[k] or nil }
      end
      if #rows > 0 then lo.bosses[b.id] = rows; any = true end
    end
    if any then ns.LootData[mid] = lo end
  end
  -- de la tabla original ya solo se lee el nombre: el resto era una segunda copia (más de 1 MB)
  for mid, d in pairs(ns.Dungeons) do ns.Dungeons[mid] = { name = d.name } end
end
-- lista de misiones de un mapa: { id, nivel, mínimo, bando, "d"/"p", {previas}, título, {títulos},
--   start = {...}, finish = {...}, obj = {{x,y,z}...}, rew = {...}, learned = true? }
-- (los mapas se dibujan en cada fotograma: la mezcla se guarda hasta que algo cambie)
local merged = {}
local EMPTY = {}
fromDungeons()

local pickSpots   -- sitio de fuera del bando del jugador (más abajo)

local variants = { [6403] = 99435, [7498] = 84548, [7500] = 84549, [7499] = 84550,
  [7508] = 84556, [7509] = 84557 }
function QL.Quests(mid)
  local m = merged[mid]
  if m then return m end
  local base = ns.QuestData and ns.QuestData[mid]
  local extra = ns.QuestLearn and ns.QuestLearn.Quests(mid)
  if not extra or #extra == 0 then
    m = base or EMPTY
  else
    local seen = {}
    m = {}
    for _, q in ipairs(base or EMPTY) do m[#m + 1] = q; seen[q[1]] = #m end
    for id, alt in pairs(variants) do seen[alt] = seen[alt] or seen[id] end
    for _, q in ipairs(extra) do
      local i = seen[q[1]]
      if not i then
        m[#m + 1] = q
      else
        -- Completar una ficha publicada con sitios aprendidos sin mutar la base.
        local copy = {}
        for k, v in pairs(m[i]) do copy[k] = v end
        for _, role in ipairs({ "start", "finish" }) do
          local p, learned = copy[role], q[role]
          if learned and not p then
            copy[role] = learned
          elseif learned and p and p.id == learned.id and p.kind == learned.kind
              and not (p.i or p.o or p.w or p.pts) then
            local mergedPlace = {}
            for k, v in pairs(p) do mergedPlace[k] = v end
            for k, v in pairs(learned) do if mergedPlace[k] == nil then mergedPlace[k] = v end end
            copy[role] = mergedPlace
          end
        end
        if not copy.obj or #copy.obj == 0 then copy.obj = q.obj end
        m[i] = copy
      end
    end
  end
  pickSpots(m)
  merged[mid] = m
  return m
end

-- botín: { bosses = { [enc] = {{objeto, %|nil, veces}...} }, trash = {{objeto, %|nil, criatura, veces}...}, names }
function QL.Loot(mid)
  local base = ns.LootData and ns.LootData[mid]
  local extra = ns.QuestLearn and ns.QuestLearn.Loot(mid)
  if not extra then return base end
  if not base then return extra end
  local out = { bosses = {}, trash = {}, names = {} }
  for enc, items in pairs(base.bosses or {}) do out.bosses[enc] = items end
  for enc, items in pairs(extra.bosses or {}) do
    if not out.bosses[enc] then out.bosses[enc] = items
    else
      -- lo de Wowhead viene sin probabilidad: la del juego, si ya la hay, y lo que Wowhead no tenga
      local learned, list = {}, {}
      for _, it in ipairs(items) do learned[it[1]] = it end
      for _, it in ipairs(out.bosses[enc]) do
        list[#list + 1] = (learned[it[1]] and learned[it[1]][2]) and learned[it[1]] or it
        learned[it[1]] = nil
      end
      for _, it in ipairs(items) do if learned[it[1]] then list[#list + 1] = it end end
      out.bosses[enc] = list
    end
  end
  local have = {}
  for _, src in ipairs({ base, extra }) do
    for _, it in ipairs(src.trash or {}) do
      if not have[it[1]] then have[it[1]] = true; out.trash[#out.trash + 1] = it end
    end
    for npc, n in pairs(src.names or {}) do out.names[npc] = out.names[npc] or n end
  end
  return out
end

local function faction()
  local f = Call(UnitFactionGroup, "player")
  return f == "Alliance" and 1 or f == "Horde" and 2 or 0
end

-- Quien sale en varias zonas (la Feria de la Luna Negra va de Elwynn a Mulgore y Cima del Trueno;
-- los festivales, a las capitales) trae el resto en wa. Se pone en w el de las tierras de tu bando,
-- y en wAll todos, para la ficha. Las zonas de inicio y capitales de cada bando:
local ZONE_SIDE = {
  [1429] = 1, [1453] = 1, [1426] = 1, [1455] = 1, [1438] = 1, [1457] = 1, [1436] = 1, [1432] = 1,
  [1433] = 1, [1431] = 1, [1437] = 1, [1439] = 1, [1947] = 1,
  [1411] = 2, [1454] = 2, [1412] = 2, [1456] = 2, [1420] = 2, [1458] = 2, [1421] = 2, [1413] = 2, [1954] = 2,
}
local function bestSpot(p, me)
  if type(p) ~= "table" or type(p.wa) ~= "table" or not p.w then return end
  if not p.wAll then
    p.wAll = { p.w }
    for _, w in ipairs(p.wa) do p.wAll[#p.wAll + 1] = w end
  end
  local best = p.wAll[1]
  -- la Feria de la Luna Negra: donde esté ahora según el calendario (o adonde llegue la próxima)
  local DM = ns.Darkmoon
  p.dmf = DM and DM.IsFairePlace(p.wAll) or nil
  local fair = p.dmf and DM.PickSpot(p.wAll)
  if fair then
    best = fair
  elseif me ~= 0 then
    for _, w in ipairs(p.wAll) do
      if ZONE_SIDE[w[1]] == me then best = w break end
    end
  end
  p.w = best
end
function pickSpots(list)
  local me = faction()
  for _, q in ipairs(list or EMPTY) do
    bestSpot(q.start, me)
    bestSpot(q.finish, me)
  end
end

-- clases del juego como las guarda la misión en cls (sin cls, la hacen todas)
local CLASS_BIT = { WARRIOR = 1, PALADIN = 2, HUNTER = 4, ROGUE = 8, PRIEST = 16, DEATHKNIGHT = 32,
  SHAMAN = 64, MAGE = 128, WARLOCK = 256, MONK = 512, DRUID = 1024 }

local function myClass()
  local name, file = Call(UnitClass, "player")
  return file and CLASS_BIT[file], name, file
end

function QL.ClassName(file)
  local names = LOCALIZED_CLASS_NAMES_MALE
  return (type(names) == "table" and names[file]) or (file and (file:sub(1, 1) .. file:sub(2):lower())) or "?"
end
QL.CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }

-- clase adicional elegida en las opciones (db.extraClass): sus misiones de clase también se ven
local function extraClass()
  local file = ns.db and ns.db.extraClass
  if not (file and CLASS_BIT[file]) then return nil end
  local _, _, mine = myClass()
  if file == mine then return nil end
  return CLASS_BIT[file], QL.ClassName(file), file
end

local function hasBit(mask, b) return math.floor(mask / b) % 2 == 1 end

-- iconos de clase del juego (la hoja de la creación de personaje); las coordenadas, del cliente si las da
local CLASS_TEX = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local CLASS_COORDS = {
  WARRIOR = { 0, 0.25, 0, 0.25 }, MAGE = { 0.25, 0.49609375, 0, 0.25 }, ROGUE = { 0.49609375, 0.7421875, 0, 0.25 },
  DRUID = { 0.7421875, 0.98828125, 0, 0.25 }, HUNTER = { 0, 0.25, 0.25, 0.5 }, SHAMAN = { 0.25, 0.49609375, 0.25, 0.5 },
  PRIEST = { 0.49609375, 0.7421875, 0.25, 0.5 }, WARLOCK = { 0.7421875, 0.98828125, 0.25, 0.5 },
  PALADIN = { 0, 0.25, 0.5, 0.75 },
}
local function classCoords(file)
  local c = file and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[file]
  return (type(c) == "table" and c[4]) and c or CLASS_COORDS[file or ""]
end

-- ¿es de una clase? (la del jugador: las de las demás no se enseñan)
local function classQuest(q) return q.cls and q.cls > 0 and q.cls % 2048 ~= 2047 end

QL.ClassCoords = classCoords

-- clase con la que se enseña una misión de clase: la tuya, o la adicional de las opciones
-- (devuelve archivo, nombre y si es la tuya; nil si no es para ninguna de las dos)
local function questClass(q)
  if not classQuest(q) then return nil end
  local b, name, file = myClass()
  if not b then return nil end   -- clase aún desconocida: se enseña con las demás, sin sección
  if hasBit(q.cls, b) then return file, name, true end
  local eb, ename, efile = extraClass()
  if eb and hasBit(q.cls, eb) then return efile, ename, false end
  return nil
end
QL.QuestClass = questClass

local function forMe(q)
  local side, me = q[4] or 0, faction()
  if not (side == 0 or me == 0 or side == me) then return false end
  if not classQuest(q) or not myClass() then return true end
  return questClass(q) ~= nil
end
QL._forMe = forMe

-- ¿es de Forever? (no está en cMaNGOS; lo aprendido en el juego también lo es)
function QL.IsForever(q) return (q.fv or q.learned) and true or false end

-- color de una misión con el toque azul de Forever
function QL.Tint(q, r, g, b)
  if not QL.IsForever(q) then return r, g, b end
  local k = FOREVER_MIX
  return r + (FOREVER[1] - r) * k, g + (FOREVER[2] - g) * k, b + (FOREVER[3] - b) * k
end
QL.FOREVER = FOREVER

-- sombreado azul de Forever: un velo que se difumina (de abajo arriba; con fromTop, de arriba
-- abajo). En la página de pergamino va su silueta (FOREVER_SHADE_TEX); esto es el repuesto
local FOREVER_SHADE = { 0.16, 0.46, 1 }
local FOREVER_SHADE_TEX = "Interface\\AddOns\\DungeonMaps\\Media\\ForeverQuestShade"
QL.FOREVER_SHADE = FOREVER_SHADE
function QL.ForeverShade(t, alpha, fromTop)
  local c = FOREVER_SHADE
  t:SetColorTexture(1, 1, 1, 1)
  if CreateColor and t.SetGradient then
    local full, none = CreateColor(c[1], c[2], c[3], alpha or 0.5), CreateColor(c[1], c[2], c[3], 0)
    if fromTop then t:SetGradient("VERTICAL", none, full) else t:SetGradient("VERTICAL", full, none) end
  else
    t:SetColorTexture(c[1], c[2], c[3], (alpha or 0.5) * 0.4)
  end
  t.foreverShade = true
end

-- el logo de WoW Forever del propio cliente (atlas "logo-wow-forever"), suelto en un texto: las
-- misiones de Forever lo llevan delante del nombre (tarjetas, ventana flotante y ficha)
local FOREVER_LOGO = "logo-wow-forever"
local hasLogo
function QL.ForeverMark(size)
  if hasLogo == nil then
    hasLogo = (C_Texture and C_Texture.GetAtlasInfo and Call(C_Texture.GetAtlasInfo, FOREVER_LOGO)) and true or false
  end
  if not hasLogo then return "" end
  size = size or 14
  return ("|A:%s:%d:%d|a "):format(FOREVER_LOGO, size, size)
end
QL.FOREVER_LOGO = FOREVER_LOGO

-- ¿es de la Feria de la Luna Negra? (quien la da o la recoge va con la Feria, Elwynn y Mulgore).
-- Su icono: el del boleto de premio de la Feria del propio cliente (objeto 19182, archivo 134481)
QL.DMF_ICON = 134481
local function fairePlace(p)
  if type(p) ~= "table" then return false end
  if p.dmf ~= nil then return p.dmf and true or false end
  local DM = ns.Darkmoon
  if not (DM and DM.IsFairePlace and p.w and type(p.wa) == "table") then return false end
  local all = p.wAll or { p.w, unpack(p.wa) }
  return DM.IsFairePlace(all) and true or false
end
function QL.IsDarkmoon(q)
  return type(q) == "table" and (fairePlace(q.start) or fairePlace(q.finish)) or false
end
function QL.DarkmoonMark(size)
  size = size or 14
  return ("|T%d:%d:%d:0:0:64:64:5:59:5:59|t "):format(QL.DMF_ICON, size, size)
end

-- El atlas pide el recuento de todas sus tarjetas cada vez que se abre, y contarlas todas (bando, clase,
-- fiestas y profesiones de cada misión) en combate pasa del tiempo que el juego deja a un script
-- («script ran too long»). Se guarda hasta que cambia algo (QL.Refresh: misiones, nivel, profesiones,
-- opciones), cambian bando o clase, o pasa un minuto (las fiestas empiezan y acaban).
local countCache, countAt, countWho = {}, 0, nil
function QL.Count(mid)
  local now = GetTime and GetTime() or 0
  local _, _, file = myClass()
  local who = faction() .. ":" .. tostring(file) .. ":" .. tostring(ns.db and ns.db.extraClass)
  if now - countAt > 60 or now < countAt or who ~= countWho then
    wipe(countCache); countAt, countWho = now, who
  end
  local n = countCache[mid]
  if n then return n end
  n = 0
  for _, q in ipairs(QL.Quests(mid)) do if q[5] == "d" and forMe(q) and QL.Available(q) then n = n + 1 end end
  countCache[mid] = n
  return n
end

function QL.HasLoot(mid)
  local lo = QL.Loot(mid)
  return lo and (next(lo.bosses or {}) ~= nil or #(lo.trash or {}) > 0) or false
end

-- las que van bajo una cabecera plegada del registro no salen al recorrerlo: se pregunta por id
-- (una vez por actualización del registro)
local hiddenLog = {}    -- misión -> "log", "ready" o false
local function hiddenStatus(id)
  local h = hiddenLog[id]
  if h == nil then
    local CQ = C_QuestLog
    local on = (CQ and Call(CQ.IsOnQuest, id))
    if on == nil and GetQuestLogIndexByID then on = (Call(GetQuestLogIndexByID, id) or 0) > 0 end
    if on then
      local done = (CQ and Call(CQ.IsComplete, id)) or Call(IsQuestComplete, id)
      h = done and "ready" or "log"
    else
      h = false
    end
    hiddenLog[id] = h
  end
  return h or nil
end

local bookReward = { [84548] = 228464, [84549] = 228466, [84550] = 228465 }
local function activeID(id)
  local alt = variants[id]
  if alt and (logSet[alt] or (not logSet[id] and hiddenStatus(alt))) then return alt end
  return id
end
QL.ActiveID = activeID

local function refreshLog()
  wipe(logSet); wipe(logComplete); wipe(hiddenLog); wipe(implied)
  local CQ = C_QuestLog
  if CQ and CQ.GetNumQuestLogEntries and CQ.GetInfo then
    local n = Call(CQ.GetNumQuestLogEntries) or 0
    for i = 1, n do
      local info = Call(CQ.GetInfo, i)
      if info and not info.isHeader and info.questID then
        logSet[info.questID] = true
        if info.isComplete == 1 or info.isComplete == true then logComplete[info.questID] = true end
      end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    local n = Call(GetNumQuestLogEntries) or 0
    for i = 1, n do
      local _, _, _, isHeader, _, isComplete, _, qid = Call(GetQuestLogTitle, i)
      if not isHeader and qid then
        logSet[qid] = true
        if isComplete == 1 then logComplete[qid] = true end
      end
    end
  end
end

local function isDone(id)
  local d = doneSet[id]
  if d == nil then
    local CQ = C_QuestLog
    d = (CQ and Call(CQ.IsQuestFlaggedCompleted, id)) or Call(IsQuestFlaggedCompleted, id) or false
    doneSet[id] = d and true or false
  end
  return d
end

-- Hecha por lo que vino después: si llevas (o has hecho) una misión que la tiene de previa, o
-- de la que es la introductoria (QuestTips .bc), esta ya está hecha o pasada aunque el juego no la
-- marque (una introductoria que te saltaste ya no se puede coger). Así una cadena no sale a medias
-- con el paso 1 "por coger" y el 2 en tu registro.
-- (se monta aparte y se pone al final: QL.Quests puede repintar a mitad, la Feria al cambiar de sitio,
-- y ese repintado deja nextOf a nil)
local function buildNextOf()
  local built = {}
  local function add(a, b)
    if not (a and b) or a == b then return end
    local t = built[a]
    if not t then t = {}; built[a] = t end
    t[#t + 1] = b
  end
  for mid in pairs(ns.QuestData or {}) do
    for _, q in ipairs(QL.Quests(mid)) do
      for _, pid in ipairs(q[6] or EMPTY_LIST) do add(pid, q[1]) end
      for _, nid in ipairs(q.nextQuests or EMPTY_LIST) do add(q[1], nid) end
    end
  end
  for id, t in pairs(ns.QuestTips or {}) do
    if type(t) == "table" and t.bc then add(id, t.bc) end
  end
  nextOf = built
end
local rawStatus
local function impliedDone(id, depth)
  local v = implied[id]
  if v ~= nil then return v end
  if (depth or 0) > 12 then return false end
  if not nextOf then buildNextOf() end
  implied[id] = false          -- (datos en círculo: se corta)
  for _, n in ipairs(nextOf[id] or EMPTY_LIST) do
    if rawStatus(n) or impliedDone(n, (depth or 0) + 1) then implied[id] = true break end
  end
  return implied[id]
end
-- Variantes que comparten progreso en QuestV2 (71427). No combinar las cuatro
-- rotaciones de Pix, que tienen objetivos distintos aunque compartan el reinicio.
rawStatus = function(id)
  local alt = variants[id]
  if alt and logSet[alt] then return logComplete[alt] and "ready" or "log" end
  if logSet[id] then return logComplete[id] and "ready" or "log" end
  if alt then
    local on = hiddenStatus(alt)
    if on then return on end
  end
  if isDone(id) or (alt and isDone(alt)) then return "done" end
  return hiddenStatus(id)
end

-- "done", "ready" (lista para entregar), "log" o nil
function QL.Status(id)
  local st = rawStatus(id)
  if st then return st end
  if impliedDone(id) then return "done" end
  return nil
end
QL._forgetImplied = function() wipe(implied); nextOf = nil end

-- sitio que importa ahora de una misión: dónde se coge si no la llevas, dónde se entrega si la
-- llevas o está lista; { role = "start"|"finish", place = {...} } o nil (hecha o sin dato)
function QL.Spot(q)
  local st = QL.Status(q[1])
  if st == "done" then return nil end
  if not st then return q.start and { role = "start", place = q.start } or nil end
  return q.finish and { role = "finish", place = q.finish } or nil
end

local requested = {}
function QL.Title(q)
  local id = activeID(q[1])
  local CQ = C_QuestLog
  local t = CQ and (Call(CQ.GetTitleForQuestID, id) or Call(CQ.GetQuestInfo, id))
  if (not t or t == "") and CQ and CQ.RequestLoadQuestByID and not requested[id] then
    requested[id] = true
    Call(CQ.RequestLoadQuestByID, id)
  end
  if t and t ~= "" then return t end
  -- las que solo traen el id: el nombre lo pone el juego en cuanto lo carga
  local own = (q[8] and q[8][ns.LOCALE]) or q[7]
  return (own and own ~= "") and own or ("#" .. id)
end

local function levelColor(level)
  local c = level and Call(GetQuestDifficultyColor, level)
  if type(c) == "table" and c.r then return c.r, c.g, c.b end
  local me = Call(UnitLevel, "player") or 60
  local d = (level or me) - me
  if d >= 5 then return 1, 0.1, 0.1 elseif d >= 3 then return 1, 0.5, 0.25
  elseif d >= -2 then return 1, 0.82, 0 elseif d >= -8 then return 0.25, 0.75, 0.25 end
  return 0.5, 0.5, 0.5
end
QL.LevelColor = levelColor

local function itemInfo(id)
  local GI = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local name, link, quality, _, _, _, subType, _, equipLoc = Call(GI, id)
  local icon = Call(C_Item and C_Item.GetItemIconByID, id) or Call(GetItemIcon, id)
  return name, link, quality, icon or 134400, equipLoc, subType
end

-- objetos que el servidor no conoce: GET_ITEM_INFO_RECEIVED con success = false, o sin respuesta en
-- ITEM_WAIT segundos. Sus casillas no se pintan, para no dejar huecos con solo el número
local ITEM_WAIT = 8
local itemAsked, itemGone = {}, {}
local function itemKnown(id)
  if itemGone[id] then return false end
  if itemInfo(id) then return true end
  local now = Call(GetTime) or 0
  if not itemAsked[id] then
    itemAsked[id] = now
    Call(C_Item and C_Item.RequestLoadItemDataByID, id)
    if C_Timer and C_Timer.After then C_Timer.After(ITEM_WAIT + 0.5, function() QL.Refresh() end) end
    return true
  end
  return now - itemAsked[id] < ITEM_WAIT
end
local function knownItems(list)
  local out = {}
  for _, id in ipairs(list or {}) do if itemKnown(id) then out[#out + 1] = id end end
  return out
end
QL._itemGone = itemGone

local function pct(p)
  if not p then return "" end
  if p >= 10 then return ("%d %%"):format(math.floor(p + 0.5)) end
  if p >= 1 then return ("%.0f %%"):format(p) end
  return ("%.1f %%"):format(p)
end

-- nombre de un PNJ ("npc") u objeto ("go") en el idioma elegido (Data/NpcNames.lua), o el inglés
local function localName(kind, id, en)
  local t = ns.NpcNames and ns.NpcNames[kind] and ns.NpcNames[kind][id]
  if not t then return en end
  return t[ns.LOCALE] or (ns.LOCALE == "esMX" and t.esES) or en
end
QL.LocalName = localName

local function placeName(p)
  if not p then return nil end
  if p.kind == "item" then
    local name = itemInfo(p.id)
    return name or p.name or ("#" .. p.id)
  end
  return (p.lname and p.lname[ns.LOCALE]) or localName(p.kind, p.id, p.name)
end
QL.PlaceName = function(p) return placeName(p) end

local function zoneName(uiMap)
  local info = C_Map and Call(C_Map.GetMapInfo, uiMap)
  return info and info.name or nil
end

-- punto de ruta del juego (y de TomTom si está); siempre deja una línea en el chat
function QL.Waypoint(w, who)
  if not (w and w[1] and w[2] and w[3]) then return end
  local zone = zoneName(w[1]) or "?"
  local set = false
  if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates
    and (not C_Map.CanSetUserWaypointOnMap or Call(C_Map.CanSetUserWaypointOnMap, w[1])) then
    local point = Call(UiMapPoint.CreateFromCoordinates, w[1], w[2], w[3])
    if point and pcall(C_Map.SetUserWaypoint, point) then
      set = true
      -- dentro de una instancia no se sigue: el localizador necesita el seguimiento para sus anclas
      if not ns.CurrentInstance() and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
      end
    end
  end
  if TomTom and TomTom.AddWaypoint then
    set = pcall(TomTom.AddWaypoint, TomTom, w[1], w[2], w[3], { title = who, from = "Dungeon Maps" }) or set
  end
  ns.Print(T(set and "ql_waypoint_set" or "ql_waypoint_chat", who or "?", zone, w[2] * 100, w[3] * 100))
  return set
end

-- "Guiarme": adónde toca ir ahora con la misión. Sin cogerla, quien la da; en el registro, los
-- objetivos de dentro mientras no estén; hecha, quien la recoge. { w = {UiMap, x, y} } fuera (la
-- flecha de TomTom), { inside = true, pt } dentro (el plano de la mazmorra), nil si no hay adónde.
function QL.GuideTarget(q, mid)
  if type(q) ~= "table" then return nil end
  local st = QL.Status(q[1])
  if st == "done" then return nil end
  if st == "log" and q.obj and #q.obj > 0 then
    return { inside = true, pt = q.obj[1], role = "obj", who = T("ql_objective") }
  end
  local spot = QL.Spot(q)
  local p = spot and spot.place
  if not p then return nil end
  local who = placeName(p) or "?"
  local w = p.w and p.w[1] and p.w[2] and p.w[3] and p.w
  if p.i and (not w or (mid and ns.CurrentInstance() == mid)) then
    return { inside = true, pt = p.i, role = spot.role, who = who }
  end
  if w then return { w = w, role = spot.role, who = who, zone = zoneName(w[1]) } end
  -- en otra mazmorra: su plano en el atlas
  if p.o and ns.Maps and ns.Maps[p.o[1]] then
    return { inside = true, other = p.o[1], pt = { p.o[2], p.o[3], p.o[4] }, role = spot.role, who = who }
  end
  return nil
end

local guideUid   -- el punto de TomTom que puso "Guiarme" (se cambia por el nuevo)
function QL.Guide(q, mid, center)
  local t = QL.GuideTarget(q, mid)
  if not t then ns.Print(T("ql_guide_none")) return false end
  if t.other then
    ns.Print(T("ql_guide_inside", t.who, ns.MapName(t.other)))
    if ns.Atlas and ns.Atlas.ShowOnMap then ns.Atlas.ShowOnMap(t.other, nil, t.pt) end
    return true
  end
  if t.inside then
    -- TomTom no sirve dentro de las instancias: la marca va en el plano de la mazmorra
    if mid and ns.CurrentInstance() ~= mid then
      ns.Print(T("ql_guide_inside", t.who, (ns.Maps and ns.Maps[mid]) and ns.MapName(ns.Maps[mid]) or "?"))
    end
    if center then center(t.pt, q) end
    return true
  end
  local w = t.w
  local label = QL.Title(q) .. " · " .. t.who
  local tt = TomTom
  if type(tt) == "table" and type(tt.AddWaypoint) == "function" then
    if guideUid and type(tt.RemoveWaypoint) == "function" then pcall(tt.RemoveWaypoint, tt, guideUid) end
    local ok, uid = pcall(tt.AddWaypoint, tt, w[1], w[2], w[3], {
      title = label, from = "Dungeon Maps", persistent = false, crazy = true, minimap = true, world = true })
    if ok and uid then
      guideUid = uid
      if type(tt.SetCrazyArrow) == "function" then pcall(tt.SetCrazyArrow, tt, uid, 15, label) end
      ns.Print(T("ql_guide_tomtom", t.who, t.zone or "?", w[2] * 100, w[3] * 100))
      return true
    end
  end
  -- sin TomTom: el punto de ruta del juego (con su marca en pantalla, fuera de las instancias)
  local set = QL.Waypoint(w, t.who)
  ns.Print(T("ql_guide_get_tomtom"))
  return set
end
QL._guideUid = function() return guideUid end

---------------------------------------------------------------------------
-- Marcas en los mapas
---------------------------------------------------------------------------
local markedList = {}
local function marked(mid)
  local out = markedList
  wipe(out)
  local focus = QL.focus[mid]
  local auto = not (ns.db and ns.db.questMarks == false)
  -- y quienes dan otras misiones al lado de la elegida, con su marcador (QuestMarkers.lua)
  local QM = ns.QuestMarkers
  for _, q in ipairs(QL.Quests(mid)) do
    if q[1] == focus or (auto and logSet[activeID(q[1])]) or (QM and QM.ForQuest(q) and not QL.Status(q[1])) then
      out[#out + 1] = q
    end
  end
  return out
end

local function markTip(self)
  local m = self.mark
  if not (GameTooltip and m) then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(QL.Title(m.q), GOLD[1], GOLD[2], GOLD[3])
  local role = m.role == "obj" and T("ql_objective")
    or m.role == "start" and T("ql_giver", m.who or "?")
    or m.role == "finish" and T("ql_ender", m.who or "?")
    or T("ql_item_drops", m.who or "?")
  GameTooltip:AddLine(role, 0.9, 0.86, 0.78, true)
  local idx = m.role == "start" and ns.QuestMarkers and ns.QuestMarkers.ForQuest(m.q)
  if idx then
    GameTooltip:AddLine(T("ql_marker", ns.QuestMarkers.Inline(idx, 14) .. " " .. ns.QuestMarkers.Name(idx)),
      0.75, 0.75, 0.75, true)
  end
  local st = QL.Status(m.q[1])
  if st == "ready" then GameTooltip:AddLine(T("ql_ready"), 0.3, 0.9, 0.3)
  elseif st == "log" then GameTooltip:AddLine(T("ql_inlog"), 0.9, 0.82, 0.5) end
  GameTooltip:Show()
end

local function newMark(layer)
  local f = CreateFrame("Frame", nil, layer)
  f.disc = f:CreateTexture(nil, "ARTWORK", nil, 0)
  f.disc:SetTexture(DISC)
  f.ring = f:CreateTexture(nil, "ARTWORK", nil, 1)
  f.ring:SetTexture(DISC)
  f.icon = f:CreateTexture(nil, "ARTWORK", nil, 2)
  -- marcador de banda de quien la da (QuestMarkers.lua), encima del "!"
  f.raid = f:CreateTexture(nil, "OVERLAY")
  f.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
  f.raid:Hide()
  f.mark = {}
  f:EnableMouse(true)
  f:SetScript("OnEnter", markTip)
  f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  return f
end

local function styleMark(f, role, size, style)
  f:SetSize(size, size)
  if role == "start" or role == "finish" then
    -- hexágono: "!" donde se coge, "?" donde se entrega (gris si aún no está lista)
    local hs = HEX_MARK[style] or 24
    f:SetSize(hs, hs)
    f.disc:Hide(); f.ring:Hide()
    f.icon:Show()
    f.icon:SetTexture(HEX)
    f.icon:SetTexCoord(unpack(role == "start" and HEX_BANG or HEX_ASK))
    f.icon:ClearAllPoints(); f.icon:SetAllPoints()
  else
    -- objetivo: disco ámbar suave con el centro claro; sitio del objeto que la empieza, más pequeño
    local s = role == "obj" and 1 or 0.75
    f.disc:Show(); f.ring:Show(); f.icon:Hide()
    f.disc:ClearAllPoints(); f.disc:SetPoint("CENTER"); f.disc:SetSize(size * 1.5 * s, size * 1.5 * s)
    f.disc:SetVertexColor(AMBER[1], AMBER[2], AMBER[3], 0.28)
    f.ring:ClearAllPoints(); f.ring:SetPoint("CENTER"); f.ring:SetSize(size * 0.55 * s, size * 0.55 * s)
    f.ring:SetVertexColor(1, 0.9, 0.55, 0.95)
  end
end

function QL.HideAll(style)
  local p = pools[style]
  if p then for _, f in ipairs(p.pins) do f:Hide() end end
end

-- mismas reglas que Bosses.Draw: style "mini"/"world"/"paper", canvas con Project y FloorWeight
function QL.Draw(style, parent, canvas, level, round, mid)
  mid = mid or (canvas and ns.Bosses.MapID(canvas.map))
  local list = mid and canvas and canvas.map and marked(mid)
  if not list or #list == 0 then QL.HideAll(style) return end
  local p = pools[style]
  if not p then
    p = { pins = {} }
    p.layer = CreateFrame("Frame", nil, parent)
    pools[style] = p
  end
  if p.layer:GetParent() ~= parent then p.layer:SetParent(parent) end
  local f = canvas.frame
  p.layer:ClearAllPoints()
  p.layer:SetAllPoints(f)
  p.layer:SetFrameLevel(level)
  p.layer:Show()
  local hw, hh = (f:GetWidth() or 0) / 2, (f:GetHeight() or 0) / 2
  local r2 = (hw - 3) ^ 2
  local size = MARK[style] or 15
  local n = 0
  local function put(q, role, pt, who)
    if not pt or not pt[1] then return end
    local wgt = canvas:FloorWeight((pt[3] or 0) - 4, (pt[3] or 0) + 4)
    if wgt <= 0 then return end
    local dx, dy = canvas:Project(pt[1], pt[2], pt[3] or 0)
    if round then
      if dx * dx + dy * dy > r2 then return end
    elseif math.abs(dx) > hw + 8 or math.abs(dy) > hh + 8 then return end
    n = n + 1
    local m = p.pins[n]
    if not m then m = newMark(p.layer); p.pins[n] = m end
    if m.role ~= role or m.size ~= size then styleMark(m, role, size, style); m.role, m.size = role, size end
    m.mark.q, m.mark.role, m.mark.who = q, role, who
    m:ClearAllPoints()
    m:SetPoint("CENTER", p.layer, "CENTER", dx, -dy)
    m:SetAlpha(wgt < 1 and 0.4 or 1)
    -- "?" de una misión a medias: gris, como el del juego
    m.icon:SetDesaturated(role == "finish" and QL.Status(q[1]) ~= "ready")   -- (una marca reutilizada no queda gris)
    local idx = role == "start" and ns.QuestMarkers and ns.QuestMarkers.ForQuest(q)
    if idx then
      local rs = math.floor((m:GetWidth() or 24) * 0.62 + 0.5)
      m.raid:SetSize(rs, rs)
      m.raid:ClearAllPoints()
      m.raid:SetPoint("BOTTOM", m, "TOP", 0, -math.floor(rs * 0.3))
      m.raid:SetTexCoord(ns.QuestMarkers.Coords(idx))
      m.raid:Show()
    else
      m.raid:Hide()
    end
    m:Show()
  end
  for _, q in ipairs(list) do
    local st = QL.Status(q[1])
    -- según su estado: sin coger, dónde se coge; cogida o lista, dónde se entrega
    local spot = QL.Spot(q)
    local exact = spot and spot.place.i
    if st == "log" or (not exact and st ~= "ready") then
      for _, pt in ipairs(q.obj or {}) do put(q, "obj", pt) end
      if not st and q.start and q.start.pts then
        for _, pt in ipairs(q.start.pts) do put(q, "item", pt, placeName(q.start)) end
      end
    end
    if exact then put(q, spot.role, exact, placeName(spot.place)) end
  end
  for i = n + 1, #p.pins do p.pins[i]:Hide() end
end

---------------------------------------------------------------------------
-- Panel
---------------------------------------------------------------------------
-- objeto: tooltip y Mayús+clic
local function itemTip(owner, id, extra)
  if not GameTooltip then return end
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  if not pcall(GameTooltip.SetItemByID, GameTooltip, id) then
    GameTooltip:SetHyperlink("item:" .. id)
  end
  if extra then for _, l in ipairs(extra) do GameTooltip:AddLine(l, 0.85, 0.82, 0.75, true) end end
  GameTooltip:AddLine(T("ql_shift_link"), 0.55, 0.55, 0.55)
  GameTooltip:Show()
end

local function itemClick(id)
  local _, link = itemInfo(id)
  if link and HandleModifiedItemClick then HandleModifiedItemClick(link) end
end

-- cadena de previas de una misión, de la primera a la última (sin repetir)
local function chain(byID, q)
  local out, seen = {}, {}
  local function visit(x, depth)
    if depth > 12 then return end
    for _, pid in ipairs(x[6] or {}) do
      local p = byID[pid]
      -- las previas de otra clase o del otro bando no son camino para ti
      if p and not seen[pid] and forMe(p) then
        seen[pid] = true
        visit(p, depth + 1)
        out[#out + 1] = p
      end
    end
  end
  visit(q, 0)
  return out
end

---------------------------------------------------------------------------
-- Consejos de cada misión: los datos de Data/QuestTips.lua (cMaNGOS) y lo aprendido en el juego
-- (QuestLearn: cogerla o entregarla siendo fantasma, el tiempo, si se comparte), en frases del
-- idioma del jugador. Cada uno: { text, warn = true si hay que tenerlo en cuenta antes de ir }.
---------------------------------------------------------------------------
local STANDING_AT = { { 42000, 8 }, { 21000, 7 }, { 9000, 6 }, { 3000, 5 }, { 0, 4 }, { -3000, 3 }, { -6000, 2 } }
local STANDING_EN = { "Hated", "Hostile", "Unfriendly", "Neutral", "Friendly", "Honored", "Revered", "Exalted" }
-- línea de profesión -> hechizo de la profesión (su nombre, en el idioma del cliente)
local SKILL_SPELL = { [129] = 3273, [164] = 2018, [165] = 2108, [171] = 2259, [182] = 2366, [185] = 2550,
  [186] = 2575, [197] = 3908, [202] = 4036, [333] = 7411, [356] = 7620, [393] = 8613 }
local SKILL_EN = { [129] = "First Aid", [164] = "Blacksmithing", [165] = "Leatherworking", [171] = "Alchemy",
  [182] = "Herbalism", [185] = "Cooking", [186] = "Mining", [197] = "Tailoring", [202] = "Engineering",
  [333] = "Enchanting", [356] = "Fishing", [393] = "Skinning" }

local titleIndex
local function titleOf(id)
  if not titleIndex then
    titleIndex = {}
    for _, list in pairs(ns.QuestData or EMPTY_LIST) do
      for _, q in ipairs(list) do titleIndex[q[1]] = titleIndex[q[1]] or q end
    end
  end
  local q = titleIndex[id]
  if q then return QL.Title(q) end
  local CQ = C_QuestLog
  local t = CQ and Call(CQ.GetTitleForQuestID, id)
  return (type(t) == "string" and t ~= "") and t or ("#" .. id)
end

-- Previas que faltan: las de su lista que son para ti y aún no has entregado, mientras no la
-- tengas. Si una previa tiene alternativas (solo se puede hacer una) y hiciste otra, no falta.
-- Devuelve las misiones que faltan (vacía si ya se puede coger).
function QL.Blockers(q)
  local out = {}
  if type(q) ~= "table" or not q[6] or #q[6] == 0 or QL.Status(q[1]) then return out end
  if not titleIndex then titleOf(0) end
  local own = ns.QuestTips and ns.QuestTips[q[1]]
  for _, pid in ipairs(q[6]) do
    local p = titleIndex[pid]
    local tips = ns.QuestTips and ns.QuestTips[pid]
    -- la introductoria de esta (QuestTips .bc) no hace falta: solo te lleva hasta quien la da
    local crumb = tips and tips.bc == q[1]
    -- la que basta con llevarla en el registro (QuestTips .prelog): cuenta también cogida
    local st = QL.Status(pid)
    local held = own and own.prelog == pid and (st == "log" or st == "ready")
    if p and forMe(p) and not crumb and not held and st ~= "done" then
      local alt = false
      for _, x in ipairs(tips and tips.excl or EMPTY_LIST) do
        if QL.Status(x) == "done" then alt = true break end
      end
      if not alt then out[#out + 1] = p end
    end
  end
  return out
end

-- "A", "B" para los textos
local function quoted(list)
  local names = {}
  for i, p in ipairs(list) do names[i] = "\"" .. QL.Title(p) .. "\"" end
  return table.concat(names, ", ")
end
QL._quoted = quoted

local function standingName(value)
  local id = 1
  for _, s in ipairs(STANDING_AT) do if value >= s[1] then id = s[2] break end end
  local label = _G["FACTION_STANDING_LABEL" .. id]
  return (type(label) == "string" and label ~= "") and label or STANDING_EN[id]
end

local function factionName(f)
  local name = Call(GetFactionInfoByID, f)
  if type(name) ~= "string" or name == "" then
    local CR = C_Reputation
    local info = CR and Call(CR.GetFactionDataByID, f)
    name = type(info) == "table" and info.name or nil
  end
  return (type(name) == "string" and name ~= "") and name or ("#" .. f)
end

local function skillName(line)
  local sp = SKILL_SPELL[line]
  local name = sp and Call(GetSpellInfo, sp)
  if type(name) == "table" then name = name.name end
  if (type(name) ~= "string" or name == "") and sp and C_Spell then name = Call(C_Spell.GetSpellName, sp) end
  return (type(name) == "string" and name ~= "") and name or SKILL_EN[line] or ("#" .. line)
end

-- tus profesiones: nombre de la línea (en el idioma del cliente) -> nivel; false si el cliente no deja
-- leerlas. Se rehace con SKILL_LINES_CHANGED. El juego solo da las líneas de las cabeceras abiertas
-- en la ventana de habilidades: con una plegada, lo que no se ve no se sabe (partial)
local mySkills, partial
local function skillsKnown()
  if mySkills ~= nil then return mySkills end
  if type(GetNumSkillLines) ~= "function" or type(GetSkillLineInfo) ~= "function" then
    mySkills = false
    return mySkills
  end
  local ok, n = pcall(GetNumSkillLines)
  n = ok and tonumber(n) or 0
  -- (sin ninguna línea aún, antes de que carguen: no se guarda, se vuelve a mirar)
  if n <= 0 then return false end
  local known, cut = {}, false
  for i = 1, n do
    local okI, name, header, expanded, rank = pcall(GetSkillLineInfo, i)
    if okI and type(name) == "string" then
      if header then
        if not expanded then cut = true end
      else
        known[name] = tonumber(rank) or 0
      end
    end
  end
  mySkills, partial = known, cut
  return mySkills
end
function QL.ForgetSkills() mySkills = nil end

-- la profesión que pide la misión: nil si no pide ninguna; si la pide, { line, need, have, state }
-- con state "ok" (la tienes a ese nivel), "low" (por debajo), "none" (no la tienes) o "unknown"
function QL.SkillState(q)
  if type(q) ~= "table" then return nil end
  local t = ns.QuestTips and ns.QuestTips[q[1]]
  local sk = type(t) == "table" and t.skill
  if type(sk) ~= "table" or not sk[1] then return nil end
  local line, need = sk[1], sk[2] or 0
  local known = skillsKnown()
  if not known then return { line = line, need = need, have = 0, state = "unknown" } end
  local have = known[skillName(line)] or (SKILL_EN[line] and known[SKILL_EN[line]])
  if not have then return { line = line, need = need, have = 0, state = partial and "unknown" or "none" } end
  return { line = line, need = need, have = have, state = have >= need and "ok" or "low" }
end

-- icono de la profesión (el de su hechizo)
function QL.SkillIcon(line)
  local sp = SKILL_SPELL[line]
  if not sp then return nil end
  local tex = type(GetSpellTexture) == "function" and Call(GetSpellTexture, sp)
  if not tex and C_Spell and type(C_Spell.GetSpellTexture) == "function" then tex = Call(C_Spell.GetSpellTexture, sp) end
  return (type(tex) == "number" or type(tex) == "string") and tex or nil
end

local function duration(secs)
  local s = Call(SecondsToTime, secs)
  if type(s) == "string" and s ~= "" then return s end
  if secs >= 3600 then return ("%d h %d min"):format(math.floor(secs / 3600), math.floor(secs % 3600 / 60)) end
  return ("%d min"):format(math.max(1, math.floor(secs / 60 + 0.5)))
end

-- ¿se puede hacer ahora? (no lo es fuera de su fiesta o con la fase cerrada, ni sin la profesión
-- que pide o por debajo de su nivel). Las que no, no cuentan en ningún total
function QL.Available(q)
  -- (la que ya hiciste o llevas cuenta siempre, acabe o no su fiesta)
  local st = type(q) == "table" and QL.Status(q[1])
  if st == "done" or st == "log" or st == "ready" then return true end
  local S = ns.Seasons
  local ss = S and S.State(q)
  if ss and not ss.active then return false end
  local sk = QL.SkillState(q)
  if sk and (sk.state == "low" or sk.state == "none") then return false end
  return true
end

-- el icono de su fiesta (del calendario de la build), delante del nombre
function QL.HolidayMark(q, size)
  local H = type(q) == "table" and q.ev and ns.Holidays and ns.Holidays[q.ev]
  if not (H and H.icon) then return "" end
  size = size or 15
  return ("|T%d:%d:%d|t "):format(H.icon, size, size)
end

-- el icono de la profesión que pide, delante del nombre
function QL.SkillMark(q, size)
  local sk = QL.SkillState(q)
  local tex = sk and QL.SkillIcon(sk.line)
  if not tex then return "" end
  size = size or 15
  return ("|T%s:%d:%d|t "):format(tostring(tex), size, size)
end

local SEASON_OFF, SEASON_ON = { 0.72, 0.72, 0.78 }, { 0.95, 0.78, 0.40 }
local SKILL_COLOR = { ok = { 0.55, 0.85, 0.45 }, low = { 1, 0.7, 0.25 }, none = { 1, 0.42, 0.3 } }

-- fiesta o fase: texto, color y si va apagada
local function seasonText(ss)
  if not ss then return nil end
  if ss.active then
    if ss.kind == "holiday" and ss.ends then
      local S = ns.Seasons
      local left = S and S.Now() and (ss.ends - S.Now()) * 60
      if left and left > 0 then return T("ql_season_ends", duration(left)), SEASON_ON end
    end
    return nil
  end
  if ss.kind == "holiday" then
    local DM = ns.Darkmoon
    if ss.returns and DM and DM.DateText then return T("ql_season_back", DM.DateText(ss.returns)), SEASON_OFF, true end
    return T("ql_sec_season"), SEASON_OFF, true
  end
  return T(ss.unconfirmed and "ql_phase_unconfirmed" or "ql_phase_closed"), SEASON_OFF, true
end

-- profesión: texto, color y si va apagada
local function skillText(sk)
  if not sk or sk.state == "unknown" then return nil end
  if sk.state == "none" then return T("ql_prof_none"), SKILL_COLOR.none, true end
  return ("%d/%d"):format(sk.have, sk.need), SKILL_COLOR[sk.state], sk.state == "low" or nil
end

-- lo de debajo de la tarjeta por fiesta, fase o profesión (lo de temporada primero): texto, color, apagada
function QL.SeasonNote(q)
  local S = ns.Seasons
  local text, color, dim = seasonText(S and S.State(q))
  if text then return text, color, dim end
  return skillText(QL.SkillState(q))
end

function QL.Tips(q)
  local out = {}
  if type(q) ~= "table" then return out end
  local t = ns.QuestTips and ns.QuestTips[q[1]] or EMPTY_LIST
  local L = ns.QuestLearn and ns.QuestLearn.Tips and ns.QuestLearn.Tips(q[1]) or EMPTY_LIST
  local function add(text, warn) out[#out + 1] = { text = text, warn = warn or nil } end
  local function who(p) return (p and placeName(p)) or T("ql_tip_someone") end
  if L.ghost then add(T("ql_tip_ghost", who(q.start)), true) end
  if L.ghostEnd then add(T("ql_tip_ghost_end", who(q.finish)), true) end
  if t.escort then add(T("ql_tip_escort"), true) end
  local timed = L.timed or t.timed
  if timed then add(T("ql_tip_timed", duration(timed)), true) end
  if t.excl then
    local names = {}
    for _, id in ipairs(t.excl) do names[#names + 1] = "\"" .. titleOf(id) .. "\"" end
    add(T("ql_tip_excl", table.concat(names, ", ")), true)
  end
  local share = L.share
  if share == false or (share == nil and t.noshare) then add(T("ql_tip_noshare")) end
  if t.src then
    local name = itemInfo(t.src)
    add(T("ql_tip_src", name and ("[" .. name .. "]") or ("#" .. t.src)))
  end
  if t.bc then add(T("ql_tip_bc", titleOf(t.bc))) end
  if t.rep then add(T("ql_tip_rep", standingName(t.rep[2] or 0), factionName(t.rep[1]))) end
  if t.skill then add(T("ql_tip_skill", skillName(t.skill[1]), t.skill[2] or 0)) end
  if q[1] == 94973 or q[1] == 94980 then add(T("ql_dropped_by", "Tunk")) end
  if q[1] == 93314 then
    local z = ns.Zones and ns.Zones[2981]
    local names = {}
    for _, id in ipairs({ 16590, 16805, 16587 }) do
      local n = z and z.names and z.names[id]
      if n then names[#names + 1] = (n[2] and n[2][ns.LOCALE]) or n[1] end
    end
    if #names > 0 then add(table.concat(names, " · ")) end
  end
  if q[1] == 96075 or q[1] == 96076 or q[1] == 96087 or q[1] == 96088 then
    add(T("ql_tip_rotation"))
  elseif t.rpt then add(T("ql_tip_rpt")) end
  return out
end

-- tipo de misión, para la etiqueta de su tarjeta: { {texto, color}, ... } por importancia. Los
-- de los datos (introductoria, escolta, con tiempo, repetible) y la etiqueta que dé el juego
-- (élite, mazmorra, banda...) si la tiene; la clase y Forever ya se ven en la tarjeta
local TYPE_COLOR = {
  tag = { 0.95, 0.78, 0.40 }, bc = { 0.45, 0.88, 0.72 }, escort = { 1, 0.62, 0.30 },
  timed = { 1, 0.48, 0.42 }, rpt = { 0.62, 0.90, 1 },
}
function QL.QuestTypes(q)
  local out = {}
  if type(q) ~= "table" then return out end
  local t = ns.QuestTips and ns.QuestTips[q[1]] or EMPTY_LIST
  local L = ns.QuestLearn and ns.QuestLearn.Tips and ns.QuestLearn.Tips(q[1]) or EMPTY_LIST
  local CQ = C_QuestLog
  local info = CQ and Call(CQ.GetQuestTagInfo, activeID(q[1]))
  local tag = type(info) == "table" and info.tagName
  local tagID = type(info) == "table" and info.tagID
  -- "Mazmorra" (81) y "Banda" (62) sobran: todas las de este panel lo son
  if type(tag) == "string" and tag ~= "" and tagID ~= 81 and tagID ~= 62 then
    out[#out + 1] = { tag, TYPE_COLOR.tag }
  end
  if t.bc then out[#out + 1] = { T("qtype_bc"), TYPE_COLOR.bc } end
  if t.escort then out[#out + 1] = { T("qtype_escort"), TYPE_COLOR.escort } end
  if L.timed or t.timed then out[#out + 1] = { T("qtype_timed"), TYPE_COLOR.timed } end
  if t.rpt then out[#out + 1] = { T("qtype_rpt"), TYPE_COLOR.rpt } end
  return out
end

-- icono de misión según su estado: textura, coordenadas, gris (hecha), apagado (a medias)
-- hecha: verde (con el tick verde del juego de icono)
local DONE_INK = { 0.46, 0.82, 0.40 }
QL.DONE_INK = DONE_INK

local function statusIcon(id)
  local st = QL.Status(id)
  if st == "done" then return DONE, nil, true end
  if st == "ready" then return HEX, HEX_ASK end
  if st == "log" then return HEX, HEX_ASK, nil, true end
  return HEX, HEX_BANG
end
QL.StatusIcon = statusIcon

-- el punto en el que se centra el mapa al elegir una misión: quien la da o la recoge si está
-- dentro (sin llevarla), o su primer objetivo
function QL.FocusPoint(q)
  local spot = QL.Spot(q)
  local exact = spot and spot.place.i
  if exact and QL.Status(q[1]) ~= "log" then return exact end
  if q.obj and q.obj[1] then return q.obj[1] end
  if q.start and q.start.pts and q.start.pts[1] then return q.start.pts[1] end
  return exact
end
QL.HEX, QL.HEX_BANG, QL.HEX_ASK, QL.FACTION_ICON = HEX, HEX_BANG, HEX_ASK, FACTION_ICON

local function questTip(q)
  return function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(QL.Title(q), GOLD[1], GOLD[2], GOLD[3])
    if (q[2] or 0) > 0 then GameTooltip:AddLine(T("ql_level", q[2], q[3] or 0), 0.85, 0.82, 0.75) end
    if q[4] == 1 then GameTooltip:AddLine(T("ql_alliance"), 0.45, 0.6, 1)
    elseif q[4] == 2 then GameTooltip:AddLine(T("ql_horde"), 1, 0.35, 0.3) end
    if QL.IsForever(q) then GameTooltip:AddLine(QL.ForeverMark(14) .. T("ql_forever"), FOREVER[1], FOREVER[2], FOREVER[3]) end
    if QL.IsDarkmoon(q) then GameTooltip:AddLine(QL.DarkmoonMark(14) .. T("ql_dmf_quest"), 0.85, 0.55, 0.95) end
    -- su fiesta o fase y cómo está; la profesión que pide y tu nivel
    local ss = ns.Seasons and ns.Seasons.State(q)
    if ss then
      local name = (ss.kind == "holiday" and ns.Seasons.HolidayName(ss.id)) or ss.name or T("ql_sec_season")
      local txt, c = seasonText(ss)
      c = c or SEASON_ON
      GameTooltip:AddLine(QL.HolidayMark(q, 14) .. name .. (txt and (": " .. txt) or ""), c[1], c[2], c[3], true)
    end
    local sk = QL.SkillState(q)
    local skTxt, skC = skillText(sk)
    if skTxt then GameTooltip:AddLine(QL.SkillMark(q, 14) .. skillName(sk.line) .. ": " .. skTxt, skC[1], skC[2], skC[3]) end
    -- su tipo (introductoria, escolta, con tiempo, repetible, élite...), en una línea
    local kinds = QL.QuestTypes(q)
    if #kinds > 0 then
      local names = {}
      for i, k in ipairs(kinds) do names[i] = k[1] end
      local c = kinds[1][2]
      GameTooltip:AddLine(table.concat(names, "  ·  "), c[1], c[2], c[3])
    end
    local cfile, cname, mine = questClass(q)
    if cfile then
      local cc = RAID_CLASS_COLORS and RAID_CLASS_COLORS[cfile]
      if mine or not cc then GameTooltip:AddLine(T("ql_class_quest", cname or "?"), ns.PlayerClassColor())
      else GameTooltip:AddLine(T("ql_class_quest", cname or "?"), cc.r, cc.g, cc.b) end
    end
    local spot = QL.Spot(q)
    if spot then
      local where = spot.place.i and T("ql_inside") or (spot.place.w and zoneName(spot.place.w[1]))
        or (spot.place.o and ns.MapName(spot.place.o[1])) or nil
      if where == "" then where = nil end
      local line = T(spot.role == "start" and "ql_giver" or "ql_ender", placeName(spot.place) or "?")
      GameTooltip:AddLine(where and (line .. "  ·  " .. where) or line, 0.85, 0.82, 0.75, true)
    end
    if q[5] == "p" then GameTooltip:AddLine(T("ql_is_prereq"), 0.7, 0.7, 0.7, true) end
    local st = QL.Status(q[1])
    if st == "done" then GameTooltip:AddLine(T("ql_done"), 0.5, 0.9, 0.5)
    elseif st == "ready" then GameTooltip:AddLine(T("ql_ready"), 0.3, 0.9, 0.3)
    elseif st == "log" then GameTooltip:AddLine(T("ql_inlog"), 0.9, 0.82, 0.5) end
    local blk = QL.Blockers(q)
    if #blk > 0 then GameTooltip:AddLine(T("ql_locked", quoted(blk)), 1, 0.35, 0.25, true) end
    if q.learned then GameTooltip:AddLine(T("ql_learned"), 0.6, 0.6, 0.6, true) end
    -- consejos: los que hay que saber antes de ir, en naranja; los demás, apagados
    for _, tip in ipairs(QL.Tips(q)) do
      if tip.warn then GameTooltip:AddLine("! " .. tip.text, 1, 0.55, 0.2, true)
      else GameTooltip:AddLine("· " .. tip.text, 0.75, 0.72, 0.65, true) end
    end
    GameTooltip:AddLine(T("ql_click_mark"), 0.55, 0.55, 0.55)
    GameTooltip:Show()
  end
end

local function bossName(m)
  return (m.lname and m.lname[ns.LOCALE]) or m.name or "?"
end

-- hueco y tipo del objeto ("Mano derecha · Espada"), como lo nombra el juego
local function itemKind(id)
  local _, _, _, _, loc, sub = itemInfo(id)
  local slot = loc and loc ~= "" and _G[loc] or nil
  if type(slot) ~= "string" then slot = nil end
  if type(sub) ~= "string" or sub == "" then sub = nil end
  if slot and sub and sub ~= slot then return slot .. "  ·  " .. sub end
  return slot or sub or ""
end

-- ¿suelta algo esa criatura rara? (su botín está entre lo de los enemigos)
function QL.RareHasLoot(mid, id)
  local lo = mid and id and QL.Loot(mid)
  for _, it in ipairs(lo and lo.trash or {}) do if it[3] == id then return true end end
  return false
end

-- Diario de botín: a la izquierda los jefes en orden (y los enemigos de la instancia), a la
-- derecha el elegido con sus objetos en tarjetas
local function lootEntries(mid)
  local out = {}
  local lo = QL.Loot(mid)
  if not lo then return out end
  local bosses, rares, rareOf = {}, {}, {}
  for _, m in ipairs(ns.Bosses.List(mid)) do
    if m.kind == "boss" and m.enc and lo.bosses and lo.bosses[m.enc] then
      if m.rare then rares[#rares + 1] = m else bosses[#bosses + 1] = m end
    elseif m.kind == "rare" and m.id then
      rareOf[m.id] = m
    end
  end
  table.sort(bosses, function(a, b) return (a.order or 999) < (b.order or 999) end)
  for _, m in ipairs(bosses) do
    local items = {}
    for _, it in ipairs(lo.bosses[m.enc]) do items[#items + 1] = { it[1], it[2], it[3] } end
    out[#out + 1] = { key = "b" .. m.enc, name = bossName(m), order = m.order, display = m.display,
      dead = ns.Bosses.IsKilled and ns.Bosses.IsKilled(m.enc), items = items }
  end
  -- los raros, aparte y detrás de los bosses: los encuentros raros (Skul...) y las criaturas raras
  -- con botín propio, que se saca de lo de los enemigos
  local first = #out + 1
  for _, m in ipairs(rares) do
    local items = {}
    for _, it in ipairs(lo.bosses[m.enc]) do items[#items + 1] = { it[1], it[2], it[3] } end
    out[#out + 1] = { key = "b" .. m.enc, name = bossName(m), display = m.display, rare = true,
      dead = ns.Bosses.IsKilled and ns.Bosses.IsKilled(m.enc), items = items }
  end
  local byRare, order = {}, {}
  for _, it in ipairs(lo.trash or {}) do
    local m = rareOf[it[3]]
    if m then
      if not byRare[m] then byRare[m] = {}; order[#order + 1] = m end
      local t = byRare[m]
      t[#t + 1] = { it[1], it[2], it[4] }
    end
  end
  for _, m in ipairs(order) do
    out[#out + 1] = { key = "r" .. m.id, name = bossName(m), display = m.display, rare = true, items = byRare[m] }
  end
  if out[first] then out[first].rareHead = true end
  if lo.trash and #lo.trash > 0 then
    local items = {}
    for _, it in ipairs(lo.trash) do
      if not rareOf[it[3]] then
        local c = lo.names and lo.names[it[3]]
        local who = c and ((c[2] and c[2][ns.LOCALE]) or localName("npc", it[3], c[1]))
        items[#items + 1] = { it[1], it[2], it[4], who and { T("ql_dropped_by", who) } or nil }
      end
    end
    if #items > 0 then out[#out + 1] = { key = "trash", name = T("ql_trash"), trash = true, items = items } end
  end
  return out
end

local BOSS_H, CARD_H, CARD_GAP = 50, 46, 4
local TRASH_ICON = "Interface\\Icons\\INV_Misc_Bag_10"
local SKULL = { "Interface\\AddOns\\DungeonMaps\\Media\\Icons", { 0.75, 1, 0.5, 0.75 } }
local RING = "talents-main-ring-c60"

-- pieza de Forever: de las hojas del addon (Data/ForeverArt.lua); si no está, el atlas del juego
local function useAtlas(t, name)
  if ns.SetForeverArt(t, name) then return true end
  if not (t and t.SetAtlas) then return false end
  if C_Texture and C_Texture.GetAtlasInfo and not C_Texture.GetAtlasInfo(name) then return false end
  return pcall(t.SetAtlas, t, name, false) and true or false
end

-- retrato redondo con aro de bronce de Forever (o un canto liso si falta el atlas)
local function medallion(parent, size)
  local m = CreateFrame("Frame", nil, parent)
  m:SetSize(size, size)
  m.back = m:CreateTexture(nil, "BACKGROUND")
  m.back:SetAllPoints()
  m.back:SetTexture(DISC)
  m.back:SetVertexColor(0.05, 0.04, 0.03, 1)
  -- tres texturas: el retrato (ya redondo), la bolsa de los enemigos recortada en círculo (la
  -- máscara se pone una vez: con máscara el cliente ya no deja tocar las coordenadas) y la calavera
  m.pic = m:CreateTexture(nil, "ARTWORK")
  m.pic:SetPoint("TOPLEFT", 1, -1); m.pic:SetPoint("BOTTOMRIGHT", -1, 1)
  m.icon = m:CreateTexture(nil, "ARTWORK")
  m.icon:SetAllPoints(m.pic)
  m.icon:SetTexture(TRASH_ICON)
  if not (m.icon.SetMask and pcall(m.icon.SetMask, m.icon, DISC)) then
    m.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
  m.skull = m:CreateTexture(nil, "ARTWORK")
  m.skull:SetPoint("TOPLEFT", size * 0.14, -size * 0.14)
  m.skull:SetPoint("BOTTOMRIGHT", -size * 0.14, size * 0.14)
  m.skull:SetTexture(SKULL[1])
  m.skull:SetTexCoord(unpack(SKULL[2]))
  m.ring = m:CreateTexture(nil, "OVERLAY")
  m.ring:SetPoint("CENTER")
  m.ringAtlas = useAtlas(m.ring, RING)
  if m.ringAtlas then
    m.ring:SetSize(size * 1.62, size * 1.62)
  else
    m.ring:SetSize(size + 4, size + 4)
    m.ring:SetTexture(DISC)
    m.ring:SetVertexColor(0.80, 0.60, 0.30, 1)
    m.ring:SetDrawLayer("BORDER")
  end
  function m:SetEntry(e)
    local has = not e.trash and e.display and e.display > 0 and SetPortraitTextureFromCreatureDisplayID
      and pcall(SetPortraitTextureFromCreatureDisplayID, self.pic, e.display) and true or false
    self.pic:SetShown(has)
    self.icon:SetShown(e.trash and true or false)
    self.skull:SetShown(not has and not e.trash)
    local dead = e.dead and true or false
    self.pic:SetDesaturated(dead); self.skull:SetDesaturated(dead)
    -- los raros con el aro plateado
    if e.rare then self.ring:SetVertexColor(0.78, 0.86, 1, 1)
    elseif not self.ringAtlas then self.ring:SetVertexColor(0.80, 0.60, 0.30, 1)
    else self.ring:SetVertexColor(1, 1, 1, 1) end
  end
  return m
end

local function bossTip(self)
  local e = self.entry
  if not (GameTooltip and e) then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  GameTooltip:SetText(e.name, AMBER[1], AMBER[2], AMBER[3])
  if e.order then GameTooltip:AddLine(T("boss_n", e.order), 0.85, 0.82, 0.75) end
  if e.rare then GameTooltip:AddLine(T("rare"), 0.78, 0.86, 1) end
  GameTooltip:AddLine(T("ql_items_n", #e.items), 0.85, 0.82, 0.75)
  if e.dead then GameTooltip:AddLine(T("boss_defeated"), 0.6, 0.6, 0.6) end
  GameTooltip:Show()
  if e.display and ns.BossModel then ns.BossModel.Show(self, e.display, "boss") end
end

local function bossButton(d, i)
  local J = d.journal
  local b = J.bossBtns[i]
  if b then return b end
  local UI = ns.UI
  b = CreateFrame("Button", nil, J.bosses.child)
  b:SetHeight(BOSS_H)
  b.sel = b:CreateTexture(nil, "BACKGROUND")
  b.sel:SetAllPoints()
  if not useAtlas(b.sel, "options_list_hover-c60") then b.sel:SetColorTexture(1, 0.8, 0.4, 0.16) end
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetAllPoints()
  b.hl:SetColorTexture(1, 0.85, 0.45, 0.08)
  b.medal = medallion(b, 34)
  b.medal:SetPoint("LEFT", 12, 0)
  b.num = b:CreateFontString(nil, "OVERLAY")
  b.num:SetFont(ns.FONT_TEXT or "Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
  b.num:SetPoint("BOTTOMRIGHT", b.medal, "BOTTOMRIGHT", 4, -3)
  b.num:SetTextColor(1, 0.92, 0.7)
  b.done = b:CreateTexture(nil, "OVERLAY")
  b.done:SetSize(14, 14)
  b.done:SetPoint("TOPRIGHT", b.medal, "TOPRIGHT", 4, 4)
  b.done:SetTexture(DONE)
  b.name = UI.label(b, 13, UI.INK)
  b.name:SetPoint("LEFT", b.medal, "RIGHT", 12, 0)
  b.name:SetPoint("RIGHT", -6, 0)
  b.name:SetJustifyH("LEFT")
  b.name:SetWordWrap(true)
  b:SetScript("OnEnter", bossTip)
  b:SetScript("OnLeave", function(self)
    if GameTooltip then GameTooltip:Hide() end
    if ns.BossModel then ns.BossModel.Hide(self) end
  end)
  b:SetScript("OnClick", function(self)
    if not self.entry then return end
    ns.UI.click()
    d.lootSel[d.mid] = self.entry.key
    d.journal.items.SetScroll(0)
    d.dirty = true
  end)
  J.bossBtns[i] = b
  return b
end

local function itemCard(d, i)
  local J = d.journal
  local c = J.cards[i]
  if c then return c end
  local UI = ns.UI
  c = CreateFrame("Button", nil, J.items.child)
  c:SetHeight(CARD_H)
  c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  c.bg = c:CreateTexture(nil, "BACKGROUND")
  c.bg:SetAllPoints()
  c.bg:SetColorTexture(1, 0.85, 0.5, 0.045)
  c.hl = c:CreateTexture(nil, "HIGHLIGHT")
  c.hl:SetAllPoints()
  c.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
  -- casilla: canto del color de la calidad, el icono dentro
  c.edge = c:CreateTexture(nil, "BORDER")
  c.edge:SetSize(38, 38)
  c.edge:SetPoint("LEFT", 5, 0)
  c.icon = c:CreateTexture(nil, "ARTWORK")
  c.icon:SetPoint("TOPLEFT", c.edge, "TOPLEFT", 2, -2)
  c.icon:SetPoint("BOTTOMRIGHT", c.edge, "BOTTOMRIGHT", -2, 2)
  c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  c.pct = UI.label(c, 13, UI.INK_SOFT)
  c.pct:SetPoint("RIGHT", -10, 0)
  c.pct:SetJustifyH("RIGHT")
  c.text = UI.label(c, 14, UI.INK)
  c.text:SetPoint("TOPLEFT", c.edge, "TOPRIGHT", 10, -3)
  c.text:SetPoint("RIGHT", c.pct, "LEFT", -8, 0)
  c.text:SetJustifyH("LEFT")
  c.text:SetWordWrap(false)
  c.kind = UI.label(c, 12, UI.INK_SOFT)
  c.kind:SetPoint("BOTTOMLEFT", c.edge, "BOTTOMRIGHT", 10, 3)
  c.kind:SetPoint("RIGHT", c.pct, "LEFT", -8, 0)
  c.kind:SetJustifyH("LEFT")
  c.kind:SetWordWrap(false)
  c:SetScript("OnEnter", function(self) if self.item then itemTip(self, self.item, self.extra) end end)
  c:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  c:SetScript("OnClick", function(self) if self.item then itemClick(self.item) end end)
  J.cards[i] = c
  return c
end

local function paintLoot(d)
  local J = d.journal
  local entries = lootEntries(d.mid)
  J.empty:SetText(T("ql_none_loot"))
  J.empty:SetShown(#entries == 0)
  J.left:SetShown(#entries > 0)
  J.head:SetShown(#entries > 0)
  J.items.frame:SetShown(#entries > 0)
  if #entries == 0 then
    for _, b in ipairs(J.bossBtns) do b:Hide() end
    for _, c in ipairs(J.cards) do c:Hide() end
    J.bosses.SetContentHeight(0); J.items.SetContentHeight(0)
    return
  end
  local selKey, sel = d.lootSel[d.mid], nil
  for _, e in ipairs(entries) do if e.key == selKey then sel = e end end
  sel = sel or entries[1]
  d.lootSel[d.mid] = sel.key

  local bw = math.max(80, (J.bosses.frame:GetWidth() or 180) - 2)
  local y = 0
  if type(J.rareHead) ~= "table" then
    J.rareHead = ns.UI.label(J.bosses.child, 12, { 0.78, 0.86, 1 })
    J.rareHead:SetJustifyH("LEFT")
  end
  J.rareHead:Hide()
  for i, e in ipairs(entries) do
    if e.rareHead then
      -- los raros, con su título, aparte de los bosses
      J.rareHead:ClearAllPoints()
      J.rareHead:SetPoint("TOPLEFT", J.bosses.child, "TOPLEFT", 12, -(y + 8))
      J.rareHead:SetText(T("rares_head"))
      J.rareHead:Show()
      y = y + 28
    end
    local b = bossButton(d, i)
    b.entry = e
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", J.bosses.child, "TOPLEFT", 0, -y)
    b:SetWidth(bw)
    b.medal:SetEntry(e)
    b.num:SetText(e.order or "")
    b.done:SetShown(e.dead and true or false)
    b.name:SetText(e.name)
    local on = e == sel
    b.sel:SetShown(on)
    if on then b.name:SetTextColor(1, 0.92, 0.7) else b.name:SetTextColor(unpack(ns.UI.INK)) end
    b:SetAlpha(e.dead and not on and 0.7 or 1)
    b:Show()
    y = y + BOSS_H + 2
  end
  for i = #entries + 1, #J.bossBtns do J.bossBtns[i]:Hide() end
  J.bosses.SetContentHeight(y)

  J.head.medal:SetEntry(sel)
  J.head.name:SetText(sel.name)
  local sub = T("ql_items_n", #sel.items)
  if sel.order then sub = T("boss_n", sel.order) .. "  ·  " .. sub
  elseif sel.rare then sub = T("rare") .. "  ·  " .. sub end
  J.head.sub:SetText(sub)

  local cw = math.max(120, (J.items.frame:GetWidth() or 300) - 2)
  y = 0
  for i, it in ipairs(sel.items) do
    local c = itemCard(d, i)
    local id, p, times = it[1], it[2], it[3]
    local name, _, quality, icon = itemInfo(id)
    local q = QUALITY[quality or 1] or QUALITY[1]
    c.item, c.extra = id, it[4]
    c:ClearAllPoints()
    c:SetPoint("TOPLEFT", J.items.child, "TOPLEFT", 0, -y)
    c:SetWidth(cw)
    c.edge:SetColorTexture(q[1] * 0.85, q[2] * 0.85, q[3] * 0.85, 1)
    c.icon:SetTexture(icon)
    c.text:SetText(name or ("… #" .. id))
    c.text:SetTextColor(q[1], q[2], q[3])
    c.kind:SetText(name and itemKind(id) or "")
    c.pct:SetText(p and pct(p) or (times and T("ql_seen", times)) or "")
    c:Show()
    y = y + CARD_H + CARD_GAP
  end
  for i = #sel.items + 1, #J.cards do J.cards[i]:Hide() end
  J.items.SetContentHeight(y)
end

---------------------------------------------------------------------------
-- Diario de misiones: tarjetas a la izquierda, la ficha en pergamino a la derecha
---------------------------------------------------------------------------
-- Todo con piezas de la interfaz de Forever (Media/ForeverQuest.tga): el pergamino de las misiones,
-- el botón rojo, las tarjetas con su brillo, el "!" y el "?", los escudos de bando, el marco de la
-- columna y la casilla de premio. Cada sitio de la ficha dice si está dentro (icono de la mazmorra:
-- cierra el panel y centra el plano en él) o fuera (botón "Mostrar en el mapa": el mapa del juego
-- en esa zona, con la marca y el punto de ruta); las previas salen con el sitio donde se cogen.
local QCARD_H, QCARD_GAP, QHEAD_H, QLEFT_W = 52, 5, 30, 246
local ICON_W = 24          -- iconos de la línea de abajo de la tarjeta: dentro de la mazmorra, la Feria
local DUN_W = 26           -- el de dentro en la ficha (se pulsa)
local CHAIN_INDENT = 14   -- sangría de las misiones de una cadena bajo su cabecera
local LOCKED_COLOR = { 1, 0.42, 0.3 }  -- "Antes: ..." de las que no se pueden coger aún
-- secciones de la lista de misiones, en este orden ("cls" = una por clase, la tuya primero)
local SECTION_ORDER = { "log", "inside", "outside", "item", "cls", "locked", "prof", "rpt", "done", "season" }
local SECTION_CLOSED = { rpt = true, done = true, season = true }   -- las que empiezan plegadas
-- icono de cada cabecera: archivo o atlas del juego, y su color
local SECTION_ICON = {
  log = { file = "Interface\\GossipFrame\\ActiveQuestIcon" },
  inside = { atlas = "dungeon", file = "Interface\\Minimap\\Dungeon" },
  outside = { file = "Interface\\GossipFrame\\AvailableQuestIcon" },
  item = { file = "Interface\\Icons\\INV_Misc_Note_01", crop = true },
  locked = { atlas = "groupfinder-icon-lock", file = "Interface\\LFGFrame\\UI-LFG-ICON-LOCK" },
  rpt = { file = "Interface\\GossipFrame\\AvailableQuestIcon", color = { 0.35, 0.65, 1 } },
  done = { file = "Interface\\RaidFrame\\ReadyCheck-Ready" },
  prof = { file = "Interface\\Icons\\Trade_BlackSmithing", crop = true },
  season = { atlas = "groupfinder-icon-lock", file = "Interface\\LFGFrame\\UI-LFG-ICON-LOCK", color = { 0.7, 0.7, 0.75 } },
}
-- plegada o desplegada (se guarda; sin guardar, como dice SECTION_CLOSED, o abierta si wantOpen)
function QL.SectionOpen(key, wantOpen)
  local v = ns.db and ns.db.qlSections and ns.db.qlSections[key]
  if v == nil then return wantOpen or not SECTION_CLOSED[key:match("^%a+")] end
  return v
end
function QL.SetSectionOpen(key, open)
  if not ns.db then return end
  ns.db.qlSections = ns.db.qlSections or {}
  ns.db.qlSections[key] = open and true or false
end
local buildChainList, fillChainList   -- lista desplegable de "Ver cadena" (más abajo)
local INK = { 0.20, 0.12, 0.05 }          -- tinta sobre el pergamino
local INK_SOFT = { 0.40, 0.29, 0.16 }
local INK_TITLE = { 0.46, 0.24, 0.02 }
local INK_LINK = { 0.52, 0.10, 0.03 }
local INK_WARN = { 0.62, 0.06, 0.02 }      -- consejo que hay que saber antes de ir
local CREST = { "alliancesymbol", "hordesymbol" }

-- pieza de Forever o, si falta en la hoja, el respaldo que se pase
local function art(t, name, fallback)
  if ns.SetForeverArt(t, name) then return true end
  if fallback then fallback(t) end
  return false
end

local function num(v, default)
  return type(v) == "number" and v or default
end

-- alto de un texto ya puesto con su ancho (el cliente lo mide; si no, una línea)
local function textH(fs, size)
  return math.max(size + 3, num(fs.GetStringHeight and fs:GetStringHeight(), 0))
end

-- botón rojo de Forever en tres piezas: el principio, el centro que se estira y el final del
-- de la derecha; al pulsarlo, las piezas hundidas
local function redButton(parent, h, template)
  local b
  if template then
    local ok, made = pcall(CreateFrame, "Button", nil, parent, template)
    if ok and made then b = made; b.isAction = true end
  end
  b = b or CreateFrame("Button", nil, parent)
  b:SetHeight(h)
  local cap = math.floor(114 * h / 128 + 0.5)
  b.l = b:CreateTexture(nil, "BACKGROUND")
  b.r = b:CreateTexture(nil, "BACKGROUND")
  b.c = b:CreateTexture(nil, "BACKGROUND")
  b.l:SetPoint("TOPLEFT"); b.l:SetPoint("BOTTOMLEFT"); b.l:SetWidth(cap)
  b.r:SetPoint("TOPRIGHT"); b.r:SetPoint("BOTTOMRIGHT"); b.r:SetWidth(cap)
  b.c:SetPoint("TOPLEFT", b.l, "TOPRIGHT"); b.c:SetPoint("BOTTOMRIGHT", b.r, "BOTTOMLEFT")
  function b:Paint(down)
    local s = down and "-pressed" or ""
    if not (ns.SetForeverArt(self.l, "128-redbutton-left" .. s .. "-c60")
        and ns.SetForeverArt(self.c, "_128-redbutton-center" .. s .. "-c60")
        and ns.SetForeverArtPart(self.r, "128-redbutton-right" .. s .. "-c60", 178 / 292, 0, 1, 1)) then
      for _, t in ipairs({ self.l, self.c, self.r }) do t:SetColorTexture(0.42, 0.06, 0.03, 1) end
    end
  end
  b:Paint(false)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetPoint("TOPLEFT", cap * 0.2, -h * 0.22)
  b.hl:SetPoint("BOTTOMRIGHT", -cap * 0.2, h * 0.22)
  b.hl:SetColorTexture(1, 0.75, 0.45, 0.14)
  b.fs = b:CreateFontString(nil, "OVERLAY")
  b.fs:SetFont(ns.FONT_TEXT, math.floor(h * 0.5 + 0.5), "")
  b.fs:SetShadowOffset(1, -1)
  b.fs:SetShadowColor(0, 0, 0, 1)
  b.fs:SetTextColor(1, 0.85, 0.55)
  local function at(dx, dy) b.fs:ClearAllPoints(); b.fs:SetPoint("CENTER", dx, dy) end
  at(0, 1)
  b:SetScript("OnMouseDown", function(self) self:Paint(true); at(1, 0) end)
  b:SetScript("OnMouseUp", function(self) self:Paint(false); at(0, 1) end)
  function b:SetLabel(text)
    self.fs:SetText(text)
    self:SetWidth(math.max(cap * 2 + 10, num(self.fs:GetStringWidth(), 60) + cap * 1.3))
  end
  return b
end
QL.RedButton = redButton

-- marco en nueve piezas (esquinas fijas, bordes y centro estirados) de una pieza de Forever
local function nineSlice(f, name, frac, px)
  if not (ns.ForeverArt and ns.ForeverArt[name]) then return false end
  local a, z = frac, 1 - frac
  local function piece(x0, y0, x1, y1, layer)
    local t = f:CreateTexture(nil, layer or "BORDER")
    ns.SetForeverArtPart(t, name, x0, y0, x1, y1)
    return t
  end
  local tl, tr = piece(0, 0, a, a), piece(z, 0, 1, a)
  local bl, br = piece(0, z, a, 1), piece(z, z, 1, 1)
  for _, t in ipairs({ tl, tr, bl, br }) do t:SetSize(px, px) end
  tl:SetPoint("TOPLEFT"); tr:SetPoint("TOPRIGHT"); bl:SetPoint("BOTTOMLEFT"); br:SetPoint("BOTTOMRIGHT")
  local t = piece(a, 0, z, a)
  t:SetPoint("TOPLEFT", tl, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", tr, "BOTTOMLEFT")
  t = piece(a, z, z, 1)
  t:SetPoint("TOPLEFT", bl, "TOPRIGHT"); t:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
  t = piece(0, a, a, z)
  t:SetPoint("TOPLEFT", tl, "BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT", bl, "TOPRIGHT")
  t = piece(z, a, 1, z)
  t:SetPoint("TOPLEFT", tr, "BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT", br, "TOPRIGHT")
  t = piece(a, a, z, z, "BACKGROUND")
  t:SetPoint("TOPLEFT", tl, "BOTTOMRIGHT"); t:SetPoint("BOTTOMRIGHT", br, "TOPLEFT")
  return true
end

-- "!" sin coger, "?" lista para entregar (gris si va a medias), marca dorada si está hecha
local function questIcon(t, id)
  local st = QL.Status(id)
  -- hecha: el tick verde del juego (el de "listo")
  if st == "done" then
    t:SetTexture(DONE)
    t:SetTexCoord(0, 1, 0, 1)
    t:SetDesaturated(false)
    return st
  end
  local name = ((st == "ready" or st == "log") and "questturnin") or "questnormal"
  if ns.SetForeverArt(t, name) then
    t:SetDesaturated(st == "log")
  else
    local tex, coords, _, faint = statusIcon(id)
    t:SetTexture(tex)
    t:SetTexCoord(unpack(coords or { 0, 1, 0, 1 }))
    t:SetDesaturated(faint and true or false)
  end
  return st
end

local function availableFrom(q)
  local lv = (q[3] or 0) > 0 and q[3] or q[2]
  return (lv and lv > 0) and T("ql_available_from", lv) or ""
end

-- debajo del título de la tarjeta: cómo va, o desde qué nivel se puede coger
-- color del estado en la tarjeta: la llevas (dorado) o lista para entregar (verde)
local STATE_COLOR = { log = { 1, 0.74, 0.12 }, ready = { 0.36, 0.92, 0.30 } }

local function cardStatus(q, st)
  if st == "done" then return T("ql_done"), { 0.55, 0.85, 0.45 } end
  if st == "ready" then return T("ql_ready"), { 0.45, 0.95, 0.35 } end
  if st == "log" then return T("ql_inlog"), { 1, 0.82, 0 } end   -- la llevas: en amarillo, bien a la vista
  return availableFrom(q), nil
end

-- el escudo del bando marca las misiones exclusivas de una facción solo en las mazmorras que
-- tienen misiones exclusivas de las dos (Uldaman, Gnomeregan...); en las de un solo bando, como
-- Sima Ígnea (todas de la Horda), no se pone en ninguna. Cuentan los datos del addon, no lo
-- aprendido en el juego, que llega sin bando
local function crestOf(mid, q)
  local alliance, horde = false, false
  for _, x in ipairs(ns.QuestData and ns.QuestData[mid] or EMPTY_LIST) do
    if x[5] == "d" then
      if x[4] == 1 then alliance = true elseif x[4] == 2 then horde = true end
    end
  end
  if not (alliance and horde) then return nil end
  return (q[4] == 1 or q[4] == 2) and q[4] or nil
end

-- Cadenas: las misiones unidas por sus previas y sus siguientes (también a través de las previas
-- de fuera de la mazmorra, "p"), solo las que son para ti. Da, de cada misión, la raíz de su
-- cadena y su paso (1 = la primera; las previas siempre antes).
local function chainsOf(mid)
  local byID = {}
  for _, q in ipairs(QL.Quests(mid)) do
    if forMe(q) then byID[q[1]] = q end
  end
  local parent = {}
  local function find(x)
    while parent[x] ~= x do x = parent[x] end
    return x
  end
  local function join(a, b)
    local ra, rb = find(a), find(b)
    if ra ~= rb then parent[ra] = rb end
  end
  for id in pairs(byID) do parent[id] = id end
  for id, q in pairs(byID) do
    for _, pid in ipairs(q[6] or EMPTY_LIST) do if byID[pid] then join(id, pid) end end
    for _, nid in ipairs(q.nextQuests or EMPTY_LIST) do if byID[nid] then join(id, nid) end end
  end
  local depth, busy = {}, {}
  local function step(id)
    if depth[id] then return depth[id] end
    if busy[id] then return 1 end          -- datos en círculo: se corta
    busy[id] = true
    local n = 1
    for _, pid in ipairs(byID[id][6] or EMPTY_LIST) do
      if byID[pid] then n = math.max(n, step(pid) + 1) end
    end
    busy[id] = nil
    depth[id] = n
    return n
  end
  return function(id) return byID[id] and find(id) or id end, function(id) return byID[id] and step(id) or 1 end
end

-- tarjetas de la izquierda: las de la mazmorra que son para ti; las de tu clase (y las de la clase
-- adicional), aparte, cada clase con su cabecera y el nombre de la mazmorra. Las que forman una
-- cadena (dos o más de la mazmorra) van juntas bajo una cabecera que se despliega, en orden;
-- isOpen(clave, grupo) dice si está desplegada.
-- Secciones de las misiones de una mazmorra que son para ti (las usan el panel del atlas y el
-- pergamino del mapa M, QuestTracker.lua). Da la lista en orden; cada sección lleva su clave,
-- título, icono, cuántas misiones tiene (n) y cuántas llevas (have), si está desplegada (open) y
-- sus unidades: una misión suelta o una cadena (en orden de pasos). Y cuántas hay y cuántas hechas.
local function questSections(mid)
  local shown, done = 0, 0
  local rootOf, stepOf = chainsOf(mid)
  -- Secciones: cada misión suelta o cadena (por el paso que toca) va a una sola, por este orden de
  -- prioridad: fuera de temporada sin coger > repetibles > hechas > en tu registro > de clase > aún no disponibles > empiezan con un
  -- objeto > empiezan dentro > empiezan fuera. Se pintan en el orden de SECTION_ORDER, cada una con su
  -- cabecera plegable y cuántas lleva; repetibles y hechas empiezan plegadas.
  local units, unitOf = {}, {}
  for _, q in ipairs(QL.Quests(mid)) do
    if q[5] == "d" and forMe(q) then
      -- (fuera de temporada o sin la profesión no cuentan en el total, aunque salgan en su sección)
      if QL.Available(q) then
        shown = shown + 1
        if QL.Status(q[1]) == "done" then done = done + 1 end
      end
      local r = rootOf(q[1])
      local u = unitOf[r]
      if not u then u = { pos = #units + 1 }; unitOf[r] = u; units[#units + 1] = u end
      u[#u + 1] = q
    end
  end
  local secs = {}
  local function put(key, u)
    secs[key] = secs[key] or { n = 0 }
    local s = secs[key]
    s[#s + 1] = u
    s.n = s.n + #u
  end
  for _, u in ipairs(units) do
    if #u > 1 then
      local pos = {}
      for i, q in ipairs(u) do pos[q] = i end
      table.sort(u, function(a, b)
        local sa, sb = stepOf(a[1]), stepOf(b[1])
        if sa ~= sb then return sa < sb end
        if (a[2] or 0) ~= (b[2] or 0) then return (a[2] or 0) < (b[2] or 0) end
        return pos[a] < pos[b]
      end)
    end
    local cur, inLog, cfile = nil, false, nil
    for _, q in ipairs(u) do
      local st = QL.Status(q[1])
      if st == "log" or st == "ready" then inLog = true end
      if st ~= "done" and not cur then cur = q end
      cfile = cfile or questClass(q)
    end
    local tips = ns.QuestTips and ns.QuestTips[(cur or u[#u])[1]] or EMPTY_LIST
    local key
    -- Una rotación sin confirmar se excluye del contador hasta que el personaje la vea abierta.
    if cur and not inLog and ns.Seasons and (ns.Seasons.State(cur) or EMPTY_LIST).active == false then
      key = "season"
    elseif tips.rpt then
      key = "rpt"
      secs.rpt = secs.rpt or { n = 0, have = 0 }
      if inLog then secs.rpt.have = secs.rpt.have + 1 end
    elseif not cur then key = "done"
    elseif inLog then key = "log"
    elseif (QL.SkillState(cur) or EMPTY_LIST).state and QL.SkillState(cur).state ~= "unknown" then key = "prof"
    elseif cfile then
      key = "cls:" .. cfile
      if not secs[key] then
        local _, _, mine = questClass(cur)
        secs[key] = { n = 0, cls = cfile, mine = mine }
      end
    elseif #QL.Blockers(cur) > 0 then key = "locked"
    -- (tips.src es el objeto que te dan al cogerla, no uno que la empiece: esas van por quien las da)
    elseif cur.start and cur.start.kind == "item" then key = "item"
    elseif cur.start and cur.start.i then key = "inside"
    else key = "outside" end
    put(key, u)
  end
  local map = ns.Maps and ns.Maps[mid]
  local where = (map and ns.MapName and ns.MapName(map)) or (ns.Dungeons and ns.Dungeons[mid] and ns.Dungeons[mid].name) or ""
  local order = {}
  for _, key in ipairs(SECTION_ORDER) do
    if key == "cls" then
      local cl = {}
      for k, s in pairs(secs) do if s.cls then cl[#cl + 1] = k end end
      table.sort(cl, function(a, b)
        if secs[a].mine ~= secs[b].mine then return secs[a].mine and true or false end
        return a < b
      end)
      for _, k in ipairs(cl) do order[#order + 1] = k end
    elseif secs[key] then
      order[#order + 1] = key
    end
  end
  local list = {}
  for _, key in ipairs(order) do
    local s = secs[key]
    -- repetibles que llevas: la cabecera lo dice en dorado y la sección se abre sola (salvo que la plegaras tú)
    local have = (s.have or 0) > 0
    local cc = s.cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[s.cls]
    s.key = key
    s.open = QL.SectionOpen(key, have)
    s.title = s.cls and T("ql_class_section", where) or T("ql_sec_" .. key)
    s.classIcon = s.cls and classCoords(s.cls) or nil
    s.headIcon = not s.cls and SECTION_ICON[key] or nil
    s.right = (s.cls and (QL.ClassName(s.cls) .. "  ·  ") or "") .. (have and (T("ql_sec_have", s.have) .. "  ·  ") or "") .. s.n
    s.rightColor = (s.cls and (cc and { cc.r, cc.g, cc.b } or AMBER)) or (have and STATE_COLOR.log) or nil
    s.color = (key == "done" and DONE_INK) or (key == "log" and STATE_COLOR.log) or nil
    list[#list + 1] = s
  end
  return list, shown, done
end
QL.Sections = questSections
QL.SECTION_ICON = SECTION_ICON

local function questEntries(mid, isOpen)
  local out = {}
  local function card(q, indent, n)
    local st = QL.Status(q[1])
    local r, g, b = levelColor((q[2] or 0) > 0 and q[2] or nil)
    if st == "done" then r, g, b = DONE_INK[1], DONE_INK[2], DONE_INK[3] end
    r, g, b = QL.Tint(q, r, g, b)
    local sub, subColor = cardStatus(q, st)
    -- sin poder cogerla aún: el candado y la previa que falta, en rojo
    local blk = QL.Blockers(q)
    local locked = #blk > 0
    if locked then
      sub = T("ql_locked_sub", QL.Title(blk[1])) .. (#blk > 1 and (" (+" .. (#blk - 1) .. ")") or "")
      subColor = LOCKED_COLOR
      r, g, b = r * 0.7, g * 0.7, b * 0.7
    end
    -- fiesta, fase o profesión: lo dice debajo (si no la llevas) y, si no puedes hacerla, va apagada
    local note, noteColor, dim = QL.SeasonNote(q)
    if note and not locked and not st then
      sub, subColor = note, noteColor
      if dim then r, g, b = r * 0.7, g * 0.7, b * 0.7 else dim = nil end
    else
      dim = nil
    end
    local cfile = questClass(q)
    local text = QL.Title(q)
    if n then text = n .. ". " .. text end
    text = QL.HolidayMark(q, 15) .. QL.SkillMark(q, 15) .. text
    if QL.IsForever(q) then text = QL.ForeverMark(15) .. text end
    out[#out + 1] = { h = QCARD_H, q = q, qid = q[1], text = text, color = { r, g, b }, state = st,
      sub = sub, subColor = subColor, inside = (q.start and q.start.i) and not locked or false,
      dmf = QL.IsDarkmoon(q),
      faction = crestOf(mid, q), classIcon = cfile and classCoords(cfile) or nil, tip = questTip(q),
      indent = indent, locked = locked, dim = dim,
      marker = ns.QuestMarkers and ns.QuestMarkers.ForQuest(q) or nil }
  end
  -- la cabecera de una cadena: el nombre de su primera misión, el icono y el color del paso que
  -- toca (el primero sin hacer) y cuántas van hechas
  local function chainHead(g, key, open)
    local now, nDone = nil, 0
    for _, q in ipairs(g) do
      if QL.Status(q[1]) == "done" then nDone = nDone + 1 elseif not now then now = q end
    end
    local cur = now or g[#g]
    local r, gg, b = levelColor((cur[2] or 0) > 0 and cur[2] or nil)
    if not now then r, gg, b = DONE_INK[1], DONE_INK[2], DONE_INK[3] end
    r, gg, b = QL.Tint(cur, r, gg, b)
    local title = QL.Title(g[1])
    local have = now and QL.Status(now[1]) == "log"
    local ids = {}
    for i, q in ipairs(g) do ids[i] = q[1] end
    local nowSt = now and QL.Status(now[1])
    out[#out + 1] = { h = QCARD_H, chain = key, ids = ids, open = open, iconId = cur[1],
      text = (QL.IsForever(cur) and QL.ForeverMark(15) or "") .. title,
      color = { r, gg, b }, state = (nowSt == "log" or nowSt == "ready") and nowSt or nil,
      -- si llevas el paso que toca, lo dice primero (corto, para que quepa)
      sub = have and (T("ql_inlog") .. " · " .. nDone .. "/" .. #g) or T("ql_chain_sub", nDone, #g),
      subColor = (nDone == #g and { 0.55, 0.85, 0.45 }) or (have and { 1, 0.82, 0 }) or nil,
      tip = function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(T("ql_chain_tip"), 1, 1, 1, true)
        for i, q in ipairs(g) do
          local st = QL.Status(q[1])
          local c = (st == "done" and { 0.55, 0.55, 0.55 }) or (q == now and { 1, 0.82, 0 }) or { 0.8, 0.8, 0.8 }
          GameTooltip:AddLine(i .. ". " .. QL.Title(q), c[1], c[2], c[3])
        end
        GameTooltip:Show()
      end }
  end
  local function unitCards(u)
    if #u < 2 then card(u[1]) return end
    local key = mid .. ":" .. u[1][1]
    local open = isOpen and isOpen(key, u) or false
    chainHead(u, key, open)
    if open then
      for n, x in ipairs(u) do card(x, CHAIN_INDENT, n) end
    end
  end
  local sections, shown, done = questSections(mid)
  for _, s in ipairs(sections) do
    out[#out + 1] = { h = QHEAD_H, head = true, sec = s.key, open = s.open, text = s.title,
      classIcon = s.classIcon, headIcon = s.headIcon, right = s.right, rightColor = s.rightColor, color = s.color }
    if s.open then
      for _, u in ipairs(s) do unitCards(u) end
    end
  end
  if shown == 0 then
    out[#out + 1] = { h = 90, note = true,
      text = T(ns.QuestData and ns.QuestData[mid] and "ql_none_side" or "ql_none_quests") }
  end
  return out, shown, done
end
QL._entries = questEntries

local function questCard(d, i)
  local Q = d.qj
  local c = Q.cards[i]
  if c then return c end
  local UI = ns.UI
  c = CreateFrame("Button", nil, Q.list.child)
  c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  c.bg = c:CreateTexture(nil, "BACKGROUND")
  c.bg:SetAllPoints()
  art(c.bg, "evergreen-scenario-trackerheader", function(t) t:SetColorTexture(0.13, 0.11, 0.09, 0.92) end)
  -- la llevas (dorado) o está lista para entregar (verde): un velo desde la izquierda y una barra
  -- gruesa en el borde, que se ven de un vistazo en toda la lista
  c.stateTint = c:CreateTexture(nil, "BORDER", nil, -1)
  c.stateTint:SetPoint("TOPLEFT", 2, -2); c.stateTint:SetPoint("BOTTOMLEFT", 2, 2)
  c.stateTint:SetColorTexture(1, 1, 1, 1)
  c.stateBar = c:CreateTexture(nil, "OVERLAY", nil, 1)
  c.stateBar:SetPoint("TOPLEFT", 0, 0); c.stateBar:SetPoint("BOTTOMLEFT", 0, 0)
  c.stateBar:SetWidth(4)
  c.glow = c:CreateTexture(nil, "BORDER")
  c.glow:SetPoint("TOPLEFT", 2, -2); c.glow:SetPoint("BOTTOMRIGHT", -2, 2)
  art(c.glow, "questlog-quest-glow-yellow", function(t) t:SetColorTexture(1, 0.8, 0.3, 0.18) end)
  c.glow:SetBlendMode("ADD")
  c.hl = c:CreateTexture(nil, "HIGHLIGHT")
  c.hl:SetPoint("TOPLEFT", 2, -2); c.hl:SetPoint("BOTTOMRIGHT", -2, 2)
  art(c.hl, "campaignheader_selectedglow", function(t) t:SetColorTexture(1, 0.85, 0.45, 0.08) end)
  c.hl:SetBlendMode("ADD")
  c.icon = c:CreateTexture(nil, "ARTWORK")
  c.icon:SetSize(30, 30)
  c.icon:SetPoint("LEFT", 6, 0)
  -- candado de Forever sobre el "!" de las que aún no se pueden coger
  c.lock = c:CreateTexture(nil, "OVERLAY")
  c.lock:SetSize(15, 18)
  c.lock:SetPoint("BOTTOMRIGHT", c.icon, "BOTTOMRIGHT", 3, -2)
  if not ns.SetForeverArt(c.lock, "groupfinder-icon-lock") then c.lock:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK") end
  c.lock:Hide()
  -- marcador de banda de quien la da (QuestMarkers.lua), en la esquina del "!"
  c.raid = c:CreateTexture(nil, "OVERLAY", nil, 2)
  c.raid:SetSize(17, 17)
  c.raid:SetPoint("TOPLEFT", c.icon, "TOPLEFT", -5, 6)
  c.raid:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
  c.raid:Hide()
  c.fac = c:CreateTexture(nil, "ARTWORK")
  c.fac:SetSize(22, 22)
  c.fac:SetPoint("RIGHT", -9, 0)
  c.cls = c:CreateTexture(nil, "ARTWORK")
  c.secIcon = c:CreateTexture(nil, "ARTWORK")
  c.secIcon:SetSize(18, 18)
  -- cabecera de sección: una raya fina debajo
  c.secLine = c:CreateTexture(nil, "BORDER")
  c.secLine:SetHeight(1)
  c.secLine:SetPoint("BOTTOMLEFT", 2, 1); c.secLine:SetPoint("BOTTOMRIGHT", -2, 1)
  c.secLine:SetColorTexture(0.85, 0.62, 0.25, 0.35)
  c.title = UI.label(c, 13, UI.INK)
  c.title:SetJustifyH("LEFT")
  c.title:SetShadowOffset(1, -1)
  c.title:SetShadowColor(0, 0, 0, 1)
  c.sub = UI.label(c, 11, UI.INK_SOFT)
  c.sub:SetJustifyH("LEFT")
  c.sub:SetWordWrap(false)
  c.sub:SetShadowOffset(1, -1)
  c.sub:SetShadowColor(0, 0, 0, 1)
  c.inside = c:CreateTexture(nil, "ARTWORK")
  c.inside:SetSize(ICON_W, ICON_W)
  c.inside:SetPoint("LEFT", c.sub, "RIGHT", 4, 0)
  art(c.inside, "dungeon", function(t) t:SetTexture("Interface\\Minimap\\Dungeon") end)
  -- misión de la Feria de la Luna Negra: su boleto, al lado (tras el de dentro si lleva los dos)
  c.dmf = c:CreateTexture(nil, "ARTWORK")
  c.dmf:SetSize(ICON_W - 2, ICON_W - 2)
  c.dmf:SetTexture(QL.DMF_ICON)
  c.dmf:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  c.right = UI.label(c, 12, UI.INK_SOFT)
  c.right:SetJustifyH("RIGHT")
  c.right:SetShadowOffset(1, -1)
  c.right:SetShadowColor(0, 0, 0, 1)
  c.right:SetPoint("RIGHT", -6, 0)
  -- cadena: el más/menos de desplegar en la cabecera y la guía que une sus misiones
  c.toggle = c:CreateTexture(nil, "OVERLAY")
  c.toggle:SetSize(22, 22)
  c.toggle:SetPoint("RIGHT", -10, 0)
  c.rail = c:CreateTexture(nil, "BACKGROUND")
  c.rail:SetWidth(2)
  c.rail:SetPoint("TOPRIGHT", c, "TOPLEFT", -(CHAIN_INDENT / 2) + 1, QCARD_GAP)
  c.rail:SetPoint("BOTTOMRIGHT", c, "BOTTOMLEFT", -(CHAIN_INDENT / 2) + 1, 0)
  c.rail:SetColorTexture(0.85, 0.62, 0.25, 0.55)
  c:SetScript("OnEnter", function(self) if self.spec and self.spec.tip then self.spec.tip(self) end end)
  c:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  c:SetScript("OnClick", function(self, button)
    if self.spec and self.spec.click then self.spec.click(self, button) end
  end)
  Q.cards[i] = c
  return c
end

local function paintCard(Q, c, s, y, w)
  c.spec = s
  c:ClearAllPoints()
  local indent = s.indent or 0
  c:SetPoint("TOPLEFT", Q.list.child, "TOPLEFT", indent, -y)
  w = w - indent
  c:SetSize(w, s.h)
  local quest = s.q ~= nil
  local chain = s.chain ~= nil
  local tile = quest or chain     -- tarjeta (misión o cabecera de cadena), no rótulo
  c.bg:SetShown(tile)
  c.bg:SetVertexColor(chain and 1.25 or 1, chain and 1.15 or 1, chain and 1 or 1)
  c.glow:SetShown(quest and s.selected or false)
  local sc = tile and STATE_COLOR[s.state or ""]
  if sc then
    c.stateBar:SetColorTexture(sc[1], sc[2], sc[3], 1)
    c.stateTint:SetWidth(math.max(20, math.floor(w * 0.6)))
    if CreateColor and c.stateTint.SetGradient then
      c.stateTint:SetGradient("HORIZONTAL", CreateColor(sc[1], sc[2], sc[3], 0.30), CreateColor(sc[1], sc[2], sc[3], 0))
    else
      c.stateTint:SetColorTexture(sc[1], sc[2], sc[3], 0.12)
    end
  end
  c.stateBar:SetShown(sc and true or false)
  c.stateTint:SetShown(sc and true or false)
  local sec = s.sec ~= nil
  c.hl:SetShown(tile or sec)
  c.secLine:SetShown(sec)
  c.icon:SetShown(tile)
  c.sub:SetShown(tile)
  c.inside:SetShown(quest and s.inside or false)
  c.dmf:SetShown(quest and s.dmf or false)
  c.dmf:ClearAllPoints()
  if quest and s.inside then c.dmf:SetPoint("LEFT", c.inside, "RIGHT", 3, 0)
  else c.dmf:SetPoint("LEFT", c.sub, "RIGHT", 5, 0) end
  c.rail:SetShown(indent > 0)
  c:EnableMouse(tile or sec)
  c.toggle:ClearAllPoints()
  if sec then
    c.toggle:SetSize(16, 16)
    c.toggle:SetPoint("LEFT", 2, 0)
  else
    c.toggle:SetSize(22, 22)
    c.toggle:SetPoint("RIGHT", -10, 0)
  end
  if chain or sec then
    local f = s.open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up"
    c.toggle:SetTexture(f)
    c.toggle:SetTexCoord(0, 1, 0, 1)
    c.toggle:Show()
  else
    c.toggle:Hide()
  end
  c.right:SetText(s.right or "")
  c.right:SetTextColor(unpack(s.rightColor or ns.UI.INK_SOFT))
  local tx = 4
  c.lock:SetShown(quest and s.locked or false)
  c.icon:SetAlpha(1)
  if quest then
    questIcon(c.icon, s.qid)
    if s.locked or s.dim then c.icon:SetDesaturated(true); c.icon:SetAlpha(0.6) end
    tx = 42
  elseif chain then
    questIcon(c.icon, s.iconId)
    tx = 42
  elseif sec then
    tx = 22
  end
  local hi = s.headIcon
  c.secIcon:ClearAllPoints()
  if hi then
    if not (hi.atlas and ns.SetForeverArt(c.secIcon, hi.atlas)) then
      c.secIcon:SetTexture(hi.file)
      if hi.crop then c.secIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else c.secIcon:SetTexCoord(0, 1, 0, 1) end
    end
    c.secIcon:SetVertexColor(unpack(hi.color or { 1, 1, 1 }))
    c.secIcon:SetPoint("LEFT", tx, 0)
    c.secIcon:Show()
    tx = tx + 22
  else
    c.secIcon:Hide()
  end
  c.cls:ClearAllPoints()
  if s.classIcon then
    local sz = s.head and 18 or 15
    c.cls:SetTexture(CLASS_TEX)
    c.cls:SetTexCoord(unpack(s.classIcon))
    c.cls:SetSize(sz, sz)
    if quest then c.cls:SetPoint("TOPLEFT", tx, -9) else c.cls:SetPoint("LEFT", tx, 0) end
    c.cls:Show()
    tx = tx + sz + 4
  else
    c.cls:Hide()
  end
  if s.faction then
    art(c.fac, CREST[s.faction], function(t) t:SetTexture(FACTION_ICON[s.faction]); t:SetTexCoord(0, 1, 0, 1) end)
    c.fac:Show()
  else
    c.fac:Hide()
  end
  local rightW = (chain and 38) or (s.faction and 34) or (s.right and (num(c.right:GetStringWidth(), 40) + 12)) or 8
  c.title:ClearAllPoints()
  c.title:SetFont((s.head or chain) and ns.FONT_TITLE or ns.FONT_TEXT, s.head and 15 or (chain and 14) or 13, "")
  c.title:SetWordWrap(s.note and true or false)
  if s.note then
    c.title:SetPoint("TOPLEFT", 6, -6)
    c.title:SetWidth(w - 12)
  elseif tile then
    c.title:SetPoint("TOPLEFT", tx, -9)
    c.title:SetWidth(math.max(20, w - tx - rightW))
  else
    c.title:SetPoint("LEFT", tx, 0)
    c.title:SetWidth(math.max(20, w - tx - rightW))
  end
  c.title:SetText(s.text or "")
  c.title:SetTextColor(unpack(s.color or (s.head and AMBER) or ns.UI.INK_SOFT))
  -- marcador y tipo de la misión
  local mk = quest and s.marker
  if mk then
    c.raid:SetTexCoord((ns.QuestMarkers and ns.QuestMarkers.Coords or function() return 0, 0.25, 0, 0.25 end)(mk))
    c.raid:Show()
  else
    c.raid:Hide()
  end
  if tile then
    c.sub:ClearAllPoints()
    c.sub:SetPoint("BOTTOMLEFT", 42, 10)
    c.sub:SetText(s.sub or "")
    c.sub:SetTextColor(unpack(s.subColor or ns.UI.INK_SOFT))
    -- la línea de abajo no pisa el escudo ni el icono de "dentro"
    local room = w - 42 - (s.faction and 34 or 8) - ((quest and s.inside) and (ICON_W + 4) or 0)
      - ((quest and s.dmf) and (ICON_W + 3) or 0)
    local sw = num(c.sub.GetUnboundedStringWidth and c.sub:GetUnboundedStringWidth() or c.sub:GetStringWidth(), 0)
    c.sub:SetWidth(math.max(10, math.min(math.ceil(sw) + 1, room)))
  end
  c:Show()
end

-- objetivos del juego, si la llevas en el registro
local function logObjectives(id)
  local CQ = C_QuestLog
  local t = CQ and Call(CQ.GetQuestObjectives, activeID(id))
  local out = {}
  if type(t) == "table" then
    for _, o in ipairs(t) do
      if type(o) == "table" and type(o.text) == "string" and o.text ~= "" then out[#out + 1] = o end
    end
  end
  return out
end

-- "Compartir misión", como el botón del registro del juego: si la llevas y vas en grupo, se la
-- ofrece a todo tu grupo (QuestLogPushQuest, con la misión elegida en el registro y luego la que
-- tenías). Si no se puede (sin grupo, no la llevas, no se puede compartir), lo dice y pone su
-- enlace en el chat.
function QL.Share(q)
  if type(q) ~= "table" then return nil end
  local id = activeID(q[1])
  local title = "\"" .. QL.Title(q) .. "\""
  local CQ = C_QuestLog
  local idx = CQ and Call(CQ.GetLogIndexForQuestID, id)
  if not idx and GetQuestLogIndexByID then idx = Call(GetQuestLogIndexByID, id) end
  local on = CQ and Call(CQ.IsOnQuest, id)
  if on == nil then on = (idx or 0) > 0 end
  local grouped = (IsInGroup and Call(IsInGroup)) or ((num(GetNumGroupMembers and Call(GetNumGroupMembers), 0)) > 0)
  local why
  if not grouped then
    why = "ql_share_solo"
  elseif not on then
    why = "ql_share_nolog"
  else
    local pushable = Call(CQ and CQ.IsPushableQuest, id)
    local pushed = false
    if pushable ~= false and QuestLogPushQuest then
      if CQ and CQ.SetSelectedQuest then
        -- el registro de ahora: se elige por id
        local before = Call(CQ.GetSelectedQuest)
        Call(CQ.SetSelectedQuest, id)
        pushed = pcall(QuestLogPushQuest)
        if before and before ~= 0 and before ~= id then Call(CQ.SetSelectedQuest, before) end
      elseif SelectQuestLogEntry and idx and idx > 0 then
        -- el de antes: por su fila
        local before = Call(GetQuestLogSelection)
        pcall(SelectQuestLogEntry, idx)
        if pushable == nil and GetQuestLogPushable then pushable = Call(GetQuestLogPushable) end
        pushed = pushable ~= false and pcall(QuestLogPushQuest)
        if before and before ~= idx then pcall(SelectQuestLogEntry, before) end
      end
    end
    if pushed then
      ns.Print(T("ql_shared", QL.Title(q)))
      return "party"
    end
    why = "ql_share_cant"
  end
  ns.Print(T(why, title))
  local link = Call(GetQuestLink, id)
  if type(link) ~= "string" or link == "" then
    local lv = (q[2] or 0) > 0 and q[2] or -1
    link = ("|cffffff00|Hquest:%d:%d|h[%s]|h|r"):format(id, lv, QL.Title(q))
  end
  if ChatEdit_InsertLink and Call(ChatEdit_InsertLink, link) then return "link" end
  if ChatFrame_OpenChat then pcall(ChatFrame_OpenChat, link) return "link" end
  return nil
end

-- piezas de la ficha, de usar y tirar en cada repintado
local function take(Q, kind, make)
  local pool = Q.pool[kind]
  if not pool then pool = { n = 0 }; Q.pool[kind] = pool end
  pool.n = pool.n + 1
  local o = pool[pool.n]
  if not o then o = make(); pool[pool.n] = o end
  o:Show()
  return o
end

local function tipLines(owner, title, lines)
  if not GameTooltip then return end
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  GameTooltip:SetText(title, 1, 0.82, 0)
  for _, l in ipairs(lines or EMPTY_LIST) do GameTooltip:AddLine(l, 0.85, 0.82, 0.75, true) end
  GameTooltip:Show()
end
local function hideTip() if GameTooltip then GameTooltip:Hide() end end

local maker = {}
function maker.text(Q) return Q.child:CreateFontString(nil, "ARTWORK") end
function maker.tex(Q) return Q.child:CreateTexture(nil, "ARTWORK") end
-- "Mostrar en el mapa" es un botón de acción del juego: si estás cerca de quien da la misión,
-- tu clic además lo selecciona y le pone su marcador de banda (ver QM.MarkMacro)
local function markMacro(self)
  local QM = ns.QuestMarkers
  if QM and QM.MarkMacro then return QM.MarkMacro(self.place) end
end
function maker.red(Q)
  local b = redButton(Q.child, 24, "InsecureActionButtonTemplate")
  b:SetScript("OnEnter", function(self)
    local lines = { T("ql_show_map_tip", self.who or "?") }
    local _, idx = markMacro(self)
    local QM = ns.QuestMarkers
    if idx then lines[#lines + 1] = T("ql_show_map_mark", QM.Inline(idx, 14) .. " " .. QM.Name(idx)) end
    tipLines(self, T("ql_show_map"), lines)
  end)
  b:SetScript("OnLeave", hideTip)
  local function show(self)
    ns.UI.click()
    if Q.d.onWorld then Q.d.onWorld(self.q, self.place, self.role) end
  end
  if b.isAction then
    -- con la plantilla, OnClick es del juego (lanza la macro): lo nuestro va antes y después
    b:RegisterForClicks("LeftButtonUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetScript("PreClick", function(self)
      -- en combate no: QM.MarkMacro da nil y el botón solo abre el mapa
      local text = markMacro(self)
      self:SetAttribute("type1", text and "macro" or nil)
      self:SetAttribute("macrotext1", text)
    end)
    b:SetScript("PostClick", show)
  else
    b:SetScript("OnClick", show)
  end
  return b
end
-- icono de la mazmorra: el sitio está dentro; al pulsarlo, el plano se centra en él
function maker.dun(Q)
  local b = CreateFrame("Button", nil, Q.child)
  b:SetSize(DUN_W, DUN_W)
  b.tex = b:CreateTexture(nil, "ARTWORK")
  b.tex:SetAllPoints()
  art(b.tex, "dungeon", function(t) t:SetTexture("Interface\\Minimap\\Dungeon") end)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetAllPoints()
  art(b.hl, "dungeon", function(t) t:SetTexture("Interface\\Minimap\\Dungeon") end)
  b.hl:SetBlendMode("ADD")
  -- otherMap: el sitio está en otra mazmorra (lugar o de los datos): abre su plano en el atlas
  b:SetScript("OnEnter", function(self)
    local other = type(self.otherMap) == "number" and self.otherMap
    tipLines(self, other and ns.MapName(other) or T("ql_inside_title"), { T("ql_show_inside") })
  end)
  b:SetScript("OnLeave", hideTip)
  b:SetScript("OnClick", function(self)
    ns.UI.click()
    local other = type(self.otherMap) == "number" and self.otherMap
    if other then
      if ns.Atlas and ns.Atlas.ShowOnMap and ns.Maps and ns.Maps[other] then ns.Atlas.ShowOnMap(other, nil, self.pt) end
    elseif Q.d.onCenter then Q.d.onCenter(self.pt, self.q) end
  end)
  return b
end
-- previa: su icono y su nombre; al pulsarla, su ficha
function maker.link(Q)
  local b = CreateFrame("Button", nil, Q.child)
  b:SetHeight(20)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetSize(18, 18)
  b.icon:SetPoint("LEFT", 0, 0)
  b.fs = b:CreateFontString(nil, "ARTWORK")
  b.fs:SetFont(ns.FONT_TEXT, 12, "")
  b.fs:SetPoint("LEFT", b.icon, "RIGHT", 4, 0)
  b.fs:SetPoint("RIGHT", 0, 0)
  b.fs:SetJustifyH("LEFT")
  b.fs:SetWordWrap(false)
  b.fs:SetShadowOffset(1, -1)
  b.fs:SetShadowColor(0, 0, 0, 0.45)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetAllPoints()
  b.hl:SetColorTexture(0.55, 0.3, 0.05, 0.12)
  b:SetScript("OnEnter", function(self) if self.tip then self.tip(self) end end)
  b:SetScript("OnLeave", hideTip)
  b:SetScript("OnClick", function(self)
    ns.UI.click()
    local d = Q.d
    d.qsel[d.mid] = self.qid
    QL.focus[d.mid] = self.qid
    Q.detail.SetScroll(0)
    QL.Refresh()
    if d.onChange then d.onChange() end
  end)
  return b
end
-- experiencia: rectángulo morado con el relleno de la barra de experiencia de Forever y, de canto,
-- el contorno morado de sus botones en tres piezas (las esquinas no se estiran)
local XP_H = 24
local XP_FILL, XP_EDGE = "ui-hud-experiencebar-fill-experience-c60", "common-button-tertiary-depressed-normal-purple-c60"
function maker.xp(Q)
  local f = CreateFrame("Frame", nil, Q.child)
  f:SetHeight(XP_H)
  f.fill = f:CreateTexture(nil, "BACKGROUND")
  f.fill:SetPoint("TOPLEFT", 3, -3)
  f.fill:SetPoint("BOTTOMRIGHT", -3, 3)
  -- (la hoja guarda solo la parte izquierda de la barra: tools/make_forever_art.py, CROP)
  if not ns.SetForeverArt(f.fill, XP_FILL) then f.fill:SetColorTexture(0.42, 0.16, 0.62, 1) end
  local cap = math.floor(XP_H * 0.3 * 51 / 39 + 0.5)   -- la pieza mide 51x39; cada esquina, un 30 %
  local parts = { { 0, 0.3, "LEFT" }, { 0.3, 0.7 }, { 0.7, 1, "RIGHT" } }
  f.edge = {}
  for i, p in ipairs(parts) do
    local t = f:CreateTexture(nil, "BORDER")
    if not ns.SetForeverArtPart(t, XP_EDGE, p[1], 0, p[2], 1) then t:SetColorTexture(0.62, 0.30, 0.86, 0) end
    t:SetPoint("TOP"); t:SetPoint("BOTTOM")
    f.edge[i] = t
  end
  f.edge[1]:SetPoint("LEFT"); f.edge[1]:SetWidth(cap)
  f.edge[3]:SetPoint("RIGHT"); f.edge[3]:SetWidth(cap)
  f.edge[2]:SetPoint("LEFT", f.edge[1], "RIGHT"); f.edge[2]:SetPoint("RIGHT", f.edge[3], "LEFT")
  f.fs = f:CreateFontString(nil, "ARTWORK")
  f.fs:SetFont(ns.FONT_TEXT, 12, "")
  f.fs:SetTextColor(1, 1, 1)
  f.fs:SetShadowOffset(1, -1)
  f.fs:SetShadowColor(0, 0, 0, 1)
  f.fs:SetPoint("CENTER", 0, 0)
  return f
end
-- premio: casilla oscura de Forever con el icono, el canto de su calidad y el nombre
function maker.item(Q)
  local c = CreateFrame("Button", nil, Q.child)
  c:SetHeight(36)
  -- la casilla de Forever es translúcida: sobre el pergamino lleva un fondo oscuro debajo
  c.back = c:CreateTexture(nil, "BACKGROUND", nil, -1)
  c.back:SetPoint("TOPLEFT", 2, -2); c.back:SetPoint("BOTTOMRIGHT", -2, 2)
  c.back:SetColorTexture(0.07, 0.05, 0.04, 0.85)
  c.bg = c:CreateTexture(nil, "BACKGROUND")
  c.bg:SetAllPoints()
  art(c.bg, "questitemborder", function(t) t:SetColorTexture(0.1, 0.08, 0.06, 0.9) end)
  c.edge = c:CreateTexture(nil, "BORDER")
  c.edge:SetSize(28, 28)
  c.edge:SetPoint("LEFT", 4, 0)
  c.icon = c:CreateTexture(nil, "ARTWORK")
  c.icon:SetPoint("TOPLEFT", c.edge, "TOPLEFT", 1, -1)
  c.icon:SetPoint("BOTTOMRIGHT", c.edge, "BOTTOMRIGHT", -1, 1)
  c.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  c.name = c:CreateFontString(nil, "ARTWORK")
  c.name:SetFont(ns.FONT_TEXT, 11, "")
  c.name:SetShadowOffset(1, -1)
  c.name:SetShadowColor(0, 0, 0, 1)
  c.name:SetPoint("LEFT", c.edge, "RIGHT", 6, 0)
  c.name:SetPoint("RIGHT", -4, 0)
  c.name:SetJustifyH("LEFT")
  c.hl = c:CreateTexture(nil, "HIGHLIGHT")
  c.hl:SetAllPoints()
  c.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
  c:SetScript("OnEnter", function(self) itemTip(self, self.item) end)
  c:SetScript("OnLeave", hideTip)
  c:SetScript("OnClick", function(self) itemClick(self.item) end)
  return c
end

-- premios de una misión: lo aprendido en el juego (ventana del PNJ o registro, que separa los de
-- elegir de los de siempre) o los datos del addon (rewc: cuántos de la lista son de elegir; las de
-- Forever, de las listas de misiones de Wowhead Forever, con su experiencia)
local function rewardsOf(q)
  local QN = ns.QuestLearn
  local id = activeID(q[1])
  local got = QN and QN.Rewards and QN.Rewards(id)
  local st = QL.Status(q[1])
  if not got and QN and QN.LearnFromLog and (st == "log" or st == "ready") then
    QN.LearnFromLog(id)
    got = QN.Rewards(id)
  end
  local out = { choice = {}, fixed = {} }
  -- lo aprendido sin ningún objeto (dinero o experiencia solo) no tapa los objetos de los datos
  local learnedItems = got and (#(got.c or EMPTY_LIST) + #(got.r or EMPTY_LIST)) > 0
  if bookReward[id] and not learnedItems then
    out.fixed[1] = bookReward[id]
  elseif got and (learnedItems or #(q.rew or EMPTY_LIST) == 0) then
    for _, id in ipairs(got.c or EMPTY_LIST) do out.choice[#out.choice + 1] = id end
    for _, id in ipairs(got.r or EMPTY_LIST) do out.fixed[#out.fixed + 1] = id end
    out.money, out.xp = got.m, got.x
  elseif got then
    for k, id in ipairs(q.rew or EMPTY_LIST) do
      if k <= (q.rewc or 0) then out.choice[#out.choice + 1] = id else out.fixed[#out.fixed + 1] = id end
    end
    out.money, out.xp = got.m or q.money, got.x or q.xp
  else
    for k, id in ipairs(q.rew or EMPTY_LIST) do
      if k <= (q.rewc or 0) then out.choice[#out.choice + 1] = id else out.fixed[#out.fixed + 1] = id end
    end
    out.money, out.xp = q.money, q.xp
  end
  -- uno solo de elegir es uno que se da
  if #out.choice == 1 then table.insert(out.fixed, 1, out.choice[1]); out.choice = {} end
  return out
end

-- dinero como lo pinta el juego (con sus monedas) o en texto
local function coins(c)
  local s = Call(GetCoinTextureString, c)
  if type(s) == "string" and s ~= "" then return s end
  -- sin la función del juego (Forever no la da): las monedas del propio cliente detrás de cada cifra
  local g, si, co = math.floor(c / 10000), math.floor(c / 100) % 100, c % 100
  local coin = "|TInterface\\MoneyFrame\\UI-%sIcon:13:13:2:0|t"
  local out = {}
  if g > 0 then out[#out + 1] = g .. coin:format("Gold") end
  if si > 0 then out[#out + 1] = si .. coin:format("Silver") end
  if co > 0 or #out == 0 then out[#out + 1] = co .. coin:format("Copper") end
  return table.concat(out, "  ")
end

-- la cadena entera de una misión (también las previas de fuera de la mazmorra), en orden
local function chainMembers(mid, q)
  local rootOf, stepOf = chainsOf(mid)
  local root = rootOf(q[1])
  local out = {}
  for _, x in ipairs(QL.Quests(mid)) do
    if forMe(x) and rootOf(x[1]) == root then out[#out + 1] = x end
  end
  table.sort(out, function(a, b)
    local sa, sb = stepOf(a[1]), stepOf(b[1])
    if sa ~= sb then return sa < sb end
    if (a[2] or 0) ~= (b[2] or 0) then return (a[2] or 0) < (b[2] or 0) end
    return a[1] < b[1]
  end)
  return out
end
QL._chainMembers = chainMembers

local CHAIN_ROW, CHAIN_W, CHAIN_MAX = 20, 270, 14
local CHAIN_FOOT = 12   -- "Ver cadena": su hueco al pie de la página

-- lista desplegable de la cadena: oscura, por encima del pergamino, una fila corta por misión
-- (icono, número y nombre en el color de su nivel; la que se ve, resaltada). Clic: su ficha.
-- Fondo de las listas desplegables: el de Forever cortado en nueve piezas, como las listas de las
-- opciones (las esquinas, el borde dorado y la sombra sin estirar; estirado entero salía un octógono
-- en medio y lo de debajo se veía por los lados), y por dentro un fondo opaco
local DROP_PAD = 14   -- margen de las filas hasta el borde dorado
local function dropBack(f)
  local inner = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  inner:SetPoint("TOPLEFT", 10, -10); inner:SetPoint("BOTTOMRIGHT", -10, 10)
  inner:SetColorTexture(0.045, 0.038, 0.03, 1)
  if ns.ForeverArt and ns.ForeverArt["common-dropdown-bg-c60"] and ns.UI and ns.UI.foreverNine then
    ns.UI.foreverNine(f, "common-dropdown-bg-c60", 0.2, 14, "BACKGROUND")
  else
    inner:SetAllPoints()
    for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
      local e = f:CreateTexture(nil, "BORDER")
      e:SetColorTexture(0.54, 0.42, 0.18, 0.95)
      e:SetPoint(pts[1]); e:SetPoint(pts[2])
      if i <= 2 then e:SetHeight(1) else e:SetWidth(1) end
    end
  end
end

function buildChainList(Q, d)
  local f = CreateFrame("Frame", nil, Q.paper)
  f:SetFrameLevel((Q.paper:GetFrameLevel() or 1) + 30)
  f:EnableMouse(true)
  f:Hide()
  dropBack(f)
  f.rows = {}
  function f.Row(i)
    local r = f.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, f)
    r:SetHeight(CHAIN_ROW)
    r:SetPoint("TOPLEFT", DROP_PAD, -DROP_PAD - (i - 1) * CHAIN_ROW)
    r:SetPoint("RIGHT", -DROP_PAD, 0)
    r.sel = r:CreateTexture(nil, "BACKGROUND")
    r.sel:SetAllPoints()
    r.sel:SetColorTexture(1, 0.78, 0.3, 0.16)
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(15, 15)
    r.icon:SetPoint("LEFT", 0, 0)
    r.lock = r:CreateTexture(nil, "OVERLAY")
    r.lock:SetSize(9, 11)
    r.lock:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", 3, -1)
    if not ns.SetForeverArt(r.lock, "groupfinder-icon-lock") then r.lock:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK") end
    r.lock:Hide()
    r.fs = r:CreateFontString(nil, "ARTWORK")
    r.fs:SetFont(ns.FONT_TEXT, 11, "")
    r.fs:SetShadowOffset(1, -1)
    r.fs:SetShadowColor(0, 0, 0, 1)
    r.fs:SetPoint("LEFT", r.icon, "RIGHT", 5, 0)
    r.fs:SetPoint("RIGHT", 0, 0)
    r.fs:SetJustifyH("LEFT")
    r.fs:SetWordWrap(false)
    r:SetScript("OnEnter", function(self) if self.tip then self.tip(self) end end)
    r:SetScript("OnLeave", hideTip)
    r:SetScript("OnClick", function(self)
      ns.UI.click()
      f:Hide()
      d.qsel[d.mid] = self.qid
      QL.focus[d.mid] = self.qid
      Q.detail.SetScroll(0)
      QL.Refresh()
      if d.onChange then d.onChange() end
    end)
    f.rows[i] = r
    return r
  end
  return f
end

function fillChainList(Q, members, q)
  local f = Q.chainList
  local n = math.min(#members, CHAIN_MAX)
  for i = 1, n do
    local x = members[i]
    local r = f.Row(i)
    local st = questIcon(r.icon, x[1])
    local cr, cg, cb = levelColor((x[2] or 0) > 0 and x[2] or nil)
    if st == "done" then cr, cg, cb = 0.55, 0.55, 0.55 end
    cr, cg, cb = QL.Tint(x, cr, cg, cb)
    local locked = #QL.Blockers(x) > 0
    r.icon:SetAlpha(locked and 0.6 or 1)
    if locked then r.icon:SetDesaturated(true); cr, cg, cb = cr * 0.7, cg * 0.7, cb * 0.7 end
    r.lock:SetShown(locked)
    local lvl = (x[2] or 0) > 0 and (" |cff9a8f80[" .. x[2] .. "]|r") or ""
    r.fs:SetText(i .. ". " .. QL.Title(x) .. lvl)
    r.fs:SetTextColor(cr, cg, cb)
    r.sel:SetShown(x[1] == q[1])
    r.qid, r.tip = x[1], questTip(x)
    r:Show()
  end
  for i = n + 1, #f.rows do f.rows[i]:Hide() end
  f:SetSize(CHAIN_W, n * CHAIN_ROW + 2 * DROP_PAD)
  f:ClearAllPoints()
  -- el botón va abajo a la derecha de la página: la lista se abre hacia arriba
  f:SetPoint("BOTTOMRIGHT", Q.chainBtn, "TOPRIGHT", 4, 2)
  f.forQ = q[1]
  f:Show()
end

-- Lista desplegable con todas las misiones de una instancia (botón del libro en el índice y la
-- galería del atlas): las que te quedan por hacer primero, por nivel, y las hechas al final; cada
-- una con su "!" o "?", el candado si aún no se puede coger y su nivel. Un clic llama a onPick(qid).
local MENU_ROW, MENU_MAX, MENU_W = 22, 16, 300
local menu
local function buildMenu()
  local UI = ns.UI
  local f = CreateFrame("Frame", "DungeonMapsQuestMenu", UIParent)
  f:SetFrameStrata("FULLSCREEN_DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:EnableMouseWheel(true)
  f:Hide()
  dropBack(f)
  f.title = UI.label(f, 14, UI.AMBER, ns.FONT_TITLE)
  -- "Seguir": la ventana flotante con las misiones de esta mazmorra
  f.track = redButton(f, 20)
  f.track:SetPoint("TOPRIGHT", -DROP_PAD, -DROP_PAD + 3)
  f.track:SetScript("OnEnter", function(self) tipLines(self, T("qf_track"), { T("qf_track_tip") }) end)
  f.track:SetScript("OnLeave", hideTip)
  f.track:SetScript("OnClick", function(self)
    ns.UI.click()
    if ns.QuestFloat and f.mid then ns.QuestFloat.Toggle(f.mid) end
    self:SetLabel(T(ns.QuestFloat and ns.QuestFloat.Tracking(f.mid) and "qf_untrack" or "qf_track"))
  end)
  -- "Ruta": la ventana Seguir en modo Ruta (Route.lua)
  f.route = redButton(f, 20)
  f.route:SetPoint("RIGHT", f.track, "LEFT", -4, 0)
  f.route:SetLabel(T("rt_button"))
  f.route:SetScript("OnEnter", function(self) tipLines(self, T("rt_button"), { T("rt_tip") }) end)
  f.route:SetScript("OnLeave", hideTip)
  f.route:SetScript("OnClick", function()
    ns.UI.click()
    if ns.QuestFloat and f.mid then ns.QuestFloat.ShowRoute(f.mid) end
    f:Hide()
  end)
  f.title:SetPoint("TOPLEFT", DROP_PAD + 2, -DROP_PAD)
  f.title:SetPoint("RIGHT", f.route, "LEFT", -6, 0)
  f.title:SetJustifyH("LEFT")
  f.title:SetWordWrap(false)
  f.more = UI.label(f, 10, UI.INK_SOFT)
  f.more:SetPoint("BOTTOMRIGHT", -DROP_PAD - 2, DROP_PAD - 2)
  f.rows = {}
  f.offset = 0
  function f.Row(i)
    local r = f.rows[i]
    if r then return r end
    r = CreateFrame("Button", nil, f)
    r:SetHeight(MENU_ROW)
    r:SetPoint("TOPLEFT", DROP_PAD, -(DROP_PAD + 24) - (i - 1) * MENU_ROW)
    r:SetPoint("RIGHT", -DROP_PAD, 0)
    r.hl = r:CreateTexture(nil, "HIGHLIGHT")
    r.hl:SetAllPoints()
    r.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(17, 17)
    r.icon:SetPoint("LEFT", 0, 0)
    r.lock = r:CreateTexture(nil, "OVERLAY")
    r.lock:SetSize(10, 12)
    r.lock:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", 3, -1)
    if not ns.SetForeverArt(r.lock, "groupfinder-icon-lock") then r.lock:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK") end
    r.lvl = r:CreateFontString(nil, "ARTWORK")
    r.lvl:SetFont(ns.FONT_TEXT, 11, "")
    r.lvl:SetPoint("RIGHT", 0, 0)
    r.lvl:SetTextColor(0.62, 0.56, 0.5)
    r.fs = r:CreateFontString(nil, "ARTWORK")
    r.fs:SetFont(ns.FONT_TEXT, 12, "")
    r.fs:SetShadowOffset(1, -1)
    r.fs:SetShadowColor(0, 0, 0, 1)
    r.fs:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.fs:SetPoint("RIGHT", r.lvl, "LEFT", -6, 0)
    r.fs:SetJustifyH("LEFT")
    r.fs:SetWordWrap(false)
    r:SetScript("OnEnter", function(self) if self.tip then self.tip(self) end end)
    r:SetScript("OnLeave", hideTip)
    r:SetScript("OnClick", function(self)
      ns.UI.click()
      f:Hide()
      if f.onPick then f.onPick(self.qid) end
    end)
    f.rows[i] = r
    return r
  end
  function f.Fill()
    local list = f.list or EMPTY_LIST
    local n = math.min(#list, MENU_MAX)
    f.offset = math.max(0, math.min(f.offset, #list - n))
    for i = 1, n do
      local x = list[i + f.offset]
      local r = f.Row(i)
      local st = questIcon(r.icon, x[1])
      local cr, cg, cb = levelColor((x[2] or 0) > 0 and x[2] or nil)
      if st == "done" then cr, cg, cb = 0.55, 0.55, 0.55 end
      cr, cg, cb = QL.Tint(x, cr, cg, cb)
      local locked = #QL.Blockers(x) > 0
      r.icon:SetAlpha(locked and 0.6 or 1)
      if locked then r.icon:SetDesaturated(true); cr, cg, cb = cr * 0.7, cg * 0.7, cb * 0.7 end
      r.lock:SetShown(locked)
      r.fs:SetText(QL.Title(x))
      r.fs:SetTextColor(cr, cg, cb)
      r.lvl:SetText((x[2] or 0) > 0 and ("[" .. x[2] .. "]") or "")
      r.qid, r.tip = x[1], questTip(x)
      r:Show()
    end
    for i = n + 1, #f.rows do f.rows[i]:Hide() end
    local rest = #list - n
    f.more:SetText(rest > 0 and ((f.offset + 1) .. "-" .. (f.offset + n) .. " / " .. #list) or "")
    f:SetSize(MENU_W, DROP_PAD + 24 + n * MENU_ROW + (rest > 0 and 16 or 0) + DROP_PAD)
  end
  f:SetScript("OnMouseWheel", function(self, delta)
    self.offset = self.offset - delta * 3
    self.Fill()
  end)
  -- Escape o un clic fuera la cierran
  if type(UISpecialFrames) == "table" then table.insert(UISpecialFrames, "DungeonMapsQuestMenu") end
  pcall(f.RegisterEvent, f, "GLOBAL_MOUSE_DOWN")
  f:SetScript("OnEvent", function(self)
    if not self:IsShown() then return end
    local over = MouseIsOver and (Call(MouseIsOver, self) or (self.anchor and Call(MouseIsOver, self.anchor)))
    if MouseIsOver and not over then self:Hide() end
  end)
  return f
end

-- las misiones de una instancia para la lista: las que te quedan, por nivel, y las hechas al final
-- (sin las que no puedes hacer ahora: fuera de temporada o sin la profesión)
function QL.MenuQuests(mid)
  local out = {}
  for _, q in ipairs(QL.Quests(mid)) do
    if q[5] == "d" and forMe(q) and QL.Available(q) then out[#out + 1] = q end
  end
  local pos = {}
  for i, q in ipairs(out) do pos[q] = i end
  table.sort(out, function(a, b)
    local da, db = QL.Status(a[1]) == "done", QL.Status(b[1]) == "done"
    if da ~= db then return db end
    if (a[2] or 0) ~= (b[2] or 0) then return (a[2] or 0) < (b[2] or 0) end
    return pos[a] < pos[b]
  end)
  return out
end

function QL.QuestMenu(anchor, mid, onPick)
  menu = menu or buildMenu()
  if menu:IsShown() and menu.anchor == anchor then menu:Hide() return menu end
  menu.anchor, menu.onPick, menu.offset, menu.mid = anchor, onPick, 0, mid
  menu.track:SetLabel(T(ns.QuestFloat and ns.QuestFloat.Tracking(mid) and "qf_untrack" or "qf_track"))
  menu.route:SetShown(ns.Route ~= nil and ns.QuestFloat ~= nil)
  menu.list = QL.MenuQuests(mid)
  local map = ns.Maps and ns.Maps[mid]
  menu.title:SetText(T("ql_menu_title", map and ns.MapName(map) or ("#" .. mid)) .. "  |cff9a8f80(" .. #menu.list .. ")|r")
  menu.Fill()
  menu:ClearAllPoints()
  menu:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 6, 6)
  menu:Show()
  if not anchor.dmMenuHook and anchor.HookScript then
    anchor.dmMenuHook = true
    anchor:HookScript("OnHide", function(self) if menu and menu.anchor == self then menu:Hide() end end)
  end
  return menu
end

local function paintDetail(d, q, byID)
  local Q = d.qj
  local child = Q.child
  local W = math.max(160, num(Q.detail.frame:GetWidth(), 300) - 4)
  for _, pool in pairs(Q.pool) do pool.n = 0 end
  Q.places, Q.links = {}, {}
  Q.shown = q
  -- misión de Forever: la página de pergamino lleva su velo azul y el logo de Forever de fondo
  local fv = QL.IsForever(q)
  Q.paperFv:SetShown(fv)
  Q.paperLogo:SetShown(fv and Q.paperLogo.ok or false)
  local y = 0
  local function text(s, size, color, font, x, w)
    local fs = take(Q, "text", function() return maker.text(Q) end)
    fs:SetFont(font or ns.FONT_TEXT, size, "")
    -- sombra suave: la tinta se despega del pergamino sin emborronarse
    fs:SetShadowOffset(1, -1)
    fs:SetShadowColor(0, 0, 0, 0.45)
    fs:SetTextColor(color[1], color[2], color[3])
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", child, "TOPLEFT", x or 0, -y)
    fs:SetWidth(w or (W - (x or 0)))
    fs:SetText(s)
    return fs, textH(fs, size)
  end
  local function para(s, color, x)
    local _, h = text(s, 12, color or INK, nil, x)
    y = y + h + 3
  end
  local function heading(s)
    y = y + 6
    local _, h = text(s, 15, INK_TITLE, ns.FONT_TITLE)
    y = y + h + 2
  end
  local function tex(name, w, h, x, yy, fallback)
    local t = take(Q, "tex", function() return maker.tex(Q) end)
    t:SetDesaturated(false)
    t:SetVertexColor(1, 1, 1, 1)
    t:SetTexCoord(0, 1, 0, 1)
    art(t, name, fallback)
    t:SetSize(w, h)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", child, "TOPLEFT", x, -yy)
    return t
  end
  -- un sitio: dentro (icono de la mazmorra) o fuera (zona y "Mostrar en el mapa")
  local function place(p, role, x, owner)
    x = x or 0
    if not p then para("?", INK_SOFT, x) return end
    local name = placeName(p) or "?"
    local who = name
    -- empieza con un objeto: lo dice y, si se sabe, debajo dónde cae (fuera o en otra mazmorra)
    if p.kind == "item" and role == "start" then
      para(T("ql_starts_item", name), INK, x)
      if not (p.w or p.o) then return end
      who = nil
    end
    local function line(where) return who and (who .. (where and ("  ·  " .. where) or "")) or where or "" end
    if p.i or p.o then
      local b = take(Q, "dun", function() return maker.dun(Q) end)
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", child, "TOPLEFT", x, -(y - 4))
      if p.i then
        b.pt, b.q, b.otherMap = p.i, owner or q, nil
      else
        -- en otra mazmorra: su icono abre el plano de esa en el atlas, centrado en el sitio
        b.pt, b.q, b.otherMap = { p.o[2], p.o[3], p.o[4] }, owner or q, p.o[1]
      end
      Q.places[#Q.places + 1] = { kind = "inside", btn = b, place = p, role = role }
      local where = p.i and T("ql_inside") or ns.MapName(p.o[1])
      local _, h = text(line(where ~= "" and where or nil), 12, INK, nil, x + DUN_W + 6)
      y = y + math.max(h, DUN_W - 4) + 6
    elseif p.w then
      local zone = zoneName(p.w[1])
      para(line(zone), INK, x)
      -- la Feria de la Luna Negra: si está ahora allí o cuándo y dónde llega
      local fairNote, fairNow
      if p.dmf and ns.Darkmoon then fairNote, fairNow = ns.Darkmoon.Note(zoneName) end
      if fairNote then
        para(fairNote, fairNow and INK or INK_WARN, x)
      -- también sale en otras zonas (los festivales, en cada capital)
      elseif p.wAll and #p.wAll > 1 then
        local others = {}
        for _, w in ipairs(p.wAll) do
          if w ~= p.w then others[#others + 1] = zoneName(w[1]) or ("#" .. w[1]) end
        end
        para(T("ql_also_at", table.concat(others, ", ")), INK_SOFT, x)
      end
      if p.w[2] and p.w[3] then
        local b = take(Q, "red", function() return maker.red(Q) end)
        b:SetLabel(T("ql_show_map"))
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", child, "TOPLEFT", x, -y)
        b.q, b.place, b.role, b.who, b.zone = owner or q, p, role, name, zone
        Q.places[#Q.places + 1] = { kind = "world", btn = b, place = p, role = role }
        y = y + 30
      end
    else
      para(who, INK, x)
    end
  end

  -- cabecera: título, Guiarme y Compartir en una fila, nivel y escudo
  local share = Q.share
  share.q = q
  share:SetLabel(T("ql_share"))
  share:ClearAllPoints()
  share:SetPoint("TOPRIGHT", child, "TOPRIGHT", -2, 0)
  share:Show()
  -- "Guiarme", a la izquierda de Compartir: la flecha de TomTom (o el punto de ruta del juego)
  -- hasta donde toca ir ahora
  local gt = QL.GuideTarget(q, d.mid)
  local gb = Q.guide
  local dest
  if gt then
    dest = gt.inside and (gt.who .. "  ·  " .. (gt.other and ns.MapName(gt.other) or T("ql_inside"))) or (gt.who .. (gt.zone and ("  ·  " .. gt.zone) or ""))
    gb.q, gb.target, gb.dest = q, gt, dest
    gb:SetLabel(T("ql_guide"))
    gb:ClearAllPoints()
    gb:SetPoint("TOPRIGHT", share, "TOPLEFT", -6, 0)
    gb:Show()
  else
    gb.dest = nil
    gb:Hide()
  end
  -- "Ver cadena", abajo a la derecha de la página (fijo, fuera del texto que se desplaza), si la
  -- misión va en una cadena (con sus previas de fuera); el texto acaba encima del botón
  local members = chainMembers(d.mid, q)
  local cb = Q.chainBtn
  cb.q, cb.members = q, members
  if Q.chainList.forQ ~= q[1] then Q.chainList:Hide() end
  if #members >= 2 then
    cb:SetLabel(T("ql_show_chain"))
    cb:Show()
    if Q.chainList:IsShown() then fillChainList(Q, members, q) end
  else
    cb:Hide()
    Q.chainList:Hide()
  end
  Q.detail.frame:SetPoint("BOTTOMRIGHT", -26, cb:IsShown() and (CHAIN_FOOT + 30) or 18)
  local btnW = num(share:GetWidth(), 90) + (gb:IsShown() and (num(gb:GetWidth(), 90) + 6) or 0)
  local _, h = text(QL.Title(q), 19, INK_TITLE, ns.FONT_TITLE, 0, W - btnW - 10)
  y = y + math.max(h, 24) + 2
  local fs
  fs, h = text(availableFrom(q), 12, INK_SOFT)
  local crest = crestOf(d.mid, q)
  if crest then
    tex(CREST[crest], 20, 20, num(fs:GetStringWidth(), 140) + 8, y - 4,
      function(t) t:SetTexture(FACTION_ICON[crest]) end)
  end
  y = y + math.max(h, 16) + 2
  local st = QL.Status(q[1])
  if st == "done" then para(T("ql_done"), { 0.12, 0.42, 0.08 })
  elseif st == "ready" then para(T("ql_ready"), { 0.10, 0.46, 0.05 })
  elseif st == "log" then para(T("ql_inlog"), { 0.52, 0.32, 0.04 }) end
  -- aún no se puede coger: el candado y las previas que faltan (debajo, en "Antes hay que hacer")
  local blk = QL.Blockers(q)
  if #blk > 0 then
    tex("groupfinder-icon-lock", 14, 17, 0, y - 1, function(t) t:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK") end)
    local _, hh = text(T("ql_locked", quoted(blk)), 12, INK_WARN, nil, 20)
    y = y + math.max(hh, 17) + 3
  end
  local cfile, cname = questClass(q)
  if cfile then
    tex(nil, 14, 14, 0, y, function(t) t:SetTexture(CLASS_TEX); t:SetTexCoord(unpack(classCoords(cfile))) end)
    local _, hh = text(T("ql_class_quest", cname or "?"), 12, INK_SOFT, nil, 18)
    y = y + hh + 3
  end
  if QL.IsForever(q) then para(QL.ForeverMark(18) .. T("ql_forever"), { 0.08, 0.28, 0.58 }) end
  if q.learned then para(T("ql_learned"), INK_SOFT) end
  -- adónde lleva "Guiarme" (el botón va arriba, junto a Compartir)
  if dest then para(T("ql_guide_to", dest), INK_SOFT) end
  tex("questlog-frame-devider", math.min(W, 186), 15, math.floor((W - math.min(W, 186)) / 2), y + 2,
    function(t) t:SetColorTexture(0.45, 0.3, 0.12, 0.5); t:SetHeight(1) end)
  y = y + 20

  -- consejos, lo primero: lo que conviene saber antes de ir (en rojo) y lo demás
  local tips = QL.Tips(q)
  if #tips > 0 then
    heading(T("ql_tips"))
    for _, tip in ipairs(tips) do
      para((tip.warn and "!  " or "·  ") .. tip.text, tip.warn and INK_WARN or INK)
    end
  end

  -- objetivo: el del registro si la llevas; si no, los sitios marcados en el plano
  local objs = logObjectives(q[1])
  if #objs > 0 or (q.obj and #q.obj > 0) then
    heading(T("ql_objective"))
    for _, o in ipairs(objs) do para("·  " .. o.text, o.finished and INK_SOFT or INK) end
    if q.obj and #q.obj > 0 then
      local b = take(Q, "dun", function() return maker.dun(Q) end)
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -(y - 4))
      b.pt, b.q, b.otherMap = q.obj[1], q, nil
      Q.places[#Q.places + 1] = { kind = "inside", btn = b, obj = true }
      local _, hh = text(T("ql_obj_marked", #q.obj), 12, INK, nil, DUN_W + 6)
      y = y + math.max(hh, DUN_W - 4) + 6
    end
  end
  -- antes hay que hacer: las previas, cada una con el sitio donde se coge
  local pre = chain(byID, q)
  if #pre > 0 then
    heading(T("ql_requires"))
    for _, p in ipairs(pre) do
      local l = take(Q, "link", function() return maker.link(Q) end)
      l:ClearAllPoints()
      l:SetPoint("TOPLEFT", child, "TOPLEFT", 0, -y)
      l:SetWidth(W)
      local pst = questIcon(l.icon, p[1])
      l.fs:SetText(QL.Title(p))
      if pst == "done" then l.fs:SetTextColor(unpack(INK_SOFT)) else l.fs:SetTextColor(unpack(INK_LINK)) end
      l.qid, l.tip = p[1], questTip(p)
      Q.links[#Q.links + 1] = l
      y = y + 22
      if pst ~= "done" then place(p.start, "start", 22, p) end
    end
  end
  heading(T("ql_starts_at"))
  place(q.start, "start")
  heading(T("ql_turn_in"))
  place(q.finish, "finish")
  -- premios, como en la ventana del PNJ: los de elegir uno y los que se dan siempre, de dos en dos,
  -- con el dinero y la experiencia
  local rw = rewardsOf(q)
  local listed = #rw.choice + #rw.fixed
  local choiceN = #rw.choice
  rw = { choice = knownItems(rw.choice), fixed = knownItems(rw.fixed), money = rw.money, xp = rw.xp }
  -- Forever no enseña los objetos que nadie ha descubierto aún: se dice cuántos hay, sin casillas vacías
  local hidden = listed - #rw.choice - #rw.fixed
  local function grid(list)
    local cw = math.floor((W - 6) / 2)
    for k, id in ipairs(list) do
      local c = take(Q, "item", function() return maker.item(Q) end)
      local col = (k - 1) % 2
      if col == 0 and k > 1 then y = y + 40 end
      c:ClearAllPoints()
      c:SetPoint("TOPLEFT", child, "TOPLEFT", col * (cw + 6), -y)
      c:SetWidth(cw)
      local name, _, quality, icon = itemInfo(id)
      local qc = QUALITY[quality or 1] or QUALITY[1]
      c.item = id
      c.icon:SetTexture(icon)
      c.edge:SetColorTexture(qc[1] * 0.85, qc[2] * 0.85, qc[3] * 0.85, 1)
      c.name:SetText(name or ("… #" .. id))
      c.name:SetTextColor(qc[1], qc[2], qc[3])
    end
    if #list > 0 then y = y + 40 end
  end
  if #rw.choice > 0 then
    heading(T("ql_choose_reward"))
    grid(rw.choice)
  end
  if #rw.fixed > 0 or rw.money or rw.xp then
    heading(T(#rw.choice > 0 and "ql_also_receive" or "ql_you_receive"))
    grid(rw.fixed)
    -- el dinero y, a su lado, la experiencia en su rectángulo morado (debajo si no cabe)
    local x, h = 0, 0
    if rw.money then
      local fs, th = text(coins(rw.money), 12, INK)
      x, h = math.ceil(num(fs:GetStringWidth(), 60)) + 14, th
    end
    if rw.xp then
      local b = take(Q, "xp", function() return maker.xp(Q) end)
      b.fs:SetText(T("ql_xp", rw.xp))
      local bw = math.ceil(num(b.fs:GetStringWidth(), 100)) + 28
      if x > 0 and x + bw > W then
        y, x, h = y + h + 8, 0, 0
      end
      b:SetWidth(math.min(bw, W))
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", child, "TOPLEFT", x, -(y - math.floor((XP_H - 14) / 2)))
      h = math.max(h, XP_H - math.floor((XP_H - 14) / 2))
    end
    if rw.money or rw.xp then y = y + h + 6 end
  end
  if hidden > 0 then
    if #rw.choice == 0 and #rw.fixed == 0 and not (rw.money or rw.xp) then heading(T("ql_rewards_head")) end
    para(T(choiceN > 1 and #rw.choice == 0 and "ql_rewards_hidden_choice" or "ql_rewards_hidden", hidden), INK_SOFT)
  elseif #rw.choice == 0 and #rw.fixed == 0 and not (rw.money or rw.xp) and (QL.IsForever(q) or q.learned) then
    heading(T("ql_rewards_head"))
    para(T("ql_rewards_unknown"), INK_SOFT)
  end
  for _, pool in pairs(Q.pool) do
    for i = pool.n + 1, #pool do pool[i]:Hide() end
  end
  Q.detail.SetContentHeight(y + 12)
end

local function paintQuests(d)
  local Q = d.qj
  local mid = d.mid
  local byID = {}
  for _, q in ipairs(QL.Quests(mid)) do byID[q[1]] = q end
  -- la ficha: la elegida (o la marcada en el mapa); si no hay, la primera de la lista
  local sel = byID[d.qsel[mid] or QL.focus[mid] or 0]
  if sel and not forMe(sel) then sel = nil end
  -- cadenas: plegadas hasta que se abren; la que lleva la misión elegida se abre sola la primera vez
  local function isOpen(key, g)
    local v = d.chainOpen[key]
    if v ~= nil then return v end
    for _, q in ipairs(g) do
      if sel and q[1] == sel[1] then d.chainOpen[key] = true return true end
    end
    return false
  end
  local entries, shown, done = questEntries(mid, isOpen)
  if not sel then
    for _, s in ipairs(entries) do if s.q then sel = s.q break end end
  end
  d.qsel[mid] = sel and sel[1] or nil
  local w = math.max(100, num(Q.list.frame:GetWidth(), QLEFT_W - 22) - 2)
  local y = 0
  for i, s in ipairs(entries) do
    if s.q then
      local q = s.q
      s.selected = sel and q[1] == sel[1]
      s.click = function(_, button)
        if button == "RightButton" then return end
        ns.UI.click()
        if d.qsel[mid] == q[1] and QL.focus[mid] == q[1] then
          -- otra vez la misma: deja de marcarse en los mapas (la ficha sigue)
          QL.focus[mid] = nil
          if ns.QuestPin then ns.QuestPin.Clear(q[1]) end
        else
          d.qsel[mid] = q[1]
          QL.focus[mid] = q[1]
          Q.detail.SetScroll(0)
        end
        QL.Refresh()
        if d.onChange then d.onChange() end
      end
    elseif s.chain then
      s.click = function(_, button)
        if button == "RightButton" then return end
        ns.UI.click()
        d.chainOpen[s.chain] = not s.open
        paintQuests(d)
      end
    elseif s.sec then
      s.click = function(_, button)
        if button == "RightButton" then return end
        ns.UI.click()
        QL.SetSectionOpen(s.sec, not s.open)
        paintQuests(d)
      end
      s.tip = function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(s.text, 1, 0.82, 0)
        GameTooltip:AddLine(T(s.open and "ql_sec_fold" or "ql_sec_unfold"), 1, 1, 1, true)
        GameTooltip:Show()
      end
    end
    paintCard(Q, questCard(d, i), s, y, w)
    y = y + s.h + ((s.q or s.chain) and QCARD_GAP or 2)
  end
  for i = #entries + 1, #Q.cards do Q.cards[i]:Hide() end
  Q.list.SetContentHeight(y + 4)
  Q.paper:SetShown(sel ~= nil)
  if sel then
    paintDetail(d, sel, byID)
  else
    Q.share:Hide(); Q.guide:Hide(); Q.chainBtn:Hide(); Q.chainList:Hide()
    Q.paperFv:Hide(); Q.paperLogo:Hide()
  end
  d.title:SetText(shown > 0 and (T("ql_quests") .. "  |  " .. done .. "/" .. shown) or T("ql_quests"))
  d.track:SetLabel(T(ns.QuestFloat and ns.QuestFloat.Tracking(mid) and "qf_untrack" or "qf_track"))
  d.track:SetShown(shown > 0 and ns.QuestFloat ~= nil)
  d.route:SetShown(ns.Route ~= nil and ns.QuestFloat ~= nil)
end
QL._paintQuests = paintQuests

-- ancho del panel según lo que enseña, sin pasar del área del mapa
local function fitWidth(d)
  local want = WIDTH[d.mode or "quests"] or WIDTH.quests
  local pw = d:GetParent() and d:GetParent():GetWidth() or 0
  if pw and pw > 0 then
    want = math.min(want, pw)
  end
  want = math.max(300, want)
  if math.abs((d:GetWidth() or 0) - want) > 0.5 then d:SetWidth(want) end
end

local function paint(d)
  d.dirty = false
  if not (d.mid and d.mode and d:IsShown()) then return end
  fitWidth(d)
  local loot = d.mode == "loot"
  d.qj:SetShown(not loot)
  d.journal:SetShown(loot)
  if loot then
    paintLoot(d)
    d.track:Hide()
    d.route:Hide()
    d.title:SetText(T("ql_loot"))
  else
    paintQuests(d)
  end
  d.foot:SetText(loot and T("ql_foot_loot") or T("ql_foot_quests"))
end

-- parent: el área del mapa; scroll: fábrica de paneles con desplazamiento (la del atlas);
-- side: "left" (sale del borde izquierdo del mapa) o "right" (por defecto)
function QL.AttachDrawer(parent, scroll, level, side)
  local UI = ns.UI
  local left = side == "left"
  local d = CreateFrame("Frame", nil, parent)
  d.side = left and "left" or "right"
  if left then
    d:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, 0)
    d:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 0, 0)
  else
    d:SetPoint("TOPRIGHT", parent, "TOPRIGHT", 0, 0)
    d:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0, 0)
  end
  d:SetWidth(WIDTH.quests)
  d:SetFrameLevel(level)
  d:EnableMouse(true)
  d:EnableMouseWheel(true)
  d:SetScript("OnMouseWheel", function() end)
  -- fondo oscuro que se funde hacia el mapa por el lado de dentro (con su filo de bronce)
  local bg = d:CreateTexture(nil, "BACKGROUND")
  local fade = d:CreateTexture(nil, "BACKGROUND")
  local line = d:CreateTexture(nil, "BORDER")
  line:SetWidth(1)
  local dark, clear = CreateColor and CreateColor(0.035, 0.03, 0.028, 0.94), CreateColor and CreateColor(0.035, 0.03, 0.028, 0)
  if left then
    bg:SetPoint("TOPLEFT"); bg:SetPoint("BOTTOMRIGHT", -24, 0)
    fade:SetPoint("TOPLEFT", bg, "TOPRIGHT"); fade:SetPoint("BOTTOMRIGHT")
    line:SetPoint("TOPRIGHT", bg, "TOPRIGHT"); line:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT")
  else
    bg:SetPoint("TOPLEFT", 24, 0); bg:SetPoint("BOTTOMRIGHT")
    fade:SetPoint("TOPLEFT"); fade:SetPoint("BOTTOMRIGHT", bg, "BOTTOMLEFT")
    line:SetPoint("TOPLEFT", bg, "TOPLEFT"); line:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT")
  end
  bg:SetColorTexture(0.035, 0.03, 0.028, 0.94)
  fade:SetColorTexture(1, 1, 1, 1)
  if not (fade.SetGradient and dark and pcall(fade.SetGradient, fade, "HORIZONTAL",
      left and dark or clear, left and clear or dark)) then
    fade:SetColorTexture(0.035, 0.03, 0.028, 0.5)
  end
  line:SetColorTexture(0.54, 0.42, 0.18, 0.55)
  d.title = UI.label(d, 17, UI.AMBER, ns.FONT_TITLE)
  d.title:SetPoint("TOPLEFT", bg, "TOPLEFT", 14, -10)
  -- "Seguir": las misiones de esta mazmorra en una ventana flotante, fuera del atlas
  d.track = redButton(d, 24)
  d.track:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -12, -6)
  d.track:SetScript("OnEnter", function(self) tipLines(self, T("qf_track"), { T("qf_track_tip") }) end)
  d.track:SetScript("OnLeave", hideTip)
  d.track:SetScript("OnClick", function(self)
    ns.UI.click()
    if ns.QuestFloat and d.mid then ns.QuestFloat.Toggle(d.mid) end
    d.dirty = true
  end)
  d.track:Hide()
  -- "Ruta": a la izquierda de Seguir
  d.route = redButton(d, 24)
  d.route:SetPoint("RIGHT", d.track, "LEFT", -6, 0)
  d.route:SetLabel(T("rt_button"))
  d.route:SetScript("OnEnter", function(self) tipLines(self, T("rt_button"), { T("rt_tip") }) end)
  d.route:SetScript("OnLeave", hideTip)
  d.route:SetScript("OnClick", function()
    ns.UI.click()
    if ns.QuestFloat and d.mid then ns.QuestFloat.ShowRoute(d.mid) end
    d.dirty = true
  end)
  d.route:Hide()
  d.foot = UI.label(d, 11, UI.INK_SOFT)
  d.foot:SetPoint("BOTTOMLEFT", bg, "BOTTOMLEFT", 14, 8)
  d.foot:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", -14, 8)
  d.foot:SetWordWrap(true)
  d.foot:SetAlpha(0.8)
  -- diario de misiones: columna de tarjetas en el marco de Forever y la ficha en su pergamino
  local Q = CreateFrame("Frame", nil, d)
  Q:SetPoint("TOPLEFT", bg, "TOPLEFT", 10, -38)
  Q:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", -10, 40)
  Q.d, Q.cards, Q.pool, Q.places, Q.links = d, {}, {}, {}, {}
  Q.left = CreateFrame("Frame", nil, Q)
  Q.left:SetPoint("TOPLEFT"); Q.left:SetPoint("BOTTOMLEFT")
  Q.left:SetWidth(QLEFT_W)
  if not nineSlice(Q.left, "questlog-frame", 0.16, 26) then
    local t = Q.left:CreateTexture(nil, "BACKGROUND")
    t:SetAllPoints()
    t:SetColorTexture(0, 0, 0, 0.3)
  end
  Q.list = scroll(Q.left)
  Q.list.frame:SetPoint("TOPLEFT", 9, -9)
  Q.list.frame:SetPoint("BOTTOMRIGHT", -17, 9)
  Q.paper = CreateFrame("Frame", nil, Q)
  Q.paper:SetPoint("TOPLEFT", Q.left, "TOPRIGHT", 10, 0)
  Q.paper:SetPoint("BOTTOMRIGHT")
  local pbg = Q.paper:CreateTexture(nil, "BACKGROUND")
  pbg:SetAllPoints()
  -- (con el pergamino de repuesto la silueta del velo no casa: entonces va un degradado simple)
  pbg.foreverArt = art(pbg, "questbg-parchment", function(t) t:SetTexture("Interface\\AddOns\\DungeonMaps\\Media\\QuestParchment") end)
  -- resaltado de Forever en la página: velo azul que sube desde abajo y el logo, grande y tenue,
  -- abajo a la derecha (el del cliente, atlas logo-wow-forever). El velo es la silueta del propio
  -- pergamino (Media/ForeverQuestShade.tga, tools/make_quest_shade.py): tiñe solo el papel, sigue
  -- su filo rasgado y se estira con la página igual que él
  Q.paperFv = Q.paper:CreateTexture(nil, "BACKGROUND", nil, 1)
  Q.paperFv:SetAllPoints(pbg)
  if pbg.foreverArt ~= false then
    Q.paperFv:SetTexture(FOREVER_SHADE_TEX)
    Q.paperFv:SetVertexColor(QL.FOREVER_SHADE[1], QL.FOREVER_SHADE[2], QL.FOREVER_SHADE[3])
    Q.paperFv:SetAlpha(0.42)
  else
    Q.paperFv:SetPoint("TOPLEFT", pbg, "BOTTOMLEFT", 8, 190)
    QL.ForeverShade(Q.paperFv, 0.34)
  end
  Q.paperFv:Hide()
  Q.paperLogo = Q.paper:CreateTexture(nil, "BACKGROUND", nil, 2)
  Q.paperLogo:SetSize(150, 150)
  Q.paperLogo:SetPoint("BOTTOMRIGHT", -18, 16)
  Q.paperLogo.ok = Q.paperLogo.SetAtlas and C_Texture and C_Texture.GetAtlasInfo
    and Call(C_Texture.GetAtlasInfo, QL.FOREVER_LOGO) and true or false
  if Q.paperLogo.ok then
    Q.paperLogo:SetAtlas(QL.FOREVER_LOGO)
    Q.paperLogo:SetVertexColor(0.16, 0.40, 0.85)
    Q.paperLogo:SetAlpha(0.16)
  end
  Q.paperLogo:Hide()
  Q.detail = scroll(Q.paper)
  Q.detail.frame:SetPoint("TOPLEFT", 22, -20)
  Q.detail.frame:SetPoint("BOTTOMRIGHT", -26, 18)
  Q.child = Q.detail.child
  Q.share = redButton(Q.child, 24)
  Q.share:SetScript("OnEnter", function(self) tipLines(self, T("ql_share"), { T("ql_share_tip") }) end)
  Q.share:SetScript("OnLeave", hideTip)
  Q.share:SetScript("OnClick", function(self) ns.UI.click(); QL.Share(self.q) end)
  -- "Guiarme": con TomTom, su flecha; si no, el punto de ruta del juego; dentro, el plano
  Q.guide = redButton(Q.child, 24)
  Q.guide:SetScript("OnEnter", function(self)
    local lines = { T("ql_guide_tip") }
    if type(self.dest) == "string" then lines[#lines + 1] = T("ql_guide_to", self.dest) end
    if not (type(TomTom) == "table" and TomTom.AddWaypoint) then lines[#lines + 1] = T("ql_guide_tip_notomtom") end
    tipLines(self, T("ql_guide"), lines)
  end)
  Q.guide:SetScript("OnLeave", hideTip)
  Q.guide:SetScript("OnClick", function(self)
    ns.UI.click()
    if type(self.q) == "table" then QL.Guide(self.q, d.mid, d.onCenter) end
  end)
  -- "Ver cadena": abre (o cierra) la lista corta de la cadena entera, debajo del botón
  Q.chainBtn = redButton(Q.paper, 24)
  Q.chainBtn:SetPoint("BOTTOMRIGHT", Q.paper, "BOTTOMRIGHT", -26, CHAIN_FOOT)
  Q.chainBtn:SetFrameLevel((Q.paper:GetFrameLevel() or 1) + 20)
  Q.chainBtn:SetScript("OnEnter", function(self) tipLines(self, T("ql_show_chain"), { T("ql_show_chain_tip") }) end)
  Q.chainBtn:SetScript("OnLeave", hideTip)
  Q.chainBtn:SetScript("OnClick", function(self)
    ns.UI.click()
    if Q.chainList:IsShown() then Q.chainList:Hide()
    elseif type(self.members) == "table" and type(self.q) == "table" then fillChainList(Q, self.members, self.q) end
  end)
  Q.chainList = buildChainList(Q, d)
  d.qj = Q
  d.qsel = {}
  d.chainOpen = {}   -- cadena ("mapa:primera misión") -> desplegada

  -- diario de botín: columna de jefes y, a su derecha, el elegido con sus objetos
  local J = CreateFrame("Frame", nil, d)
  J:SetPoint("TOPLEFT", bg, "TOPLEFT", 10, -38)
  J:SetPoint("BOTTOMRIGHT", bg, "BOTTOMRIGHT", -10, 40)
  J.bossBtns, J.cards = {}, {}
  J.left = CreateFrame("Frame", nil, J)
  J.left:SetPoint("TOPLEFT"); J.left:SetPoint("BOTTOMLEFT")
  J.left:SetWidth(210)
  local lbg = J.left:CreateTexture(nil, "BACKGROUND")
  lbg:SetAllPoints()
  if useAtlas(lbg, "heavybronze-frame-background-c60") then
    lbg:SetVertexColor(0.55, 0.5, 0.45, 0.9)
  else
    lbg:SetColorTexture(0, 0, 0, 0.3)
  end
  local div = J.left:CreateTexture(nil, "BORDER")
  div:SetWidth(2)
  div:SetPoint("TOPLEFT", J.left, "TOPRIGHT", 0, 0); div:SetPoint("BOTTOMLEFT", J.left, "BOTTOMRIGHT", 0, 0)
  div:SetColorTexture(0.54, 0.42, 0.18, 0.7)
  J.bosses = scroll(J.left)
  J.bosses.frame:SetPoint("TOPLEFT", 4, -6)
  J.bosses.frame:SetPoint("BOTTOMRIGHT", -12, 6)

  J.head = CreateFrame("Frame", nil, J)
  J.head:SetPoint("TOPLEFT", J.left, "TOPRIGHT", 18, 0)
  J.head:SetPoint("RIGHT", J, "RIGHT", 0, 0)
  J.head:SetHeight(74)
  J.head.medal = medallion(J.head, 54)
  J.head.medal:SetPoint("LEFT", 12, 0)
  J.head.name = UI.label(J.head, 19, UI.AMBER, ns.FONT_TITLE)
  J.head.name:SetPoint("BOTTOMLEFT", J.head.medal, "RIGHT", 16, 2)
  J.head.name:SetPoint("RIGHT", J.head, "RIGHT", -8, 0)
  J.head.name:SetJustifyH("LEFT")
  J.head.name:SetWordWrap(false)
  J.head.sub = UI.label(J.head, 12, UI.INK_SOFT)
  J.head.sub:SetPoint("TOPLEFT", J.head.medal, "RIGHT", 16, -4)
  local rule = J.head:CreateTexture(nil, "ARTWORK")
  rule:SetHeight(2)
  rule:SetPoint("BOTTOMLEFT", 0, 0); rule:SetPoint("BOTTOMRIGHT", 0, 0)
  if not useAtlas(rule, "common-framedivider-c60") then rule:SetColorTexture(0.54, 0.42, 0.18, 0.6) end
  J.head.medal:EnableMouse(true)
  J.head.medal:SetScript("OnEnter", function(self)
    local e
    for _, b in ipairs(J.bossBtns) do if b:IsShown() and b.sel:IsShown() then e = b.entry end end
    if e and e.display and ns.BossModel then ns.BossModel.Show(self, e.display, "boss") end
  end)
  J.head.medal:SetScript("OnLeave", function(self) if ns.BossModel then ns.BossModel.Hide(self) end end)

  J.items = scroll(J)
  J.items.frame:SetPoint("TOPLEFT", J.head, "BOTTOMLEFT", 0, -10)
  J.items.frame:SetPoint("BOTTOMRIGHT", J, "BOTTOMRIGHT", -12, 0)
  J.empty = UI.label(J, 13, UI.INK_SOFT)
  J.empty:SetPoint("TOPLEFT", 6, -6); J.empty:SetPoint("RIGHT", -6, 0)
  J.empty:SetJustifyH("LEFT")
  J.empty:SetWordWrap(true)
  J:Hide()
  d.journal = J
  d.lootSel = {}

  d:SetScript("OnUpdate", function(self) if self.dirty then paint(self) end end)
  d:SetScript("OnShow", function(self) self.dirty = true end)
  d:Hide()
  drawers[#drawers + 1] = d

  function d:SetMap(mid)
    if self.mid ~= mid then
      self.mid = mid
      Q.list.SetScroll(0); Q.detail.SetScroll(0); J.bosses.SetScroll(0); J.items.SetScroll(0)
      self.dirty = true
    end
  end
  -- el botín, con esa entrada elegida ("b<encuentro>", "r<criatura rara>" o "trash") si la hay
  function d:ShowLoot(key)
    if self.mid and key then
      for _, e in ipairs(lootEntries(self.mid)) do
        if e.key == key then self.lootSel[self.mid] = key; J.items.SetScroll(0) break end
      end
    end
    self:SetMode("loot")
  end
  -- "quests", "loot" o nil (cerrado)
  function d:SetMode(mode)
    if self.mode ~= mode then Q.list.SetScroll(0) end
    self.mode = mode
    if mode then fitWidth(self) end
    self:SetShown(mode ~= nil)
    self.dirty = true
  end
  return d
end

function QL.Refresh()
  wipe(merged); wipe(implied); nextOf = nil
  wipe(countCache)
  if ns.QuestMarkers then ns.QuestMarkers.Refresh() end
  if ns.QuestTracker then ns.QuestTracker.Refresh() end
  if ns.QuestFloat then ns.QuestFloat.Refresh() end
  for _, d in ipairs(drawers) do d.dirty = true end
end
-- lo que usa la ventana flotante de seguimiento (QuestFloat.lua)
QL.QuestIcon, QL.LogObjectives, QL.QuestTip, QL.DropBack = questIcon, logObjectives, questTip, dropBack
QL.ChainsOf = chainsOf

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------
local refreshSoon = false   -- repintado pendiente (GET_ITEM_INFO_RECEIVED y QUEST_DATA_LOAD_RESULT)
local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_LOGIN", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED",
  "GET_ITEM_INFO_RECEIVED", "QUEST_DATA_LOAD_RESULT", "PLAYER_LEVEL_UP", "SKILL_LINES_CHANGED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event, a, b)
  if ns.Asleep() then return end   -- campo de batalla o arena
  if event == "SKILL_LINES_CHANGED" then QL.ForgetSkills(); QL.Refresh() return end
  -- la misión elegida deja de marcarse al cogerla (desde ahí la marca el registro) o al entregarla
  if (event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN") and (a or b) then
    for mid, qid in pairs(QL.focus) do
      if qid == a or (event == "QUEST_ACCEPTED" and qid == b) then QL.focus[mid] = nil end
    end
    if ns.QuestPin then
      ns.QuestPin.Clear(a)
      if event == "QUEST_ACCEPTED" and b then ns.QuestPin.Clear(b) end
    end
    if ns.Atlas and ns.Atlas.Redraw then ns.Atlas.Redraw() end
  end
  if event == "PLAYER_LOGIN" or event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN"
    or event == "QUEST_ACCEPTED" then
    refreshLog()
    if event ~= "QUEST_LOG_UPDATE" then wipe(doneSet) end
  end
  if event == "QUEST_TURNED_IN" and a then doneSet[a] = true; wipe(implied) end
  -- los nombres de objetos y misiones llegan a ráfagas (bolsas, subasta, otros addons): se repinta
  -- una vez cada poco, y solo si es de los que pidió el addon o hay algo abierto que lo enseña
  if event == "GET_ITEM_INFO_RECEIVED" or event == "QUEST_DATA_LOAD_RESULT" then
    local gone = event == "GET_ITEM_INFO_RECEIVED" and a and b == false
    if gone then
      if itemGone[a] then return end
      itemGone[a] = true   -- uno que el servidor no conoce (pocos): se quita su casilla ya
    end
    if event == "GET_ITEM_INFO_RECEIVED" and not gone and not (a and itemAsked[a]) and #drawers == 0 then return end
    if not gone and C_Timer and C_Timer.After then
      if refreshSoon then return end
      refreshSoon = true
      C_Timer.After(0.25, function() refreshSoon = false; QL.Refresh() end)
      return
    end
  end
  QL.Refresh()
end)

-- para pruebas
QL._pools = pools
QL._refreshLog = refreshLog
QL._forgetDone = function() wipe(doneSet); wipe(implied); wipe(countCache) end
QL._paint = paint
