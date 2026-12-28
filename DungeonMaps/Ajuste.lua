-- Dungeon Maps · ajuste de cámara
--
-- La brújula (Brujula.lua) va siguiendo los puntos de vuelo de alrededor, uno tras otro sin parar,
-- y apunta dónde sale el marcador de navegación de cada uno (dentro de la pantalla, pegado a un
-- borde o, si queda detrás, abajo). Cada marcador es su punto de vuelo visto desde la cámara: con
-- cinco o más sale dónde está la cámara (tres coordenadas), hacia dónde mira, cuánto se inclina, lo
-- que gira mientras tanto y lo que no se sabe de la lente, buscando lo que mejor explica todos los
-- marcadores (mínimos cuadrados, Levenberg-Marquardt).
--
-- Coordenadas del mundo como el juego: X norte, Y oeste, Z arriba. Rumbo 0 = norte, antihorario.
-- Inclinación positiva = la cámara mira hacia abajo (como en la brújula). En pantalla, px desde el
-- centro: x a la derecha, y arriba.

local _, ns = ...
local A = {}
ns.Ajuste = A

local sqrt, sin, cos, atan2, abs, max, min, pi = math.sqrt, math.sin, math.cos, math.atan2, math.abs, math.max,
  math.min, math.pi

A.MIN_N = 5           -- lecturas que hacen falta (6 incógnitas, 2 números por lectura)
A.RMS_MAX = 6         -- px: si lo que queda sin explicar es más, la cámara se movió o algo leyó mal
A.SIG_MAX = 45        -- yd: más incierto que esto no sirve (el motor lo pesa con su error)
local lensC, lensS = 1, 0.05   -- la lente que se cree (escala de la focal) y lo que no se sabe de ella
local priorZ, priorP           -- { valor, error } de la altura de la cámara y de su inclinación, si se saben
local distC, distS             -- { valor, error } de la distancia de la cámara a tu cabeza (modo órbita)
local PX_SIG = 1.5    -- px: lo que se da por error de cada lectura como mínimo (la lente, el redondeo)
local CLEAN = 3       -- px: con más error medio que esto se busca una lectura mala que quitar
-- incógnitas: X, Y, Z, rumbo, inclinación, escala de la lente, giro (rad/s) y, en el modo órbita,
-- la distancia de la cámara. En ese modo X, Y, Z no son la cámara sino el punto sobre el que gira
-- (tu cabeza): el juego la gira a tu alrededor (con el ratón, al estar ausente...), no sobre sí misma.
-- La distancia la dice el zoom, pero la cámara se acerca si choca con una pared o el techo: es una
-- incógnita más, con el zoom como lo que se cree; cuando la cámara gira, las lecturas la dicen.
local NP = 7
local STEP = { 0.5, 0.5, 0.5, 1e-4, 1e-4, 1e-4, 1e-4, 0.05 }
local RATE_SIG = 1.5  -- rad/s: lo que se cree del giro de la cámara sin lecturas que lo digan

local function wrap(a) return (a + pi) % (2 * pi) - pi end

-- Dentro de una corrutina (la brújula calcula así, un trozo por fotograma) se cede cuando el trozo
-- ya lleva A.SLICE ms; fuera (las pruebas) no hace nada. Al volver, lo que se cree de la lente y de la
-- cámara es el de este cálculo.
local coRunning, coYield = coroutine.running, coroutine.yield
local clock = debugprofilestop or function() return os.clock() * 1000 end
local sliceAt = 0
A.SLICE = 3
local breathe
local aimGrid

---------------------------------------------------------------------------
-- El marcador fuera de la pantalla
---------------------------------------------------------------------------
-- El juego no esconde el marcador cuando su punto no se ve: lo deja en el borde, y dónde lo deja
-- también dice hacia dónde está el punto. Lo que hace (tal como lo describe el modelo de
-- DungeonNav 2.1.0; aquí escrito de nuevo, por comprobar en cada pantalla con el registro):
--   · por encima o por debajo de la pantalla: al borde, por la línea que va del centro al punto;
--   · más allá del campo de visión por un lado (el ángulo horizontal pasa de "front"): se pega a
--     ese lado y va bajando cuanto más atrás queda el punto;
--   · detrás (a partir de "back"): en el borde de abajo, y su x va del lado (en "back") al centro
--     (justo detrás) en proporción al ángulo. Con 90 de campo y 16:9 son unos 18 px por grado.
-- Los ángulos se miden en el marco de la cámara inclinada.
local MK = { front = math.rad(10), back = math.rad(160), pull = math.rad(20), blend = math.rad(5) }
local scr          -- { hw, hh, m, front, back, blendAt } de la pantalla en uso (A.Screen)

