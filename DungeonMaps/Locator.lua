-- Dungeon Maps · Localizador
--
-- Coordenadas del cliente si están disponibles. Si faltan, se combinan las
-- distancias 3D a puntos de vuelo mediante un filtro de Kalman extendido.
-- Si no se pueden medir, siguen la cámara, la marcha y el suelo de Motor.lua.

local _, ns = ...
local Call, IsSecret = ns.Call, ns.IsSecret
local sqrt, atan2, abs, max, min, exp, pi = math.sqrt, math.atan2, math.abs, math.max, math.min, math.exp, math.pi
local T = ns.T

local L = {}
ns.Locator = L

-- Ajustes del filtro
local ACTIVE = 8            -- anclas en rotación
local SETTLE = 0.12         -- s de espera tras cambiar de ancla
local TIMEOUT = 0.9         -- s sin lectura válida = fallo
local TIMEOUT_ZERO = 0.3    -- s si el juego devuelve 0 (ancla sin ruta)
local DEAD_AFTER = 2        -- fallos seguidos sin ninguna lectura buena = ancla muerta
local FLOOR_REACH = 4       -- tolerancia de altura cerca del suelo, en yardas
local R_RANGE = 1.5 ^ 2     -- varianza de la medida (yd²)
local Q_ACCEL = 40          -- ruido de aceleración horizontal (yd²/s³)
local Q_Z = 6               -- deriva vertical (yd²/s)
local GATE = 4              -- puerta de innovación (sigmas) una vez convergido
local MAX_SPEED = 60
local FIX_SIGMA = 10        -- sigma horizontal máxima para considerar la posición fiable
local MIN_UPDATES = 5
local REJECTS_TO_RESET = 8
-- Suavizado de lo que se dibuja (no afecta al filtro): constantes de tiempo en segundos
-- La flecha avanza sola con la velocidad suavizada y se corrige poco a poco hacia la posición
-- del filtro: así no se queda atrás al correr y los saltos de cada medida se reparten.
local SMOOTH_VEL = 0.15       -- velocidad con la que avanza la flecha
local SMOOTH_MOVING = 0.25    -- en marcha: corrección hacia la posición del filtro
local SMOOTH_STILL = 0.60     -- quieto: absorbe el ruido de las medidas
local SMOOTH_DIR = 0.08       -- dirección de la marcha (de la que sale el rumbo sin GetPlayerFacing)
local SMOOTH_HEADING = 0.10   -- giro de la flecha
local MIN_DIR_SPEED = 1.5     -- yd/s: por debajo no se cambia el rumbo
local SNAP_DIST2 = 25 ^ 2     -- saltos mayores (reajuste del filtro) se aplican sin suavizar

local PIN_TYPE = (Enum and Enum.SuperTrackingMapPinType and Enum.SuperTrackingMapPinType.TaxiNode) or 2
local TRACK_MAPPIN = (Enum and Enum.SuperTrackingType and Enum.SuperTrackingType.MapPin) or 6

-- Estado del filtro
local s = { 0, 0, 0, 0, 0 }
local P
local lastPredict
local updates, rejects = 0, 0

-- Estado de la rotación de anclas
local running, mapID = false, nil
local active, pool, byId = {}, {}, {}
local idx, current, previous = 1, nil, nil
local switchAt, baseline = 0, nil
local blockedUntil = 0
local status = T("stopped")
local paused = false
local dispX, dispY, dispH, dispT
local dispVX, dispVY, dirX, dirY   -- velocidad dibujada (pantalla) y dirección de marcha (mundo)
local saved
local heading
local moving = false
local roomsMap               -- salas de la instancia actual (para ajustar la altura)
local lastGoodAt             -- última medida aceptada (GetTime)
local lastAnchorAt = 0       -- última vez que se pasó una posición buena al motor propio
local anchorsOff = false     -- sin distancias en este cliente: solo el motor propio
local continentScore = {}    -- éxitos - fallos por continente de las anclas
local compass = false        -- la brújula (Brujula.lua) lleva el seguimiento mientras manda el motor
local plan, nativeX, nativeY, nativeZ
local probeAt, tryUntil, retryAt = 0, 0, 0
local RANGE_TTL = 1.5
local motorRules             -- (más abajo) ¿manda el motor propio?

