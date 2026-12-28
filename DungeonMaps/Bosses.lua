-- Dungeon Maps · bosses, raros y patrullas
-- Dibuja sobre el lienzo de una instancia (Canvas.lua) dónde está cada boss, numerado en el
-- orden de los encuentros, los raros con todos los sitios donde pueden salir y, para los que
-- caminan, su ruta de patrulla como una línea de puntos con flechas en el sentido de la marcha.
--
-- Datos:
--  · Data/Bosses.lua (tools/find_bosses.py): las instancias clásicas, de la base de datos
--    abierta de cMaNGOS, con los nombres de los encuentros de Forever en todos los idiomas.
--  · Aprendidos en el juego: las instancias propias de Forever no están en ninguna base. Al
--    empezar un encuentro (ENCOUNTER_START, con su id) se guarda tu posición, que es la del
--    boss con unas yardas de error, y se comparte con el grupo al salir de combate.
--    Mensaje: "B1:<mapa>:<encuentro>:<x*10>:<y*10>:<z>:<modelo>:<nombre>".
--  · Retratos: cada marca lleva el modelo (CreatureDisplayInfo) de su criatura y el juego pinta
--    su retrato (SetPortraitTextureFromCreatureDisplayID) dentro de un marco propio. De los
--    aprendidos, el modelo de boss1 al empezar el encuentro.
--  · Derrotados: ENCOUNTER_END con éxito, y los bosses de tu bloqueo de banda o mazmorra.

local _, ns = ...
local Call, T = ns.Call, ns.T

local B = {}
ns.Bosses = B

local PREFIX = "DungeonMaps"
local ICONS = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"
local SIZE = {
  boss = { world = 30, paper = 28, mini = 18 },
  rare = { world = 28, paper = 26, mini = 17 },
}
-- Retrato de la criatura (de su modelo) dentro de un marco de Icons.tga: aro de bronce para
-- los bosses y borde de raro plateado con alas para los raros. Hueco del marco en fracción
-- del icono (diámetro y desplazamiento hacia abajo). Sin retrato, la placa de siempre.
local FRAME = {
  boss = { col = 1, row = 3, hole = 42 / 64, dy = 0, badge = { 3, 2 } },
  rare = { col = 2, row = 3, hole = 31 / 64, dy = 1 / 64, badge = { 0, 3 } },
}
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local DASH, GAP = 5, 4                    -- trazos de la ruta, en píxeles
local ARROW_EVERY = { world = 90, paper = 90, mini = 60 }
local MAX_DASHES = 900
local COLOR = { boss = { 1, 0.74, 0.30 }, rare = { 0.78, 0.86, 1 } }

local pools = {}        -- estilo -> { layer, pins, dashes, arrows }
B.stats = {}            -- estilo -> { iconos, trazos de ruta, trazos de flecha } del último dibujo
local killed = {}       -- encuentro -> true (instancia actual)
local killedMap, killedDiff, killedName
local KILLS_GAP = 3600  -- una hora fuera: al volver es otra copia de la mazmorra (como el rastreador)
local pending = {}      -- aprendidos que esperan a salir de combate para compartirse
local registered = false

local function cell(t, col, row)
  t:SetTexCoord(col * 0.25, (col + 1) * 0.25, row * 0.25, (row + 1) * 0.25)
end

local function locName(item)
  return (item.lname and item.lname[ns.LOCALE]) or item.name
end

---------------------------------------------------------------------------
-- Datos de la instancia: lista uniforme de marcas
--   { kind = "boss"/"rare", name, lname, order, enc, at = {{x,y,z}…}, path = {x,y,z,…}|nil, learned, flags }
--   flags (datos): bit 1 = posición aproximada, bit 2 = sin localizar (at vacío hasta aprenderlo),
--   bit 4 = encuentro de una criatura rara (Skul, Minero Johnson...): rare = true, sin número, y se
--   dibuja y se lista con los raros, aparte de los bosses (sigue siendo kind "boss" para sus muertes
--   y su botín)
---------------------------------------------------------------------------
local cache = {}

local function learnedFor(id)
  local L = ns.db and ns.db.learned
  return L and L[id]
end

-- retrato aprendido en el juego o recibido de otros jugadores: db.portraits[mapa][enc] = { modelo, propio }
local function shotFor(id, enc)
  local P = ns.db and ns.db.portraits and ns.db.portraits[id]
  local p = P and P[enc]
  return type(p) == "table" and tonumber(p[1]) or nil
end
B.PortraitFor = shotFor

-- Bandas cuyo número de encuentro aún no trae el cliente (flag 8 en Data/Bosses.lua: va el de la
-- criatura). Al empezar o acabar el combate el juego da el de verdad y su nombre (en el idioma del
-- juego): se enlaza con el jefe del mismo nombre y se recuerda en db.encAlias[mapa][real] = provisional
local function provisional(b) return math.floor((tonumber(b[8]) or 0) / 8) % 2 == 1 end

-- 71427 identifica los seis encuentros antes guardados por número de criatura.
local hyjal = { [249790] = 3337, [250070] = 3338, [249787] = 3341,
  [250074] = 3343, [250076] = 3344, [250077] = 3346 }