-- W, H: pantalla (puntos de UIParent); m: a cuánto de los bordes de arriba y abajo deja el juego el
-- centro del marcador (la mitad de su tamaño; 15 en la pantalla del usuario); fov: cameraFov en
-- grados; mx: lo mismo en los lados, si se ha medido aparte (si no, m)
function A.Screen(W, H, m, fov, mx)
  m = m or 15
  local spread = 0.3 * math.rad(fov or 90) * W / H
  local back = MK.back - spread
  scr = { hw = W / 2 - (mx or m), hh = H / 2 - m, m = m, front = spread - MK.front, back = back,
    blendAt = back - MK.blend }
  return scr
end

-- qué clase de lectura es, por dónde salió (px desde el centro)
A.FREE, A.TOP, A.LOW, A.SIDE = 1, 2, 3, 4
function A.Kind(x, y)
  local e = 0.75
  if abs(x) >= scr.hw - e then return A.SIDE end
  if y >= scr.hh - e then return A.TOP end
  if y <= -scr.hh + e then return A.LOW end
  return A.FREE
end
-- lo que pesa cada coordenada de cada clase. Todas igual: con las lecturas reales (Templo de
-- Atal'Hakkar, 2026-12-08) pesar menos las pegadas a un borde dejaba pasar ajustes que no cuadran
-- (hasta 39 yd fuera); pesándolas igual esos se ven y se descartan (lo peor, 11 yd)
local KW = { { 1, 1 }, { 1, 1 }, { 1, 1 }, { 1, 1 } }

-- dónde deja el juego el marcador del punto (ax, ay, az) visto desde la cámara p, dt s después
-- (con el giro p[7]); px desde el centro, x a la derecha, y arriba
local function marker(p, f, ax, ay, az, dt)
  local yw = p[4] + (p[7] or 0) * (dt or 0)
  local cy, sy, cp, sp = cos(yw), sin(yw), cos(p[5]), sin(p[5])
  -- (modo órbita: la cámara, a la distancia p[8] detrás de tu cabeza, mirándola)
  local d = p[8] or 0
  local dn, dw, du = ax - (p[1] - d * cp * cy), ay - (p[2] - d * cp * sy), az - (p[3] + d * sp)
  local right = dn * sy - dw * cy
  local level = dn * cy + dw * sy
  local ahead = level * cp - du * sp
  local fs = f * p[6]
  local depth = ahead < 0 and -ahead or ahead
  if depth < 1e-6 then depth = 1e-6 end
  local x, y = fs * right / depth, fs * (level * sp + du * cp) / depth
  local hw, hh, m = scr.hw, scr.hh, scr.m
  -- por encima o por debajo: al borde, acercando la x al centro en la proporción de la altura medida
  -- desde el borde de la pantalla (hh + m), no desde donde queda el centro del marcador (hh). Con
  -- las lecturas reales (Templo de Atal'Hakkar, 2026-12-08: 345 ventanas con la cámara girando y 19
  -- quieta) es lo que mejor cuadra: rms 0,49 -> 0,44 px girando, 0,06 -> 0,02 px quieta, y la
  -- posición deja de correrse hacia donde mira la cámara (2,4 -> 0,7 yd).
  if y > hh then x, y = x * (hh + m) / (y + m), hh elseif y < -hh then x, y = x * (hh + m) / (m - y), -hh end
  if x > hw then x = hw elseif x < -hw then x = -hw end
  local s = right < 0 and -1 or 1
  local th = atan2(abs(right), ahead)   -- (abs: con -0,0 atan2 daría -pi)
  if th > scr.front then
    local ex = s * hw
    if th < scr.back then
      -- a un lado: hacia el borde, a la altura a la que saldría girado hacia el centro lo que
      -- pasa del campo de visión, y bajando hasta abajo a medida que se va quedando atrás
      local b = th - scr.front
      local l2 = cos(b) * level + s * sin(b) * right
      local a2 = l2 * cp - du * sp
      if a2 < 0 then a2 = -a2 end
      local t, low = hh - m, -hh + m
      if a2 > 1e-6 then
        local seen = fs * (l2 * sp + du * cp) / a2 + m
        if seen < t then t = seen end
      end
      if t < low then t = low end
      local fr = b / (scr.back - scr.front)
      if fr > 1 then fr = 1 end
      t = t - (t - low) * fr
      local pull = b / MK.pull
      if pull > 1 then pull = 1 end
      x, y = x + (ex - x) * pull, y + (t - m - y) * pull
    else
      x, y = ex, -hh
    end
  end
  if th > scr.blendAt then
    -- detrás: abajo, del lado al centro según el ángulo
    local tx = s * hw * (1 - (th - scr.blendAt) / (pi - scr.blendAt))
    local pull = th < scr.back and (th - scr.blendAt) / MK.blend or 1
    x, y = x + (tx - x) * pull, y + (-hh - y) * pull * pull
  end
  return x, y
end
function A.Marker(p, f, ax, ay, az, dt) return marker(p, f, ax, ay, az, dt) end

-- dónde sale en pantalla el punto (ax, ay, az) desde la cámara p (o nil si queda detrás)
local function project(p, f, ax, ay, az)
  local dn, dw, du = ax - p[1], ay - p[2], az - p[3]
  local cy, sy, cp, sp = cos(p[4]), sin(p[4]), cos(p[5]), sin(p[5])
  local right = dn * sy - dw * cy
  local fh = dn * cy + dw * sy
  local zc = fh * cp - du * sp
  if zc < 1 then return nil end
  local yc = fh * sp + du * cp
  local k = f * p[6] / zc
  return right * k, yc * k
end

-- residuos (px) de las lecturas en uso (las pegadas arriba o abajo: o[5] = nil y o.edge), y los de lo
-- que ya se sabe (la lente; la altura y la inclinación si se dan). Devuelve cuántos hay y cuántos
-- son de lecturas.
local function residuals(p, f, obs, use, out)
  local m = 0
  for i = 1, #obs do
    local o = obs[i]
    if use[i] and o.full then
      -- lectura completa (la brújula de anillo): dónde salió, también pegada a un borde o detrás
      local x, y = marker(p, f, o[1], o[2], o[3], o.dt)
      local w = KW[o.kind or 1]
      m = m + 1; out[m] = (x - o[4]) * w[1]
      m = m + 1; out[m] = (y - o[5]) * w[2]
    elseif use[i] then
      local x, y = project(p, f, o[1], o[2], o[3])
      if not x then x, y = 1e4, 1e4 end
      m = m + 1
      if o[5] then
        out[m] = x - o[4]
        m = m + 1; out[m] = y - o[5]
      else
        -- pegada al borde (o.edge: su altura, px desde el centro): el juego la lleva allí por la
        -- línea del centro al punto; si el punto cae dentro de la pantalla, no estaría pegada
        local e = o.edge
        local out_ = y * e > 0 and abs(y) >= abs(e)
        out[m] = (out_ and x * e / y or x) - o[4]
        m = m + 1; out[m] = out_ and 0 or (y - e)
      end
    end
  end
  local mo = m
  m = m + 1
  out[m] = (p[6] - lensC) / lensS * PX_SIG
  m = m + 1
  out[m] = (p[7] or 0) / RATE_SIG * PX_SIG
  if priorZ then m = m + 1; out[m] = (p[3] - priorZ[1]) / priorZ[2] * PX_SIG end
  if priorP then m = m + 1; out[m] = (p[5] - priorP[1]) / priorP[2] * PX_SIG end
  if NP == 8 and p[8] then m = m + 1; out[m] = (p[8] - distC) / distS * PX_SIG end
  for k = m + 1, #out do out[k] = nil end
  return m, mo
end

breathe = function()
  if not coRunning() or clock() - sliceAt < A.SLICE then return end
  local a, b, c, d = lensC, lensS, priorZ, priorP
  coYield()
  sliceAt = clock()
  lensC, lensS, priorZ, priorP = a, b, c, d
end

local function sumsq(r, m)
  local s = 0
  for k = 1, m do s = s + r[k] * r[k] end
  return s
end

-- resuelve a x = b (n x n) por eliminación con pivote; nil si es singular
local function solve(a, b, n)
  local M = {}
  for i = 1, n do
    M[i] = {}
    for j = 1, n do M[i][j] = a[i][j] end
    M[i][n + 1] = b[i]
  end
  for c = 1, n do
    local piv, pv = c, abs(M[c][c])
    for r = c + 1, n do if abs(M[r][c]) > pv then piv, pv = r, abs(M[r][c]) end end
    if pv < 1e-15 then return nil end
    M[c], M[piv] = M[piv], M[c]
    for r = c + 1, n do
      local k = M[r][c] / M[c][c]
      if k ~= 0 then for j = c, n + 1 do M[r][j] = M[r][j] - k * M[c][j] end end
    end
  end
  local x = {}
  for i = n, 1, -1 do
    local s = M[i][n + 1]
    for j = i + 1, n do s = s - M[i][j] * x[j] end
    x[i] = s / M[i][i]
  end
  return x
end

-- JᵀJ y Jᵀr con derivadas numéricas
local function normal(p, f, obs, use, r, m)
  local J = {}
  local r2 = {}
  for j = 1, NP do
    local keep = p[j]
    p[j] = keep + STEP[j]
    residuals(p, f, obs, use, r2)
    p[j] = keep
    local col = {}
    for k = 1, m do col[k] = (r2[k] - r[k]) / STEP[j] end
    J[j] = col
  end
  local JtJ, Jtr = {}, {}
  for a = 1, NP do
    JtJ[a] = {}
    local s = 0
    for k = 1, m do s = s + J[a][k] * r[k] end
    Jtr[a] = s
    for b = 1, NP do
      local t = 0
      for k = 1, m do t = t + J[a][k] * J[b][k] end
      JtJ[a][b] = t
    end
  end
  return JtJ, Jtr
end

-- Levenberg-Marquardt desde p (se modifica): devuelve el coste final
local function fit(p, f, obs, use)
  local r, rt = {}, {}
  local m, mo = residuals(p, f, obs, use, r)
  local c = sumsq(r, m)
  local lambda = 1e-3
  for it = 1, 60 do
    if it % 2 == 0 then breathe() end   -- (con muchas lecturas, unas pocas vueltas ya son 1-2 ms)
    local JtJ, Jtr = normal(p, f, obs, use, r, m)
    local better = false
    for _ = 1, 12 do
      local Aa = {}
      for a = 1, NP do
        Aa[a] = {}
        for b = 1, NP do Aa[a][b] = JtJ[a][b] end
        Aa[a][a] = JtJ[a][a] * (1 + lambda) + 1e-9
      end
      local nb = {}
      for a = 1, NP do nb[a] = -Jtr[a] end
      local d = solve(Aa, nb, NP)
      if not d then break end
      local q = {}
      for a = 1, NP do q[a] = p[a] + d[a] end
      q[4], q[5] = wrap(q[4]), max(-1.4, min(1.4, q[5]))
      if q[8] and q[8] < 0 then q[8] = 0 end
      local mt = residuals(q, f, obs, use, rt)
      local ct = sumsq(rt, mt)
      if ct < c then
        local gain = c - ct
        for a = 1, NP do p[a] = q[a] end
        r, rt = rt, r
        c = ct
        lambda = max(lambda / 4, 1e-9)
        better = gain > 1e-7 * (c + 1)
        break
      end
      lambda = lambda * 6
    end
    if not better then break end
  end
  return c, r, m, mo
end

-- (para la brújula) dónde saldría un punto desde la cámara p = { X, Y, Z, rumbo, inclinación, escala }
function A.Project(p, f, ax, ay, az) return project(p, f, ax, ay, az) end

-- rumbo e inclinación que explican la lectura más lejana desde la posición (X, Y, Z)
local function aimFrom(obs, f, X, Y, Z)
  local best, bd
  for _, o in ipairs(obs) do
    local d = sqrt((o[1] - X) ^ 2 + (o[2] - Y) ^ 2)
    if not bd or d > bd then best, bd = o, d end
  end
  local b = atan2(best[2] - Y, best[1] - X)
  local e = atan2(best[3] - Z, bd)
  local pitch = best[5] and atan2(best[5], f) - e or (priorP and priorP[1] or 0.6)
  local x = best[4]
  if not best[5] and best.edge then
    -- pegada: el punto está más allá en la misma línea, a la altura que da la inclinación
    local yp = f * math.tan(pitch + e)
    if yp * best.edge > 0 and abs(yp) > abs(best.edge) then x = x * yp / best.edge end
  end
  return wrap(b + atan2(x, f * cos(pitch))), pitch
end

-- rumbo e inclinación de la cámara en (X, Y, Z) que mejor explican lecturas de todas partes: se
-- prueban 24 rumbos y 6 inclinaciones (cada lectura cuenta como mucho GRID_CAP px); los dos mejores
-- que difieran en más de 30°
local GRID_CAP = 120
local gridOut = {}
local allIn = setmetatable({}, { __index = function() return true end })
aimGrid = function(obs, f, X, Y, Z)
  local best = {}
  local p = { X, Y, Z, 0, 0, lensC, 0, NP == 8 and distC or nil }
  local cap2 = GRID_CAP * GRID_CAP
  for i = 0, 23 do
    if i % 6 == 5 then breathe() end
    p[4] = -pi + i * pi / 12
    for _, pt in ipairs({ -0.1, 0.15, 0.4, 0.65, 0.9, 1.15 }) do
      p[5] = pt
      if p[8] then p[1], p[2], p[3] = A.Pivot(X, Y, Z, p[4], pt, p[8]) end
      local _, mo = residuals(p, f, obs, allIn, gridOut)
      local c = 0
      for k = 1, mo do
        local r2 = gridOut[k] * gridOut[k]
        c = c + (r2 < cap2 and r2 or cap2)
      end
      best[#best + 1] = { p[4], p[5], c = c }
    end
  end
  table.sort(best, function(a, b) return a.c < b.c end)
  local out = { best[1] }
  for k = 2, #best do
    if abs(wrap(best[k][1] - best[1][1])) > math.rad(30) then out[2] = best[k] break end
  end
  return out
end

-- de la cámara (X, Y, Z) mirando con ese rumbo e inclinación al punto a la distancia d delante
function A.Pivot(X, Y, Z, yaw, pitch, d)
  local cp = cos(pitch)
  return X + d * cp * cos(yaw), Y + d * cp * sin(yaw), Z - d * sin(pitch)
end

-- obs: { { X, Y, Z del ancla, x, y en px desde el centro (y = nil y edge = su altura: pegada al borde) }, ... };
-- f: focal en px (lo que se cree); starts: { { X, Y, Z [, rumbo, inclinación] }, ... } sitios de donde
-- partir; lens: { escala, error } de la lente aprendida (si no, 1 ± 5 %); prior: { z = { v, err },
-- pitch = { v, err } } lo que se sabe de la cámara (hace falta si casi todas solo dan la x).
-- Devuelve { x, y, z (cámara), yaw, pitch, scale, rms (px), sig (yd), n, used = { índices } }
-- o nil y el porqué.
function A.Solve(obs, f, starts, lens, prior)
  lensC, lensS = lens and lens[1] or 1, lens and lens[2] or 0.05
  priorZ, priorP = prior and prior.z, prior and prior.pitch
  if not obs or #obs < A.MIN_N then return nil, "pocas" end
  local full = obs[1].full and scr ~= nil
  -- modo órbita (prior.dist = { zoom, error }): la cámara gira alrededor de tu cabeza
  local orbit = full and prior and prior.dist
  NP = orbit and 8 or 7
  if orbit then distC, distS = max(0, orbit[1]), max(0.1, orbit[2]) end
  local bestP, bestC
  local tried = {}   -- dónde acabó el ajuste desde cada sitio de partida
  local use = {}
  for i = 1, #obs do use[i] = true end
  for _, s in ipairs(starts or {}) do
    local tries = {}
    local yaw0, pitch0
    if not full then yaw0, pitch0 = aimFrom(obs, f, s[1], s[2], s[3]) end
    if full then
      -- lecturas de todas partes (también pegadas o detrás): el rumbo y la inclinación, de una
      -- rejilla; y el que se da, si se da
      if s[4] then tries[1] = { s[1], s[2], s[3], s[4], s[5] or 0.4, lensC, s[7] or 0 } end
      for _, g in ipairs(aimGrid(obs, f, s[1], s[2], s[3])) do
        tries[#tries + 1] = { s[1], s[2], s[3], g[1], g[2], lensC, 0 }
      end
      -- (los sitios de partida son de la cámara: en el modo órbita, a tu cabeza)
      if orbit then
        for _, q in ipairs(tries) do
          q[8] = distC
          q[1], q[2], q[3] = A.Pivot(q[1], q[2], q[3], q[4], q[5], distC)
        end
      end
    else
      tries[1] = { s[1], s[2], s[3], yaw0, pitch0, lensC, 0 }
      if s[4] then tries[2] = { s[1], s[2], s[3], s[4], s[5] or pitch0, lensC, 0 } end
    end
    for _, p in ipairs(tries) do
      local c = fit(p, f, obs, use)
      breathe()
      tried[#tried + 1] = p
      if not bestC or c < bestC then bestP, bestC = p, c end
    end
  end
  if not bestP then return nil, "sin inicio" end
  local p = bestP
  local fits = {}
  for _, q in ipairs(tried) do if q ~= bestP then fits[#fits + 1] = q end end
  -- si no cuadra todo, fuera la lectura sin la que mejor cuadra lo demás (una cada vez, mientras
  -- queden bastantes y quitarla arregle de verdad)
  local n = #obs
  local c, r, m, mo = fit(p, f, obs, use)
  local function rmsOf(cost, k) return sqrt(cost / max(k, 1)) end
  while n > A.MIN_N and rmsOf(c, mo) > CLEAN do
    local bi, bp, bc, bmo
    for i = 1, #obs do
      if use[i] then
        use[i] = false
        local q = {}
        for k = 1, NP do q[k] = p[k] end
        local ci, _, _, moi = fit(q, f, obs, use)
        breathe()
        use[i] = true
        if not bc or ci < bc then bi, bp, bc, bmo = i, q, ci, moi end
      end
    end
    if not bi or rmsOf(bc, bmo) > 0.6 * rmsOf(c, mo) then break end
    use[bi] = false
    n = n - 1
    p = bp
    c, r, m, mo = fit(p, f, obs, use)
  end
  local resid = 0
  for k = 1, mo do resid = resid + r[k] * r[k] end
  local rms = sqrt(resid / max(mo, 1))
  if n < A.MIN_N then return nil, "pocas" end
  -- lo incierto de la posición: el error de las lecturas por (JᵀJ)⁻¹
  local JtJ = normal(p, f, obs, use, r, m)
  local dof = max(mo - NP + (m - mo), 1)
  local s2 = max(resid / dof, PX_SIG * PX_SIG)
  local e1 = solve(JtJ, { 1, 0, 0, 0, 0, 0, 0, 0 }, NP)
  local e2 = solve(JtJ, { 0, 1, 0, 0, 0, 0, 0, 0 }, NP)
  local e3 = solve(JtJ, { 0, 0, 1, 0, 0, 0, 0, 0 }, NP)
  if not (e1 and e2 and e3) then return nil, "singular" end
  local sig = sqrt(max(s2 * (e1[1] + e2[2]), 0))
  local sigZ = sqrt(max(s2 * e3[3], 0))
  local used = {}
  for i = 1, #obs do if use[i] then used[#used + 1] = i end end
  local res = { x = p[1], y = p[2], z = p[3], yaw = p[4], pitch = p[5], scale = p[6], rate = p[7], rms = rms, sig = sig,
    sigZ = sigZ, n = n, used = used }
  if orbit then
    -- x, y, z: la cámara (en la última lectura); hx, hy, hz: tu cabeza; dist: a cuánto estaba
    local d = p[8]
    res.hx, res.hy, res.hz, res.dist = p[1], p[2], p[3], d
    res.x, res.y, res.z = A.Pivot(p[1], p[2], p[3], p[4], p[5], -d)
  end
  if rms > A.RMS_MAX then return nil, "rms", res end
  if sig > A.SIG_MAX or sig ~= sig then return nil, "sigma", res end
  -- tiene que explicar casi todas las lecturas, de puntos de vuelo distintos
  if n < A.KEEP * #obs then return nil, "quitadas", res end
  local ids, nid = {}, 0
  for _, i in ipairs(used) do
    local o = obs[i]
    local k = o.id or (o[1] .. ":" .. o[2])
    if not ids[k] then ids[k], nid = true, nid + 1 end
  end
  if nid < A.MIN_N then return nil, "repetidas", res end
  -- otro sitio lejano que explica las mismas lecturas casi igual de bien: no se sabe cuál es
  for _, q in ipairs(fits) do
    if (q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2 > A.RIVAL_D * A.RIVAL_D then
      local _, rqv, _, moq = fit(q, f, obs, use)
      breathe()
      local sq = 0
      for k = 1, moq do sq = sq + rqv[k] * rqv[k] end
      local d2 = (q[1] - p[1]) ^ 2 + (q[2] - p[2]) ^ 2
      if d2 > A.RIVAL_D * A.RIVAL_D and sqrt(sq / max(moq, 1)) <= rms * A.RIVAL_K + A.RIVAL_PX then
        res.rival = sqrt(d2)
        return nil, "dudosa", res
      end
    end
  end
  return res
end

---------------------------------------------------------------------------
-- Búsqueda por todo el suelo
---------------------------------------------------------------------------
-- Si el motor está perdido, partir de lo que cree no sirve: el ajuste baja al hoyo más cercano y
-- da un sitio malo. Aquí se prueba cada punto del suelo de la mazmorra (cada ~30 yd, por plantas):
-- con tus pies allí, la lectura más lejana dice hacia dónde mira la cámara (y cuánto se inclina,
-- si salió dentro de la pantalla; si no, se prueban varias inclinaciones), y se mira cuánto se
-- parecen las demás lecturas a lo que se vería desde allí. Los mejores sitios, separados entre sí,
-- son los puntos de partida del ajuste; y si dos sitios lejanos cuadran casi igual, no hay
-- posición (A.Solve: "dudosa").
A.KEEP = 0.75       -- parte de las lecturas que tiene que explicar
A.CHUNK = 20        -- sitios del suelo entre mirar si toca ceder
A.RIVAL_D = 30      -- yd: un sitio de partida que acaba más lejos que esto es otro sitio
A.RIVAL_K = 1.5     -- ... y si cuadra hasta esto por el error del bueno (más RIVAL_PX), dudosa
A.RIVAL_PX = 1.0
local SCAN_CAP = 80        -- px: una lectura que no cuadra no cuenta más que esto
local SCAN_KEEP = 6        -- sitios que se afinan
local SCAN_APART = 40      -- yd entre ellos
local SCAN_PITCH = { 0.05, 0.2, 0.35, 0.5, 0.65, 0.8, 0.95, 1.1 }

-- rumbo de la cámara en (CX, CY, CZ) con esa inclinación para que la lectura o salga donde salió
local function yawFrom(o, f, CX, CY, CZ, pitch)
  local dn, dw, du = o[1] - CX, o[2] - CY, o[3] - CZ
  local dh = sqrt(dn * dn + dw * dw)
  local b = atan2(dw, dn)
  local cp, sp = cos(pitch), sin(pitch)
  local x = o[4]
  local u = 0
  for _ = 1, (o[5] or not o.edge) and 1 or 3 do
    local a, bb = f * dh, -x * cp * dh
    local R = sqrt(a * a + bb * bb)
    local s = -x * du * sp / R
    u = math.asin(max(-1, min(1, s))) - atan2(bb, a)
    if o[5] or not o.edge then break end
    -- pegada al borde: la x de verdad está más allá, por la línea del centro al punto
    local fh = dh * cos(u)
    local zc = fh * cp - du * sp
    if zc <= 1 then break end
    local yt = f * (fh * sp + du * cp) / zc
    local e = o.edge
    if yt * e > 0 and abs(yt) > abs(e) then x = o[4] * yt / e else x = o[4] end
  end
  return wrap(b + u)
end

-- inclinación para que la lectura o (dentro de la pantalla) salga a su altura
local function pitchFrom(o, f, CX, CY, CZ, yaw)
  local dn, dw, du = o[1] - CX, o[2] - CY, o[3] - CZ
  local fh = dn * cos(yaw) + dw * sin(yaw)
  return atan2(o[5], f) - atan2(du, fh)
end

-- rumbo e inclinación de la cámara en (CX, CY, CZ) con los que una lectura dentro de la pantalla
-- sale donde salió (f ya con la escala de la lente)
function A.Aim(o, f, CX, CY, CZ, pitch)
  local yaw = yawFrom(o, f, CX, CY, CZ, pitch or 0.4)
  pitch = pitchFrom(o, f, CX, CY, CZ, yaw)
  return yawFrom(o, f, CX, CY, CZ, pitch), pitch
end

-- Rumbo con el que una lectura de cualquier clase (también pegada a un borde o detrás) sale donde
-- salió, con la cámara p de lo demás (p[4] es de donde se parte, y se cambia): unas vueltas de Newton
-- sobre lo que se aparta (lo que dice cada clase: la x arriba y abajo, la y en los lados). nil si
-- esa lectura apenas dice nada del rumbo o no cuadra. Con la cámara mirando abajo (el horizonte por
-- encima de la pantalla) ninguna sale dentro, y sin esto el rumbo solo llegaría con cada ajuste.
A.TURN_MIN = 25        -- (px/rad)²: menos que esto, la lectura casi no cambia con el rumbo
A.TURN_PX = 5          -- px: lo que puede quedar sin explicar
function A.Turn(o, f, p)
  local w = KW[o.kind or 1]
  local function err(yw)
    p[4] = yw
    local x, y = marker(p, f, o[1], o[2], o[3], 0)
    return (x - o[4]) * w[1], (y - o[5]) * w[2]
  end
  local y0 = p[4]
  local yw = y0
  for _ = 1, 8 do
    local ex, ey = err(yw)
    local ex2, ey2 = err(yw + 1e-3)
    local gx, gy = (ex2 - ex) * 1e3, (ey2 - ey) * 1e3
    local g2 = gx * gx + gy * gy
    if g2 < A.TURN_MIN then p[4] = y0 return nil end
    local step = max(-0.3, min(0.3, -(gx * ex + gy * ey) / g2))
    yw = wrap(yw + step)
    if abs(step) < 1e-4 then break end
  end
  local ex, ey = err(yw)
  p[4] = yw
  if ex * ex + ey * ey > A.TURN_PX * A.TURN_PX then p[4] = y0 return nil end
  return yw
end

-- cuánto se parecen las lecturas a lo que se vería desde la cámara p (con tope por lectura)
local scratch, allUse = {}, setmetatable({}, { __index = function() return true end })
local function scanCost(p, f, obs)
  local _, mo = residuals(p, f, obs, allUse, scratch)
  local c, cap2 = 0, SCAN_CAP * SCAN_CAP
  for k = 1, mo do
    local r2 = scratch[k] * scratch[k]
    c = c + (r2 < cap2 and r2 or cap2)
  end
  return c
end

-- cands: { X1, Y1, Z1, X2, ... } pies en el suelo (mundo). Devuelve sitios de partida de la cámara.
function A.Scan(obs, f, cands, zoom, lens, prior)
  zoom = zoom or 0
  lensC, lensS = lens and lens[1] or 1, lens and lens[2] or 0.05
  priorZ, priorP = nil, nil
  -- la lectura más lejana (la que menos cambia con dónde estés) da el rumbo; la más lejana de las
  -- que salen dentro de la pantalla, la inclinación
  local cx, cy, n = 0, 0, #cands / 3
  for k = 0, n - 1 do cx, cy = cx + cands[3 * k + 1], cy + cands[3 * k + 2] end
  cx, cy = cx / max(n, 1), cy / max(n, 1)
  local far, farY, df, dy
  for _, o in ipairs(obs) do
    local d = (o[1] - cx) ^ 2 + (o[2] - cy) ^ 2
    if not df or d > df then far, df = o, d end
    if o[5] and (not dy or d > dy) then farY, dy = o, d end
  end
  if not far then return {} end
  local pitches = SCAN_PITCH
  if not farY and prior and prior.pitch then
    local p0, e = prior.pitch[1], min(prior.pitch[2], 0.3)
    pitches = { p0 - e, p0 - e / 2, p0, p0 + e / 2, p0 + e }
  elseif farY then
    pitches = { 0.4 }   -- (se saca de la lectura)
  end
  local best = {}
  local p = { 0, 0, 0, 0, 0, lensC, 0 }
  for k = 0, n - 1 do
    if k % A.CHUNK == A.CHUNK - 1 then breathe() end
    local X, Y, Z = cands[3 * k + 1], cands[3 * k + 2], cands[3 * k + 3] + A.HEAD
    for _, p0 in ipairs(pitches) do
      local yaw, pitch = 0, p0
      local CX, CY, CZ = X, Y, Z
      for _ = 1, 3 do
        yaw = yawFrom(far, f, CX, CY, CZ, pitch)
        if farY then pitch = pitchFrom(farY, f, CX, CY, CZ, yaw) end
        local h = zoom * cos(pitch)
        CX, CY, CZ = X - h * cos(yaw), Y - h * sin(yaw), Z + zoom * sin(pitch)
      end
      p[1], p[2], p[3], p[4], p[5] = CX, CY, CZ, yaw, max(-1.4, min(1.4, pitch))
      local c = scanCost(p, f, obs)
      best[#best + 1] = { c = c, CX, CY, CZ, p[4], p[5] }
    end
  end
  table.sort(best, function(a, b) return a.c < b.c end)
  local out = {}
  for _, s in ipairs(best) do
    local ok = true
    for _, o in ipairs(out) do
      if (o[1] - s[1]) ^ 2 + (o[2] - s[2]) ^ 2 < SCAN_APART * SCAN_APART then ok = false break end
    end
    if ok then
      out[#out + 1] = { s[1], s[2], s[3], s[4], s[5] }
      if #out >= SCAN_KEEP then break end
    end
  end
  return out
end

-- A.Solve partiendo de los mejores sitios del suelo (y de starts, si se dan)
function A.SolveGlobal(obs, f, cands, zoom, lens, prior, starts)
  if not obs or #obs < A.MIN_N then return nil, "pocas" end
  -- casi todas pegadas arriba (solo x): sin la altura de los marcadores no se sabe en qué planta
  -- estás, y cambiar de planta corre la posición decenas de yardas con lecturas igual de buenas
  -- (en la prueba, 2-4 veces el error que dice). Ahí no se busca por todo el suelo.
  local ny, free = 0, {}
  for _, o in ipairs(obs) do
    if o[5] and (not o.full or o.kind == A.FREE) then ny = ny + 1; free[#free + 1] = o end
  end
  if ny < 3 then return nil, "solo x" end
  local s = {}
  -- (la búsqueda por el suelo, con las que salen dentro de la pantalla; el ajuste, con todas)
  for _, q in ipairs(A.Scan(obs[1].full and free or obs, f, cands or {}, zoom, lens, prior)) do s[#s + 1] = q end
  for _, q in ipairs(starts or {}) do s[#s + 1] = q end
  return A.Solve(obs, f, s, lens, prior)
end

A.HEAD = 1.8   -- yd de los pies al punto que mira la cámara

-- de la cámara a tus pies: estás delante de ella, a la distancia del zoom, y por debajo
function A.Player(r, zoom)
  if r.hx then return r.hx, r.hy, r.hz - A.HEAD end
  zoom = zoom or 0
  local h = zoom * cos(r.pitch)
  return r.x + h * cos(r.yaw), r.y + h * sin(r.yaw), r.z - zoom * sin(r.pitch) - A.HEAD
end
