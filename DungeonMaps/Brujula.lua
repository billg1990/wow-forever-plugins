-- Dungeon Maps · Brújula
--
-- Dentro de las mazmorras el juego no da ni tu posición ni hacia dónde miras, pero el marcador de
-- navegación (el que señala lo que sigues) sí se dibuja: el juego lo pone en pantalla sobre su
-- objetivo, visto desde tu cámara; si el objetivo cae fuera, lo deja pegado al borde (arriba, abajo,
-- a un lado) o, si queda detrás, abajo. Si el objetivo es un punto de vuelo de posición conocida
-- (Data\Anchors.lua), dónde sale el marcador depende de dónde está la cámara y hacia dónde mira.
--
-- Anillo: se van siguiendo, uno tras otro sin parar, los puntos de vuelo de alrededor (uno por cada
-- parte de la vuelta, los más cercanos), y se lee dónde sale el marcador de cada uno, salga donde
-- salga. Cada medio segundo, las lecturas del último segundo y medio (una por punto, corridas lo que
-- has andado desde cada una) van a Ajuste.lua, que saca dónde está la cámara, hacia dónde mira, cuánto
-- se inclina y lo que gira; con el zoom, dónde estás tú (al motor: Motor.Fix, como mucho una vez por
-- segundo). Entre ajuste y ajuste, cada lectura que sale dentro de la pantalla da el rumbo al
-- momento desde la última cámara conocida.
-- Con el rumbo: con el botón derecho del ratón tu personaje mira a donde la cámara; con tu velocidad
-- (GetUnitSpeed) y las teclas de andar, el motor sabe el dibujo exacto de tu camino.
-- Solo se miran el marcador y las teclas que pulsas; el marcador sigue oculto.

local ADDON, ns = ...
local B = {}
ns.Brujula = B

local Call = ns.Call
local sqrt, atan2, cos, sin, tan, abs, min, max, pi = math.sqrt, math.atan2, math.cos, math.sin, math.tan,
  math.abs, math.min, math.max, math.pi
local rad, floor = math.rad, math.floor

local PIN = (Enum and Enum.SuperTrackingMapPinType and Enum.SuperTrackingMapPinType.TaxiNode) or 2
local TOP_PIN = (Enum and Enum.SuperTrackingType and Enum.SuperTrackingType.MapPin) or 6
local NEAR_MIN = 400        -- yd: más cerca, lo que no se sabe de la cámara tuerce demasiado la lectura
local FAR_MAX = 6000        -- yd: más lejos, el marcador casi no cambia con dónde estés
local SECTORS = 16          -- partes de la vuelta: en cada una, el punto más cercano
local RING_N = 20           -- puntos en el anillo (los que faltan, los más cercanos que queden)
local RING_MOVE = 150       -- yd: si el motor cree que te has movido más, se rehace el anillo
local RING_AGE = 10         -- s: ... y cada tanto, por si acaso
local SETTLE = 0.1          -- s tras cambiar de punto (en el juego el marcador tarda hasta 50 ms)
local STALE_MAX = 0.4       -- s: si el marcador sigue donde salió el anterior, se espera hasta esto
local STALE_PX = 0.5        -- px: ... "donde salió" es esto
local STALE_GAP = 20        -- px: más cerca que esto de donde saldría el anterior que del nuevo: aún no ha cambiado
local FRESH = 1.0           -- s: rumbo de la cámara que aún vale para el personaje
local WIN = 1.5             -- s de lecturas que se ajustan juntas
local WIN_HELD = 0.6        -- ... con un botón del ratón pulsado o girando con las teclas
local WIN_BLIND = 0.5       -- ... andando sin saber hacia dónde (lo andado no se puede corregir)
local MIN_READS = 8         -- lecturas para ajustar (de puntos distintos)
local SOLVE_EVERY = 0.5     -- s entre ajustes
local FIX_EVERY = 1         -- s entre posiciones al motor (los ajustes seguidos comparten lecturas)
local GLOBAL_AFTER = 4      -- s sin posición: se busca por todo el suelo
local JUMP = 30             -- yd: un ajuste tan lejos del anterior (y de lo que dicen) espera al siguiente
local JUMP_KEEP = 3         -- s: ... si el anterior es así de reciente
local SOL_KEEP = 10         -- s que vale la cámara del último ajuste para el rumbo de cada lectura
local INSET = 15            -- px del borde al centro del marcador pegado (se aprende)
local EDGE_PINS = 3         -- ... la distancia más corta que repiten tantos puntos distintos
local TURN_RATE = pi        -- rad/s de giro con el teclado
local FOLLOW = 0.8          -- s: al andar sin ratón la cámara vuelve detrás de ti
local STILL_RATE = rad(3)   -- rad/s: por debajo, la cámara está quieta
local RUN = 7               -- yd/s si el juego no da la velocidad (en combate es secreta)
local LOG_FIX, LOG_WIN = 1, 3   -- s entre líneas del registro (ajustes, lecturas)
local DIST_SIG = 0.25       -- lo que no se sabe de la distancia de la cámara (parte del zoom, más 1 yd)

