-- Dungeon Maps · Aportaciones de los jugadores
-- Los jefes de las mazmorras propias de WoW Forever (mapas >= 2700) que los datos no sitúan se
-- aprenden en el juego. Si el jugador lo permite (casilla de la bienvenida, marcada por defecto),
-- esas posiciones se comparten con los demás jugadores del addon por un canal oculto. Solo viajan
-- posiciones de jefes concretos dentro de las mazmorras: nunca el nombre del jugador (se guarda un
-- resumen de 6 caracteres para no contar dos veces al mismo) ni su posición fuera de un encuentro.
--
-- Mensajes (prefijo "DungeonMaps"):
--   R:<mapa>:<enc>:<x*10>:<y*10>:<z>:<modelo>:<versión>[:o<fuente>][:q]
--       una posición. ":o" = reenvío de lo que otro aportó, con su fuente original (así un reenvío
--       no cuenta como fuente nueva); ":q" = respuesta a un Q:
--   S:<resumen8>:<n>                                          resumen de lo que voy a enviar
--   Q:<hex>                                                   petición del recolector: bit i = 1 si
--                                                             ya tiene ns.ForeverEncounters[i]
--   M:, O:, L:                                                misiones y botín aprendidos (QuestLearn.lua);
--                                                             solo si se vio el aviso de compartir versión 2

local _, ns = ...
local C = {}
ns.Contribute = C

local Call = ns.Call
local T = function(...) return ns.T(...) end

local PREFIX = "DungeonMaps"
local CHANNEL = "DungeonMapsData"
local MIN_MAP = 2700          -- solo mazmorras propias de Forever
local MAX_PER_BOSS = 20       -- aportaciones guardadas por jefe
local MAX_PER_SRC = 30        -- aportaciones aceptadas de un mismo jugador por sesión
local MAX_BURST = 20          -- R: que se envían de una vez (al entrar o al responder)
local NEAR = 15               -- yd: dos aportaciones a menos de esto hablan del mismo sitio
local SUMMARY_TTL = 600       -- s: si otro anunció mi mismo resumen hace menos, me callo
local REPLY_QUORUM = 3        -- respuestas de otros a un Q: tras las que ya no respondo

C.stats = { sent = 0, bytes = 0, received = 0, dropped = 0 }
C.noChannel = false

local warned, sessionDone = false, false
local retrying = false        -- hay un envío de la cola programado (C_Timer)
local perSrc = {}             -- src -> aportaciones aceptadas en esta sesión
local queue = {}              -- R: pendientes de enviar (de OnLearned)
local waiting                 -- respuesta pendiente a un Q:

local function round(v) return math.floor(v + 0.5) end

local function djb2(s)
  local h = 5381
  for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
  return h
end

-- resumen del remitente: nunca se guarda su nombre
local function srcOf(sender)
  local name = sender:gsub("%-.*$", ""):lower()
  return ("%06x"):format(djb2(name) % 16777216)
end

local function allowed()
  return ns.db and ns.db.shareBosses and ns.db.shareNoticeSeen and true or false
end

-- misiones y botín: solo si ya vio el texto de la casilla que los nombra (versión 2)
function C.QuestLootAllowed()
  return allowed() and (tonumber(ns.db.shareNoticeV) or 1) >= 2
end

-- misiones de fase vistas abiertas (A:, también fuera de las mazmorras): con el texto que lo dice (versión 3)
function C.PhaseShareAllowed()
  return allowed() and (tonumber(ns.db.shareNoticeV) or 1) >= 3
end

local function bossOf(id, enc)
  local d = ns.BossData[id]
  if not (d and d.bosses) then return nil end
  for _, b in ipairs(d.bosses) do if b[1] == enc then return b end end
end

local function hasDataSpot(b)
  -- Un punto provisional de las bandas no invalida las mediciones de los jugadores.
  if b[1] and ((b[1] >= 3337 and b[1] <= 3349) or (b[1] >= 3483 and b[1] <= 3491))
      and (b[8] or 0) % 2 == 1 then return false end
  return type(b[5]) == "table" and #b[5] > 0
end
local function hasDataPortrait(b) return (tonumber(b[7]) or 0) > 0 end

