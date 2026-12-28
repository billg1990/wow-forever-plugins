-- Dungeon Maps · ruta para preparar las misiones de una mazmorra
-- Elegida una mazmorra, junta lo que hay que hacer fuera antes de entrar (coger sus misiones y
-- completar las previas que falten), lo ordena por el camino más corto que respeta el orden
-- obligatorio (coger, hacer, entregar) y acaba en la puerta; al salir, la ruta de las entregas.
-- La idea viene de WorthPreparing (GPL-3): de ese addon no se usa nada más que la idea.
-- Aquí no hay interfaz: la pinta la ventana Seguir (QuestFloat.lua).
--
-- Coste entre dos sitios, en segundos: coordenadas del mundo con Data/WorldBounds.lua (de la
-- build), en línea recta a velocidad de carrera; cambiar de continente cuesta lo mismo que un
-- viaje largo, para que la ruta acabe un continente antes de empezar otro.

local _, ns = ...
local T = ns.T

local R = {}
ns.Route = R

local RUN = 7            -- yardas por segundo, a pie
local HOP = 600          -- cambiar de continente (barco, zepelín, portal)
local MAP_YD = 2000      -- un mapa sin límites conocidos: 2000 × 2000 yardas
local EXACT = 12         -- hasta tantas paradas, el orden exacto
local PASSES = 200       -- vueltas de mejora (2-opt) con más paradas

---------------------------------------------------------------------------
-- Coste
---------------------------------------------------------------------------
-- continente y coordenadas del mundo de un sitio { uiMap, x, y }, o nil
function R.World(w)
  local b = w and ns.WorldBounds and ns.WorldBounds[w[1]]
  if not b then return nil end
  return b[1], b[2] + (b[4] - b[2]) * w[3], b[3] + (b[5] - b[3]) * w[2]
end

-- continente de un mapa sin límites: subiendo por sus padres hasta el continente (tipo 2)
local contCache = {}
-- el mapa del continente (UiMap) al número de la tabla (Map.db2): Reinos del Este 0, Kalimdor 1
local CONTINENT_MAP = { [1415] = 0, [1414] = 1 }
local function continentOf(ui)
  if contCache[ui] ~= nil then return contCache[ui] or nil end
  local found = false
  local CM = C_Map
  local id = ui
  for _ = 1, 8 do
    local info = CM and CM.GetMapInfo and ns.Call(CM.GetMapInfo, id)
    if type(info) ~= "table" then break end
    if info.mapType == 2 then found = CONTINENT_MAP[id] or id break end
    if not info.parentMapID or info.parentMapID == 0 then break end
    id = info.parentMapID
  end
  contCache[ui] = found
  return found or nil
end

function R.Cost(a, b)
  if not (a and b and a[1] and b[1]) then return 0 end
  local ca, xa, ya = R.World(a)
  local cb, xb, yb = R.World(b)
  if ca and cb then
    if ca ~= cb then return HOP end
    return math.sqrt((xa - xb) ^ 2 + (ya - yb) ^ 2) / RUN
  end
  if a[1] == b[1] then
    return math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) * MAP_YD / RUN
  end
  -- uno sin límites: el continente de cada uno (por sus padres o por la tabla)
  local ka = ca or continentOf(a[1])
  local kb = cb or continentOf(b[1])
  if ka and kb and ka == kb then return HOP / 4 end   -- mismo continente, distancia sin saber
  return HOP
end

---------------------------------------------------------------------------
-- Orden
---------------------------------------------------------------------------
-- puede ir esta parada con las ya hechas (por clave)?
local function ready(stop, done)
  for _, k in ipairs(stop.after or {}) do if not done[k] then return false end end
  return true
end

