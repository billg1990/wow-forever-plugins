-- Dungeon Maps · Misiones y botín aprendidos en el juego
-- Las mazmorras propias de WoW Forever (mapas >= 2700) no están en ninguna base de datos: lo que
-- se ve en el panel de misiones y botín de esas mazmorras lo aprende el addon mientras juegas.
--  · Misiones: al aceptarla se guarda quién la da y dónde (dentro de la mazmorra, el sitio en
--    el mapa; fuera, la zona y el punto del mapa de la zona); al entregarla, quién la recoge.
--    Es de la mazmorra si la aceptas dentro, si el registro la agrupa bajo el nombre de la
--    mazmorra o si avanza dentro. Cada vez que un objetivo avanza dentro, ese sitio se guarda
--    como sitio del objetivo (hasta 8, separados entre sí).
--  · Botín: al despojar un cadáver dentro, cada objeto con la criatura que lo soltó
--    (GetLootSourceInfo); la criatura es un jefe si era boss1..boss5 de un encuentro. Se cuentan
--    los cadáveres despojados para dar la probabilidad cuando hay bastantes.
-- Lo propio se guarda en DungeonMapsDB.qlLearned. Con la casilla de compartir (y su aviso nuevo,
-- que nombra misiones y botín) también viaja a los demás por el canal del addon, solo lo de dentro
-- de esas mazmorras: de quien da o recoge una misión fuera, la zona y no el punto. Lo recibido va a
-- DungeonMapsDB.qlShared y sale en el panel cuando lo confirman dos fuentes (contando la propia).

local _, ns = ...
local Call, T = ns.Call, ns.T

local QN = {}
ns.QuestLearn = QN

local MIN_MAP = 2700         -- solo mazmorras propias de Forever
local MAX_OBJ = 8            -- sitios de objetivo por misión
local OBJ_GAP = 15           -- yd entre dos sitios de objetivo
local MIN_KILLS = 3          -- cadáveres antes de dar un porcentaje
local BOSS_Q, TRASH_Q = 2, 3 -- calidad mínima que se guarda (verde para jefes, azul para el resto)
local MAX_CORPSES = 400      -- cadáveres recordados (para no contar dos veces el mismo)

local detail, completing     -- QUEST_DETAIL / QUEST_COMPLETE pendientes
local ghost, learnTip, learnTipsOnAccept   -- consejos aprendidos (más abajo)
local progress = {}          -- misión -> objetivos cumplidos (para ver cuándo avanza)
local corpses, corpseList = {}, {}
local bossNpc = {}           -- criatura -> encuentro (boss1..boss5 del encuentro en curso)
local nameIndex              -- nombre de mazmorra (minúsculas) -> mapa

local function db()
  if not ns.db then return nil end
  local L = ns.db.qlLearned
  if type(L) ~= "table" then L = {}; ns.db.qlLearned = L end
  L.quests = L.quests or {}
  L.loot = L.loot or {}
  L.bossNpc = L.bossNpc or {}
  return L
end

local function r1(v) return math.floor(v * 10 + 0.5) / 10 end
local function r4(v) return math.floor(v * 10000 + 0.5) / 10000 end

-- se aprende en las de Forever (lo que traen los datos de ellas también salió de aquí y puede
-- estar incompleto: se sigue aprendiendo y el panel junta las dos cosas)
local function learnable(mid)
  return type(mid) == "number" and mid >= MIN_MAP and ns.Maps and ns.Maps[mid] and true or false
end
QN.Learnable = learnable

local function npcOf(guid)
  guid = ns.Plain(guid)
  if type(guid) ~= "string" then return nil end
  local kind, _, _, _, _, id = strsplit("-", guid)
  id = tonumber(id)
  if not id then return nil end
  if kind == "Creature" or kind == "Vehicle" then return "npc", id end
  if kind == "GameObject" then return "go", id end
end

-- dónde estoy: dentro, el sitio en el mapa de la mazmorra; fuera, la zona y su punto
local function here()
  local id = ns.CurrentInstance()
  if id then
    local x, y, z, _, sigma, fixed = ns.Locator.Get()
    local motor = ns.Locator.UsingMotor and ns.Locator.UsingMotor()
    if fixed and x and not motor and not (sigma and sigma > 15) then return { i = { r1(x), r1(y), r1(z or 0) } }, id end
    return {}, id
  end
  local ui = C_Map and Call(C_Map.GetBestMapForUnit, "player")
  local pos = ui and Call(C_Map.GetPlayerMapPosition, ui, "player")
  if pos and pos.GetXY then
    local ok, x, y = pcall(pos.GetXY, pos)
    if ok and x and y and (x > 0 or y > 0) then return { w = { ui, r4(x), r4(y) } } end
  end
  return {}
end

local function questUnit()
  for _, u in ipairs({ "questnpc", "npc" }) do
    local guid = Call(UnitGUID, u)
    if guid then
      local kind, id = npcOf(guid)
      if kind then return kind, id, Call(UnitName, u) end
    end
  end