local on = false
local cx, cy, cz             -- centro de la instancia (mundo) para cuando el motor aún no sabe
local list, byId = {}, {}    -- puntos de vuelo { id, x (norte), y (oeste), z } y por su número
local cur, curAt, curFrames  -- punto seguido, desde cuándo, fotogramas desde el cambio
local lastRd                 -- última lectura { x, y, id } (px desde el centro)
local prevA                  -- el punto seguido antes del actual
local yawRate = 0            -- rad/s a los que gira la cámara
local yaw, yawAt, pitch      -- rumbo de la cámara (rad, 0 = norte, antihorario) y su inclinación
local facing                 -- rumbo del personaje
local lastNow                -- último paso
local mode = "ring"          -- ring (el anillo) / share (otro addon mueve el marcador: se lee el suyo)
local ring, ringI, ringX, ringY, ringAt = {}, 0, nil, nil, 0
local win = {}               -- lecturas recientes, una por punto
local ODO = { n = 0, w = 0 } -- lo andado (yd al norte, al oeste) desde que empezó
local sol                    -- lo último ajustado: tu cabeza { X, Y, Z }, lo andado entonces, cuándo, lente
local held                   -- un ajuste lejos del anterior, esperando que el siguiente lo confirme
local job                    -- el ajuste en curso (va por trozos, un trozo por fotograma)
local nextSolve, nextFix, lastFixAt, fails = 0, 0, -1e9, 0
local nextLogFix, nextLogWin, nextLog = 0, 0, 0
local blocked = false        -- el juego no deja cambiar de objetivo: no se insiste
local pausedUntil = 0
local stats = { reads = 0, solves = 0, fails = 0, fixes = 0, ground = 0 }
local lastRun = RUN
local BACK_RATIO = 4.5 / 7   -- andar hacia atrás: 4,5 yd/s frente a 7 corriendo
local LOG_EVERY = 5          -- la línea "B;" del registro (estado): antes cada 0,5 s y llenaba un tercio
local inset, insetX = INSET, nil   -- arriba y abajo; a los lados (nil: el mismo)
-- distancias al borde vistas (al décimo de px) y qué puntos las dieron, por borde y pantalla
local edgeSeen = { key = nil, y = {}, x = {} }
-- puntos de vuelo que el juego suelta nada más seguirlos (veces, y los que ya no se intentan)
local strikes, bad = {}, {}
-- Lo que tarda el marcador en ir al punto nuevo (s): en cada cambio con la cámara quieta se mira en
-- qué fotograma se mueve. Se espera lo más lento de los últimos cambios; mientras no se sabe, SETTLE.
local LAT = { t = nil, samples = {}, open = false, x = 0, y = 0, at = 0 }
local LAT_KEEP, LAT_MIN = 12, 3
local pressed               -- botón que pulsaste sobre la interfaz (no sobre el mundo): no se cambia de punto

-- teclas de andar (solo se miran, no se tocan)
local keys = {}
local KEYMAP = {
  MoveForwardStart = { "fwd", true }, MoveForwardStop = { "fwd", false },
  MoveBackwardStart = { "back", true }, MoveBackwardStop = { "back", false },
  StrafeLeftStart = { "sl", true }, StrafeLeftStop = { "sl", false },
  StrafeRightStart = { "sr", true }, StrafeRightStop = { "sr", false },
  TurnLeftStart = { "tl", true }, TurnLeftStop = { "tl", false },
  TurnRightStart = { "tr", true }, TurnRightStop = { "tr", false },
  MoveAndSteerStart = { "steer", true }, MoveAndSteerStop = { "steer", false },
}
local hooked = false
local function hookKeys()
  if hooked or not hooksecurefunc then return end
  hooked = true
  for name, kv in pairs(KEYMAP) do
    if type(_G[name]) == "function" then
      pcall(hooksecurefunc, name, function()
        keys[kv[1]] = kv[2]
        if kv[2] and (kv[1] == "fwd" or kv[1] == "back") then keys.auto = false end
      end)
    end
  end
  if type(_G.ToggleAutoRun) == "function" then
    pcall(hooksecurefunc, "ToggleAutoRun", function() keys.auto = not keys.auto end)
  end
end

local function button(b) return Call(IsMouseButtonDown, b) and true or false end

local function wrap(a) return (a + pi) % (2 * pi) - pi end

-- dónde estás (mundo: X norte, Y oeste): lo que dice el motor, o el centro de la instancia
local function where()
  local Mo = ns.Motor
  if Mo and Mo._Estimate and not stats.alone then
    local x, y, z, spread = Mo._Estimate()
    if x then return -y, -x, z, spread end
  end
  return cx, cy, cz, nil
end

local function zoomNow() return tonumber(Call(GetCameraZoom)) or 0 end

-- la cámara está detrás de tu cabeza (X, Y, Zh), a la distancia del zoom, mirando con ese rumbo e
-- inclinación
local function camFrom(X, Y, Zh, yw, pt, zoom)
  zoom = zoom or zoomNow()
  if not yw or zoom <= 0 then return X, Y, Zh end
  pt = pt or 0.4
  local h = zoom * cos(pt)
  return X - h * cos(yw), Y - h * sin(yw), Zh + zoom * sin(pt)
end

-- una línea en el registro del motor (para estudiar luego qué pasó en el juego)
local function log(fmt, ...)
  local Mo = ns.Motor
  if not stats.alone and Mo and Mo.LogLine then Mo.LogLine(fmt:format(...)) end
end

local function fovNow()
  local fov = tonumber(Call(C_CVar and C_CVar.GetCVar, "cameraFov")) or 90
  if fov < 4 then fov = fov * 180 / pi end
  if fov < 30 or fov > 150 then fov = 90 end
  return fov
end

-- distancia focal de la cámara en puntos de pantalla. El campo de visión vertical del juego es 0,6
-- veces cameraFov (con 90, 27° hacia arriba y otros tantos hacia abajo), sea cual sea la forma de
-- la pantalla.
local function focal(W, H)
  return (H / 2) / tan(0.3 * rad(fovNow()))
end

local function navFrame()
  if not (C_Navigation and C_Navigation.GetFrame) then return nil end
  local ok, f = pcall(C_Navigation.GetFrame)
  if ok and type(f) == "table" then return f end
  return nil
end

-- dónde sale el marcador: x, y, ancho, alto (puntos de UIParent) y si el juego lo ha pegado al borde
local function screen()
  local nav = navFrame()
  if not nav then return nil end
  local shown = Call(nav.IsShown, nav)
  if shown == false then return nil end
  local x, y = Call(nav.GetCenter, nav)
  if type(x) ~= "number" or type(y) ~= "number" then return nil end
  local W, H = Call(GetScreenWidth), Call(GetScreenHeight)
  if type(W) ~= "number" or type(H) ~= "number" or W <= 0 or H <= 0 then return nil end
  local s1 = Call(nav.GetEffectiveScale, nav)
  local s2 = UIParent and Call(UIParent.GetEffectiveScale, UIParent)
  if type(s1) == "number" and type(s2) == "number" and s2 > 0 then x, y = x * s1 / s2, y * s1 / s2 end
  -- nil si el juego no lo dice (o llega secreto): entonces lo decide la posición (kindOf)
  local clamped = Call(C_Navigation.WasClampedToScreen)
  if clamped ~= nil then clamped = clamped and true or false end
  return x, y, W, H, clamped
end

-- lo que el juego pone por encima de todo lo seguido (el marcador enseña eso), o nil
local function topType()
  local f = C_SuperTrack.GetHighestPrioritySuperTrackingType
  if not f then return nil end
  return Call(f)
end

-- ¿la cámara está quieta? (sin ratón ni teclas de girar, y sin giro leído)
local function still()
  return not (button("RightButton") or button("LeftButton") or keys.tl or keys.tr) and abs(yawRate) < STILL_RATE
end