local driver = CreateFrame("Frame")
-- sin brújula y sin ninguna distancia en este tiempo, se deja de medir (ver el bucle)
local GIVE_UP = 10
local distStart = 0
driver:Hide()

---------------------------------------------------------------------------
-- Álgebra mínima 5x5
---------------------------------------------------------------------------
local function diag(a, b, c, d, e)
  return {
    { a, 0, 0, 0, 0 }, { 0, b, 0, 0, 0 }, { 0, 0, c, 0, 0 }, { 0, 0, 0, d, 0 }, { 0, 0, 0, 0, e },
  }
end

local function predict(now)
  local dt = lastPredict and (now - lastPredict) or 0
  lastPredict = now
  if dt <= 0 then return end
  if dt > 2 then dt = 2 end
  s[1] = s[1] + s[4] * dt
  s[2] = s[2] + s[5] * dt
  -- P = F P F^T con F = I + dt en (1,4) y (2,5)
  for i = 1, 5 do
    P[i][1] = P[i][1] + dt * P[i][4]
    P[i][2] = P[i][2] + dt * P[i][5]
  end
  for j = 1, 5 do
    P[1][j] = P[1][j] + dt * P[4][j]
    P[2][j] = P[2][j] + dt * P[5][j]
  end
  -- ruido de aceleración constante por tramos
  local q3, q2, q1 = Q_ACCEL * dt * dt * dt / 3, Q_ACCEL * dt * dt / 2, Q_ACCEL * dt
  P[1][1] = P[1][1] + q3; P[2][2] = P[2][2] + q3
  P[1][4] = P[1][4] + q2; P[4][1] = P[4][1] + q2
  P[2][5] = P[2][5] + q2; P[5][2] = P[5][2] + q2
  P[4][4] = P[4][4] + q1; P[5][5] = P[5][5] + q1
  P[3][3] = P[3][3] + Q_Z * dt
end

local function range(a)
  local dx, dy, dz = s[1] - a.x, s[2] - a.y, s[3] - a.z
  return sqrt(dx * dx + dy * dy + dz * dz), dx, dy, dz
end

local function sigmaH()
  return sqrt(max(0, P[1][1]) + max(0, P[2][2]))
end

-- Actualización con una distancia medida d al ancla a. Devuelve true si se acepta.
local function update(a, d)
  local h, dx, dy, dz = range(a)
  if h < 1 then return false end
  local H = { dx / h, dy / h, dz / h, 0, 0 }
  local PH = {}
  for i = 1, 5 do
    local acc = 0
    for j = 1, 3 do acc = acc + P[i][j] * H[j] end
    PH[i] = acc
  end
  local S = H[1] * PH[1] + H[2] * PH[2] + H[3] * PH[3] + R_RANGE
  local y = d - h
  local converged = updates >= MIN_UPDATES and sigmaH() < 40
  if converged and y * y > GATE * GATE * S then
    rejects = rejects + 1
    return false
  end
  for i = 1, 5 do
    local k = PH[i] / S
    s[i] = s[i] + k * y
    for j = 1, 5 do P[i][j] = P[i][j] - k * PH[j] end
  end
  for i = 1, 5 do
    for j = i + 1, 5 do
      local m = (P[i][j] + P[j][i]) / 2
      P[i][j], P[j][i] = m, m
    end
  end
  local v = sqrt(s[4] * s[4] + s[5] * s[5])
  if v > MAX_SPEED then s[4], s[5] = s[4] * MAX_SPEED / v, s[5] * MAX_SPEED / v end
  updates, rejects = updates + 1, 0
  return true
end

-- Velocidad cero cuando el jugador está parado (pseudo-medida fuerte)
local function zeroVelocity()
  s[4], s[5] = 0, 0
  for i = 1, 5 do
    P[4][i], P[i][4], P[5][i], P[i][5] = 0, 0, 0, 0
  end
  P[4][4], P[5][5] = 0.01, 0.01
end

local function resetFilter(x, y, z, spread)
  s = { x, y, z, 0, 0 }
  P = diag(spread * spread, spread * spread, 60 * 60, 9, 9)
  lastPredict, updates, rejects = nil, 0, 0