end

-- registro: nivel, título y encabezado (zona o mazmorra) de una misión
local function logEntry(qid)
  local CQ = C_QuestLog
  local header
  if CQ and CQ.GetNumQuestLogEntries and CQ.GetInfo then
    for i = 1, Call(CQ.GetNumQuestLogEntries) or 0 do
      local info = Call(CQ.GetInfo, i)
      if info then
        if info.isHeader then header = info.title
        elseif info.questID == qid then return info.level, info.title, header end
      end
    end
  elseif GetNumQuestLogEntries and GetQuestLogTitle then
    for i = 1, Call(GetNumQuestLogEntries) or 0 do
      local title, level, _, isHeader, _, _, _, id = Call(GetQuestLogTitle, i)
      if isHeader then header = title elseif id == qid then return level, title, header end
    end
  end
end

-- mazmorra por el nombre del encabezado del registro (en el idioma del cliente o en el del addon)
local function mapByName(name)
  if type(name) ~= "string" or name == "" then return nil end
  if not nameIndex then
    nameIndex = {}
    local lc = Call(GetLocale) or "enUS"
    for id, m in pairs(ns.Maps or {}) do
      if id >= MIN_MAP then
        for _, n in ipairs({ m.name, m.lname and m.lname[lc], ns.MapName(m), Call(GetRealZoneText, id) }) do
          if type(n) == "string" and n ~= "" then nameIndex[n:lower()] = id end
        end
      end
    end
  end
  return nameIndex[name:lower()]
end

local function questOf(mid, qid, create)
  local L = db()
  if not L then return nil end
  local Q = L.quests[mid]
  if not Q then
    if not create then return nil end
    Q = {}; L.quests[mid] = Q
  end
  local q = Q[qid]
  if not q and create then q = { obj = {} }; Q[qid] = q end
  return q
end

-- mapa al que ya pertenece una misión aprendida
local function knownMap(qid)
  local L = db()
  for mid, Q in pairs(L and L.quests or {}) do if Q[qid] then return mid end end
end

local function fill(q, qid)
  local lvl, title = logEntry(qid)
  if lvl and lvl > 0 then q.lvl = lvl end
  if title and title ~= "" then
    q.title = q.title or title
    q.names = q.names or {}
    q.names[Call(GetLocale) or "enUS"] = title
  end
end

local function changed() if ns.QuestLoot then ns.QuestLoot.Refresh() end end

---------------------------------------------------------------------------
-- Compartir (Contribute.QueueQL)
--   M:<mapa>:<misión>:<nivel>:<da>:<recoge>~<idioma>~<título>~<quien la da>~<quien la recoge>
--     da/recoge: "-", o "n<criatura>"/"g<objeto>" con "@i<x*10>,<y*10>,<z>" dentro o "@<UiMap>" fuera
--   O:<mapa>:<misión>:<x*10>:<y*10>:<z>                    un sitio del objetivo
--   L:<mapa>:<fuente>:<cadáveres>:<obj>x<veces>,…[~<nombre>]   fuente "e<encuentro>" o "n<criatura>"
---------------------------------------------------------------------------
local LOOT_EVERY = 60        -- s: el botín se junta y sale de golpe
local outbox, outboxTimer = {}, false

local function canShare()
  return ns.Contribute and ns.Contribute.QuestLootAllowed and ns.Contribute.QuestLootAllowed() or false
end

local function rnd(v) return math.floor(v + 0.5) end

-- sin separadores y cortado sin partir una letra de varios bytes
local function clean(v, n)
  if type(v) ~= "string" then return "" end
  v = v:gsub("[~|\r\n]", "")
  if #v > n then v = v:sub(1, n):gsub("[\192-\255][\128-\191]*$", "") end
  return v
end

local function placeTok(p)
  if not (p and p.id and p.id > 0 and (p.kind == "npc" or p.kind == "go")) then return "-" end
  local t = (p.kind == "go" and "g" or "n") .. p.id
  if p.i then return t .. ("@i%d,%d,%d"):format(rnd(p.i[1] * 10), rnd(p.i[2] * 10), rnd(p.i[3] or 0)) end
  if p.w then return t .. "@" .. p.w[1] end
  return t
end

local function shareQuest(mid, qid, q)
  if not canShare() then return end
  ns.Contribute.QueueQL(("M:%d:%d:%d:%s:%s~%s~%s~%s~%s"):format(mid, qid, q.lvl or 0, placeTok(q.start),
    placeTok(q.finish), Call(GetLocale) or "enUS", clean(q.title, 70), clean(q.start and q.start.name, 40),
    clean(q.finish and q.finish.name, 40)))
end

local function shareSpot(mid, qid, pt)
  if not canShare() then return end
  ns.Contribute.QueueQL(("O:%d:%d:%d:%d:%d"):format(mid, qid, rnd(pt[1] * 10), rnd(pt[2] * 10), rnd(pt[3] or 0)))