local function moving()
  local sp = tonumber(Call(GetUnitSpeed, "player"))
  if sp then return sp > 0.05 end
  return keys.fwd or keys.back or keys.sl or keys.sr or keys.auto or keys.steer or false
end

-- ¿el juego sigue nuestro punto, y es lo que enseña el marcador? (una misión puede ir por encima
-- aunque el punto de vuelo siga puesto; si sigues otra cosa, se cede un rato)
local function ours()
  local kind, id = Call(C_SuperTrack.GetSuperTrackedMapPin)
  if not (kind == PIN and cur and id == cur.id) then return false end
  local top = topType()
  return top == nil or top == TOP_PIN
end

-- Otro addon que también va cambiando de punto de vuelo con el marcador (DungeonJournal 3.x lo hace
-- mientras su mapa está a la vista; en el Templo Sumergido, 2026-12-07, nos lo quitó 45 de 63 s).
-- El juego solo tiene un marcador: si en FOREIGN_WIN s pasa a seguir FOREIGN_N puntos de vuelo
-- distintos que no hemos puesto nosotros, no nos peleamos. Modo "share": no se cambia nada y se leen
-- los puntos que pone el otro (cada uno es una lectura del anillo como las nuestras). Se vuelve a lo
-- nuestro cuando el otro lleva SHARE_HOLD s sin cambiar de punto.
local FOREIGN_N, FOREIGN_WIN, SHARE_HOLD = 2, 20, 8
local foreign = {}           -- { cuándo, punto } de los puntos de vuelo ajenos vistos
local shareUntil = 0
local SH = { id = nil, at = 0, read = true }