-- retrato recibido de un boss que los datos traen sin él (el propio, si lo hay, manda)
local function storePortrait(id, enc, display)
  if not (display and display > 0 and display < 1e7) then return end
  ns.db.portraits = ns.db.portraits or {}
  local P = ns.db.portraits
  P[id] = P[id] or {}
  if not P[id][enc] then
    P[id][enc] = { math.floor(display), 0 }
    if ns.Bosses and ns.Bosses.Invalidate then ns.Bosses.Invalidate(id) end
  end
end

---------------------------------------------------------------------------
-- Canal y envío
---------------------------------------------------------------------------
local function chanIndex()
  local id = Call(GetChannelName, CHANNEL)
  return (type(id) == "number" and id > 0) and id or nil
end

local function noChannel()
  C.noChannel = true
  if not warned then
    warned = true
    ns.Print(T("share_no_channel"))
  end
end

-- El canal va detrás de los del jugador. Abrirlo nada más entrar, antes de que el juego le
-- devuelva General, Comercio, Defensa local..., le quitaba el /1 (aviso de un jugador, 1.5.0).
-- Por eso se espera a que su lista de canales lleve CALM s sin cambiar antes de abrirlo
-- (unos segundos; MAX_WAIT como mucho). No se reordenan sus canales: cambiarles el número en
-- plena sesión dejó a un jugador sin ver sus propios mensajes del grupo.
local CALM, MAX_WAIT = 3, 30
local seated, seatWaiting = false, false
local seatSig, seatSince, initAt
local afterSeat = {}          -- lo que espera a que se pueda abrir el canal

local function clock() return GetTime and GetTime() or 0 end