end

local function flushLoot()
  outboxTimer = false
  if not canShare() then wipe(outbox) return end
  for mid, keys in pairs(outbox) do
    for key, e in pairs(keys) do
      local tail = (e.name and key:sub(1, 1) == "n") and ("~" .. clean(e.name, 40)) or ""
      local head = ("L:%d:%s:%d:"):format(mid, key, e.k)
      local parts, len = {}, #head + #tail
      for item, n in pairs(e.items) do
        local part = item .. "x" .. n
        if len + #part + 1 > 250 and #parts > 0 then
          ns.Contribute.QueueQL(head .. table.concat(parts, ",") .. tail)
          head = ("L:%d:%s:0:"):format(mid, key)
          wipe(parts)
          len = #head + #tail
        end
        parts[#parts + 1] = part
        len = len + #part + 1
      end
      -- también sin objetos: los cadáveres cuentan para la probabilidad
      ns.Contribute.QueueQL(head .. table.concat(parts, ",") .. tail)
    end
  end
  wipe(outbox)
end
QN.FlushLoot = flushLoot

local function toOutbox(mid, key, kills, item, name)
  if not canShare() then return end
  outbox[mid] = outbox[mid] or {}
  local e = outbox[mid][key]
  if not e then e = { k = 0, items = {} }; outbox[mid][key] = e end
  e.k = e.k + (kills or 0)
  if item then e.items[item] = (e.items[item] or 0) + 1 end
  if name and not e.name then e.name = name end
  if not outboxTimer and C_Timer then
    outboxTimer = true
    C_Timer.After(LOOT_EVERY, flushLoot)
  end
end

---------------------------------------------------------------------------
-- Premios de las misiones
---------------------------------------------------------------------------
-- Lo que da una misión lo enseña el juego en la ventana del PNJ (al ofrecerla y al entregarla) y
-- en el registro (si la llevas). Se guarda, de cualquier misión, en DungeonMapsDB.qlRewards:
--   [misión] = { c = {objetos a elegir uno}, r = {objetos que se dan siempre}, m = cobre, x = experiencia }
-- y la ficha del diario lo enseña cuando los datos del addon no traen nada (las de Forever).
local function itemOf(link)
  return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end

-- Devuelve los premios y si la lectura está completa: falta algún objeto si el juego aún no lo
-- tiene en caché (su enlace sale nil), y entonces no se guarda para poder leerlo más tarde.
local function readRewards(qid, fromLog)
  local out = { c = {}, r = {} }
  local numC = fromLog and GetNumQuestLogChoices or GetNumQuestChoices
  local numR = fromLog and GetNumQuestLogRewards or GetNumQuestRewards
  local link = fromLog and GetQuestLogItemLink or GetQuestItemLink
  local nC, nR = tonumber(Call(numC, qid)) or 0, tonumber(Call(numR, qid)) or 0
  for i = 1, nC do
    local id = itemOf(Call(link, "choice", i))
    if id then out.c[#out.c + 1] = id end
  end
  for i = 1, nR do
    local id = itemOf(Call(link, "reward", i))
    if id then out.r[#out.r + 1] = id end
  end
  local m = tonumber(Call(fromLog and GetQuestLogRewardMoney or GetRewardMoney, qid)) or 0
  local x = tonumber(Call(fromLog and GetQuestLogRewardXP or GetRewardXP, qid)) or 0
  if m > 0 then out.m = m end
  if x > 0 then out.x = x end
  return out, (#out.c == nC and #out.r == nR)
end

local function saveRewards(qid, r, complete)
  qid = tonumber(qid)
  if not (ns.db and qid and qid > 0 and r) then return end
  if #r.c == 0 and #r.r == 0 and not r.m and not r.x then return end
  local R = ns.db.qlRewards
  if type(R) ~= "table" then R = {}; ns.db.qlRewards = R end
  local old = R[qid]
  -- incompleta (objetos sin cargar): no se guarda, para que se vuelva a leer más tarde; de lo
  -- ya guardado solo se actualizan el dinero y la experiencia
  if not complete then
    if old then old.m, old.x = r.m or old.m, r.x or old.x end
    return
  end
  -- lo ya visto no se pierde si esta vez el juego aún no tenía algún objeto cargado
  if old and (#old.c + #old.r) > (#r.c + #r.r) then
    old.m, old.x = r.m or old.m, r.x or old.x
    return
  end
  R[qid] = r
  changed()
end

function QN.Rewards(qid)
  local R = ns.db and ns.db.qlRewards
  return type(R) == "table" and R[qid] or nil
end

-- de una misión del registro: se elige un momento en el registro para leerla y se deja como estaba
-- triedLog[misión] = true si ya se leyó entera; si no, el momento del último intento (se
-- reintenta pasados RETRY_LOG segundos, cuando el juego ya haya cargado los objetos)
local triedLog = {}
local RETRY_LOG = 5
function QN.LearnFromLog(qid)
  if not SelectQuestLogEntry then return end
  local t = GetTime and GetTime() or 0
  local tried = triedLog[qid]
  if tried == true or (tried and t - tried < RETRY_LOG) then return end
  triedLog[qid] = t
  local CQ = C_QuestLog
  local idx = CQ and Call(CQ.GetLogIndexForQuestID, qid)
  if not idx and GetQuestLogIndexByID then idx = Call(GetQuestLogIndexByID, qid) end
  if not idx and GetNumQuestLogEntries and GetQuestLogTitle then
    for i = 1, Call(GetNumQuestLogEntries) or 0 do
      local _, _, _, isHeader, _, _, _, id = Call(GetQuestLogTitle, i)
      if not isHeader and id == qid then idx = i break end
    end
  end
  if not (idx and idx > 0) then return end
  local prev = Call(GetQuestLogSelection)
  if not pcall(SelectQuestLogEntry, idx) then return end
  local r, complete = readRewards(qid, true)
  if prev and prev > 0 then pcall(SelectQuestLogEntry, prev) end
  if complete then triedLog[qid] = true end
  saveRewards(qid, r, complete)
end

---------------------------------------------------------------------------
-- Consejos aprendidos (de cualquier misión, no solo de las mazmorras de Forever): lo que ninguna
-- base de datos dice. En DungeonMapsDB.qlTips[misión] = { g = se coge siendo fantasma, ge = se
-- entrega siendo fantasma, t = segundos de tiempo límite, sh = true/false si se puede compartir }.
-- Con la casilla de compartir viaja como T:<misión>:<código> (g, ge, t<segundos>, sh, ns) y lo de
-- los demás cuenta cuando lo dan dos fuentes (QN.Tips).
---------------------------------------------------------------------------
local TIP_CODES = { g = true, ge = true, sh = true, ns = true }

function ghost()
  return (Call(UnitIsGhost, "player") or Call(UnitIsDeadOrGhost, "player")) and true or false
end

local function tipsDB()
  if not ns.db then return nil end
  local T2 = ns.db.qlTips
  if type(T2) ~= "table" then T2 = {}; ns.db.qlTips = T2 end
  return T2
end

-- guarda un código (g, ge, sh, ns o t<segundos>) y lo manda si es nuevo
function learnTip(qid, code)
  local D = tipsDB()
  if not (D and qid and qid > 0) then return end
  local e = D[qid] or {}
  local new
  if code == "g" or code == "ge" then
    new = not e[code]; e[code] = true
  elseif code == "sh" or code == "ns" then
    local v = code == "sh"
    new = e.sh ~= v; e.sh = v
  else
    local secs = tonumber(code:match("^t(%d+)$"))
    if not secs then return end
    new = e.t ~= secs; e.t = secs
  end
  D[qid] = e
  if new then
    if canShare() then ns.Contribute.QueueQL(("T:%d:%s"):format(qid, code)) end
    changed()
  end
end

-- al aceptarla: si eras fantasma, su tiempo límite y si se puede compartir (cuando el registro ya la tiene)
function learnTipsOnAccept(qid, wasGhost)
  if wasGhost then learnTip(qid, "g") end
  local function later()
    local CQ = C_QuestLog
    local total = CQ and Call(CQ.GetTimeAllowed, qid)
    total = tonumber(total)
    if total and total > 0 then learnTip(qid, "t" .. math.floor(total + 0.5)) end
    local push = CQ and Call(CQ.IsPushableQuest, qid)
    if push == true then learnTip(qid, "sh") elseif push == false then learnTip(qid, "ns") end
  end
  if C_Timer and C_Timer.After then C_Timer.After(1, later) else later() end
end

local MAX_TIP_Q = 500

-- lo propio, y lo de los demás confirmado por dos fuentes: { ghost, ghostEnd, timed, share }
function QN.Tips(qid)
  local own = ns.db and type(ns.db.qlTips) == "table" and ns.db.qlTips[qid]
  local S = ns.db and ns.db.qlShared
  local other = S and type(S.tips) == "table" and S.tips[qid]
  if not (own or other) then return nil end
  local out = {}
  local function two(code) local e = other and other[code] return e and (e.n or 0) >= 2 end
  own = own or {}
  out.ghost = own.g or two("g") or nil
  out.ghostEnd = own.ge or two("ge") or nil
  if own.sh ~= nil then out.share = own.sh
  elseif two("sh") then out.share = true
  elseif two("ns") then out.share = false end
  out.timed = own.t
  if not out.timed and other then
    for code, e in pairs(other) do
      local secs = tonumber(code:match("^t(%d+)$"))
      if secs and (e.n or 0) >= 2 then out.timed = secs end
    end
  end
  return out
end

---------------------------------------------------------------------------
-- Misiones
---------------------------------------------------------------------------
-- una misión de fase de Forever (Data/Phases.lua) que se ofrece o se coge está abierta: se guarda en
-- db.qlOpen (día) y se comparte una vez con A:<id>, para que los demás la vean disponible
local function notePhaseOpen(qid)
  local S = ns.Seasons
  local st = S and S.State({ qid })
  if not (st and st.kind == "phase") then return end
  ns.db.qlOpen = type(ns.db.qlOpen) == "table" and ns.db.qlOpen or {}
  if ns.db.qlOpen[qid] then return end
  ns.db.qlOpen[qid] = math.floor((time and time() or 0) / 86400)
  S.Invalidate()
  if ns.QuestLoot and ns.QuestLoot.Refresh then ns.QuestLoot.Refresh() end
  local C = ns.Contribute
  if C and C.QueueQL and C.PhaseShareAllowed and C.PhaseShareAllowed() then C.QueueQL("A:" .. qid) end
end

local function onDetail()
  local qid = Call(GetQuestID)
  if not qid or qid == 0 then detail = nil return end
  notePhaseOpen(qid)
  local kind, id, name = questUnit()
  local place, inside = here()
  -- compartida por otro jugador: quien la ofrece no dice dónde empieza
  local g = Call(UnitGUID, "questnpc")
  local shared = Call(UnitIsPlayer, "questnpc") or (type(g) == "string" and g:find("^Player%-") ~= nil)
  detail = { qid = qid, kind = kind, id = id, name = name, place = place, inside = inside,
    title = Call(GetTitleText), ghost = ghost(), shared = shared and true or nil }
  saveRewards(qid, readRewards(qid, false))
end

local function onAccepted(a, b)
  -- clásico: (índice en el registro, misión); los clientes nuevos dan solo la misión
  local qid = tonumber(b) or tonumber(a)
  if not qid then return end
  notePhaseOpen(qid)
  local d = (detail and detail.qid == qid) and detail or nil
  learnTipsOnAccept(qid, d and d.ghost)
  local _, _, header = logEntry(qid)
  local mid = (d and d.inside) or ns.CurrentInstance() or mapByName(header) or knownMap(qid)
  if not learnable(mid, "quests") then detail = nil return end
  local q = questOf(mid, qid, true)
  fill(q, qid)
  if d and d.title and not q.title then q.title = d.title end
  if d and d.shared then
    -- compartida por un jugador: q.start se queda como estaba
  elseif d and d.kind then
    q.start = { kind = d.kind, id = d.id, name = d.name, i = d.place.i, w = d.place.w }
  elseif d then
    q.start = q.start or { kind = "item", id = 0 }
  end
  detail = nil
  shareQuest(mid, qid, q)
  changed()
end

local function onComplete()
  local qid = Call(GetQuestID)
  if not qid or qid == 0 then completing = nil return end
  local kind, id, name = questUnit()
  completing = { qid = qid, kind = kind, id = id, name = name, place = (here()), ghost = ghost() }
  saveRewards(qid, readRewards(qid, false))
end

local function onTurnedIn(qid)
  qid = tonumber(ns.Plain(qid))
  local c = completing
  completing = nil
  if not qid then return end
  if c and c.qid == qid and c.ghost then learnTip(qid, "ge") end
  local mid = knownMap(qid)
  if not mid then return end
  local q = questOf(mid, qid)
  if c and c.qid == qid and c.kind then
    q.finish = { kind = c.kind, id = c.id, name = c.name, i = c.place.i, w = c.place.w }
    shareQuest(mid, qid, q)
    changed()
  end
end

local function fulfilled(qid)
  local CQ = C_QuestLog
  local objs = CQ and Call(CQ.GetQuestObjectives, qid)
  if type(objs) ~= "table" then return nil end
  local n = 0
  for _, o in ipairs(objs) do n = n + (tonumber(o.numFulfilled) or (o.finished and 1 or 0)) end
  return n
end

local function addSpot(q, pt)
  q.obj = q.obj or {}
  for _, o in ipairs(q.obj) do
    if (o[1] - pt[1]) ^ 2 + (o[2] - pt[2]) ^ 2 < OBJ_GAP * OBJ_GAP and math.abs((o[3] or 0) - (pt[3] or 0)) < 8 then
      return false
    end
  end
  if #q.obj >= MAX_OBJ then return false end
  q.obj[#q.obj + 1] = { pt[1], pt[2], pt[3] }
  return true
end

-- un objetivo que avanza dentro: ese sitio es del objetivo, y la misión es de la mazmorra
local function onLogUpdate()
  local mid = ns.CurrentInstance()
  local inside = learnable(mid, "quests")
  local CQ = C_QuestLog
  if not (CQ and CQ.GetNumQuestLogEntries and CQ.GetInfo) then return end
  local place
  for i = 1, Call(CQ.GetNumQuestLogEntries) or 0 do
    local info = Call(CQ.GetInfo, i)
    local qid = info and not info.isHeader and info.questID
    if qid then
      local n = fulfilled(qid)
      local before = progress[qid]
      progress[qid] = n
      if inside and n and before and n > before then
        place = place or (here())
        if place.i then
          local qm = knownMap(qid) or mid
          local q = questOf(qm, qid, true)
          local new = not q.title
          fill(q, qid)
          if new then shareQuest(qm, qid, q) end
          if addSpot(q, place.i) then shareSpot(qm, qid, place.i); changed() end
        end
      end
    end
  end
end

---------------------------------------------------------------------------
-- Botín
---------------------------------------------------------------------------
local function onEncounterStart(enc)
  enc = tonumber(ns.Plain(enc))
  local mid = ns.CurrentInstance()
  if not (enc and learnable(mid, "loot")) then return end
  local L = db()
  if not L then return end
  L.bossNpc[mid] = L.bossNpc[mid] or {}
  for k = 1, 5 do
    local kind, npc = npcOf(Call(UnitGUID, "boss" .. k))
    if kind == "npc" then
      bossNpc[npc] = enc
      L.bossNpc[mid][npc] = enc
    end
  end
end

local function quality(slot, link)
  local q = select(5, Call(GetLootSlotInfo, slot))
  if type(q) ~= "number" then q = select(4, Call(GetLootSlotInfo, slot)) end
  if type(q) == "number" and q >= 0 and q <= 7 then return q end
  local GI = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  return select(3, Call(GI, link)) or 0
end

local function nameOfGuid(guid)
  for _, u in ipairs({ "target", "mouseover", "focus" }) do
    if Call(UnitGUID, u) == guid then return Call(UnitName, u) end
  end
end

local function onLootOpened()
  local mid = ns.CurrentInstance()
  if not learnable(mid, "loot") then return end
  local L = db()
  if not L then return end
  local known = L.bossNpc[mid] or {}
  L.loot[mid] = L.loot[mid] or {}
  local LM = L.loot[mid]
  local fresh = {}       -- cadáveres nuevos de esta ventana: cuentan una vez
  local any = false
  for slot = 1, Call(GetNumLootItems) or 0 do
    local link = Call(GetLootSlotLink, slot)
    local item = type(link) == "string" and tonumber(link:match("item:(%d+)"))
    local srcs = { pcall(GetLootSourceInfo, slot) }
    if srcs[1] then
      -- la ranura de monedas no tiene enlace (item = nil), pero su cadáver cuenta igual
      local q = item and quality(slot, link)
      for k = 2, #srcs, 2 do
        local guid = ns.Plain(srcs[k])
        local kind, npc = npcOf(guid)
        if kind == "npc" and (not corpses[guid] or fresh[guid]) then
          local enc = bossNpc[npc] or known[npc]
          local key = enc and ("e" .. enc) or ("n" .. npc)
          local e = LM[key]
          if not fresh[guid] then
            -- cada cadáver cuenta una vez para la probabilidad, suelte lo que suelte
            if not e then e = { k = 0, items = {} }; LM[key] = e end
            fresh[guid] = key
            e.k = e.k + 1
            if not enc and not e.name then e.name = nameOfGuid(guid) end
            toOutbox(mid, key, 1, nil, not enc and e.name or nil)
          end
          if item and q >= (enc and BOSS_Q or TRASH_Q) then
            e.items[item] = (e.items[item] or 0) + 1
            toOutbox(mid, key, 0, item)
            any = true
          end
        end
      end
    end
  end
  for guid in pairs(fresh) do
    corpses[guid] = true
    corpseList[#corpseList + 1] = guid
    if #corpseList > MAX_CORPSES then corpses[table.remove(corpseList, 1)] = nil end
  end
  if any then changed() end
end

---------------------------------------------------------------------------
-- Para el panel (QuestLoot.lua): el mismo formato que las listas que QuestLoot.lua saca de Data/Dungeons.lua
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- Lo que mandan los demás (Contribute.onMessage → QN.OnShared)
---------------------------------------------------------------------------
local MAX_Q, MAX_KEYS, MAX_ITEMS, MAX_SRC = 300, 200, 80, 20

local function shared()
  local S = ns.db.qlShared
  if type(S) ~= "table" then S = {}; ns.db.qlShared = S end
  S.quests = S.quests or {}
  S.loot = S.loot or {}
  return S
end

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

local function parsePlace(tok, name)
  local k, id, rest = tok:match("^([ng])(%d+)(.*)$")
  id = tonumber(id)
  if not (k and id and id > 0 and id < 1e7) then return nil end
  local p = { kind = k == "g" and "go" or "npc", id = id, name = (name ~= "" and name) or nil }
  local x, y, z = rest:match("^@i(%-?%d+),(%-?%d+),(%-?%d+)$")
  if x then
    p.i = { tonumber(x) / 10, tonumber(y) / 10, tonumber(z) }
  else
    local ui = tonumber(rest:match("^@(%d+)$"))
    if ui then p.w = { ui } end        -- la zona, sin el punto
  end
  return p
end

local function sharedQuest(S, mid, qid, src)
  local Q = S.quests[mid]
  if not Q then Q = {}; S.quests[mid] = Q end
  local e = Q[qid]
  if not e then
    if count(Q) >= MAX_Q then return nil end
    e = { src = {}, n = 0, obj = {} }; Q[qid] = e
  end
  if not e.src[src] and e.n < MAX_SRC then e.src[src] = true; e.n = e.n + 1 end
  return e
end

-- ¿la han visto abierta (misión de fase) al menos dos jugadores con Dungeon Maps?
function QN.OpenShared(qid)
  local S = ns.db and ns.db.qlShared
  local e = type(S) == "table" and type(S.open) == "table" and S.open[qid]
  return (e and (e.n or 0) >= 2) and true or false
end

function QN.OnShared(text, src)
  if not (ns.db and type(text) == "string" and type(src) == "string") then return false end
  local S = shared()
  local kind = text:sub(1, 2)
  if kind == "M:" then
    local head, loc, title, sname, fname = text:match("^(M:[^~]+)~([^~]*)~([^~]*)~([^~]*)~([^~]*)$")
    if not head then return false end
    local mid, qid, lvl, st, fi = head:match("^M:(%d+):(%d+):(%d+):([^:]+):([^:]+)$")
    mid, qid, lvl = tonumber(mid), tonumber(qid), tonumber(lvl)
    if not (mid and learnable(mid) and qid and qid > 0 and qid < 1e7 and lvl and lvl <= 200) then return false end
    local e = sharedQuest(S, mid, qid, src)
    if not e then return false end
    if lvl > 0 and not e.lvl then e.lvl = lvl end
    if title ~= "" then
      e.title = e.title or title
      if loc:match("^%l%l%u%u$") then e.names = e.names or {}; e.names[loc] = e.names[loc] or title end
    end
    e.start = e.start or parsePlace(st, sname)
    e.finish = e.finish or parsePlace(fi, fname)
  elseif kind == "A:" then
    -- otro jugador vio abierta una misión de fase: cuenta con dos fuentes (QN.OpenShared)
    local qid = tonumber(text:match("^A:(%d+)$"))
    if not (qid and qid > 0 and qid < 1e7) then return false end
    S.open = S.open or {}
    local e = S.open[qid]
    if not e then
      if count(S.open) >= MAX_TIP_Q then return false end
      e = { src = {}, n = 0 }; S.open[qid] = e
    end
    if not e.src[src] and e.n < MAX_SRC then e.src[src] = true; e.n = e.n + 1 end
    if ns.Seasons then ns.Seasons.Invalidate() end
  elseif kind == "T:" then
    local qid, code = text:match("^T:(%d+):(%w+)$")
    qid = tonumber(qid)
    if not (qid and qid > 0 and qid < 1e7 and code) then return false end
    local secs = tonumber(code:match("^t(%d+)$"))
    if not (TIP_CODES[code] or (secs and secs > 0 and secs <= 86400)) then return false end
    S.tips = S.tips or {}
    local e = S.tips[qid]
    if not e then
      if count(S.tips) >= MAX_TIP_Q then return false end
      e = {}; S.tips[qid] = e
    end
    local c = e[code]
    if not c then c = { src = {}, n = 0 }; e[code] = c end
    if not c.src[src] and c.n < MAX_SRC then c.src[src] = true; c.n = c.n + 1 end
  elseif kind == "O:" then
    local mid, qid, x, y, z = text:match("^O:(%d+):(%d+):(%-?%d+):(%-?%d+):(%-?%d+)$")
    mid, qid = tonumber(mid), tonumber(qid)
    if not (mid and learnable(mid) and qid and qid > 0 and qid < 1e7) then return false end
    local e = sharedQuest(S, mid, qid, src)
    if not e then return false end
    addSpot(e, { tonumber(x) / 10, tonumber(y) / 10, tonumber(z) })
  elseif kind == "L:" then
    local mid, key, kills, list, tail = text:match("^L:(%d+):([en]%d+):(%d+):([%dx,]*)(.*)$")
    mid, kills = tonumber(mid), tonumber(kills)
    if not (mid and learnable(mid) and kills and kills <= 50) then return false end
    if mid == 2981 and key:sub(1, 1) == "e" then
      key = "e" .. ns.Bosses.Canon(mid, tonumber(key:sub(2)))
    end
    local name = tail:match("^~(.+)$")
    if tail ~= "" and not name then return false end
    S.loot[mid] = S.loot[mid] or {}
    local LM = S.loot[mid]
    local e = LM[key]
    if not e then
      if count(LM) >= MAX_KEYS then return false end
      e = { k = {}, items = {} }; LM[key] = e
    end
    if not e.k[src] and count(e.k) >= MAX_SRC then return false end
    e.k[src] = math.min(10000, (e.k[src] or 0) + kills)
    if name and key:sub(1, 1) == "n" and not e.name then e.name = name end
    for item, n in list:gmatch("(%d+)x(%d+)") do
      item, n = tonumber(item), tonumber(n)
      if item and item > 0 and item < 1e7 and n and n <= 50 then
        local by = e.items[item]
        if not by and count(e.items) < MAX_ITEMS then by = {}; e.items[item] = by end
        if by then by[src] = math.min(10000, (by[src] or 0) + n) end
      end
    end
  else
    return false
  end
  changed()
  return true
end

---------------------------------------------------------------------------
-- Para el panel (QuestLoot.lua): el mismo formato que las listas que QuestLoot.lua saca de Data/Dungeons.lua.
-- Lo propio siempre; lo de los demás cuando lo dan dos fuentes, contando la propia.
---------------------------------------------------------------------------
function QN.Quests(mid)
  local L = db()
  local own = L and L.quests[mid] or {}
  local S = ns.db and ns.db.qlShared
  local other = S and S.quests and S.quests[mid] or {}
  local out = {}
  local function add(qid, q, o)
    local title = q.title or (o and o.title)
    local start, finish = q.start or (o and o.start), q.finish or (o and o.finish)
    local obj = (q.obj and #q.obj > 0 and q.obj) or (o and o.obj) or {}
    if not (title or start or #obj > 0) then return end
    local names = q.names or (o and o.names) or {}
    out[#out + 1] = { qid, q.lvl or (o and o.lvl) or 0, 0, 0, "d", {}, title or ("#" .. qid), names,
      start = start, finish = finish, obj = obj, learned = true }
  end
  for qid, q in pairs(own) do add(qid, q, other[qid]) end
  for qid, o in pairs(other) do
    if not own[qid] and (o.n or 0) >= 2 then add(qid, o) end
  end
  if #out == 0 then return nil end
  table.sort(out, function(a, b) if a[2] ~= b[2] then return a[2] < b[2] end return a[1] < b[1] end)
  return out
end

local function chance(n, kills)
  if kills >= MIN_KILLS then return math.min(100, n * 100 / kills) end
end

function QN.Loot(mid)
  local L = db()
  local own = L and L.loot[mid] or {}
  local S = ns.db and ns.db.qlShared
  local other = S and S.loot and S.loot[mid] or {}
  local out = { bosses = {}, trash = {}, names = {}, learned = true }
  local any = false
  local keys = {}
  for key in pairs(own) do keys[key] = true end
  for key in pairs(other) do keys[key] = true end
  for key in pairs(keys) do
    local mine, theirs = own[key], other[key]
    local kills = mine and mine.k or 0
    for _, k in pairs(theirs and theirs.k or {}) do kills = kills + k end
    -- objeto -> { veces, fuentes }
    local items = {}
    for item, n in pairs(mine and mine.items or {}) do items[item] = { n, 1, mine = true } end
    for item, by in pairs(theirs and theirs.items or {}) do
      local it = items[item] or { 0, 0 }
      for _, n in pairs(by) do it[1] = it[1] + n; it[2] = it[2] + 1 end
      items[item] = it
    end
    local list = {}
    for item, it in pairs(items) do
      if it.mine or it[2] >= 2 then list[#list + 1] = { item, chance(it[1], kills), it[1] } end
    end
    table.sort(list, function(a, b) if a[3] ~= b[3] then return a[3] > b[3] end return a[1] < b[1] end)
    local enc, npc = tonumber(key:match("^e(%d+)$")), tonumber(key:match("^n(%d+)$"))
    if #list > 0 then
      any = true
      if enc then
        out.bosses[enc] = list
      elseif npc then
        for _, it in ipairs(list) do out.trash[#out.trash + 1] = { it[1], it[2], npc, it[3] } end
        local name = (mine and mine.name) or (theirs and theirs.name)
        if name then out.names[npc] = { name, {} } end
      end
    end
  end
  table.sort(out.trash, function(a, b) return (a[4] or 0) > (b[4] or 0) end)
  return any and out or nil
end

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_DETAIL", "QUEST_ACCEPTED", "QUEST_COMPLETE", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE",
  "LOOT_OPENED", "ENCOUNTER_START", "PLAYER_ENTERING_WORLD" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event, a, b)
  if ns.Asleep() then return end   -- campo de batalla o arena
  if not ns.db then return end
  if event == "QUEST_DETAIL" then onDetail()
  elseif event == "QUEST_ACCEPTED" then onAccepted(ns.Plain(a), ns.Plain(b))
  elseif event == "QUEST_COMPLETE" then onComplete()
  elseif event == "QUEST_TURNED_IN" then onTurnedIn(a)
  elseif event == "QUEST_LOG_UPDATE" then onLogUpdate()
  elseif event == "LOOT_OPENED" then onLootOpened()
  elseif event == "ENCOUNTER_START" then onEncounterStart(a)
  elseif event == "PLAYER_ENTERING_WORLD" then wipe(bossNpc); nameIndex = nil; if next(outbox) then flushLoot() end
  end
end)