local function noteForeign(now, id)
  foreign[#foreign + 1] = { now, id }
  local keep, ids, n = {}, {}, 0
  for _, f in ipairs(foreign) do
    if now - f[1] <= FOREIGN_WIN then
      keep[#keep + 1] = f
      if not ids[f[2]] then ids[f[2]], n = true, n + 1 end
    end
  end
  foreign = keep
  return n >= FOREIGN_N, n
end

-- El juego ya no sigue nuestro punto de vuelo. Si sigue otra cosa (una misión, un punto tuyo...),
-- se te deja unos segundos. Si no sigue nada, lo ha soltado él: se pasa a otro sin esperar, y el
-- que suelta dos veces no se vuelve a intentar. Queda en el registro (BX) qué seguía el juego.
local function dropped(now)
  local T = C_SuperTrack
  local kind, id = Call(T.GetSuperTrackedMapPin)
  local quest = T.GetSuperTrackedQuestID and Call(T.GetSuperTrackedQuestID)
  local wp = T.IsSuperTrackingUserWaypoint and Call(T.IsSuperTrackingUserWaypoint)
  local top = topType()
  local mine = kind == PIN and cur and id == cur.id
  local other = (kind ~= nil and id ~= nil and not mine) or (quest and quest ~= 0) or wp and true or false
  local above = mine and top ~= nil and top ~= TOP_PIN
  log("BX;%s;%s;%s;%s;%s;%s", cur and cur.id or "-", tostring(kind), tostring(id), tostring(quest), tostring(wp), tostring(top))
  -- otro punto de vuelo, no el nuestro: ¿otro addon cambiándolo?
  if kind == PIN and id and not mine and (top == nil or top == TOP_PIN) then
    local sharing, n = noteForeign(now, id)
    if sharing then
      log("BJ;on;%d", n)
      shareUntil = now + SHARE_HOLD
      SH.id, SH.at, SH.read = id, now, false
      cur, mode = nil, "share"
      return
    end
  end
  if above then
    pausedUntil = now + 1     -- otra cosa manda por encima: se mira otra vez enseguida
  elseif other then
    pausedUntil = now + 3
  elseif cur then
    strikes[cur.id] = (strikes[cur.id] or 0) + 1
    if strikes[cur.id] >= 2 then bad[cur.id] = true; ringAt = -1e9 end
  end
  cur, mode = nil, "ring"
end

local function track(a, now)
  if blocked then return false end
  -- mientras tienes pulsado un botón de la interfaz (una misión, el mapa...), el clic es tuyo
  if pressed then
    if button(pressed) then return false end
    pressed = nil
  end
  -- si mientras tanto has elegido seguir otra cosa, no se te quita
  if cur and not ours() then
    dropped(now)
    if now < pausedUntil or mode ~= "ring" then return false end
  end
  local ox, oy = screen()
  LAT.open, LAT.x, LAT.y, LAT.at = ox ~= nil and cur ~= nil and still(), ox, oy, now
  if not pcall(C_SuperTrack.SetSuperTrackedMapPin, PIN, a.id) then
    blocked = true
    return false
  end
  prevA, cur, curAt, curFrames = cur, a, now, 0
  return true
end

-- los puntos de alrededor: en cada parte de la vuelta, el más cercano; luego, los más cercanos
local function buildRing(X, Y, now)
  ring, ringI, ringX, ringY, ringAt = {}, 0, X, Y, now
  if not X then return end
  for pass = 1, 2 do
    local lo, hi = NEAR_MIN, FAR_MAX
    if pass == 2 then lo, hi = 150, 1e9 end   -- (pocos a la distancia buena: los que haya)
    local cand = {}
    for _, a in ipairs(list) do
      if not bad[a.id] then
        local d = sqrt((a.x - X) ^ 2 + (a.y - Y) ^ 2)
        if d >= lo and d <= hi then
          local k = floor((atan2(a.y - Y, a.x - X) + pi) / (2 * pi) * SECTORS) % SECTORS
          cand[#cand + 1] = { a = a, d = d, k = k }
        end
      end
    end
    table.sort(cand, function(p, q) return p.d < q.d end)
    local sec, used = {}, {}
    ring = {}
    for _, c in ipairs(cand) do
      if not sec[c.k] then sec[c.k], used[c.a] = true, true; ring[#ring + 1] = c.a end
    end
    for _, c in ipairs(cand) do
      if #ring >= RING_N then break end
      if not used[c.a] then used[c.a] = true; ring[#ring + 1] = c.a end
    end
    if #ring >= MIN_READS then break end
  end
  -- en el orden en que se leen, cada uno lejos del anterior en la vuelta (a saltos de ~0,38 de
  -- vuelta, el ángulo áureo): unas pocas lecturas seguidas (con el ratón pulsado la ventana es corta)
  -- ya miran a todas partes
  local n = #ring
  if n > 2 then
    local b = {}
    for _, a in ipairs(ring) do b[a] = atan2(a.y - Y, a.x - X) end
    table.sort(ring, function(p, q) return b[p] < b[q] end)
    local function gcd(u, v) while v > 0 do u, v = v, u % v end return u end
    local step = max(1, floor(n * 0.382 + 0.5))
    while gcd(step, n) ~= 1 do step = step + 1 end
    local out = {}
    for i = 0, n - 1 do out[i + 1] = ring[(i * step) % n + 1] end
    ring = out
  end
end

local function nextAnchor(now)
  local n = #ring
  if n == 0 then return end
  for _ = 1, n do
    ringI = ringI % n + 1
    local a = ring[ringI]
    if a ~= cur or n == 1 then track(a, now) return end
  end
end

-- con el ratón y las teclas, hacia dónde mira el personaje
-- rumbo de la cámara ahora: la última lectura más lo que ha girado desde entonces
local function yawNow(now)
  if not yaw then return nil end
  return wrap(yaw + yawRate * max(-0.5, min(now - yawAt, 0.5)))
end

local function updateFacing(now, dt)
  local direct = Call(GetPlayerFacing)
  if type(direct) == "number" then facing = direct; return end
  local R, L = button("RightButton"), button("LeftButton")
  local fresh = yaw and now - yawAt < FRESH
  local yw = yawNow(now)
  if R then
    -- con el botón derecho el personaje gira con la cámara
    facing = fresh and yw or nil
    return
  end
  if facing then
    local turn = (keys.tl and 1 or 0) - (keys.tr and 1 or 0)
    facing = wrap(facing + turn * TURN_RATE * dt)
    -- andando sin ratón la cámara vuelve detrás del personaje
    local sp = tonumber(Call(GetUnitSpeed, "player")) or 0
    if not L and turn == 0 and sp > 0.1 and fresh then
      facing = wrap(facing + wrap(yw - facing) * min(1, dt / FOLLOW))
    end
  elseif fresh and not L then
    facing = yw
  end
end

-- la lente aprendida de ajustes buenos (por campo de visión y forma de la pantalla)
local function lensKey(W, H)
  return ("%.0f:%.2f"):format(fovNow(), W / H)
end
local function lensPrior(W, H)
  local L = ns.db and ns.db.lens and ns.db.lens[lensKey(W, H)]
  if not L then return { 1, 0.02 } end
  return { L.s, max(0.01, 0.02 / sqrt(1 + L.n / 2)) }
end
local function learnLens(r, W, H)
  if not ns.db or r.n < 7 or r.rms > 3 then return end
  ns.db.lens = ns.db.lens or {}
  local k = lensKey(W, H)
  local L = ns.db.lens[k] or { s = 1, n = 0 }
  L.n = min(L.n + 1, 40)
  L.s = L.s + (r.scale - L.s) / L.n
  ns.db.lens[k] = L
end

-- puntos del suelo de la mazmorra (cada 30 yd, por plantas) en coordenadas del mundo, para buscar
-- por todas partes (Ajuste.SolveGlobal); se rehacen al cambiar de mazmorra
local candSrc, cands
local function floorCands()
  local Mo = ns.Motor
  local P = Mo and Mo.FloorPoints and Mo.FloorPoints(30)
  if not P or #P == 0 then return nil end
  if P ~= candSrc then
    candSrc, cands = P, {}
    for k = 1, #P, 3 do
      cands[#cands + 1] = -P[k + 1]; cands[#cands + 1] = -P[k]; cands[#cands + 1] = P[k + 2]
    end
  end
  return cands
end

-- qué clase de lectura es: dentro, o pegada arriba, abajo (también detrás) o a un lado. El juego
-- dice si la ha pegado; el borde, el más cercano. De paso se aprende a cuánto del borde la deja.
-- El juego deja el centro del marcador pegado siempre a la misma distancia del borde; pero no todo
-- lo pegado está en el borde (al pasar de arriba al lado va entrando poco a poco), y aprender de
-- todas lo corre hacia dentro (en el Templo, 2026-12-08: de 15 a 20 px, con el borde de verdad a
-- 15,0 y 15,1). Vale la más corta que repiten EDGE_PINS puntos distintos, en cada borde.
local function learnEdge(side, d, id, W, H)
  local key = W .. "x" .. H
  if edgeSeen.key ~= key then edgeSeen.key, edgeSeen.y, edgeSeen.x, inset, insetX = key, {}, {}, INSET, nil end
  if not (d > 1 and d < 60) then return end
  local t = side and edgeSeen.x or edgeSeen.y
  local k = floor(d * 10 + 0.5)
  local ids = t[k]
  if not ids then ids = { n = 0 }; t[k] = ids end
  if not ids[id] then ids[id], ids.n = true, ids.n + 1 end
  if ids.n < EDGE_PINS then return end
  local best = k
  for k2, s in pairs(t) do if k2 < best and s.n >= EDGE_PINS then best = k2 end end
  if side then insetX = best / 10 else inset = best / 10 end
end

local function kindOf(xr, yr, W, H, clamped, id)
  local A = ns.Ajuste
  if clamped == nil then
    -- sin saberlo del juego: pegado si cae a poco más del margen de un borde
    local m = math.max(inset, insetX or inset) + 2
    clamped = W / 2 - abs(xr) <= m or H / 2 - abs(yr) <= m
    if not clamped then return A.FREE end
    local d, k = W / 2 - abs(xr), A.SIDE
    if H / 2 - yr < d then d, k = H / 2 - yr, A.TOP end
    if H / 2 + yr < d then k = A.LOW end
    return k   -- (no se aprende el margen de una lectura dudosa)
  end
  if not clamped then return A.FREE end
  local d, k = W / 2 - abs(xr), A.SIDE
  if H / 2 - yr < d then d, k = H / 2 - yr, A.TOP end
  if H / 2 + yr < d then d, k = H / 2 + yr, A.LOW end
  learnEdge(k == A.SIDE, d, id, W, H)
  return k
end

-- rumbo al momento: con la cámara del último ajuste (o, si no hay, la de donde cree el motor), lo
-- que gira para que esta lectura salga donde salió
local function quickYaw(a, now, xr, yr, W, H, kind)
  local A = ns.Ajuste
  local X, Y, Zh, f = nil, nil, nil, focal(W, H)
  if sol and now - sol.t < SOL_KEEP then
    X, Y, Zh = sol[1] + ODO.n - sol.n, sol[2] + ODO.w - sol.w, sol[3]
    f = f * sol.scale
  else
    local x, y, z = where()
    if not x then return end
    X, Y, Zh = x, y, (z or cz or 0) + A.HEAD
  end
  local o = { a.x, a.y, a.z, xr, yr, kind = kind }
  local yw, pt = yaw, pitch or 0.4
  local zoom = zoomNow()
  if kind ~= A.FREE then
    -- pegada a un borde: solo el rumbo (con la inclinación de antes), girando la cámara alrededor
    -- de tu cabeza hasta que la lectura sale donde salió
    if not (yw and A.Turn) then return end
    yw = A.Turn(o, f, { X, Y, Zh, yw, pt, 1, 0, zoom })
    if not yw then return end
  else
    for _ = 1, 2 do
      local CX, CY, CZ = camFrom(X, Y, Zh, yw, pt, zoom)
      yw, pt = A.Aim(o, f, CX, CY, CZ, pt)
      if yw ~= yw or pt ~= pt then return end
    end
  end
  -- lo que gira la cámara, de una lectura a la siguiente (mezclado con lo de antes: cada punto tiene
  -- su poco de error)
  if yaw and now - yawAt > 0.02 and now - yawAt < 0.5 then
    yawRate = yawRate + (wrap(yw - yaw) / (now - yawAt) - yawRate) * 0.5
  end
  yaw, yawAt, pitch = yw, now, max(-1.4, min(1.4, pt))
end

-- dónde debería salir el marcador del punto a con la cámara de ahora (la del último ajuste, con el
-- rumbo de ahora), o nil si no se sabe
local function predict(a, now, W, H)
  local A = ns.Ajuste
  if not (sol and yaw and now - sol.t < SOL_KEEP and A.Marker) then return nil end
  local yw = yawNow(now)
  local CX, CY, CZ = camFrom(sol[1] + ODO.n - sol.n, sol[2] + ODO.w - sol.w, sol[3], yw, pitch)
  return A.Marker({ CX, CY, CZ, yw, pitch or 0.4, sol.scale, 0 }, focal(W, H), a.x, a.y, a.z, 0)
end

local function record(a, now, xr, yr, W, H, clamped)
  local A = ns.Ajuste
  if not (A and A.Screen) then return end
  local k = kindOf(xr, yr, W, H, clamped, a.id)
  A.Screen(W, H, inset, fovNow(), insetX)
  for i = #win, 1, -1 do if win[i].id == a.id then table.remove(win, i) end end
  win[#win + 1] = { a.x, a.y, a.z, xr, yr, id = a.id, kind = k, t = now, n = ODO.n, w = ODO.w }
  stats.reads = stats.reads + 1
  lastRd = { x = xr, y = yr, id = a.id }
  quickYaw(a, now, xr, yr, W, H, k)
end

-- las lecturas que aún valen: más cortas con el ratón pulsado o andando sin saber hacia dónde
local function trimWindow(now)
  local span = WIN
  if button("RightButton") or button("LeftButton") or keys.tl or keys.tr then span = WIN_HELD end
  if not facing and moving() then span = min(span, WIN_BLIND) end
  local k = 1
  for i = 1, #win do
    if now - win[i].t <= span then win[k] = win[i]; k = k + 1 end
  end
  for i = #win, k, -1 do win[i] = nil end
end

-- con las lecturas del anillo: dónde está la cámara (el cálculo va por trozos: Ajuste cede cada poco,
-- ~1 ms, y se sigue en el fotograma siguiente; entero, en una mazmorra grande, sería un tirón)
local function solve(now)
  local A = ns.Ajuste
  if job or now < nextSolve or #win < MIN_READS or not (A and A.Solve) then return end
  nextSolve = now + SOLVE_EVERY
  local W, H = Call(GetScreenWidth), Call(GetScreenHeight)
  if type(W) ~= "number" or type(H) ~= "number" or W <= 0 or H <= 0 then return end
  A.Screen(W, H, inset, fovNow(), insetX)
  -- todas vistas desde donde estabas en la última: cada punto se corre lo que has andado desde la suya
  local last = win[#win]
  local t0, n0, w0 = last.t, last.n, last.w
  local obs, ny = {}, 0
  for k, o in ipairs(win) do
    obs[k] = { o[1] + n0 - o.n, o[2] + w0 - o.w, o[3], o[4], o[5], id = o.id, kind = o.kind,
      full = true, dt = o.t - t0 }
    if o.kind == A.FREE then ny = ny + 1 end
  end
  local zoom = zoomNow()
  local yaw0 = yaw and wrap(yaw + yawRate * max(-0.5, min(t0 - yawAt, 0.5)))
  local starts = {}
  if sol and now - sol.t < SOL_KEEP then
    local CX, CY, CZ = camFrom(sol[1] + n0 - sol.n, sol[2] + w0 - sol.w, sol[3], yaw0, pitch, zoom)
    starts[#starts + 1] = { CX, CY, CZ, yaw0, pitch, nil, yawRate }
  end
  local X, Y, Z = where()
  local Zh
  if X then
    Zh = (Z or cz or 0) + A.HEAD
    local CX, CY, CZ = camFrom(X, Y, Zh, yaw0, pitch, zoom)
    starts[#starts + 1] = { CX, CY, CZ, yaw0, pitch, nil, yawRate }
  end
  if cx then starts[#starts + 1] = { cx, cy, (cz or 0) + A.HEAD } end
  -- casi todas pegadas (sin su altura no se sabe en qué planta estás): la altura, de lo que se sabe
  -- la cámara gira alrededor de tu cabeza, a la distancia del zoom (o menos, si choca con algo)
  local prior = { dist = { zoom, DIST_SIG * zoom + 1 } }
  if ny < 3 and Zh then prior.z = { Zh, 25 } end
  local f, lens = focal(W, H), lensPrior(W, H)
  -- sin posición hace rato (o el ajuste no sale): por todo el suelo
  local C = (now - lastFixAt > GLOBAL_AFTER or fails >= 3) and ny >= 3 and floorCands()
  if now >= nextLogWin then
    nextLogWin = now + LOG_WIN
    local t = {}
    -- (cada lectura: punto, x, y, clase y cuándo, en s antes de la última)
    for _, o in ipairs(obs) do t[#t + 1] = ("%d,%.1f,%.1f,%d,%+.3f"):format(o.id, o[4], o[5], o.kind, o.dt) end
    log("BW;%.0f;%.0f;%.1f;%.1f;%.1f;%s", W, H, zoom, inset, insetX or inset, table.concat(t, ";"))
  end
  local co = coroutine.create(function()
    if C then
      local r, why, rr = A.SolveGlobal(obs, f, C, zoom, lens, prior, starts)
      if r or why ~= "solo x" then return r, why, rr end
    end
    return A.Solve(obs, f, starts, lens, prior)
  end)
  job = { co = co, W = W, H = H, zoom = zoom, t0 = t0, n0 = n0, w0 = w0, frames = 0, global = C and true or false }
  B.SolveJob()
end

-- El zoom es un máximo. Si una pared adelanta la cámara, la posición
-- nominal puede quedar bajo el suelo. Recorremos el rayo desde la cámara
-- hasta el zoom, en yardas de mundo. Solo acortamos ante un cruce único y
-- continuo. Dos pisos posibles, saltos y ángulos rasantes no son evidencia.
function B.GroundFix(r, zoom)
  local A, Mo = ns.Ajuste, ns.Motor
  local x, y, z = A.Player(r, zoom)
  if not (Mo and Mo.FloorAt and r.hx and zoom >= 5 and zoom <= 100
      and r.pitch > 0.30 and r.rms < 2.5 and r.sig < 16 and r.sigZ < 20)
      or Call(IsFalling) or Call(IsSwimming) then return x, y, z end
  local near = Mo.FloorAt(-y, -x, z, 2.5, 2.5)
  if near then return x, y, z end
  local prev, gap, hit
  for d = 0, math.ceil(zoom) do
    local X, Y, Z = A.Pivot(r.x, r.y, r.z, r.yaw, r.pitch, min(d, zoom))
    Z = Z - A.HEAD
    local h = Mo.FloorAt(-Y, -X, Z, 3, 3)
    if h and prev and abs(h-prev) <= 1.5 and gap > 0 and Z <= h then
      if hit then return x, y, z end
      hit = d - 1 + (min(d, zoom) - d + 1) * gap / (gap + h - Z)
    end
    prev, gap = h, h and Z - h
  end
  if not hit or hit < 1 or hit > zoom - 2 then return x, y, z end
  local X, Y, Z = A.Pivot(r.x, r.y, r.z, r.yaw, r.pitch, hit)
  local ground = Mo.FloorAt(-Y, -X, Z - A.HEAD, 1, 1)
  if not ground then return x, y, z end
  return X, Y, ground, hit
end

-- un trozo del ajuste; al acabar, el rumbo a la brújula y la posición al motor
function B.SolveJob()
  local j = job
  if not j then return end
  local A, Mo = ns.Ajuste, ns.Motor
  j.frames = j.frames + 1
  local ok, r, why, rr = coroutine.resume(j.co)
  if not ok then
    job = nil
    log("BF;-;error;%s", tostring(r))
    return
  end
  if coroutine.status(j.co) ~= "dead" then return end
  job = nil
  stats.solves = stats.solves + 1
  local now = GetTime()
  if not r then
    fails, stats.fails = fails + 1, stats.fails + 1
    if now >= nextLogFix then
      nextLogFix = now + LOG_FIX
      log("BF;-;%s;%s;%s", why or "?", rr and ("%d;%.1f;%.1f;%s"):format(rr.n, rr.rms, rr.sig,
        rr.rival and ("%.0f"):format(rr.rival) or "") or "", j.global and "g" or "")
    end
    return
  end
  fails = 0
  -- Evitar que una búsqueda larga o un cambio de zoom introduzcan un punto antiguo.
  if now - j.t0 > 2 or abs(zoomNow() - j.zoom) > 1 then return end
  local px, py, pz, reach = B.GroundFix(r, j.zoom)
  if reach then stats.ground = stats.ground + 1 end
  -- ¿lejos del anterior (corrido lo que has andado)? Un sitio malo que cuadra por casualidad no
  -- salta solo: hace falta que el siguiente diga lo mismo
  local function far(q)
    local dn, dw = px - (q[1] + j.n0 - q.n), py - (q[2] + j.w0 - q.w)
    return sqrt(dn * dn + dw * dw) > max(JUMP, 3 * r.sig + 5)
  end
  if held and j.t0 - held.t > JUMP_KEEP then held = nil end
  if sol and j.t0 - sol.t < JUMP_KEEP and far(sol) and not (held and not far(held)) then
    held = { px, py, pz + A.HEAD, n = j.n0, w = j.w0, t = j.t0 }
    if now >= nextLogFix then
      nextLogFix = now + LOG_FIX
      log("BF;-;salto;%d;%.1f;%.1f;;%s", r.n, r.rms, r.sig, j.global and "g" or "")
    end
    return
  end
  held = nil
  learnLens(r, j.W, j.H)
  -- Sin malla de suelo, exigir dos ventanas de cámara concordantes antes
  -- de centrar el plano o compartir la posición. Se compensa la marcha.
  local stable = false
  if stats.alone then
    local prev = stats.reference
    if prev and j.t0 - prev.t <= 2.5 and r.sig <= 15 and r.sigZ <= 24 and r.rms <= 3
        and (px-prev[1]-j.n0+prev.n)^2 + (py-prev[2]-j.w0+prev.w)^2 <= 100
        and abs(pz + A.HEAD - prev[3]) <= 8 then
      stable = j.t0 - prev.t >= 0.8 or (sol and sol.stable)
    else
      stats.reference = nil
    end
  end
  sol = { px, py, pz + A.HEAD, n = j.n0, w = j.w0, t = j.t0, scale = r.scale, sig = r.sig, stable = stable }
  if stats.alone and (not stats.reference or stable and j.t0-stats.reference.t >= 0.8) then
    if r.sig <= 15 and r.sigZ <= 24 and r.rms <= 3 then stats.reference = sol end
  end
  -- el rumbo del ajuste (y lo que gira), si no hay ya uno más nuevo de una lectura suelta
  if not yawAt or yawAt <= j.t0 then yaw, yawAt, pitch, yawRate = r.yaw, j.t0, r.pitch, r.rate or 0 end
  lastFixAt = now
  if now < nextFix then return end
  nextFix = now + FIX_EVERY
  -- y lo que has andado mientras tanto
  px, py = px + ODO.n - j.n0, py + ODO.w - j.w0
  -- (lo que la cámara se puede acercar si choca con algo ya va en el error del ajuste)
  local sig = r.sig
  stats.fixes = stats.fixes + 1
  log("BF;%d;%.1f;%.1f;%.1f;%.1f;%.1f;%.3f;%.2f;%d;%s;%.3f;%.3f;%.1f", r.n, r.rms, sig, -py, -px, pz, r.scale,
    r.rate or 0, j.frames, j.global and "g" or "", r.yaw, r.pitch, reach or r.dist or j.zoom)
  if not stats.alone and Mo and Mo.Fix then Mo.Fix(-py, -px, pz, sig, r.sigZ + 3) end
end

-- Modo compartido: el otro addon cambia el punto seguido; cada vez que el marcador ha tenido
-- tiempo de llegar al nuevo, se lee, igual que los nuestros.
local function shareStep(now)
  local kind, id = Call(C_SuperTrack.GetSuperTrackedMapPin)
  if kind ~= PIN then id = nil end
  if id ~= SH.id then
    SH.id, SH.at, SH.read = id, now, false
    if id then shareUntil = now + SHARE_HOLD end
  end
  if now >= shareUntil then
    log("BJ;off")
    cur, mode, foreign = nil, "ring", {}
    return
  end
  local a = id and byId[id]
  if not a or SH.read then return end
  local wait = LAT.t and LAT.t + 0.002 or SETTLE
  if now - SH.at < wait then return end
  SH.read = true
  local top = topType()
  if top ~= nil and top ~= TOP_PIN then return end
  local x, y, W, H, clamped = screen()
  if not x then return end
  record(a, now, x - W / 2, y - H / 2, W, H, clamped)
end

-- el anillo: leer el punto seguido en cuanto el marcador ha llegado, y pasar al siguiente
local function ringStep(now)
  if cur then curFrames = curFrames + 1 end
  if LAT.open and cur then
    local x, y = screen()
    if x and (abs(x - LAT.x) > 4 or abs(y - LAT.y) > 4) then
      LAT.open = false
      local S = LAT.samples
      S[#S + 1] = now - LAT.at
      if #S > LAT_KEEP then table.remove(S, 1) end
      if #S >= LAT_MIN then
        local worst = 0
        for _, v in ipairs(S) do worst = max(worst, v) end
        LAT.t = min(worst, SETTLE)
      end
    elseif now - LAT.at > 0.25 then
      LAT.open = false
    end
  end
  if cur and now - curAt > 0.3 and not ours() then
    -- sigues otra cosa (una misión...): se deja unos segundos y luego se vuelve; si el juego lo soltó, a otro
    dropped(now)
    if now < pausedUntil or mode ~= "ring" then return end
  end
  local X, Y = where()
  if #ring == 0 or now - ringAt > RING_AGE or (X and ringX and (X - ringX) ^ 2 + (Y - ringY) ^ 2 > RING_MOVE * RING_MOVE) then
    buildRing(X, Y, now)
  end
  if not cur then nextAnchor(now) return end
  local wait = LAT.t and LAT.t + 0.002 or SETTLE
  if now - curAt < wait or curFrames < 2 then return end
  if not ours() then
    -- el juego no sigue nada: lo ha soltado él; a otro sin esperar
    if Call(C_SuperTrack.GetSuperTrackedMapPin) == nil then
      dropped(now)
      if mode == "ring" and now >= pausedUntil then nextAnchor(now) end
    end
    return
  end
  if ns.Locator and ns.Locator.Probe then ns.Locator.Probe(now) end
  local x, y, W, H, clamped = screen()
  if x then
    local xr, yr = x - W / 2, y - H / 2
    -- ¿aún el marcador del anterior? (mismo sitio): se espera un poco
    if lastRd and lastRd.id ~= cur.id and abs(xr - lastRd.x) < STALE_PX and abs(yr - lastRd.y) < STALE_PX
      and now - curAt < STALE_MAX then
      return
    end
    -- ... o donde debería salir el anterior, y no el nuevo (la cámara gira: no se queda quieto)
    if prevA and prevA ~= cur and now - curAt < STALE_MAX then
      ns.Ajuste.Screen(W, H, inset, fovNow(), insetX)
      local px, py = predict(prevA, now, W, H)
      local qx, qy = predict(cur, now, W, H)
      if px and qx and sqrt((xr - px) ^ 2 + (yr - py) ^ 2) + STALE_GAP < sqrt((xr - qx) ^ 2 + (yr - qy) ^ 2) then
        return
      end
    end
    record(cur, now, xr, yr, W, H, clamped)
  end
  nextAnchor(now)
end

-- un paso (cada fotograma, desde el localizador cuando manda el motor propio)
function B.Step(now)
  if not on then return end
  -- sin pasos un rato (mandaban las distancias, o el mapa del juego): el seguimiento ya no es nuestro
  if lastNow and now - lastNow > 0.3 then
    B.Lost()
  end
  local dt = lastNow and min(now - lastNow, 0.5) or 0
  lastNow = now
  if stats.alone then B.Odometer(Call(GetUnitSpeed,"player"),dt) end
  local w, h, zoom = Call(GetScreenWidth), Call(GetScreenHeight), zoomNow()
  if stats.width and (stats.width ~= w or stats.height ~= h or abs(zoom - stats.zoom) > 0.5 or stats.fov ~= fovNow()) then
    job, win, held, lastRd, stats.reference = nil, {}, nil, nil, nil
  end
  stats.width, stats.height, stats.zoom, stats.fov = w, h, zoom, fovNow()
  if job then B.SolveJob() end
  if now >= nextLog then
    nextLog = now + LOG_EVERY
    log("B;%s;%s;%s;%s;%d", mode, yaw and ("%.3f"):format(yaw) or "-", facing and ("%.3f"):format(facing) or "-",
      cur and cur.id or "-", #win)
  end
  trimWindow(now)
  if mode == "share" then
    shareStep(now)
  elseif now >= pausedUntil then
    ringStep(now)
  end
  solve(now)
  updateFacing(now, dt)
end

-- cuánto te has movido (yd del motor: x este, y sur), o nil si no se sabe hacia dónde
function B.Odometer(speed, dt)
  if not on or not dt or dt <= 0 then return nil end
  if speed == 0 or (speed and speed <= 0.1) then return 0, 0 end
  local R, L = button("RightButton"), button("LeftButton")
  local fwd = keys.fwd or keys.auto or keys.steer or (R and L)
  local sl, sr = keys.sl or (R and keys.tl), keys.sr or (R and keys.tr)
  local fx = (fwd and 1 or 0) - (keys.back and 1 or 0)
  local sx = (sl and 1 or 0) - (sr and 1 or 0)
  -- la velocidad de correr se aprende solo andando hacia delante (hacia atrás se va más despacio)
  if speed and speed > 0.1 and fx > 0 then lastRun = speed end
  if not speed then
    -- en combate la velocidad es secreta: la de correr aprendida (hacia atrás, la de retroceder)
    if fx == 0 and sx == 0 then return nil end
    speed = fx < 0 and lastRun * BACK_RATIO or lastRun
  end
  if not facing then return nil end
  if (not yawAt or GetTime() - yawAt > 3) and not Call(GetPlayerFacing) then return nil end
  local rel = (fx == 0 and sx == 0) and 0 or atan2(sx, fx)
  local d = facing + rel
  local l = speed * dt
  local dx, dy = -sin(d) * l, -cos(d) * l
  ODO.n, ODO.w = ODO.n - dy, ODO.w - dx   -- (lo andado, para corregir las lecturas y los ajustes)
  return dx, dy
end

function B.Facing() if on then return facing end end
function B.Yaw() if on and yaw then return yawNow(GetTime()), GetTime() - yawAt end end

-- (el marcador no existe hasta que se sigue algo: basta con que el juego tenga las funciones)
function B.Usable()
  return not blocked and C_SuperTrack and C_SuperTrack.SetSuperTrackedMapPin and C_Navigation
    and C_Navigation.GetFrame and ns.Anchors and #ns.Anchors >= 4 and true or false
end

-- ¿da rumbo ahora mismo? (para el estado del mapa)
function B.Shared() return on and mode == "share" end

function B.Hint()
  if not on then return end
  if blocked or GetTime() < pausedUntil then return ns.T("paused_other") end
  if mode == "share" then return ns.T("compass_shared") end
  if stats.reads >= 15 and fails >= 3 and GetTime()-lastFixAt > 4 then return ns.T("compass_turn") end
end

function B.Working() return on and yaw ~= nil and GetTime() - yawAt < 3 end

function B.Position()
  if not on or not stats.alone or not sol then return end
  local age = GetTime() - sol.t
  if age > 2 then return end
  local speed = Call(GetUnitSpeed, "player") or (moving() and lastRun or 0)
  local errorYd = max(3,sol.sig) + age * speed
  return -(sol[2]+ODO.w-sol.w), -(sol[1]+ODO.n-sol.n), sol[3]-ns.Ajuste.HEAD,
    Call(GetPlayerFacing) or facing, errorYd, sol.stable and errorYd <= 18 and age <= 1.5, speed
end

function B.Start(wx, wy, wz, alone)
  hookKeys()
  cx, cy, cz = wx or 0, wy or 0, wz or 0
  list, byId = {}, {}
  for _, n in ipairs(ns.Anchors or {}) do
    list[#list + 1] = { id = n[1], x = n[2], y = n[3], z = n[4] }
    byId[n[1]] = list[#list]
  end
  foreign, shareUntil, SH.id, SH.read = {}, 0, nil, true
  on = true
  cur, yaw, yawAt, pitch, facing, lastNow, lastRd, prevA = nil, nil, nil, nil, nil, nil, nil, nil
  yawRate, mode, pausedUntil = 0, "ring", 0
  ring, ringI, ringX, ringY, ringAt = {}, 0, nil, nil, 0
  win, sol, job, held = {}, nil, nil, nil
  ODO.n, ODO.w = 0, 0
  nextSolve, nextFix, lastFixAt, fails = 0, 0, -1e9, 0
  nextLogFix, nextLogWin, nextLog = 0, 0, 0
  stats = { reads = 0, solves = 0, fails = 0, fixes = 0, ground = 0, alone = alone }
  strikes, bad = {}, {}
  LAT.t, LAT.samples, LAT.open = nil, {}, false
  edgeSeen.key = nil
end

function B.Stop() on = false; cur = nil; job = nil end

-- el localizador dejó el seguimiento (mapa del juego a la vista): hay que volver a apuntar
function B.Lost()
  stats.reference = nil
  cur, prevA, job, lastRd, held, sol, win = nil, nil, nil, nil, nil, nil, {}
  yaw, yawAt, pitch, facing, yawRate, lastNow = nil, nil, nil, nil, 0, nil
  LAT.open = false
  if mode ~= "share" then mode = "ring" end
end

function B.Debug()
  if not on then return "brújula: parada" end
  return ("brújula: %s, rumbo %s, cámara %s, %d lecturas, %d ajustes (%d sin posición), %d posiciones, %d en el anillo, %d cruces de suelo%s"):format(mode,
    facing and ("%.0f°"):format(math.deg(facing) % 360) or "-",
    yaw and ("%.0f° hace %.1f s"):format(math.deg(yaw) % 360, GetTime() - yawAt) or "-",
    stats.reads, stats.solves, stats.fails, stats.fixes, #ring, stats.ground, blocked and " (bloqueada)" or "")
end

-- si el juego no deja cambiar de objetivo (acción bloqueada), no se vuelve a intentar
local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "ADDON_ACTION_BLOCKED")
pcall(ev.RegisterEvent, ev, "ADDON_ACTION_FORBIDDEN")
pcall(ev.RegisterEvent, ev, "GLOBAL_MOUSE_DOWN")
ev:SetScript("OnEvent", function(_, event, who, what)
  if event == "GLOBAL_MOUSE_DOWN" then
    -- ¿sobre la interfaz? (sobre el mundo es mover la cámara: ahí se sigue)
    local over
    if GetMouseFoci then
      local ok, foci = pcall(GetMouseFoci)
      over = ok and ns.Plain(foci) and type(foci) == "table" and ns.Plain(foci[1]) or nil
    elseif GetMouseFocus then
      local ok, f = pcall(GetMouseFocus)
      over = ok and f or nil
    end
    pressed = (over ~= nil and over ~= WorldFrame) and who or nil
    return
  end
  if who == ADDON and type(what) == "string" and what:find("SuperTrack") then blocked = true end
end)

-- odómetro del motor: la brújula si sabe; si no, el ping del minimapa (siempre se le pregunta,
-- para que no se le acumule el camino)
if ns.Motor and ns.Motor.SetOdometer then
  local ping = ns.Odometro and ns.Odometro.Step
  ns.Motor.SetOdometer(function(speed, dt)
    local pdx, pdy
    if ping then pdx, pdy = ping(speed, dt) end
    local dx, dy = B.Odometer(speed, dt)
    if dx then return dx, dy end
    if on and pdx and pdy then ODO.n, ODO.w = ODO.n - pdy, ODO.w - pdx end
    return pdx, pdy
  end)
end