-- las que no están en la ruta no cuentan en after (una previa ya hecha, por ejemplo)
local function cleanAfter(stops)
  local present = {}
  for _, s in ipairs(stops) do present[s.key] = true end
  for _, s in ipairs(stops) do
    local keep = {}
    for _, k in ipairs(s.after or {}) do if present[k] and k ~= s.key then keep[#keep + 1] = k end end
    s._after = keep
  end
end

function R.Total(start, list, cost)
  cost = cost or R.Cost
  local t, at = 0, start
  for _, s in ipairs(list) do t = t + cost(at, s.w); at = s.w or at end
  return t
end

-- válido el orden (after) desde la posición i
local function valid(list)
  local done = {}
  for _, s in ipairs(list) do
    for _, k in ipairs(s._after) do if not done[k] then return false end end
    done[s.key] = true
  end
  return true
end

-- exacto: programación dinámica sobre subconjuntos (n <= EXACT)
local function exact(start, list, cost)
  local n = #list
  local idx = {}
  for i, s in ipairs(list) do idx[s.key] = i end
  local need = {}   -- los bits de las que tienen que ir antes
  for i, s in ipairs(list) do
    local m = {}
    for _, k in ipairs(s._after) do m[#m + 1] = 2 ^ (idx[k] - 1) end
    need[i] = m
  end
  local function has(mask, bit) return math.floor(mask / bit) % 2 == 1 end
  local function covers(mask, m)
    for _, bit in ipairs(m) do if not has(mask, bit) then return false end end
    return true
  end
  local best, from = {}, {}
  -- best[mask][i]: coste mínimo de visitar mask acabando en i
  for i = 1, n do
    if #need[i] == 0 then
      local m = 2 ^ (i - 1)
      best[m] = best[m] or {}
      best[m][i] = cost(start, list[i].w)
      from[m] = from[m] or {}
    end
  end
  local full = 2 ^ n - 1
  for mask = 1, full do
    local row = best[mask]
    if row then
      for i = 1, n do
        local c = row[i]
        for j = 1, c and n or 0 do
          local bit = 2 ^ (j - 1)
          if not has(mask, bit) and covers(mask, need[j]) then
            local nm = mask + bit
            local nc = c + cost(list[i].w, list[j].w)
            best[nm] = best[nm] or {}
            from[nm] = from[nm] or {}
            local old = best[nm][j]
            if not old or nc < old - 1e-9 then
              best[nm][j], from[nm][j] = nc, i
            end
          end
        end
      end
    end
  end
  local row = best[full]
  if not row then return nil end
  local last, lc
  for i = 1, n do
    local c = row[i]
    if c and (not last or c < lc - 1e-9) then last, lc = i, c end
  end
  local out, mask = {}, full
  while last do
    table.insert(out, 1, list[last])
    local prev = from[mask] and from[mask][last]
    mask = mask - 2 ^ (last - 1)
    last = prev
  end
  return out
end

-- grande: la más cercana que pueda ir y luego 2-opt (dar la vuelta a un tramo) si sigue valiendo
local function heuristic(start, list, cost, tail)
  local out, done, at = {}, {}, start
  local left = {}
  for _, s in ipairs(list) do left[#left + 1] = s end
  while #left > 0 do
    local bi, bc
    for i, s in ipairs(left) do
      if ready({ after = s._after }, done) then
        local c = cost(at, s.w)
        if not bi or c < bc - 1e-9 or (math.abs(c - bc) <= 1e-9 and s.key < left[bi].key) then bi, bc = i, c end
      end
    end
    if not bi then bi = 1 end   -- un ciclo en los datos: se rompe por el primero
    local s = table.remove(left, bi)
    out[#out + 1] = s; done[s.key] = true; at = s.w or at
  end
  local function total(l)
    local all = {}
    for _, s in ipairs(l) do all[#all + 1] = s end
    if tail then all[#all + 1] = tail end
    return R.Total(start, all, cost)
  end
  local cur = total(out)
  for _ = 1, PASSES do
    local improved = false
    for i = 1, #out - 1 do
      for j = i + 1, #out do
        local cand = {}
        for k = 1, i - 1 do cand[#cand + 1] = out[k] end
        for k = j, i, -1 do cand[#cand + 1] = out[k] end
        for k = j + 1, #out do cand[#cand + 1] = out[k] end
        if valid(cand) then
          local c = total(cand)
          if c < cur - 1e-9 then out, cur, improved = cand, c, true end
        end
      end
    end
    if not improved then break end
  end
  return out
end

-- las paradas en orden: empieza en start, la puerta (kind "door") siempre la última
function R.Order(start, stops, cost)
  cost = cost or R.Cost
  cleanAfter(stops)
  local door, list = nil, {}
  for _, s in ipairs(stops) do
    if s.kind == "door" and not door then door = s else list[#list + 1] = s end
  end
  table.sort(list, function(a, b) return a.key < b.key end)
  local out
  if #list <= EXACT then
    -- la vuelta a la puerta cuenta: se añade como última parada obligatoria
    if door then
      local d = { key = door.key, w = door.w, _after = {} }
      for _, s in ipairs(list) do d._after[#d._after + 1] = s.key end
      local all = {}
      for _, s in ipairs(list) do all[#all + 1] = s end
      all[#all + 1] = d
      local r = #all <= EXACT + 1 and exact(start, all, cost)
      if r then
        out = {}
        for _, s in ipairs(r) do if s ~= d then out[#out + 1] = s end end
      end
    else
      out = exact(start, list, cost)
    end
  end
  out = out or heuristic(start, list, cost, door)
  if door then out[#out + 1] = door end
  for _, s in ipairs(stops) do s._after = nil end
  return out
end

---------------------------------------------------------------------------
-- Paradas
---------------------------------------------------------------------------
local function QL() return ns.QuestLoot end

-- sitio de fuera de un lugar de los datos ({ w = {uiMap, x, y}, i = dentro, o = otra mazmorra })
local function outside(place)
  if type(place) ~= "table" or place.i or place.o then return nil end
  local w = place.w
  if w and w[1] and w[2] and w[3] then return w end
  return nil
end

-- dónde están los objetivos de una misión que llevas (lo da el juego, si sabe)
local function objectiveSpot(id)
  local CQ = C_QuestLog
  if not (CQ and CQ.GetNextWaypoint) then return nil end
  local ok, ui, x, y = pcall(CQ.GetNextWaypoint, id)
  if ok and type(ui) == "number" and type(x) == "number" and type(y) == "number" then return { ui, x, y } end
  return nil
end

local function myLevel() return ns.Call(UnitLevel, "player") or 60 end

-- previas que faltan, en orden (las de las previas primero), sin repetir: { {q = previa, only = "pick"?} }.
-- De unas alternativas (solo se puede hacer una, QuestTips .excl) entra una: la que llevas o la primera.
-- Una previa que se hace dentro de esta misma mazmorra no entra: marca out.inside (la misión es de
-- después de la visita). La que basta con llevar en el registro (.prelog) entra solo para cogerla.
local function chainOf(q, seen, out, own, depth)
  local L = QL()
  if (depth or 0) > 12 then return out end
  local tips = ns.QuestTips and ns.QuestTips[q[1]]
  local list = {}
  for _, p in ipairs(L.Blockers(q)) do if L.Status(p[1]) then list[#list + 1] = p end end
  for _, p in ipairs(L.Blockers(q)) do if not L.Status(p[1]) then list[#list + 1] = p end end
  local taken = {}
  for _, p in ipairs(list) do
    local ptips = ns.QuestTips and ns.QuestTips[p[1]]
    local alt = false
    for _, x in ipairs(ptips and ptips.excl or {}) do if taken[x] then alt = true end end
    if not alt then
      taken[p[1]] = true
      local only = tips and tips.prelog == p[1] and "pick" or nil
      if own[p[1]] and not only then
        out.inside = true
      elseif not seen[p[1]] then
        seen[p[1]] = true
        if not L.Available(p) then out.blocked = true end
        if not only then chainOf(p, seen, out, own, (depth or 0) + 1) end
        out[#out + 1] = { q = p, only = only }
      end
    end
  end
  return out
end

-- la última parada de una previa ya puesta (entregar o, si basta con llevarla, cogerla)
local function lastOf(have, id)
  if have["turnin:" .. id] then return "turnin:" .. id end
  if have["pick:" .. id] then return "pick:" .. id end
  return nil
end

-- paradas de una previa: coger, hacer, entregar (lo que quede; solo coger si only == "pick")
local function addSteps(stops, have, p, before, only)
  local L = QL()
  local id, st = p[1], L.Status(p[1])
  local last = before
  local function add(kind, w)
    local key = kind .. ":" .. id
    if have[key] then last = { key } return end
    local s = { key = key, kind = kind, q = p, w = w, after = {} }
    for _, k in ipairs(last or {}) do s.after[#s.after + 1] = k end
    stops[#stops + 1] = s
    have[key] = s
    last = { key }
  end
  if not st then add("pick", outside(p.start)) end
  if only == "pick" then return end
  if st ~= "ready" then add("work", st == "log" and objectiveSpot(id) or nil) end
  add("turnin", outside(p.finish))
end

-- las misiones de la mazmorra que cuentan: para ti, se pueden hacer, sin coger ni hacer
local function candidates(mid)
  local L = QL()
  local list = {}
  for _, q in ipairs(L.Quests(mid)) do
    if q[5] == "d" and L._forMe(q) and L.Available(q) then list[#list + 1] = q end
  end
  return list
end

-- ¿se coge fuera (o con un objeto)?
local function startsOutside(q)
  local start = q.start
  return outside(start) ~= nil or (type(start) == "table" and start.kind == "item" and not start.i and not start.o)
end

-- lo que hay que preparar: { {q, chain} }, y las de nivel alto { n, level } o nil
local function plan(mid)
  local L = QL()
  local me = myLevel()
  local own = {}
  for _, q in ipairs(L.Quests(mid)) do if q[5] == "d" then own[q[1]] = true end end
  local out, low = {}, nil
  for _, q in ipairs(candidates(mid)) do
    if not L.Status(q[1]) then
      local chain = chainOf(q, {}, {}, own)
      if not chain.inside and not chain.blocked and (startsOutside(q) or #chain > 0) then
        local need = q[3] or 0
        for _, c in ipairs(chain) do if (c.q[3] or 0) > need then need = c.q[3] end end
        if need > me then
          low = low or { n = 0 }
          low.n = low.n + 1
          if not low.level or need < low.level then low.level = need end
        else
          out[#out + 1] = { q = q, chain = chain }
        end
      end
    end
  end
  return out, low
end

-- { paradas }, { n = las de nivel alto, level = el nivel con el que entrarían } o nil
function R.Build(mid)
  local L = QL()
  local stops, have = {}, {}
  local todo, low = plan(mid)
  for _, it in ipairs(todo) do
    local q = it.q
    -- previas: cada una después de las suyas
    for _, c in ipairs(it.chain) do
      local before = {}
      for _, b in ipairs(L.Blockers(c.q)) do
        local k = lastOf(have, b[1])
        if k then before[#before + 1] = k end
      end
      addSteps(stops, have, c.q, before, c.only)
    end
    -- la misión: se coge fuera (o con un objeto) después de sus previas
    local key = "pick:" .. q[1]
    if startsOutside(q) and not have[key] then
      local s = { key = key, kind = "pick", q = q, w = outside(q.start), after = {} }
      for _, b in ipairs(L.Blockers(q)) do
        local k = lastOf(have, b[1])
        if k then s.after[#s.after + 1] = k end
      end
      stops[#stops + 1] = s
      have[key] = s
    end
  end
  local door = ns.Entrances and ns.Entrances[mid]
  if door then
    local d = { key = "door", kind = "door", w = { door[1], door[2], door[3] }, after = {} }
    for _, s in ipairs(stops) do d.after[#d.after + 1] = s.key end
    stops[#stops + 1] = d
  end
  return stops, low
end

-- al salir: las misiones listas para entregar fuera
function R.BuildTurnins(mid)
  local L = QL()
  local stops = {}
  for _, q in ipairs(L.Quests(mid)) do
    if q[5] == "d" and L._forMe(q) and L.Status(q[1]) == "ready" then
      local w = outside(q.finish)
      if w then stops[#stops + 1] = { key = "turnin:" .. q[1], kind = "turnin", q = q, w = w, after = {} } end
    end
  end
  return stops
end

-- para la lista del atlas: cuántas faltan por coger fuera (o con previa pendiente); nil sin misiones
function R.Missing(mid)
  if #candidates(mid) == 0 then return nil end
  return #(plan(mid))
end

---------------------------------------------------------------------------
-- Seguir la ruta
---------------------------------------------------------------------------
-- la ruta de cada personaje: ns.db.routes["Nombre-Reino"] = { mid, mode = "prep"|"turnin",
-- order = {claves}, done = {clave = true}, skipped = {clave = true}, inside = estaba dentro, next }
local live, lastLow = {}, nil   -- las paradas de ahora (por clave) y las de nivel alto
local loaded = false            -- ya se han mirado desde que se cargó (tras /reload, no)

local function charKey()
  return (ns.Call(UnitName, "player") or "?") .. "-" .. (ns.Call(GetRealmName) or "?")
end
local function state()
  local all = ns.db and ns.db.routes
  return type(all) == "table" and all[charKey()] or nil
end
local function save(st)
  if not ns.db then return end
  ns.db.routes = ns.db.routes or {}
  ns.db.routes[charKey()] = st
end

local function playerSpot()
  local CM = C_Map
  local ui = CM and CM.GetBestMapForUnit and ns.Call(CM.GetBestMapForUnit, "player")
  local pos = ui and CM.GetPlayerMapPosition and ns.Call(CM.GetPlayerMapPosition, ui, "player")
  if type(pos) == "table" and pos.GetXY then
    local ok, x, y = pcall(pos.GetXY, pos)
    if ok and x and y then return { ui, x, y } end
  end
  return nil
end

R.PlayerSpot = playerSpot

local function build(st)
  if st.mode == "turnin" then return R.BuildTurnins(st.mid), nil end
  return R.Build(st.mid)
end

local function changed() ns.Fire("ROUTE_CHANGED") end

-- texto de una parada: «Coger: Título», «Entrada: Mazmorra»…
function R.StopText(stop, mid)
  if not stop then return "" end
  if stop.kind == "door" then
    local st = state()
    return T("rt_door", ns.MapName(mid or (st and st.mid)))
  end
  local title = stop.q and QL().Title(stop.q) or "?"
  return T("rt_" .. stop.kind, title)
end

function R.Active() return state() end

function R.Paused()
  local st = state()
  return st ~= nil and st.mode == "prep" and ns.CurrentInstance() == st.mid
end

-- las paradas que quedan, en orden
local updating = false
function R.Stops()
  local st = state()
  local out = {}
  if not st then return out end
  -- recién cargado (tras /reload no hay paradas en memoria): se miran ya
  if not loaded and not updating then R.Update() end
  for _, k in ipairs(st.order) do
    if live[k] and not st.done[k] and not st.skipped[k] then out[#out + 1] = live[k] end
  end
  return out
end

function R.Next() return R.Stops()[1] end

function R.DoneCount()
  local st = state()
  if not st then return 0, 0 end
  return #st.order - #R.Stops(), #st.order
end

function R.Low() return lastLow end

-- ¿la ruta acaba en la puerta? (sin entrada conocida, no)
function R.HasDoor()
  local st = state()
  if not st then return false end
  for _, k in ipairs(st.order) do if k == "door" then return true end end
  return false
end

-- la que toca ha cambiado: el punto de ruta (o TomTom) a ella y una línea en el chat
local function announce(st)
  local nx = R.Next()
  local key = nx and nx.key or nil
  if key == st.next then return end
  st.next = key
  if not nx or R.Paused() then return end
  local text = R.StopText(nx, st.mid)
  if nx.w and QL().Waypoint then
    QL().Waypoint(nx.w, text)
  else
    ns.Print(T("rt_next", text))
  end
end

-- ordenar lo que queda desde donde estás
local function reorder(st, stops)
  local keep = {}
  for _, s in ipairs(stops) do
    if not st.done[s.key] and not st.skipped[s.key] then keep[#keep + 1] = s end
  end
  local order = {}
  -- las hechas siguen contando en el total: delante, en el orden que tenían
  for _, k in ipairs(st.order or {}) do if st.done[k] or st.skipped[k] then order[#order + 1] = k end end
  for _, s in ipairs(R.Order(playerSpot(), keep)) do order[#order + 1] = s.key end
  st.order = order
end

local function setLive(stops)
  loaded = true
  live = {}
  for _, s in ipairs(stops) do live[s.key] = s end
end

function R.Start(mid, mode)
  if not mid then return false end
  local st = { mid = mid, mode = mode or "prep", order = {}, done = {}, skipped = {}, inside = ns.CurrentInstance() == mid }
  local stops, low = build(st)
  lastLow = low
  local real = 0
  for _, s in ipairs(stops) do if s.kind ~= "door" then real = real + 1 end end
  if real == 0 then
    ns.Print(low and low.n > 0 and T("rt_next", T("rt_low", low.n, low.level)) or T("rt_all"))
    return false
  end
  setLive(stops)
  reorder(st, stops)
  save(st)
  announce(st)
  changed()
  return true
end

function R.Stop(silent)
  if not state() then return end
  save(nil)
  live, lastLow, loaded = {}, nil, false
  if not silent then ns.Print(T("rt_finished")) end
  changed()
end

function R.Skip(key)
  local st = state()
  if not (st and key) then return end
  st.skipped[key] = true
  announce(st)
  changed()
end

-- vuelve a mirar el registro y dónde estás
function R.Update()
  local st = state()
  if not st then return end
  updating = true
  local ok, err = pcall(R._update, st)
  updating = false
  if not ok then error(err, 0) end
end
function R._forget() live, loaded = {}, false end   -- para las pruebas: como tras /reload

function R._update(st)
  local inside = ns.CurrentInstance() == st.mid
  if st.mode == "prep" and inside then
    -- dentro: la puerta está hecha y la ruta, en pausa
    st.inside = true
    st.done.door = true
    changed()
    return
  end
  -- muerto dentro y liberado: apareces fuera como fantasma, pero no has salido
  if st.mode == "prep" and st.inside and not inside and ns.Call(UnitIsDeadOrGhost, "player") then return end
  if st.mode == "prep" and st.inside and not inside then
    -- al salir: las entregas de fuera, o se acaba
    st.inside = false
    local t = R.BuildTurnins(st.mid)
    if #t == 0 then R.Stop() return end
    st.mode, st.order, st.done, st.skipped, st.next = "turnin", {}, {}, {}, nil
    setLive(t)
    reorder(st, t)
    ns.Print(T("rt_turnins", #t))
    announce(st)
    changed()
    return
  end
  local stops, low = build(st)
  lastLow = low
  setLive(stops)
  local known, fresh = {}, false
  for _, k in ipairs(st.order) do known[k] = true end
  for _, s in ipairs(stops) do if not known[s.key] then fresh = true end end
  -- las que ya no salen: hechas (el resto no se mueve); las hechas que vuelven (una misión
  -- abandonada), otra vez en la ruta
  for _, k in ipairs(st.order) do
    if not live[k] then
      st.done[k] = true
    elseif st.done[k] and k ~= "door" then
      st.done[k] = nil
      fresh = true
    end
  end
  if fresh then reorder(st, stops) end
  if #R.Stops() == 0 then R.Stop() return end
  announce(st)
  changed()
end

-- eventos: el registro, entregar, cambiar de zona (con un poco de espera: llegan a ráfagas)
local soon = false
local function later()
  if soon then return end
  if C_Timer and C_Timer.After then
    soon = true
    C_Timer.After(0.5, function() soon = false; R.Update() end)
  else
    R.Update()
  end
end
local ev = CreateFrame("Frame")
for _, e in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE", "ZONE_CHANGED_NEW_AREA",
  "PLAYER_ENTERING_WORLD" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event)
  if ns.Asleep() then return end   -- campo de batalla o arena
  if event == "PLAYER_ENTERING_WORLD" then
    -- una ruta guardada de una mazmorra que ya no está en los datos: fuera
    local st = state()
    if st and not (ns.Maps and ns.Maps[st.mid]) then save(nil) return end
  end
  if state() then later() end
end)