-- CriteriaTree da el nombre del jefe y DungeonEncounter el del encuentro.
local criteria = {
  [3337] = { "Bandalar", {koKR = "반달라", ruRU = "Бандалар", zhCN = "班达拉尔", zhTW = "邦達拉爾"} },
  [3340] = { "Sylvestris Dusksong", {esES = "Sylvestris Cantocaso", esMX = "Sylvestris Cantocaso", frFR = "Sylvestris Chandelaube", koKR = "실베스트리스 더스크송", ptBR = "Sylvestris Melipoente", ruRU = "Сильвестра Сумрачная Песня", zhCN = "希尔维斯翠丝·暮歌", zhTW = "席兒維絲翠‧暮歌"} },
  [3341] = { "Anara Chillwind", {esES = "Anara Viento Gélido", esMX = "Anara Viento Gélido", frFR = "Anara Noroît", koKR = "아나라 칠윈드", ptBR = "Anara Ventogelante", ruRU = "Анара Холодный Ветер", zhCN = "阿娜拉·寒风", zhTW = "安娜拉‧冰風"} },
  [3342] = { "Elder Minderel", {deDE = "Ältester Minderel", esES = "Anciano Minderel", esMX = "Ancestro Minderel", frFR = "Ancien Minderel", koKR = "장로 민데렐", ptBR = "Minderel Ancião", ruRU = "Старейшина Миндерел", zhCN = "长者敏德雷尔", zhTW = "明德瑞"} },
  [3485] = { "Ravus and Darlissa", {deDE = "Ravus und Darlissa", esES = "Ravus y Darlissa", esMX = "Ravus y Darlissa", frFR = "Ravus et Darlissa", koKR = "라부스와 달리사", ptBR = "Ravus e Darlissa", ruRU = "Равий и Дарлисса", zhCN = "拉弗斯与达莉莎", zhTW = "拉弗斯和妲莉莎"} },
}
function B.CriteriaName(enc, locale)
  local t = criteria[enc]
  return t and (t[2][locale or "enUS"] or t[1])
end

local function migrateHyjal(db)
  if not db then return end
  local function move(t, old, new)
    if type(t) ~= "table" or t[old] == nil then return end
    if t[new] == nil then t[new] = t[old] end
    t[old] = nil
  end
  for old, new in pairs(hyjal) do
    for _, key in ipairs({ "learned", "portraits", "reports" }) do
      if type(db[key]) == "table" then move(db[key][2981], old, new) end
    end
    local k, r = db.bossKills, db.bossTrackerRun
    if type(k) == "table" and k.mid == 2981 then move(k.set, old, new) end
    if type(r) == "table" and r.mid == 2981 then move(r.kills, old, new) end
  end
  if type(db.encAlias) == "table" then db.encAlias[2981] = nil end
end

function B.Canon(id, enc, name)
  if not (id and enc) then return enc end
  if id == 2981 then return hyjal[enc] or enc end
  local A = ns.db and type(ns.db.encAlias) == "table" and ns.db.encAlias[id]
  if type(A) == "table" and A[enc] then return A[enc] end
  local data = ns.BossData and ns.BossData[id]
  if not (data and data.bosses) then return enc end
  for _, b in ipairs(data.bosses) do if b[1] == enc then return enc end end
  if type(name) ~= "string" or name == "" then return enc end
  local lc = GetLocale and GetLocale() or ""
  for _, b in ipairs(data.bosses) do
    if provisional(b) and (b[3] == name or (type(b[4]) == "table" and b[4][lc] == name)) then
      if ns.db then
        ns.db.encAlias = type(ns.db.encAlias) == "table" and ns.db.encAlias or {}
        ns.db.encAlias[id] = ns.db.encAlias[id] or {}
        ns.db.encAlias[id][enc] = b[1]
      end
      return b[1]
    end
  end
  return enc
end