end

---------------------------------------------------------------------------
-- Selección de anclas: máxima diversidad de dirección vista desde la instancia
---------------------------------------------------------------------------
local function chooseAnchors(cx, cy)
  local all = {}
  for _, n in ipairs(ns.Anchors or {}) do
    local a = { id = n[1], x = n[2], y = n[3], z = n[4], c = n[5] or 0, miss = 0, good = 0 }
    local ang = atan2(a.y - cy, a.x - cx)
    a.ang = ang
    all[#all + 1] = a
  end
  table.sort(all, function(p, q) return p.ang < q.ang end)
  -- reparto en sectores: un ancla por sector, el resto a la reserva
  local sectors = ACTIVE
  local chosen, used = {}, {}
  for k = 0, sectors - 1 do
    local target = -math.pi + (k + 0.5) * (2 * math.pi / sectors)
    local best, bestD
    for i, a in ipairs(all) do
      if not used[i] then
        local d = abs(((a.ang - target + math.pi) % (2 * math.pi)) - math.pi)
        if not bestD or d < bestD then best, bestD = i, d end
      end
    end
    if best then used[best] = true; chosen[#chosen + 1] = all[best] end
  end
  local rest = {}
  for i, a in ipairs(all) do if not used[i] then rest[#rest + 1] = a end end
  -- reserva intercalada por ángulo para mantener la diversidad al reemplazar
  local reserve, step = {}, max(1, math.floor(#rest / 8))
  for off = 1, step do
    for i = off, #rest, step do reserve[#reserve + 1] = rest[i] end
  end
  return chosen, reserve
end

---------------------------------------------------------------------------
-- Super-seguimiento: guardar, apuntar, restaurar
---------------------------------------------------------------------------
local function rememberTracking()
  local st = {}
  local T = C_SuperTrack
  st.quest = Call(T.GetSuperTrackedQuestID)
  st.waypoint = Call(T.IsSuperTrackingUserWaypoint)
  local kind, id = Call(T.GetSuperTrackedMapPin)
  if kind and id then st.pinKind, st.pinId = kind, id end
  return st
end

local function restoreTracking(st)
  local T = C_SuperTrack
  local kind, id = Call(T.GetSuperTrackedMapPin)
  if kind == PIN_TYPE and id and byId[id] then
    if compass and ns.Brujula.Shared() then return end
    pcall(T.ClearSuperTrackedMapPin)
  end
  if not st then return end
  if kind and id and not (kind == PIN_TYPE and byId[id]) then return end
  if st.pinKind then
    pcall(T.SetSuperTrackedMapPin, st.pinKind, st.pinId)
  elseif st.waypoint then
    pcall(T.SetSuperTrackedUserWaypoint, true)
  elseif st.quest and st.quest ~= 0 then
    pcall(T.SetSuperTrackedQuestID, st.quest)
  end
end

-- Oculta el indicador de navegación en pantalla mientras medimos
local hideMarker, hooked = false, false
local function setMarkerHidden(hidden)
  hideMarker = hidden
  local f = SuperTrackedFrame
  if type(f) ~= "table" or not f.SetAlpha then return end
  if not hooked then
    hooked = true
    local guard = false
    hooksecurefunc(f, "SetAlpha", function(self)
      if hideMarker and not guard then
        guard = true; self:SetAlpha(0); guard = false
      end
    end)
  end
  f:SetAlpha(hidden and 0 or 1)
end

---------------------------------------------------------------------------
-- Bucle de medida
---------------------------------------------------------------------------
local function trackAnchor(a, now)
  previous, current = current, a
  switchAt = now
  baseline = Call(C_Navigation.GetDistance)
  if not pcall(C_SuperTrack.SetSuperTrackedMapPin, PIN_TYPE, a.id) then
    blockedUntil = now + 1
  end
end

local function nextAnchor(now)
  if #active == 0 then return end
  for _ = 1, #active do
    idx = idx % #active + 1
    local a = active[idx]
    if a and not a.dead then return trackAnchor(a, now) end
  end
end

local function replaceDead(a)
  a.dead = true
  continentScore[a.c] = (continentScore[a.c] or 0) - 1
  -- elige de la reserva preferentemente un ancla de un continente que responde
  local pick, pickScore
  for i, b in ipairs(pool) do
    local sc = continentScore[b.c] or 0
    if not pick or sc > pickScore then pick, pickScore = i, sc end
    if sc > 0 then break end
  end
  for i, b in ipairs(active) do
    if b == a then
      local repl = pick and table.remove(pool, pick)
      if repl then active[i] = repl end
      return
    end
  end
end

-- Ajuste de la altura a las salas que hay bajo (x, y): la distancia a anclas lejanas
-- apenas informa de Z, pero el mapa sí sabe a qué alturas hay suelo.
local function pointInQuad(px, py, r)
  local inside, j = false, 4
  for i = 1, 4 do
    local xi, yi, xj, yj = r[i * 2 - 1], r[i * 2], r[j * 2 - 1], r[j * 2]
    if ((yi > py) ~= (yj > py)) and (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then inside = not inside end
    j = i
  end
  return inside
end

-- Una sala que se proyecta encima del jugador puede pertenecer a otra planta.
-- Ajustar solo la salida y nunca realimentar el filtro con la sala elegida.
local shownZ
local function snapHeight()
  shownZ = s[3]
  if updates < MIN_UPDATES or sigmaH() > FIX_SIGMA or Call(IsFalling) or Call(IsSwimming) then return end
  local x, y = ns.WorldToScreen(s[1], s[2])
  local z, bestD, target = s[3], nil, nil
  local Mo = ns.Motor
  local ground = Mo and Mo.FloorAt and Mo.FloorAt(x, y, z, FLOOR_REACH, FLOOR_REACH)
  if ground then shownZ = ground; return end
  if not roomsMap then return end
  for _, r in ipairs(roomsMap) do
    if pointInQuad(x, y, r) then
      local lo, hi = r[9], r[10]
      local d = (z < lo and lo - z) or (z > hi and z - hi) or 0
      if not bestD or d < bestD then
        bestD = d
        target = max(lo, min(z, hi))
      end
    end
  end
  if bestD and bestD <= FLOOR_REACH then shownZ = target end
end

-- ¿El juego está siguiendo nuestro pin? (si el jugador sigue otra cosa, cedemos)
local function trackingIsOurs()
  local kind, id = Call(C_SuperTrack.GetSuperTrackedMapPin)
  if not (kind == PIN_TYPE and current and id == current.id) then return false end
  local top = Call(C_SuperTrack.GetHighestPrioritySuperTrackingType)
  return top == nil or top == TRACK_MAPPIN
end

local function step(now)
  if not current then return nextAnchor(now) end
  local elapsed = now - switchAt
  if elapsed < SETTLE then return end

  if not trackingIsOurs() then
    if elapsed < 0.3 then return end
    status, paused = T("paused_other"), true
    if elapsed > 3 then
      saved = rememberTracking()
      trackAnchor(current, now)
    end
    return
  end

  paused = false
  local ok, raw = pcall(C_Navigation and C_Navigation.GetDistance)
  if not ok then blockedUntil = now + 1; return end
  if IsSecret(raw) then
    status, paused = T("paused_secret"), true
    blockedUntil = now + 2
    return
  end
  if type(raw) ~= "number" or not (raw > 0 and raw < 100000) then
    if elapsed > ((raw == 0) and TIMEOUT_ZERO or TIMEOUT) then
      current.miss = current.miss + 1
      if current.good == 0 and current.miss >= DEAD_AFTER then replaceDead(current) end
      nextAnchor(now)
      -- si no queda ningún ancla viva (y la reserva está vacía), nextAnchor no cambia nada y
      -- esto se repetiría en cada fotograma: se espera unos segundos antes de reintentar
      if current.dead then
        local alive = false
        for _, a in ipairs(active) do if not a.dead then alive = true; break end end
        if not alive then
          status = T("no_map_data")
          blockedUntil = now + 5
        end
      end
    end
    return
  end

  -- ¿La lectura pertenece al ancla actual y no a la anterior?
  local accept
  if updates >= MIN_UPDATES and previous and previous ~= current then
    local pc = range(current)
    local pp = range(previous)
    accept = abs(raw - pc) <= abs(raw - pp) or abs(pc - pp) < 3
  else
    accept = (baseline == nil) or abs(raw - baseline) > 0.05 or elapsed > 0.5
  end
  if not accept then
    if elapsed > TIMEOUT then
      current.miss = current.miss + 1
      nextAnchor(now)
    end
    return
  end

  -- Las distancias a un pin anterior, o las de una misión, pueden ser positivas
  -- sin corresponder al mapa. La desigualdad triangular da un límite conservador.
  local b = plan.bounds
  local cx, cy = ns.ScreenToWorld((b[1]+b[3])/2, (b[2]+b[4])/2)
  local radius = sqrt((b[3]-b[1])^2 + (b[4]-b[2])^2) / 2 + 40
  local flat = sqrt((current.x-cx)^2 + (current.y-cy)^2)
  if raw < flat - radius or raw > flat + radius + abs(current.z - (plan.zmid or 0)) + 500 then
    nextAnchor(now)
    return
  end
  predict(now)
  if not moving and not Call(IsFalling) then zeroVelocity() end
  if update(current, raw) then
    lastGoodAt = now
    if current.good == 0 then continentScore[current.c] = (continentScore[current.c] or 0) + 1 end
    current.good, current.miss = current.good + 1, 0
    snapHeight()
    if updates >= MIN_UPDATES and sigmaH() <= FIX_SIGMA and ns.Motor and ns.Motor.IsRunning()
        and now - lastAnchorAt > 2 then
      local x, y = ns.WorldToScreen(s[1], s[2])
      if ns.ValidPoint(plan, x, y, s[3]) then
        ns.Motor.Anchor(x, y, shownZ, sigmaH())
        lastAnchorAt = now
      end
    end
  elseif rejects >= REJECTS_TO_RESET then
    resetFilter(s[1], s[2], s[3], 80)
  end
  nextAnchor(now)
end

local motion = CreateFrame("Frame")
motion:RegisterEvent("PLAYER_STARTED_MOVING")
motion:RegisterEvent("PLAYER_STOPPED_MOVING")
motion:SetScript("OnEvent", function(_, event)
  moving = (event == "PLAYER_STARTED_MOVING")
  if not moving and running and P then
    predict(GetTime())
    local falling = Call(IsFalling)
    if not falling then zeroVelocity() end
  end
end)

-- Con el mapa del juego a la vista (sin la planta de Dungeon Maps encima), cada cambio de
-- seguimiento hace que el mapa quite y vuelva a poner todos sus pines de misión, y parpadean.
-- Mientras tanto se deja el seguimiento que tenías y no se mide; con la planta delante, sí.
local holding = false
local function mapExposed()
  local f = WorldMapFrame
  if not (f and f.IsShown and f:IsShown()) then return false end
  local W = ns.WorldMapLayer
  return not (W and W.Covering and W.Covering())
end

-- Mientras la brújula lleva el pin no se lo quitamos para sondear. Solo si
-- una lectura del pin que acaba de verificar es legible probamos la rotación.
function L.Probe(now)
  if anchorsOff or now < probeAt then return end
  probeAt = now + 1
  local d = Call(C_Navigation and C_Navigation.GetDistance)
  if type(d) == "number" and d > 0 and d < 100000 then
    tryUntil, probeAt = now + 2, now + 8
    current, previous = nil, nil
  end
end

local function releasePins()
  if saved then restoreTracking(saved); saved = nil; setMarkerHidden(false) end
  current, previous = nil, nil
  if compass then ns.Brujula.Lost() end
end

local function acquirePins()
  if not saved and (compass or not anchorsOff) then
    saved = rememberTracking()
    setMarkerHidden(true)
  end
end

local function updateNative(now)
  local was = nativeX
  nativeX, nativeY, nativeZ = ns.UnitPoint("player", mapID, plan)
  if nativeX then
    if not was then
      releasePins()
      dispX, dispT, dispH, heading = nil, nil, nil, nil
    end
    paused, holding = false, false
    lastGoodAt, updates, retryAt = nil, 0, 0
    if ns.Motor and ns.Motor.IsRunning() and (not was or now - lastAnchorAt >= 1) then
      ns.Motor.Anchor(nativeX, nativeY, nativeZ, 1)
      lastAnchorAt = now
    end
    return true
  elseif was then
    if P then
      local b = plan.bounds
      resetFilter(-(b[2]+b[4])/2, -(b[1]+b[3])/2, plan.zmid or 0, max(b[3]-b[1],b[4]-b[2])/2+50)
    end
    distStart, blockedUntil, tryUntil = now, 0, 0
    status = T("searching")
  end
end

driver:SetScript("OnUpdate", function()
  if not running then return end
  local now = GetTime()
  if updateNative(now) then return end
  if anchorsOff and not compass then
    if not (ns.Motor and ns.Motor.IsRunning()) then status = T("motor_none") end
    return
  end
  if now < retryAt then return end
  if retryAt > 0 then
    retryAt, distStart = 0, now
    local b = plan.bounds
    active, pool = chooseAnchors(-(b[2]+b[4])/2, -(b[1]+b[3])/2)
    idx, continentScore = 0, {}
  end
  if mapExposed() then
    if not holding then
      holding = true
      releasePins()
    end
    status, paused = T("paused_map"), true
    return
  elseif holding then
    holding = false
    distStart = now
    paused = false
    status = T("searching")
  end
  acquirePins()
  if lastGoodAt and now - lastGoodAt > RANGE_TTL then
    -- No reaprovechar la confianza ni la velocidad de una rotación interrumpida.
    local b = plan.bounds
    local cx, cy = ns.ScreenToWorld((b[1]+b[3])/2, (b[2]+b[4])/2)
    resetFilter(cx, cy, plan.zmid or 0, max(b[3]-b[1], b[4]-b[2])/2 + 50)
    lastGoodAt, distStart, current, previous, dispX = nil, now, nil, nil, nil
    status, paused = T("searching"), false
  end
  -- sin distancias manda el motor propio: el seguimiento lo lleva la brújula (rumbo y líneas)
  if compass and not lastGoodAt and now >= tryUntil then
    if current then current, previous = nil, nil; ns.Brujula.Lost() end
    if now < blockedUntil then return end
    local ok, err = pcall(ns.Brujula.Step, now)
    if not ok then
      blockedUntil = now + 1
      if ns.db and ns.db.debug then ns.Print("brújula: %s", tostring(err)) end
    end
    return
  end
  -- sin brújula y sin una sola distancia en GIVE_UP s: el juego no las da (dentro de las instancias,
  -- desde el parche de diciembre). Se devuelve lo que seguías y el marcador del juego en vez de ir
  -- cambiando de punto de vuelo para nada; el motor, si la instancia tiene sus datos, sigue solo.
  if now < blockedUntil then return end
  if not compass and not lastGoodAt and now - distStart > GIVE_UP then
    releasePins()
    retryAt, distStart = now + 30, now + 30
    status, paused = (ns.Motor and ns.Motor.IsRunning() and T("motor_calc")) or T("motor_none"), false
    return
  end
  local ok, err = pcall(step, now)
  if not ok then
    blockedUntil = now + 1
    if ns.db and ns.db.debug then ns.Print("localizador: %s", tostring(err)) end
  end
end)

---------------------------------------------------------------------------
-- API
---------------------------------------------------------------------------
function L.Available()
  return C_SuperTrack and C_SuperTrack.SetSuperTrackedMapPin and C_Navigation and C_Navigation.GetDistance
    and ns.Anchors and #ns.Anchors >= 4 and true or false
end

-- planta que enseñan los mapas: la de la última posición segura. Si el motor duda un momento no
-- se quita el filtro (saldrían todas las plantas de la instancia y la de arriba taparía la tuya).
local floorZ
function L.Floor(z, fixed)
  if fixed and z then floorZ = z end
  return floorZ
end

function L.Start(id, map)
  if not map then L.Stop(); return false end
  if running and mapID == id then return true end
  floorZ = nil
  if running then L.Stop() end
  plan = map
  blockedUntil, probeAt, tryUntil, retryAt = 0, 0, 0, 0
  active, pool, byId = {}, {}, {}
  current, previous, heading, dispH, dispX, dispT = nil, nil, nil, nil, nil, nil
  local Mo = ns.Motor
  local motorOn = Mo and Mo.Start(id)
  local b = map.bounds
  local cx, cy = ns.ScreenToWorld((b[1] + b[3]) / 2, (b[2] + b[4]) / 2)
  local Bj = ns.Brujula
  compass = Bj and Bj.Usable() and true or false
  if compass then Bj.Start(cx, cy, map.zmid or 0, not motorOn) end
  -- en el registro: si la brújula está cargada y si arranca (un archivo nuevo del addon solo
  -- entra al abrir el juego)
  if motorOn and Mo.LogLine then Mo.LogLine(("BS;%s;%s"):format(Bj and "1" or "0", compass and "1" or "0")) end
  if not L.Available() then
    if not motorOn and not compass and not UnitPosition then return false end
    anchorsOff = true
    running, mapID, P, updates, lastGoodAt = true, id, nil, 0, nil
    status, paused = T("motor_calc"), false
    if compass then
      for _, n in ipairs(ns.Anchors) do byId[n[1]] = true end
    end
    if not updateNative(GetTime()) and not mapExposed() then acquirePins() end
    driver:Show()
    return true
  end
  anchorsOff = false
  lastGoodAt, lastAnchorAt = nil, 0
  distStart = GetTime()
  local spread = max(b[3] - b[1], b[4] - b[2]) / 2 + 50
  resetFilter(cx, cy, map.zmid or 0, spread)
  byId = {}
  active, pool = chooseAnchors(cx, cy)
  for _, a in ipairs(active) do byId[a.id] = true end
  for _, a in ipairs(pool) do byId[a.id] = true end
  roomsMap = map.rooms
  continentScore = {}
  running, mapID, idx, current, previous = true, id, 0, nil, nil
  status, paused = T("searching"), false
  heading = nil
  dispX, dispY, dispH, dispT = nil, nil, nil, nil
  dispVX, dispVY, dirX, dirY = 0, 0, 0, 0
  if not updateNative(GetTime()) and not mapExposed() then acquirePins() end
  driver:Show()
  return true
end

function L.Stop()
  if not running then return end
  running, mapID = false, nil
  holding = false
  -- al salir de la instancia, el suelo descodificado del motor se suelta (Naxxramas pasa de 190 000 casillas)
  if ns.Motor then (ns.Motor.Release or ns.Motor.Stop)() end
  driver:Hide()
  releasePins()
  if compass then ns.Brujula.Stop() end
  anchorsOff, compass = false, false
  floorZ, plan, nativeX, nativeY, nativeZ, lastGoodAt = nil, nil, nil, nil, nil, nil
  status, paused = T("stopped"), false
end

function L.MapID() return mapID end
function L.IsRunning() return running end

-- Suavidad elegida (db.smoothing): multiplica las constantes de tiempo, del 50 al 200 %
function L.SmoothFactor()
  local v = tonumber(ns.db and ns.db.smoothing) or 1
  return v < 0.5 and 0.5 or v > 2 and 2 or v
end

-- Devuelve x, y (pantalla, yardas), z, rumbo (rad, 0 = norte, antihorario), sigma, fiable
-- ¿manda el motor propio? Cuando las distancias no han dado nada en unos segundos (dentro de
-- las mazmorras el juego ya no las da) y la instancia tiene sus datos.
motorRules = function()
  local Mo = ns.Motor
  if not running or nativeX or not (compass or (Mo and Mo.IsRunning())) then return false end
  return anchorsOff or not lastGoodAt or GetTime() - lastGoodAt > RANGE_TTL
    or updates < MIN_UPDATES or sigmaH() > FIX_SIGMA or not ns.ValidPoint(plan, -s[2], -s[1], s[3])
end
L.UsingMotor = motorRules

function L.Get()
  if not running then return nil end
  if nativeX then
    return nativeX, nativeY, nativeZ, Call(GetPlayerFacing), 0, true, Call(GetUnitSpeed, "player") or 0
  end
  if motorRules() then
    local source = (ns.Motor and ns.Motor.IsRunning()) and ns.Motor.Get or ns.Brujula.Position
    local x,y,z,h,sig,fixed,speed = source()
    if ns.ValidPoint(plan,x,y,z) then return x,y,z,h,sig,fixed,speed end
    return nil
  end
  if not lastGoodAt or GetTime() - lastGoodAt > RANGE_TTL then return nil end
  if not P or updates == 0 then return nil end
  local now = GetTime()
  local dt = lastPredict and min(now - lastPredict, 0.5) or 0
  local X, Y = s[1] + s[4] * dt, s[2] + s[5] * dt
  local sig = sigmaH()
  local speed = sqrt(s[4] * s[4] + s[5] * s[5])
  local fixed = updates >= MIN_UPDATES and sig <= FIX_SIGMA
  if not ns.ValidPoint(plan, -Y, -X, s[3]) then return nil end
  if paused then -- conserva el aviso de pausa
  elseif fixed then status = T("precision", math.floor(sig + 0.5))
  elseif updates > 0 then status = T("refining") end
  local x, y = ns.WorldToScreen(X, Y)
  local vx, vy = ns.WorldToScreen(s[4], s[5])   -- la conversión es lineal: vale para velocidades
  local gap = dispT and now - dispT or 0
  local dt = min(gap, 0.25)
  local m = L.SmoothFactor()
  local function ease(tau) return 1 - exp(-dt / (tau * m)) end

  -- Lo que se dibuja (el filtro sigue intacto)
  -- sin medida fiable, recién empezado, salto grande o nadie la ha leído en un rato: sin suavizar
  if not fixed or not dispX or gap > 0.25 or (x - dispX) ^ 2 + (y - dispY) ^ 2 > SNAP_DIST2 then
    dispX, dispY, dispVX, dispVY = x, y, vx, vy
    dirX, dirY = s[4], s[5]
  elseif dt > 0 then
    local kv = ease(SMOOTH_VEL)
    dispVX, dispVY = dispVX + (vx - dispVX) * kv, dispVY + (vy - dispVY) * kv
    dispX, dispY = dispX + dispVX * dt, dispY + dispVY * dt
    local k = ease((moving and speed > 1) and SMOOTH_MOVING or SMOOTH_STILL)
    dispX, dispY = dispX + (x - dispX) * k, dispY + (y - dispY) * k
  end

  -- Rumbo: el del juego si lo da; si no, la dirección suavizada de la marcha
  local facing = Call(GetPlayerFacing)
  if facing then
    heading = facing
  else
    if dt > 0 then
      local kd = ease(SMOOTH_DIR)
      dirX, dirY = dirX + (s[4] - dirX) * kd, dirY + (s[5] - dirY) * kd
    end
    if moving and speed > MIN_DIR_SPEED and dirX * dirX + dirY * dirY > MIN_DIR_SPEED ^ 2 then
      heading = atan2(dirY, dirX)
    end
  end
  if heading then
    if not dispH or facing then
      dispH = heading
    elseif dt > 0 then
      local d = (heading - dispH + pi) % (2 * pi) - pi
      dispH = dispH + d * ease(SMOOTH_HEADING)
    end
  end
  dispT = now
  return dispX, dispY, shownZ, dispH, sig, fixed, speed
end

function L.Status()
  if nativeX then return T("native_position") end
  if holding then return T("paused_map") end
  if running and not paused and lastGoodAt and not motorRules() then
    if updates >= MIN_UPDATES and sigmaH() <= FIX_SIGMA then
      return T("precision", math.floor(sigmaH() + 0.5))
    end
    return T("refining")
  end
  if running and motorRules() then
    local st
    if ns.Motor and ns.Motor.IsRunning() then
      st = ns.Motor.Status()
    else
      local _, _, _, _, sig, fixed = L.Get()
      st = fixed and T("precision", math.floor(sig+0.5)) or T("searching")
    end
    if compass then
      local hint = ns.Brujula.Hint()
      if hint then st = st .. " · " .. hint
      elseif ns.Brujula.Working() then st = st .. " · " .. T("compass_tag") end
    end
    return st
  end
  return status
end

function L.Debug()
  local alive = 0
  for _, a in ipairs(active) do if not a.dead then alive = alive + 1 end end
  local line = T("debug_line",
    alive, #active, #pool, updates, rejects, P and sigmaH() or -1)
  if ns.Motor and ns.Motor.IsRunning() then line = line .. "\n" .. ns.Motor.Debug() end
  if compass then line = line .. "\n" .. ns.Brujula.Debug() end
  return line
end