-- canales del jugador, sin el nuestro: { { número, nombre }, ... }
local function otherChannels()
  local out = {}
  local ok, t = pcall(function() return { GetChannelList() } end)
  if not ok or type(t) ~= "table" then return out end
  -- GetChannelList da número, nombre y, según el cliente, si está desactivado
  for i = 1, #t - 1 do
    local id, name = ns.Plain(t[i]), ns.Plain(t[i + 1])
    if type(id) == "number" and type(name) == "string" and name:lower() ~= CHANNEL:lower() then
      out[#out + 1] = { id, name }
    end
  end
  return out
end

local function seatPoll()
  if seated then return end
  local list = otherChannels()
  local parts = {}
  for i, c in ipairs(list) do parts[i] = c[1] .. "=" .. c[2] end
  local sig, t = table.concat(parts, ";"), clock()
  initAt = initAt or t
  if sig ~= seatSig then seatSig, seatSince = sig, t end
  if (#list > 0 and t - seatSince >= CALM) or t - initAt >= MAX_WAIT then
    seated, seatWaiting = true, false
    local fns = afterSeat
    afterSeat = {}
    for _, fn in ipairs(fns) do fn() end
    return
  end
  C_Timer.After(0.5, seatPoll)
end

local function whenSeated(fn)
  if seated then return fn() end
  for _, f in ipairs(afterSeat) do if f == fn then return end end
  afterSeat[#afterSeat + 1] = fn
  if not seatWaiting then
    seatWaiting = true
    seatPoll()
  end
end

local function join()
  if chanIndex() then C.noChannel = false return end
  if not seated then return whenSeated(join) end
  if not allowed() then return end
  if not JoinTemporaryChannel then return noChannel() end
  local ok, _, name = pcall(JoinTemporaryChannel, CHANNEL)
  if not ok or not name then return noChannel() end
  C.noChannel = false
  -- el canal es solo para el addon: fuera de las ventanas de chat. Con la función del cliente, no
  -- con ChatFrame_RemoveChannel: esa es de Blizzard en Lua y reescribe la lista de canales de cada
  -- ventana desde el addon; la lista queda manchada y, en campo de batalla, cada mensaje de chat
  -- daba «attempted to iterate a table that cannot be accessed while tainted» (miles por partida).
  -- El juego rehace él mismo esa lista (UPDATE_CHAT_WINDOWS) con lo que dice el cliente.
  if type(RemoveChatWindowChannel) == "function" then
    for i = 1, NUM_CHAT_WINDOWS or 10 do
      pcall(RemoveChatWindowChannel, i, CHANNEL)
    end
  end
end

local function leave()
  if LeaveChannelByName then pcall(LeaveChannelByName, CHANNEL) end
end

local function groupChannel()
  if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and Call(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
  if IsInRaid and Call(IsInRaid) then return "RAID" end
  if IsInGroup and Call(IsInGroup) then return "PARTY" end
end

-- todos los destinos: el canal, la hermandad y el grupo
local function targets()
  local t = {}
  local id = chanIndex()
  if id then t[#t + 1] = { "CHANNEL", id } end
  if IsInGuild and Call(IsInGuild) then t[#t + 1] = { "GUILD" } end
  local g = groupChannel()
  if g then t[#t + 1] = { g } end
  return t
end

-- un solo destino para los envíos largos: el canal, si no la hermandad, si no el grupo
local function mainTarget() return targets()[1] end

local function locked()
  if InCombatLockdown and InCombatLockdown() then return true end
  local f = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
  return f and Call(f) and true or false
end

-- Cupo de envíos (cubo de fichas): hasta BURST seguidos y luego uno cada GAP segundos. El cliente
-- limita los mensajes de addon por prefijo y descarta los de una ráfaga larga.
local GAP, BURST = 0.25, 8
local tokens, tokensAt = BURST, nil
local function refill()
  local t = GetTime and GetTime() or 0
  if tokensAt and t > tokensAt then tokens = math.min(BURST, tokens + (t - tokensAt) / GAP) end
  tokensAt = t
end

local function send(msg, dest)
  refill()
  tokens = tokens - 1         -- también si no sale: así el bucle de pump siempre avanza
  if not (dest and C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  local ok, res = pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, dest[1], dest[2])
  -- según el cliente devuelve nada, un booleano o un enum (0 = enviado); false o un número
  -- distinto de 0 es que no salió (p. ej. por el límite de mensajes)
  if not ok or res == false or (type(res) == "number" and res ~= 0) then return end
  C.stats.sent = C.stats.sent + 1
  C.stats.bytes = C.stats.bytes + #msg
end

-- e = { mapa, enc, x, y, z, modelo, fuente original (solo en los reenvíos) }
local function rmsg(e, reply)
  return ("R:%d:%d:%d:%d:%d:%d:%s%s%s"):format(e[1], e[2], round(e[3] * 10), round(e[4] * 10), round(e[5] or 0),
    e[6] or 0, ns.VERSION, e[7] and (":o" .. e[7]) or "", reply and ":q" or "")
end

-- envía msgs de uno en uno, uno por segundo, sin OnUpdate
local function drip(msgs, i, dest)
  if i > #msgs or not allowed() then return end
  if locked() then
    C_Timer.After(5, function() drip(msgs, i, dest) end)
    return
  end
  send(msgs[i], dest)
  if i < #msgs then C_Timer.After(1, function() drip(msgs, i + 1, dest) end) end
end

-- La cola sale por destinos (un mensaje a cada uno) mientras quede cupo; lo demás espera a que
-- el cupo se recargue, revisando cada GAP segundos.
local outbox = {}             -- { mensaje, destino } listos para enviar, en orden

local function pump()
  retrying = false
  if not allowed() then wipe(queue); wipe(outbox) return end
  if locked() then
    retrying = true
    C_Timer.After(5, pump)
    return
  end
  if next(queue) then
    local dests = targets()
    for _, msg in ipairs(queue) do
      for _, d in ipairs(dests) do outbox[#outbox + 1] = { msg, d } end
    end
    wipe(queue)
  end
  refill()
  while outbox[1] and tokens >= 1 do
    local item = table.remove(outbox, 1)
    send(item[1], item[2])
  end
  if outbox[1] then
    retrying = true
    C_Timer.After(GAP, pump)
  end
end

local function flush()
  if not (next(queue) or next(outbox)) then return end
  if not allowed() then wipe(queue); wipe(outbox) return end
  if retrying then return end   -- ya hay un envío programado: recogerá lo nuevo
  pump()
end

---------------------------------------------------------------------------
-- Datos
---------------------------------------------------------------------------
local function median(t)
  table.sort(t)
  local n = #t
  if n % 2 == 1 then return t[(n + 1) / 2] end
  return (t[n / 2] + t[n / 2 + 1]) / 2
end

-- posición en la que coinciden al menos dos jugadores distintos: x, y, z, n
function C.Consensus(id, enc)
  local list = ns.db and ns.db.reports and ns.db.reports[id] and ns.db.reports[id][enc]
  if not list or #list < 2 then return nil end
  local best
  for i, p in ipairs(list) do
    local group, srcs = { p }, { [p[4]] = true }
    for j, q in ipairs(list) do
      if j ~= i and not srcs[q[4]] then
        local dx, dy = q[1] - p[1], q[2] - p[2]
        if dx * dx + dy * dy <= NEAR * NEAR and math.abs((q[3] or 0) - (p[3] or 0)) <= NEAR then
          group[#group + 1] = q
          srcs[q[4]] = true
        end
      end
    end
    if not best or #group > #best then best = group end
  end
  if #best < 2 then return nil end
  local xs, ys, zs = {}, {}, {}
  for _, p in ipairs(best) do xs[#xs + 1], ys[#ys + 1], zs[#zs + 1] = p[1], p[2], p[3] or 0 end
  return median(xs), median(ys), median(zs), #best
end

local function finite(v) return type(v) == "number" and v == v and v > -1e6 and v < 1e6 end

-- guarda una aportación recibida si es creíble; devuelve true si la guarda.
-- src = fuente de la posición; sender = quien la envía (para el tope por sesión; por defecto src)
function C.Store(id, enc, x, y, z, src, display, ver, sender)
  sender = sender or src
  local map = id and id >= MIN_MAP and ns.Maps[id]
  local b = map and bossOf(id, enc)
  if b and not hasDataPortrait(b) then storePortrait(id, enc, display) end
  if not b or hasDataSpot(b) or not (finite(x) and finite(y) and finite(z)) or not ns.MapContains(map, x, y, z)
      or (perSrc[sender] or 0) >= MAX_PER_SRC then
    C.stats.dropped = C.stats.dropped + 1
    return false
  end
  perSrc[sender] = (perSrc[sender] or 0) + 1
  ns.db.reports = ns.db.reports or {}
  local r = ns.db.reports
  r[id] = r[id] or {}
  local list = r[id][enc] or {}
  r[id][enc] = list
  for i = #list, 1, -1 do if list[i][4] == src then table.remove(list, i) end end
  -- { x, y, z, fuente, versión, día, modelo del retrato }
  list[#list + 1] = { round(x * 10) / 10, round(y * 10) / 10, round(z), src, ver or "", math.floor((time and time() or 0) / 86400),
    (display and display > 0) and math.floor(display) or nil }
  while #list > MAX_PER_BOSS do table.remove(list, 1) end
  C.stats.received = C.stats.received + 1
  if ns.Bosses and ns.Bosses.Invalidate then ns.Bosses.Invalidate(id) end
  return true
end

-- quita las aportaciones de jefes que los datos ya sitúan (o que ya no existen)
function C.Prune()
  local r = ns.db and ns.db.reports
  if type(r) ~= "table" then return end
  for id, encs in pairs(r) do
    if type(encs) == "table" then
      for enc in pairs(encs) do
        local b = type(id) == "number" and bossOf(id, enc)
        if not b or hasDataSpot(b) then encs[enc] = nil end
      end
    end
    if type(encs) ~= "table" or not next(encs) then r[id] = nil end
  end
end

-- lo que puedo compartir: primero lo aprendido por mí; después todo lo recibido (confirmado o
-- no, para que lo de un solo jugador también llegue), con su fuente original y repartido entre
-- los jefes: la primera aportación de cada jefe, luego la segunda...
local function shareable()
  local out, seen = {}, {}
  for id, encs in pairs(ns.db.learned or {}) do
    if type(id) == "number" and id >= MIN_MAP and type(encs) == "table" then
      for enc, l in pairs(encs) do
        local b = bossOf(id, enc)
        if b and not hasDataSpot(b) and type(l) == "table" and l[1] and l[2] then
          out[#out + 1] = { id, enc, l[1], l[2], l[3] or 0, l[5] or 0 }
          seen[id .. ":" .. enc] = true
        end
      end
    end
  end
  local byId = function(a, b) return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2]) end
  table.sort(out, byId)
  local lists = {}
  for id, encs in pairs(ns.db.reports or {}) do
    for enc, list in pairs(encs) do
      if not seen[id .. ":" .. enc] and #list > 0 then lists[#lists + 1] = { id, enc, list } end
    end
  end
  table.sort(lists, byId)
  for rank = 1, MAX_PER_BOSS do
    for _, l in ipairs(lists) do
      local p = l[3][rank]
      if p then out[#out + 1] = { l[1], l[2], p[1], p[2], p[3] or 0, p[7] or 0, p[4] } end
    end
  end
  -- retratos que aprendí de bosses que ya tienen sitio en los datos: viajan con ese sitio
  for id, encs in pairs(ns.db.portraits or {}) do
    if type(id) == "number" and id >= MIN_MAP and type(encs) == "table" then
      for enc, p in pairs(encs) do
        local b = bossOf(id, enc)
        if b and hasDataSpot(b) and not hasDataPortrait(b) and type(p) == "table" and p[2] == 1 then
          local at = b[5][1]
          out[#out + 1] = { id, enc, at[1], at[2], at[3] or 0, p[1] }
        end
      end
    end
  end
  return out
end

local function digestOf(list)
  local parts = {}
  for i, e in ipairs(list) do parts[i] = ("%d:%d:%d:%d"):format(e[1], e[2], round(e[3] * 10), round(e[4] * 10)) end
  return ("%08x"):format(djb2(table.concat(parts, ";")))
end

-- mapa de bits de los encuentros de los que ya tengo algo
local function bitmap()
  local have = {}
  for id, encs in pairs(ns.db.reports or {}) do for enc in pairs(encs) do have[enc] = true end end
  for id, encs in pairs(ns.db.learned or {}) do
    if type(id) == "number" and id >= MIN_MAP and type(encs) == "table" then for enc in pairs(encs) do have[enc] = true end end
  end
  local hex, list = {}, ns.ForeverEncounters or {}
  for j = 1, math.ceil(#list / 4) do
    local v = 0
    for k = 0, 3 do
      local e = list[(j - 1) * 4 + k + 1]
      if e and have[e] then v = v + 2 ^ k end
    end
    hex[j] = ("%x"):format(v)
  end
  return table.concat(hex)
end

local function parseBitmap(hex)
  local have, list = {}, ns.ForeverEncounters or {}
  for j = 1, #hex do
    local v = tonumber(hex:sub(j, j), 16)
    for k = 0, 3 do
      local e = list[(j - 1) * 4 + k + 1]
      if e and math.floor(v / 2 ^ k) % 2 == 1 then have[e] = true end
    end
  end
  return have
end

---------------------------------------------------------------------------
-- API
---------------------------------------------------------------------------
function C.SetSharing(on)
  ns.db.shareBosses = on and true or false
  if allowed() then join() else leave(); wipe(queue); wipe(outbox) end
end

-- un jefe aprendido en el juego (lo llama Bosses al empezar el encuentro)
function C.OnLearned(id, enc, x, y, z, display)
  if not (allowed() and type(id) == "number" and id >= MIN_MAP and enc and x and y) then return end
  queue[#queue + 1] = rmsg({ id, enc, x, y, z or 0, display or 0 })
  flush()
end

-- retrato aprendido en el juego (al apuntar, pasar el ratón o empezar el encuentro). Viaja como
-- una aportación con el sitio que ya traen los datos: los clientes 1.2 la descartan sin más
function C.OnPortrait(id, enc, display)
  if not (allowed() and type(id) == "number" and id >= MIN_MAP and enc and display) then return end
  local b = bossOf(id, enc)
  if not (b and hasDataSpot(b)) then return end   -- sin sitio: ya viaja con OnLearned
  local at = b[5][1]
  queue[#queue + 1] = rmsg({ id, enc, at[1], at[2], at[3] or 0, display })
  flush()
end

-- al entrar: anuncia el resumen y envía lo que tengo, de uno en uno (una vez abierto el canal,
-- que espera a los del jugador)
local announce

function C.OnLogin()
  if sessionDone or not allowed() then return end
  sessionDone = true
  whenSeated(announce)
end

announce = function()
  if not allowed() then return end
  join()
  local dest = mainTarget()
  if not dest then return end
  if ns.db.collector then send("Q:" .. bitmap(), dest) end
  local list = shareable()
  if #list == 0 then return end
  local digest = digestOf(list)
  local seen = ns.db.lastSummarySeen
  if type(seen) == "table" and seen[1] == digest and time() - (seen[2] or 0) < SUMMARY_TTL then return end
  send(("S:%s:%d"):format(digest, #list), dest)
  local msgs = {}
  for i = 1, math.min(#list, MAX_BURST) do msgs[i] = rmsg(list[i]) end
  C_Timer.After(1, function() drip(msgs, 1, dest) end)
end

-- solo para las pruebas: olvida que ya se envió el resumen de esta sesión
function C.ResetSession() sessionDone = false end

local function replyTarget(dist)
  if dist == "CHANNEL" then
    local id = chanIndex()
    return id and { "CHANNEL", id }
  elseif dist == "GUILD" or dist == "PARTY" or dist == "RAID" or dist == "INSTANCE_CHAT" then
    return { dist }
  end
end

local function onQuery(hex, dist)
  if waiting or not allowed() then return end
  local dest = replyTarget(dist)
  if not dest then return end
  local have = parseBitmap(hex)
  waiting = { heard = {}, nheard = 0, covered = {} }
  C_Timer.After(math.random(2, 20), function()
    local w = waiting
    waiting = nil
    if not w or w.nheard >= REPLY_QUORUM then return end
    local msgs = {}
    for _, e in ipairs(shareable()) do
      if #msgs >= MAX_BURST then break end
      if not have[e[2]] and not w.covered[e[2]] then msgs[#msgs + 1] = rmsg(e, true) end
    end
    if #msgs > 0 then drip(msgs, 1, dest) end
  end)
end

-- misiones y botín aprendidos (QuestLearn.lua): M:, O:, L:, los consejos T: y las fases abiertas A:
function C.QueueQL(msg)
  if not (C.QuestLootAllowed() and type(msg) == "string" and #msg <= 255) then return end
  join()
  queue[#queue + 1] = msg
  flush()
end

local function onMessage(prefix, text, dist, sender)
  if ns.Plain(prefix) ~= PREFIX then return end
  text, dist, sender = ns.Plain(text), ns.Plain(dist), ns.Plain(sender)
  if type(text) ~= "string" or type(sender) ~= "string" then return end
  local kind = text:sub(1, 2)
  local ql = kind == "M:" or kind == "O:" or kind == "L:" or kind == "T:" or kind == "A:"
  if kind ~= "R:" and kind ~= "S:" and kind ~= "Q:" and not ql then return end
  if sender:gsub("%-.*$", "") == Call(UnitName, "player") then return end   -- mi propio eco
  if #text > 255 then C.stats.dropped = C.stats.dropped + 1 return end
  local src = srcOf(sender)
  if ql then
    if ns.QuestLearn and ns.QuestLearn.OnShared and not ns.QuestLearn.OnShared(text, src) then
      C.stats.dropped = C.stats.dropped + 1
    else
      C.stats.received = C.stats.received + 1
    end
    return
  end
  if kind == "R:" then
    local body, reply = text, false
    if body:sub(-2) == ":q" then body, reply = body:sub(1, -3), true end
    local origin = body:match(":o(%x%x%x%x%x%x)$")
    if origin then body = body:sub(1, -9) end
    local id, enc, x, y, z, display, ver = body:match("^R:(%d+):(%d+):(%-?%d+):(%-?%d+):(%-?%d+):(%d+):([%d%.]+)$")
    if not id then C.stats.dropped = C.stats.dropped + 1 return end
    id, enc = tonumber(id), tonumber(enc)
    if reply and waiting and not waiting.heard[src] then
      waiting.heard[src] = true
      waiting.nheard = waiting.nheard + 1
      waiting.covered[enc] = true
    end
    C.Store(id, enc, tonumber(x) / 10, tonumber(y) / 10, tonumber(z), origin or src, tonumber(display), ver, src)
  elseif kind == "S:" then
    local digest = text:match("^S:(%x%x%x%x%x%x%x%x):%d+$")
    if digest then ns.db.lastSummarySeen = { digest, time() } else C.stats.dropped = C.stats.dropped + 1 end
  else
    local hex = text:match("^Q:(%x+)$")
    if hex and #hex <= math.ceil(#(ns.ForeverEncounters or {}) / 4) then onQuery(hex, dist)
    else C.stats.dropped = C.stats.dropped + 1 end
  end
end

function C.Init()
  if C.frame then return end
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX) end
  local f = CreateFrame("Frame")
  C.frame = f
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:RegisterEvent("PLAYER_REGEN_ENABLED")
  f:RegisterEvent("CHANNEL_UI_UPDATE")
  f:SetScript("OnEvent", function(_, event, a1, a2, a3, a4)
    if ns.Asleep() then return end   -- campo de batalla o arena
    if event == "CHAT_MSG_ADDON" then
      onMessage(a1, a2, a3, a4)
    elseif event == "PLAYER_REGEN_ENABLED" then
      flush()
    elseif event == "CHANNEL_UI_UPDATE" then
      if chanIndex() then C.noChannel = false end
    end
  end)
  initAt = clock()
  C.Prune()
end