local function build(id)
  local list = {}
  local data = ns.BossData and ns.BossData[id]
  -- lo aprendido con el número de verdad de un jefe que los datos llevan con el provisional, a su sitio
  local learned = {}
  for enc, l in pairs(learnedFor(id) or {}) do
    local k = type(l) == "table" and B.Canon(id, enc, l[4]) or enc
    if learned[k] == nil or k == enc then learned[k] = l end
  end
  local have = {}
  if data then
    for _, b in ipairs(data.bosses or {}) do
      local m = { kind = "boss", enc = b[1], order = b[2], name = b[3], lname = b[4], at = b[5] or {}, path = b[6] or nil,
        display = b[7], flags = b[8] or 0 }
      local l = learned[b[1]]
      -- Las estimaciones de banda se pueden corregir con una lectura directa del jugador.
      local estimate = (id == 2981 or id == 3052) and m.flags % 2 == 1
      if (#m.at == 0 or estimate) and type(l) == "table" and l[1] and l[2] then
        -- sin sitio en los datos: el aprendido en el juego (o recibido) ocupa su lugar
        m.at, m.learned = { { l[1], l[2], l[3] or 0 } }, true
        if (not m.display or m.display == 0) and l[5] then m.display = l[5] end
      end
      if (#m.at == 0 or (estimate and not m.learned)) and ns.Contribute and ns.Contribute.Consensus then
        -- si no, lo que han reunido varios jugadores (aportaciones)
        local cx, cy, cz = ns.Contribute.Consensus(id, b[1])
        if cx then m.at, m.fromPlayers = { { cx, cy, cz or 0 } }, true end
      end
      if not m.display or m.display == 0 then m.display = shotFor(id, b[1]) end
      m.approx = m.flags % 2 == 1 and not m.learned and not m.fromPlayers
      m.rare = math.floor(m.flags / 4) % 2 == 1 or nil
      m.unlocated = #m.at == 0
      list[#list + 1] = m
      have[b[1]] = true
    end
    for _, r in ipairs(data.rares or {}) do
      list[#list + 1] = { kind = "rare", id = r[1], name = r[2], lname = r[3], at = r[4], path = r[5] or nil,
        display = r[6] }
    end
  end
  -- los números de los bosses, seguidos: los encuentros raros no cuentan
  local n = 0
  for _, m in ipairs(list) do
    if m.kind == "boss" then
      if m.rare then m.order = nil else n = n + 1; m.order = n end
    end
  end
  for enc, l in pairs(learned) do
    if not have[enc] and type(l) == "table" and l[1] and l[2] then
      local portraits = data and data.portraits
      list[#list + 1] = { kind = "boss", enc = enc, name = l[4] or "?", at = { { l[1], l[2], l[3] or 0 } }, learned = true,
        display = (portraits and portraits[enc]) or l[5] or shotFor(id, enc) }
    end
  end
  cache[id] = list
  return list
end

-- olvida la lista de un mapa (o de todos) para rehacerla con lo aprendido o recibido
function B.Invalidate(id)
  if id then cache[id] = nil else wipe(cache) end
end

function B.List(id)
  if not id then return {} end
  return cache[id] or build(id)
end

-- cómo se enseña una marca: "rare" para los raros y los encuentros raros, "boss" para el resto
local function look(m) return (m.kind == "rare" or m.rare) and "rare" or "boss" end
B.Look = look

local function hasSpot(id, enc)
  for _, m in ipairs(B.List(id)) do
    if m.enc == enc and m.at and #m.at > 0 then
      return not (m.approx and (id == 2981 or id == 3052))
    end
  end
  return false
end

---------------------------------------------------------------------------
-- Derrotados
---------------------------------------------------------------------------
-- Los derrotados se guardan (ns.db.bossKills = { mid, diff, name, seen, set }) para que sigan
-- marcados al morir y volver a entrar desde el cadáver, al recargar o al reconectar. Se olvidan
-- si cambia la mazmorra o la dificultad, tras una hora fuera, si la reinicias (el mensaje del
-- juego) o si un jefe que dabas por muerto vuelve a pelear (otra copia de la mazmorra).
local function nowSec() return Call(GetServerTime) or Call(time) or 0 end
local function diffNow()
  local _, _, d = Call(GetInstanceInfo)
  return tonumber(ns.Plain(d)) or 0
end

local function saveKills()
  if not (ns.db and killedMap) then return end
  local set = {}
  for enc in pairs(killed) do set[enc] = true end
  ns.db.bossKills = { mid = killedMap, diff = killedDiff, name = killedName, seen = nowSec(), set = set }
end

-- sigue dentro: la media hora cuenta desde la última vez que estuviste
function B.TouchKills()
  local s = ns.db and ns.db.bossKills
  if killedMap and type(s) == "table" and s.mid == killedMap then s.seen = nowSec() end
end

local function resetKilled(id)
  if not id then
    -- fuera (de fantasma camino del cuerpo, por ejemplo): se guarda lo que había y se suelta
    if killedMap then saveKills(); wipe(killed); killedMap, killedDiff, killedName = nil, nil, nil end
    return
  end
  local diff = diffNow()
  if killedMap == id and killedDiff == diff then return end
  wipe(killed); killedMap, killedDiff = id, diff
  local name = ns.Plain(Call(GetInstanceInfo))
  killedName = type(name) == "string" and name or nil   -- para reconocer el aviso de reinicio
  local s = ns.db and ns.db.bossKills
  if type(s) == "table" and s.mid == id and s.diff == diff and type(s.set) == "table"
      and nowSec() - (tonumber(s.seen) or 0) <= KILLS_GAP then
    for enc in pairs(s.set) do killed[enc] = true end
  end
  saveKills()
end

-- "<mazmorra> se ha reiniciado.": lo guardado de esa mazmorra ya no vale
local resetPattern
local function onSystemMessage(msg)
  msg = ns.Plain(msg)
  if type(msg) ~= "string" or type(INSTANCE_RESET_SUCCESS) ~= "string" then return end
  if not resetPattern then
    -- el hueco del nombre (%s o %1$s) se aparta, se escapa lo demás y el hueco pasa a (.+)
    local pat = INSTANCE_RESET_SUCCESS:gsub("%%%d?%$?s", "")
    pat = pat:gsub("[%(%)%.%+%-%*%?%[%]%^%$%%]", "%%%0")
    resetPattern = "^" .. pat:gsub("", "(.+)") .. "$"
  end
  local name = msg:match(resetPattern)
  if not name then return end
  if B.onReset then B.onReset(name) end
  local s = ns.db and ns.db.bossKills
  if type(s) == "table" and (not s.name or s.name == name) then
    ns.db.bossKills = nil
    if not ns.CurrentInstance() then wipe(killed); killedMap, killedDiff, killedName = nil, nil, nil end
  end
end

-- bosses de tu bloqueo (bandas y mazmorras con bloqueo): por el nombre, en el idioma del juego
local function readLockouts(id)
  local n = Call(GetNumSavedInstances)
  if not n or n == 0 then return end
  for i = 1, n do
    -- pcall directo y no ns.Call: Call devuelve como mucho 10 valores y aquí hacen falta
    -- el 11 (numEncounters) y el 14 (instanceID). r[1] es el ok del pcall: todo va +1.
    local r = GetSavedInstanceInfo and { pcall(GetSavedInstanceInfo, i) } or {}
    local locked, numEnc, instID
    if r[1] then locked, numEnc, instID = ns.Plain(r[6]), ns.Plain(r[12]), ns.Plain(r[15]) end
    if locked and instID == id and numEnc then
      for e = 1, numEnc do
        local bossName, _, isKilled = Call(GetSavedInstanceEncounterInfo, i, e)
        if isKilled and bossName then
          for _, m in ipairs(B.List(id)) do
            if m.kind == "boss" and (m.name == bossName or B.CriteriaName(m.enc, GetLocale()) == bossName or (m.lname and m.lname[GetLocale and GetLocale() or ""] == bossName)) then
              killed[m.enc] = true
            end
          end
        end
      end
    end
  end
  saveKills()
end

-- Los avisos de muerte solo llegan a quien está dentro: un jefe muerto mientras estabas fuera (de
-- fantasma, desconectado, en un vendedor) se lee del estado de la instancia al volver
local function reconcile(id)
  local isComplete = C_RaidLocks and C_RaidLocks.IsEncounterComplete
  if not (id and type(isComplete) == "function") then return false end
  local diff, changed = diffNow(), false
  for _, m in ipairs(B.List(id)) do
    if m.kind == "boss" and m.enc and not killed[m.enc] then
      local ok, done = pcall(isComplete, id, m.enc, diff)
      if ok and ns.Plain(done) == true then killed[m.enc] = true; changed = true end
    end
  end
  if changed then saveKills() end
  return changed
end

-- el cadáver de un jefe visto (objetivo, ratón, placa) también cuenta: cubre las muertes cuyo
-- aviso no llegó. Dentro de las mazmorras el nombre suele ser secreto: entonces no hace nada.
local function deadBossSeen(id, unit, name)
  if not Call(UnitIsDead, unit) then return false end
  local lc = GetLocale and GetLocale() or ""
  for _, m in ipairs(B.List(id)) do
    if m.kind == "boss" and m.enc and not killed[m.enc]
        and (m.name == name or (m.lname and m.lname[lc] == name)) then
      killed[m.enc] = true
      saveKills()
      if B.onKill then B.onKill(m.enc, true) end
      return true
    end
  end
  return false
end

function B.IsKilled(enc) return killed[enc] and true or false end
-- derrotado en esa mazmorra, aunque ya no estés dentro (de fantasma camino del cuerpo): lo guardado
function B.KilledIn(mid, enc)
  if killedMap == mid then return killed[enc] and true or false end
  local s = ns.db and ns.db.bossKills
  return type(s) == "table" and s.mid == mid and type(s.set) == "table" and s.set[enc] and true or false
end

---------------------------------------------------------------------------
-- Aprender y compartir
---------------------------------------------------------------------------
local function channel()
  if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and Call(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
  if IsInRaid and Call(IsInRaid) then return "RAID" end
  if IsInGroup and Call(IsInGroup) then return "PARTY" end
end

local function store(id, enc, x, y, z, name, display)
  ns.db.learned = ns.db.learned or {}
  ns.db.learned[id] = ns.db.learned[id] or {}
  ns.db.learned[id][enc] = { math.floor(x * 10 + 0.5) / 10, math.floor(y * 10 + 0.5) / 10, math.floor((z or 0) + 0.5), name,
    (display and display > 0) and display or nil }
  cache[id] = nil
end

local function flush()
  if not next(pending) or (InCombatLockdown and InCombatLockdown()) then return end
  local ch = channel()
  if ch and C_ChatInfo and C_ChatInfo.SendAddonMessage then
    for _, p in ipairs(pending) do
      local msg = ("B1:%d:%d:%d:%d:%d:%d:%s"):format(p[1], p[2], math.floor(p[3] * 10 + 0.5), math.floor(p[4] * 10 + 0.5),
        math.floor((p[5] or 0) + 0.5), p[7] or 0, (p[6] or ""):sub(1, 120))
      pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, ch)
    end
  end
  wipe(pending)
end

-- modelo del boss del encuentro (boss1), para su retrato: un PlayerModel oculto lo lee
local probe
local function bossDisplay(unit)
  unit = unit or "boss1"
  if not (UnitExists and Call(UnitExists, unit)) then return nil end
  if not probe then
    local ok, m = pcall(CreateFrame, "PlayerModel", nil, UIParent)
    if not ok or not m then return nil end
    probe = m
    -- visible pero invisible: algunos clientes no cargan el modelo en un marco oculto
    probe:SetSize(1, 1)
    probe:SetPoint("TOPLEFT", UIParent, "BOTTOMRIGHT", 50, -50)
    probe:SetAlpha(0)
    probe:Show()
  end
  pcall(probe.SetUnit, probe, unit)
  local d = Call(probe.GetDisplayInfo, probe)
  return tonumber(d)
end

-- guarda el retrato de un boss que los datos traen sin él, y lo comparte con los demás
local function learnPortrait(id, m, display)
  if not (id and m and display and display > 0) or (m.display and m.display > 0) then return end
  ns.db.portraits = ns.db.portraits or {}
  ns.db.portraits[id] = ns.db.portraits[id] or {}
  ns.db.portraits[id][m.enc] = { display, 1 }
  cache[id] = nil
  ns.Print(T("portrait_learned", locName(m)))
  if ns.Contribute and ns.Contribute.OnPortrait then ns.Contribute.OnPortrait(id, m.enc, display) end
end

local function bossOfEnc(id, enc)
  for _, m in ipairs(B.List(id)) do if m.kind == "boss" and m.enc == enc then return m end end
end

-- al apuntar, pasar el ratón o ver la placa de nombre de una criatura: si se llama como un boss
-- sin retrato de esta instancia, se lee su modelo
local function onUnitSeen(unit)
  local id = ns.CurrentInstance()
  if not id then return end
  local name = ns.Plain(Call(UnitName, unit))
  if type(name) ~= "string" or name == "" then return end
  if deadBossSeen(id, unit, name) then return end
  local lc = GetLocale and GetLocale() or ""
  for _, m in ipairs(B.List(id)) do
    if m.kind == "boss" and not (m.display and m.display > 0)
        and (m.name == name or (m.lname and m.lname[lc] == name)) then
      learnPortrait(id, m, bossDisplay(unit))
      return
    end
  end
end

local function onEncounterStart(enc, name)
  enc, name = tonumber(ns.Plain(enc)), ns.Plain(name)
  local id = ns.CurrentInstance()
  if id and enc then learnPortrait(id, bossOfEnc(id, enc), bossDisplay()) end
  if not (id and enc) or hasSpot(id, enc) then return end
  local x, y, z, _, sigma, fixed = ns.Locator.Get()
  if not fixed or (sigma and sigma > 15) then return end
  -- la posición del motor propio puede estar segura y equivocada: no enseña sitios (se comparten)
  if ns.Locator.UsingMotor and ns.Locator.UsingMotor() then return end
  name = type(name) == "string" and name or ("#" .. enc)
  local display = bossDisplay()
  store(id, enc, x, y, z, name, display)
  pending[#pending + 1] = { id, enc, x, y, z, name, display }
  ns.Print(T("boss_learned", name))
  -- mazmorras propias de Forever: también a las aportaciones (si el jugador lo permite)
  if ns.Contribute then ns.Contribute.OnLearned(id, enc, x, y, z, display) end
end

local function onMessage(prefix, text, _, sender)
  if ns.Plain(prefix) ~= PREFIX then return end
  text = ns.Plain(text)
  if type(text) ~= "string" or text:sub(1, 3) ~= "B1:" then return end
  local id, enc, x, y, z, display, name = text:match("^B1:(%d+):(%d+):(%-?%d+):(%-?%d+):(%-?%d+):(%d+):(.*)$")
  id, enc = tonumber(id), tonumber(enc)
  enc = B.Canon(id, enc)
  if not (id and enc and ns.Maps[id]) or hasSpot(id, enc) then return end
  if id == 2981 or id == 3052 then
    local known
    for _, b in ipairs(ns.BossData[id].bosses) do if b[1] == enc then known = true break end end
    if not known or not ns.MapContains(ns.Maps[id], tonumber(x) / 10, tonumber(y) / 10, tonumber(z)) then return end
  end
  if name == "" then name = nil end
  store(id, enc, tonumber(x) / 10, tonumber(y) / 10, tonumber(z), name, tonumber(display))
end

function B.Init()
  if registered then return end
  migrateHyjal(ns.db)
  registered = true
  local f = CreateFrame("Frame")
  f:RegisterEvent("ENCOUNTER_START")
  f:RegisterEvent("ENCOUNTER_END")
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:RegisterEvent("UPDATE_INSTANCE_INFO")
  f:RegisterEvent("PLAYER_TARGET_CHANGED")
  f:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
  f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
  f:RegisterEvent("CHAT_MSG_SYSTEM")
  f:SetScript("OnEvent", function(_, event, a1, a2, a3, a4, a5)
    if ns.Asleep() then return end   -- campo de batalla o arena
    if event == "PLAYER_TARGET_CHANGED" then
      onUnitSeen("target")
    elseif event == "UPDATE_MOUSEOVER_UNIT" then
      onUnitSeen("mouseover")
    elseif event == "NAME_PLATE_UNIT_ADDED" then
      if type(a1) == "string" then onUnitSeen(a1) end
    elseif event == "ENCOUNTER_START" then
      -- un jefe que dabas por muerto vuelve a pelear: es otra copia de la mazmorra
      local enc = B.Canon(ns.CurrentInstance(), tonumber(ns.Plain(a1)), ns.Plain(a2))
      if enc and killed[enc] then wipe(killed); saveKills() end
      onEncounterStart(enc, a2)
    elseif event == "ENCOUNTER_END" then
      local id = ns.CurrentInstance()
      resetKilled(id)
      local enc = B.Canon(id, tonumber(ns.Plain(a1)), ns.Plain(a2))
      if ns.Plain(a5) == 1 and enc then
        killed[enc] = true; saveKills()
        if B.onKill then B.onKill(enc) end
      end
      flush()
    elseif event == "CHAT_MSG_SYSTEM" then
      onSystemMessage(a1)
    elseif event == "CHAT_MSG_ADDON" then
      onMessage(a1, a2, a3, a4)
    elseif event == "PLAYER_REGEN_ENABLED" then
      flush()
    elseif event == "UPDATE_INSTANCE_INFO" then
      local id = ns.CurrentInstance()
      if id then resetKilled(id); readLockouts(id); reconcile(id) end
    end
  end)
end

-- al entrar en una instancia: derrotados de esta instancia y bloqueos
function B.OnInstanceChanged()
  local id = ns.CurrentInstance()
  resetKilled(id)
  if id then
    if RequestRaidInfo then pcall(RequestRaidInfo) end
    readLockouts(id)
    reconcile(id)
  end
end

---------------------------------------------------------------------------
-- Dibujo
---------------------------------------------------------------------------
-- el consejo de un jefe (Data/BossTips.lua) en el idioma del addon, o nil
local TIP_ALIAS = { esMX = "esES", ptPT = "ptBR", enGB = "enUS" }
function B.Tip(enc)
  local t = enc and ns.BossTips and ns.BossTips[enc]
  if not t then return nil end
  local lc = ns.LOCALE or "enUS"
  return t[lc] or t[TIP_ALIAS[lc] or ""] or t.enUS
end
-- añade el consejo al tooltip abierto (en verde claro, partido en líneas)
function B.AddTip(enc)
  local tip = B.Tip(enc)
  if tip and GameTooltip then GameTooltip:AddLine(tip, 0.62, 0.9, 0.62, true) end
end

local function tooltipFor(self)
  local m = self.mark
  if not (GameTooltip and m) then return end
  GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
  local c = COLOR[look(m)]
  GameTooltip:SetText(locName(m), c[1], c[2], c[3])
  if m.kind == "boss" then
    if m.rare then GameTooltip:AddLine(T("rare"), 0.85, 0.82, 0.75) end
    if m.order then GameTooltip:AddLine(T("boss_n", m.order), 0.85, 0.82, 0.75) end
    if killed[m.enc] then GameTooltip:AddLine(T("boss_defeated"), 0.6, 0.6, 0.6) end
    B.AddTip(m.enc)
  else
    GameTooltip:AddLine(T("rare"), 0.85, 0.82, 0.75)
  end
  if #m.at > 1 then GameTooltip:AddLine(T("spots", #m.at), 0.7, 0.7, 0.7, true) end
  if m.path then GameTooltip:AddLine(T("patrol_tip"), 0.7, 0.85, 1, true) end
  if m.learned then GameTooltip:AddLine(T("learned_tip"), 0.7, 0.7, 0.7, true) end
  if m.approx then GameTooltip:AddLine(T("boss_approx"), 0.7, 0.7, 0.7, true) end
  if m.fromPlayers then GameTooltip:AddLine(T("boss_from_players"), 0.7, 0.7, 0.7, true) end
  if m.kind == "boss" and m.enc and self.style == "paper" and B.onBossClick then
    GameTooltip:AddLine(T("boss_click_loot"), 0.55, 0.85, 0.45, true)
  end
  GameTooltip:Show()
  ns.BossModel.Show(self, m.display, look(m))
end

local function newPin(layer, style)
  local f = CreateFrame("Frame", nil, layer)
  -- retrato (enmascarado en círculo) debajo del marco; la placa de siempre si no hay retrato
  f.portrait = f:CreateTexture(nil, "ARTWORK", nil, 1)
  local mask = f:CreateMaskTexture()
  mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(f.portrait)
  f.portrait:AddMaskTexture(mask)
  f.icon = f:CreateTexture(nil, "ARTWORK", nil, 3)
  f.icon:SetAllPoints()
  f.icon:SetTexture(ICONS)
  if style ~= "mini" then
    f.num = f:CreateFontString(nil, "OVERLAY")
    f.num:SetFont(ns.FONT_TEXT, 10, "OUTLINE")
    f.num:SetPoint("CENTER", f, "BOTTOMRIGHT", -3, 4)
    f.num:SetTextColor(1, 0.92, 0.7)
  else
    f.num = false
  end
  f:EnableMouse(true)
  f.style = style
  -- clic en un jefe del atlas: su botín (B.onBossClick lo pone Atlas.lua)
  f:SetScript("OnMouseUp", function(self, button)
    local m = self.mark
    if button == "LeftButton" and style == "paper" and m and m.kind == "boss" and m.enc and B.onBossClick then
      B.onBossClick(m)
    end
  end)
  f:SetScript("OnEnter", tooltipFor)
  f:SetScript("OnLeave", function(self)
    if GameTooltip then GameTooltip:Hide() end
    ns.BossModel.Hide(self)
  end)
  return f
end

local function poolFor(style, parent)
  local p = pools[style]
  if not p then
    p = { pins = {}, dashes = {}, arrows = {} }
    p.layer = CreateFrame("Frame", nil, parent)
    p.lines = CreateFrame("Frame", nil, p.layer)
    p.lines:SetAllPoints(p.layer)
    pools[style] = p
  end
  if p.layer:GetParent() ~= parent then p.layer:SetParent(parent) end
  return p
end

function B.HideAll(style)
  B.stats[style] = { 0, 0, 0 }
  if ns.Camino then ns.Camino.HideAll(style) end
  local p = pools[style]
  if not p then return end
  -- al volver a mostrarse, los retratos se piden otra vez (por si el modelo aún no estaba cargado)
  for _, x in ipairs(p.pins) do x:Hide(); x.display = nil end
  for _, x in ipairs(p.dashes) do x:Hide() end
  for _, x in ipairs(p.arrows) do x:Hide() end
end

local function enabled(kind)
  local db = ns.db
  if not db or db.bosses == false then return false end
  if kind == "rare" then return db.rares ~= false end
  if kind == "patrol" then return db.patrols ~= false end
  return true
end

-- Coloca bosses, raros y rutas sobre un lienzo. style: "mini", "world" o "paper"; parent: marco
-- por encima del lienzo; level: nivel de marco de la capa; round: minimapa redondo (recorta en círculo).
local idOf = setmetatable({}, { __mode = "k" })
local function mapID(map)
  if not map then return nil end
  if idOf[map] == nil then
    idOf[map] = false
    for id, m in pairs(ns.Maps) do if m == map then idOf[map] = id break end end
  end
  return idOf[map] or nil
end
B.MapID = mapID

function B.Draw(style, parent, canvas, level, round)
  local id = canvas and mapID(canvas.map)
  if not (enabled("boss") and canvas and canvas.map and id) then B.HideAll(style) return end
  local p = poolFor(style, parent)
  local layer, f = p.layer, canvas.frame
  layer:ClearAllPoints()
  layer:SetAllPoints(f)
  layer:SetFrameLevel(level)
  p.lines:SetFrameLevel(level)
  layer:Show()
  local hw, hh = (f:GetWidth() or 0) / 2, (f:GetHeight() or 0) / 2
  local r2 = (hw - 3) ^ 2
  local function visible(dx, dy, pad)
    if round then return dx * dx + dy * dy <= r2 end
    return math.abs(dx) <= hw + pad and math.abs(dy) <= hh + pad
  end

  local np, nd, na = 0, 0, 0
  local list = B.List(id)

  -- la ruta de la mazmorra (Camino.lua): lo primero, debajo de patrullas e iconos
  if ns.Camino then ns.Camino.Draw(style, p.lines, canvas, f, visible, id) end

  -- rutas: debajo de los iconos
  if enabled("patrol") then
    local every = ARROW_EVERY[style] or 90
    for _, m in ipairs(list) do
      local path = m.path
      if path and (look(m) == "boss" or enabled("rare")) then
        local c = COLOR[look(m)]
        local npts = #path / 3
        -- cerrar el circuito si acaba cerca de donde empieza
        local closed = npts > 2 and (path[1] - path[#path - 2]) ^ 2 + (path[2] - path[#path - 1]) ^ 2 < 1600
        local segs = closed and npts or npts - 1
        local carry, sinceArrow = 0, every * 0.5
        for s = 1, segs do
          local i1, i2 = (s - 1) * 3 + 1, (s % npts) * 3 + 1
          local wgt = canvas:FloorWeight(math.min(path[i1 + 2], path[i2 + 2]) - 3, math.max(path[i1 + 2], path[i2 + 2]) + 3)
          local x1, y1 = canvas:Project(path[i1], path[i1 + 1], path[i1 + 2])
          local x2, y2 = canvas:Project(path[i2], path[i2 + 1], path[i2 + 2])
          local L = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
          if wgt > 0 and L > 0.5 then
            local ux, uy = (x2 - x1) / L, (y2 - y1) / L
            local alpha = (wgt < 1 and 0.35 or 0.9) * (killed[m.enc] and 0.45 or 1)
            local t = carry
            while t < L and nd < MAX_DASHES do
              local t2 = math.min(L, t + DASH)
              local ax, ay = x1 + ux * t, y1 + uy * t
              local bx, by = x1 + ux * t2, y1 + uy * t2
              if visible((ax + bx) / 2, (ay + by) / 2, 0) then
                nd = nd + 1
                local d = p.dashes[nd]
                if not d then
                  d = p.lines:CreateLine(nil, "ARTWORK")
                  d:SetColorTexture(1, 1, 1, 1)
                  p.dashes[nd] = d
                end
                d:SetStartPoint("CENTER", f, ax, -ay)
                d:SetEndPoint("CENTER", f, bx, -by)
                d:SetThickness(style == "mini" and 1.6 or 2.2)
                d:SetVertexColor(c[1], c[2], c[3], alpha)
                d:Show()
              end
              t = t + DASH + GAP
            end
            carry = t - L
            -- flechas en el sentido de la marcha
            local pos = every - sinceArrow
            while pos < L do
              local ax, ay = x1 + ux * pos, y1 + uy * pos
              if visible(ax, ay, 0) then
                -- punta de flecha: dos trazos desde la punta hacia atrás
                local sz = style == "mini" and 4 or 5.5
                local tx, ty = ax + ux * sz * 0.6, ay + uy * sz * 0.6
                for side = -1, 1, 2 do
                  na = na + 1
                  local a = p.arrows[na]
                  if not a then
                    a = p.lines:CreateLine(nil, "OVERLAY")
                    a:SetColorTexture(1, 1, 1, 1)
                    p.arrows[na] = a
                  end
                  local bx = tx - ux * sz * 1.4 - uy * sz * side
                  local by = ty - uy * sz * 1.4 + ux * sz * side
                  a:SetStartPoint("CENTER", f, tx, -ty)
                  a:SetEndPoint("CENTER", f, bx, -by)
                  a:SetThickness(style == "mini" and 1.6 or 2.2)
                  a:SetVertexColor(c[1], c[2], c[3], alpha)
                  a:Show()
                end
              end
              pos = pos + every
            end
            sinceArrow = (L - (pos - every))
          end
        end
      end
    end
  end

  -- iconos
  for _, m in ipairs(list) do
    if look(m) == "boss" or enabled("rare") then
      local size = SIZE[look(m)][style] or 20
      local dead = m.kind == "boss" and killed[m.enc]
      for k, at in ipairs(m.at) do
        local dx, dy = canvas:Project(at[1], at[2], at[3])
        local wgt = canvas:FloorWeight((at[3] or 0) - 4, (at[3] or 0) + 4)
        if wgt > 0 and visible(dx, dy, size) then
          np = np + 1
          local pin = p.pins[np]
          if not pin then pin = newPin(layer, style); p.pins[np] = pin end
          pin:SetFrameLevel(level + 1)
          pin:ClearAllPoints()
          pin:SetPoint("CENTER", f, "CENTER", dx, -dy)
          pin:SetSize(size, size)
          local fr = FRAME[look(m)]
          local hasPortrait = m.display and m.display > 0 and SetPortraitTextureFromCreatureDisplayID
          if hasPortrait then
            if pin.display ~= m.display then
              local ok = pcall(SetPortraitTextureFromCreatureDisplayID, pin.portrait, m.display)
              -- si falla, no se recuerda: el siguiente dibujo lo vuelve a intentar en vez de
              -- mostrar el retrato anterior de este marco reutilizado
              pin.display = ok and m.display or nil
              if not ok then hasPortrait = false end
            end
          end
          if hasPortrait then
            cell(pin.icon, fr.col, fr.row)
            local hole = size * fr.hole
            pin.portrait:ClearAllPoints()
            pin.portrait:SetPoint("CENTER", pin, "CENTER", 0, -size * fr.dy)
            pin.portrait:SetSize(hole, hole)
            pin.portrait:SetDesaturated(dead and true or false)
            pin.portrait:Show()
          else
            cell(pin.icon, fr.badge[1], fr.badge[2])
            pin.portrait:Hide()
          end
          pin.icon:SetDesaturated(dead and true or false)
          if pin.num then
            pin.num:SetText((m.order and k == 1) and m.order or "")
            pin.num:SetShown(m.order ~= nil)
          end
          pin.mark = m
          local alpha = wgt < 1 and 0.4 or 1
          if dead then alpha = alpha * 0.55 end
          if #m.at > 1 then alpha = alpha * 0.75 end
          pin:SetAlpha(alpha)
          pin:Show()
        end
      end
    end
  end

  B.stats[style] = { np, nd, na }
  for i = np + 1, #p.pins do p.pins[i]:Hide() end
  for i = nd + 1, #p.dashes do p.dashes[i]:Hide() end
  for i = na + 1, #p.arrows do p.arrows[i]:Hide() end
end

-- interruptor general (botón del mapa M, /dmaps bosses)
function B.Toggle()
  ns.db.bosses = not (ns.db.bosses ~= false)
  return ns.db.bosses
end

function B.Count(id)
  local nb, nr, np = 0, 0, 0
  for _, m in ipairs(B.List(id)) do
    if look(m) == "boss" then nb = nb + 1 else nr = nr + 1 end
    if m.path then np = np + 1 end
  end
  return nb, nr, np
end
