-- Dungeon Maps · Motor de posición propio
--
-- Dentro de las mazmorras el juego ya no da distancias (C_Navigation.GetDistance no devuelve
-- nada en la build 71309) ni rumbo. Este motor no se salta nada: calcula la posición por su
-- cuenta con lo que el juego sí enseña a cualquiera, sobre el suelo real de cada instancia
-- (Data\Motor.lua, sacado de las texturas y mallas de la build):
--   · si andas o estás quieto, y a qué velocidad,
--   · el nombre de la subzona en la que estás,
--   · las barras de nombre de los enemigos: quién es (su número de criatura) y si está a menos
--     de 28 yd o más lejos, y también quién NO sale y debería salir si estuvieras en un sitio.
--   · fuera de combate, a qué franja de yardas está cada enemigo: si queda al alcance de objetos
--     de uso de 5, 8, 10... 45 yd (C_Item.IsItemInRange), como medir distancias a sitios conocidos.
-- Es un filtro de partículas: cientos de hipótesis de dónde estás que caminan contigo por el
-- suelo, chocan con las paredes y pierden peso cuando lo que ves no cuadra con ellas.

local _, ns = ...
local floor, sqrt, cos, sin, atan2, exp, abs, min, max, log, pi =
  math.floor, math.sqrt, math.cos, math.sin, math.atan2, math.exp, math.abs, math.min, math.max, math.log, math.pi
local random, byte, match = math.random, string.byte, string.match
local Call = ns.Call
local T = ns.T

local M = {}
ns.Motor = M

-- Ajustes (los de la simulación con la que se validó: mediana 6-7 yd en Sima Ígnea y Minas)
local N = 400              -- hipótesis
local DT = 0.1             -- s por paso
local OBS_EVERY = 0.5      -- s entre lecturas de las barras de nombre
local RANGE = 45           -- yd a las que salen las barras de nombre (se lee de nameplateMaxDistance)
local NEAR = 28            -- yd de CheckInteractDistance(unidad, 4)
local STEP_Z = 2.5         -- desnivel máximo entre casillas vecinas al andar
local FALL_Z = 40          -- al caer se puede bajar todo esto
local SPEED = 7            -- yd/s si el juego no dice la velocidad (en combate es secreta)
local TURN = 0.35          -- giro aleatorio de cada hipótesis (rad / raíz de s)
local W_WALL = 0.05        -- peso que queda al chocar con una pared
local W_AREA = 0.05        -- ... al estar en otra subzona
local W_OBS = 0.05         -- ... si un enemigo que ves no puede estar a esa distancia
local NEG_BASE = 0.35      -- ... por cada enemigo vivo que deberías ver y no ves
local NEG_MAX = 4
local NEG_MARGIN = 5
local ALIVE_SHARE = 0.5    -- con el motor así de seguro se mira qué parte de los enemigos sigue en pie
local ALIVE_RATE = 0.1     -- ... y se va ajustando a ese paso
local ALIVE_MIN = 0.2
local NOT_FRESH_ALIVE = 0.6 -- sin entrar por la puerta (un /reload dentro) no se sabe cuántos quedan
local LOST = 1e-6         -- media de peso por debajo de la cual el motor se da por perdido
-- ... pero si iba seguro (dispersión menor que esto), lo que ves y no cuadra se deja pasar un rato:
-- en La Masacre (2026-12-06) iba clavado por el pasillo, asomaron 4 élites que ahí no cuadraban y
-- se dio por perdido de golpe: repartió las hipótesis por toda la mazmorra y saltó 270 yd
local LOST_SURE = 40
local LOST_PATIENCE = 12   -- s seguidos sin que nada cuadre para darse por perdido igualmente
local lostT = 0
local INJECT_TRIES = 10   -- intentos por hipótesis nueva
local INJECT = 0.05        -- parte de hipótesis nuevas alrededor de lo que ves
-- ... y si el odómetro (la brújula) dice cómo te mueves: ninguna. En una mazmorra llena de enemigos
-- iguales (la Cumbre de Roca Negra: élites 54-55) hay sitios parecidos por todas partes, y las
-- hipótesis traídas allí ganan en cuanto las barras no cuadran un momento en el sitio bueno: el
-- mapa salta 100-300 yd. Con la brújula, la recuperación llega por sus pares (y si nada cuadra, se
-- empieza de nuevo). En la simulación: de 642 saltos de más de 40 yd a 171, y mejores medianas.
local ODO_INJECT = 0
local TUNE = {}            -- (para las pruebas)
M._Tune = TUNE
local TRAIL_W = 0.9        -- en marcha y sin nada a la vista: fuera de tu rastro pesa menos
local CLUSTER2 = 12 * 12   -- radio del grupo más denso (yd²)
local CANDIDATES = 40
local FIX_SHARE = 0.5      -- parte del peso en el grupo más denso para dar la posición por buena
local FIX_RIVAL = 0.15     -- ... si el segundo sitio más probable (a más de 30 yd) no pasa de esto
local FIX_STABLE = 3       -- ... y lleva estos segundos sin saltar más de 20 yd
local RIVAL2 = 30 * 30
local JUMP2 = 20 * 20
-- Saltar lejos: un sitio lejano tiene que ganar JUMP_HOLD s seguidos; mientras, se sigue en el de
-- cerca (a NEAR_KEEP yd de lo último enseñado) si aún pesa al menos NEAR_SHARE del ganador. En la
-- Sima Ígnea (2026-12-07), con un solo enemigo a la vista, saltaba 150 yd y se quedaba allí.
-- (en una tabla: el archivo ya roza el límite de 200 variables locales de Lua)
local HOLD = { far2 = 40 * 40, time = 6, keep = 25, share = 0.25, lostR = 30,
  reach = 60, reachShare = 0.5, reachAfter = 5,
  lostAt = -1e9 }   -- y el estado: desde cuándo gana un sitio lejano (since, x, y) y la última pérdida
local TRAIL_SPREAD = 12
local BUCKET = 48          -- yd por cubo de la rejilla de enemigos
local NPC_BUCKET = 64      -- yd por cubo del índice de cada tipo (lo visto: hasta RANGE + paseo)
local SMOOTH = 0.35        -- s: suavizado de lo que se dibuja
local SMOOTH_DIR = 0.6     -- s: suavizado de la dirección de la marcha
local SNAP2 = 30 * 30
local CHUNK = 16           -- casillas por trozo de fila (para buscar el suelo sin recorrer la fila)

-- dígitos en base 91: del 35 al 126 sin la barra (92)
local V = {}
do
  local k = 0
  for c = 35, 126 do
    if c ~= 92 then V[c] = k; k = k + 1 end
  end
end
local B = 91

---------------------------------------------------------------------------
-- Datos de la instancia (se descodifican al entrar y se sueltan al salir)
---------------------------------------------------------------------------
local map            -- { cell, zq, rows, RX, RN, RZ, RA, RS, RO, cum, total }
local mobs           -- { X, Y, Z, D, NPC, alive, byNpc, buckets }
local areaName = {}  -- área -> nombre de la subzona en el idioma del cliente (o false)
local knownName = {} -- nombre de subzona -> true si es de esta instancia
local mapID

local function decodeFloor(D)
  local m = { cell = D.cell or 2, zq = D.zq or 1, rows = {}, RX = {}, RN = {}, RZ = {}, RA = {}, RS = {}, RO = {}, cum = {} }
  local RX, RN, RZ, RA, RS, RO, cum = m.RX, m.RN, m.RZ, m.RA, m.RS, m.RO, m.cum
  local areas, ix0, iy0, z0 = D.areas, D.ix, D.iy, D.z
  local r, total = 0, 0
  for _, ch in ipairs(D.floor) do
    local i, len = 1, #ch
    while i <= len do
      local a1, a2, a3 = byte(ch, i, i + 2)
      local iy = iy0 + V[a1] * B + V[a2]
      local nr = V[a3]
      i = i + 3
      local row = m.rows[iy]
      if not row then row = {}; m.rows[iy] = row end   -- trozo de CHUNK casillas -> tiras que lo pisan
      for _ = 1, nr do
        local b1, b2, b3, b4, b5, b6 = byte(ch, i, i + 5)
        local n = V[b6]
        r = r + 1
        RX[r] = ix0 + V[b1] * B + V[b2]
        RZ[r] = z0 + V[b3] * B + V[b4]
        RA[r] = areas[V[b5] + 1] or 0
        RN[r] = n
        RS[r] = ch
        RO[r] = i + 6
        total = total + n
        cum[r] = total
        for c = floor(RX[r] / CHUNK), floor((RX[r] + n - 1) / CHUNK) do
          local t = row[c]
          if not t then t = {}; row[c] = t end
          t[#t + 1] = r
        end
        i = i + 6 + n
      end
    end
  end
  m.runs, m.total = r, total
  m.RY = {}
  for iy, row in pairs(m.rows) do
    for _, t in pairs(row) do
      for k = 1, #t do m.RY[t[k]] = iy end
    end
  end
  return m
end

local function decodeMobs(D)
  local s = D.mobs or ""
  local X, Y, Z, SD, NPC, alive, byNpc, buckets = {}, {}, {}, {}, {}, {}, {}, {}
  local spots = {}
  local n = 0
  for i = 1, #s - 9, 10 do
    local d1, d2, d3, d4, d5, d6, d7, d8, d9, d10 = byte(s, i, i + 9)
    n = n + 1
    local npc = (V[d1] * B + V[d2]) * B + V[d3]
    NPC[n] = npc
    X[n] = D.mx + (V[d4] * B + V[d5]) / 2
    Y[n] = D.my + (V[d6] * B + V[d7]) / 2
    Z[n] = D.mz + (V[d8] * B + V[d9]) / 2
    SD[n] = V[d10]
    local l = byNpc[npc]
    if not l then l = {}; byNpc[npc] = l end
    l[#l + 1] = n
    -- un mismo sitio con varias criaturas posibles (cMaNGOS elige una al aparecer): un grupo
    local spot = s:sub(i + 3, i + 8)
    local g = spots[spot]
    if g then g[#g + 1] = n else spots[spot] = { n } end
  end
  -- en la rejilla de lo que no se ve va un enemigo por sitio: el primero del grupo, que lleva la
  -- lista; cada uno del grupo empieza con 1/k de vida (entre todos, un enemigo)
  local members, group, init = {}, {}, {}
  local PATH, patrolLeads = {}, {}
  for j, p in pairs(D.patrols or {}) do PATH[j] = p end
  for _, g in pairs(spots) do
    local lead = g[1]
    for _, j in ipairs(g) do
      init[j] = 1 / #g
      alive[j] = init[j]
      if #g > 1 then group[j] = g end
    end
    if #g > 1 then members[lead] = g end
    local path
    for _, j in ipairs(g) do path = path or PATH[j] end
    if path then
      -- los que patrullan van aparte, con su ruta: se miran siempre
      PATH[lead] = path
      patrolLeads[#patrolLeads + 1] = lead
    else
      local key = (floor(X[lead] / BUCKET) + 2048) * 4096 + floor(Y[lead] / BUCKET) + 2048
      local b = buckets[key]
      if not b then b = {}; buckets[key] = b end
      b[#b + 1] = lead
    end
  end
  -- por tipo: en cubos de NPC_BUCKET (los que pasean mucho, aparte: se miran siempre)
  local npcCells = {}
  for npc, list in pairs(byNpc) do
    local cells, wide = {}, {}
    for _, j in ipairs(list) do
      if SD[j] > NPC_BUCKET - RANGE - 3 or PATH[j] then
        wide[#wide + 1] = j
      else
        local key = (floor(X[j] / NPC_BUCKET) + 2048) * 4096 + floor(Y[j] / NPC_BUCKET) + 2048
        local c = cells[key]
        if not c then c = {}; cells[key] = c end
        c[#c + 1] = j
      end
    end
    npcCells[npc] = { cells = cells, wide = wide }
  end
  -- nivel y élite de cada sitio (lo único que el juego deja ver de un enemigo sin nombre)
  local kind = {}
  local ks = D.kinds or ""
  for i = 1, #ks - 6, 7 do
    local d1, d2, d3, d4, d5, d6, d7 = byte(ks, i, i + 6)
    kind[(V[d1] * B + V[d2]) * B + V[d3]] = { V[d4], V[d5], V[d6], V[d7] }
  end
  local LO, HI, EL, MA = {}, {}, {}, {}
  for j = 1, n do
    local k = kind[NPC[j]]
    if k then LO[j], HI[j], EL[j], MA[j] = k[1], k[2], k[3], k[4] end
  end
  return { X = X, Y = Y, Z = Z, D = SD, NPC = NPC, alive = alive, init = init, group = group, members = members,
    byNpc = byNpc, buckets = buckets, npcCells = npcCells, n = n, LO = LO, HI = HI, EL = EL, MA = MA,
    PATH = PATH, patrolLeads = patrolLeads }
end

-- nombres de subzona de la instancia (Data\Zones.lua) en el idioma del cliente
local function buildNames(id, D)
  areaName, knownName = {}, {}
  local Z = ns.Zones and ns.Zones[id]
  local loc = (GetLocale and GetLocale()) or "enUS"
  if loc == "enGB" then loc = "enUS" end
  for _, a in ipairs(D.areas or {}) do
    local n = Z and Z.names and Z.names[a]
    local name = n and ((n[2] and n[2][loc]) or (loc == "esMX" and n[2] and n[2].esES) or (loc == "enUS" and n[1]))
    if name and name ~= "" then
      areaName[a] = name
      knownName[name] = true
    else
      areaName[a] = false
    end
  end
end

-- Suelo bajo (x, y) más cercano a la altura z, de z - abajo a z + arriba. Devuelve altura, área.
local function floorAt(x, y, z, up, down)
  local m = map
  local c = m.cell
  local row = m.rows[floor(y / c)]
  if not row then return nil end
  local ix = floor(x / c)
  row = row[floor(ix / CHUNK)]
  if not row then return nil end
  local RX, RN, RZ, RS, RO, zq = m.RX, m.RN, m.RZ, m.RS, m.RO, m.zq
  local bestH, bestA, bestD
  for k = 1, #row do
    local r = row[k]
    local o = ix - RX[r]
    if o >= 0 and o < RN[r] then
      local h = RZ[r] + V[byte(RS[r], RO[r] + o)] * zq
      local d = h - z
      if d <= up and d >= -down then
        if d < 0 then d = -d end
        if not bestD or d < bestD then bestH, bestA, bestD = h, m.RA[r], d end
      end
    end
  end
  return bestH, bestA
end
M.FloorAt = function(x, y, z, up, down)
  if not map then return nil end
  return floorAt(x, y, z, up or STEP_Z, down or STEP_Z)
end

-- Un punto del suelo cada `step` yd (y cada 10 yd de altura: una planta encima de otra cuenta
-- aparte), para que la brújula busque por toda la mazmorra y no solo cerca de lo que cree el
-- motor. { x1, y1, z1, x2, y2, z2, ... } en coordenadas del motor; se guarda por mapa y paso.
local floorPts = {}
function M.FloorPoints(step)
  if not map then return nil end
  step = step or 30
  local key = (mapID or 0) .. ":" .. step
  if floorPts[key] then return floorPts[key] end
  local m, seen, out = map, {}, {}
  local c, zq = m.cell, m.zq
  for r = 1, m.runs do
    local y = (m.RY[r] + 0.5) * c
    local by = floor(y / step)
    for o = 0, m.RN[r] - 1 do
      local x = (m.RX[r] + o + 0.5) * c
      local z = m.RZ[r] + V[byte(m.RS[r], m.RO[r] + o)] * zq
      local k = (floor(x / step) * 4096 + by) * 512 + floor(z / 10)
      if not seen[k] then
        seen[k] = true
        out[#out + 1] = x; out[#out + 1] = y; out[#out + 1] = z
      end
    end
  end
  floorPts[key] = out
  return out
end

---------------------------------------------------------------------------
-- Hipótesis
---------------------------------------------------------------------------
local PX, PY, PZ, PH, PW, PA = {}, {}, {}, {}, {}, {}
local POFF = {}             -- yd seguidas de cada hipótesis fuera del suelo (viaja con ella al remuestrear)
-- Enemigos sin nombre muertos: cada hipótesis lleva su propia lista (sitio -> true), la de los
-- que habrían muerto si ella fuera la buena. Las listas se comparten entre hipótesis y no se
-- tocan: una muerte nueva hace otra lista.
local NOKILL = {}
local PK = {}
for i = 1, N do PK[i] = NOKILL end
local estX, estY, estZ, spread, share
HOLD.lastEstimate, HOLD.advanceX, HOLD.advanceY, HOLD.competingFloor = 0, 0, 0, false
local core = 0            -- radio (yd) del grupo más denso
local rival = 0           -- peso del segundo sitio más probable
local stableSince = 0
local trail = {}
local aliveQ = 1           -- parte de los enemigos que sigue en pie (los muertos sin contar)
local deadGuid = {}       -- GUID de los que ya se contaron muertos
local zoneUid             -- copia de la mazmorra (de los GUID): en otra copia, todos vivos otra vez
local lastSub = ""
local lastAnon, lastPlates   -- lo último que se vio (para las pruebas)

local function gauss()
  local u = random()
  if u < 1e-12 then u = 1e-12 end
  return sqrt(-2 * log(u)) * cos(2 * pi * random())
end

-- una casilla de suelo al azar (todas, o solo las de la subzona que se llama así)
local function randomCell(name)
  local m = map
  if m.total == 0 then return nil end
  for _ = 1, 400 do
    local t = random() * m.total
    local lo, hi = 1, m.runs
    while lo < hi do
      local mid = floor((lo + hi) / 2)
      if m.cum[mid] < t then lo = mid + 1 else hi = mid end
    end
    local r = lo
    if not name or areaName[m.RA[r]] == name then
      local o = random(0, m.RN[r] - 1)
      local x = (m.RX[r] + o + random()) * m.cell
      local y = (m.RY[r] + random()) * m.cell
      local z = m.RZ[r] + V[byte(m.RS[r], m.RO[r] + o)] * m.zq
      return x, y, z, m.RA[r]
    end
  end
  return nil
end

local function spreadAll(name)
  for i = 1, N do
    local x, y, z, a = randomCell(name)
    if not x then x, y, z, a = randomCell(nil) end
    if not x then return false end
    PX[i], PY[i], PZ[i], PA[i], PH[i], PW[i], POFF[i] = x, y, z, a, random() * 2 * pi, 1, 0
  end
  return true
end

-- todas las hipótesis alrededor de uno o varios centros { x, y, z, x, y, z, ... }
local DZ = { 0, -4, 4, -8, 8, -12, 12, -16, 16 }   -- (en Zul'Gurub llegas 15 yd por encima del suelo de los datos)
local function seedAround(c, sigma)
  local k = floor(#c / 3)
  local n, tries = 0, 0
  while n < N and tries < N * 20 do
    tries = tries + 1
    local e = random(0, k - 1) * 3
    local px, py = c[e + 1] + gauss() * sigma, c[e + 2] + gauss() * sigma
    local h, a
    for q = 1, #DZ do
      h, a = floorAt(px, py, c[e + 3] + DZ[q], STEP_Z, STEP_Z)
      if h then break end
    end
    if h then
      n = n + 1
      PX[n], PY[n], PZ[n], PA[n], PH[n], PW[n], POFF[n] = px, py, h, a, random() * 2 * pi, 1, 0
    end
  end
  if n == 0 then return spreadAll(nil) end
  for i = n + 1, N do   -- relleno con copias si el suelo cercano es poco
    local j = random(1, n)
    PX[i], PY[i], PZ[i], PA[i], PH[i], PW[i], POFF[i] = PX[j], PY[j], PZ[j], PA[j], random() * 2 * pi, 1, 0
    PK[i] = PK[j]
  end
  return true
end

-- a la llegada: las puertas de la instancia (las de tu subzona, si el juego la nombra)
local function seedEntries(D, sub)
  local e = D.entry
  if not e or #e < 3 then return false end
  if sub and knownName[sub] and #e > 3 then
    local pick = {}
    for q = 1, #e - 2, 3 do
      local _, a = floorAt(e[q], e[q + 1], e[q + 2], 4, 4)
      if areaName[a] == sub then pick[#pick + 1] = e[q]; pick[#pick + 1] = e[q + 1]; pick[#pick + 1] = e[q + 2] end
    end
    if #pick > 0 then e = pick end
  end
  return seedAround(e, 4)
end

local function resample(tot)
  local step = tot / N
  local u = random() * step
  local c, i = PW[1], 1
  local nx, ny, nz, nh, na, nk, no = {}, {}, {}, {}, {}, {}, {}
  for k = 1, N do
    while u > c and i < N do
      i = i + 1
      c = c + PW[i]
    end
    nx[k], ny[k], nz[k], na[k], nk[k], no[k] = PX[i], PY[i], PZ[i], PA[i], PK[i], POFF[i] or 0
    nh[k] = PH[i] + gauss() * 0.05
    u = u + step
  end
  PX, PY, PZ, PH, PA, PK, POFF = nx, ny, nz, nh, na, nk, no
  for k = 1, N do PW[k] = 1 end
end

-- el grupo más denso (radio 12 yd), no la media: con varias hipótesis la media cae en la pared
-- nada cuadra: primero cerca de lo último enseñado (no te teletransportas); si vuelve a pasar
-- antes de LOST_PATIENCE s, por toda la mazmorra (por la subzona si el juego la nombra)
local function lostAgain(sub)
  local now = GetTime()
  if estX and now - HOLD.lostAt > LOST_PATIENCE then
    HOLD.lostAt = now
    seedAround({ estX, estY, estZ or 0 }, HOLD.lostR)
  else
    spreadAll(knownName[sub] and sub or nil)
  end
end

-- dónde se pueden meter hipótesis nuevas: con una posición que lleva un rato quieta en su sitio y
-- con la mayoría de las hipótesis, solo cerca de ella (no te teletransportas: en la Sima Ígnea,
-- con un solo enemigo a la vista, metía hipótesis al otro lado de la sima y acababa saltando allí)
local function injectReach()
  if estX and share and share > HOLD.reachShare and GetTime() - stableSince > HOLD.reachAfter then
    return estX, estY, HOLD.reach * HOLD.reach
  end
end

local function estimate()
  local tot = 0
  for i = 1, N do tot = tot + PW[i] end
  if tot <= 0 then return end
  local best, bw = 1, -1
  local cand, candW = {}, {}
  for q = 1, CANDIDATES do
    local c = random(1, N)
    local cx, cy, w = PX[c], PY[c], 0
    for i = 1, N do
      local dx, dy = PX[i] - cx, PY[i] - cy
      if dx * dx + dy * dy < CLUSTER2 then w = w + PW[i] end
    end
    cand[q], candW[q] = c, w
    if w > bw then best, bw = c, w end
  end
  local cx, cy = PX[best], PY[best]
  -- ¿salta lejos de lo que se enseñaba? Solo si el sitio nuevo lleva un rato ganando
  local H = HOLD
  if estX and (cx - estX) ^ 2 + (cy - estY) ^ 2 > H.far2 then
    local now = GetTime()
    if not H.since or (cx - H.x) ^ 2 + (cy - H.y) ^ 2 > H.far2 then H.since, H.x, H.y = now, cx, cy end
    if now - H.since < H.time then
      local nb, nw = nil, 0
      for q = 1, CANDIDATES do
        local c = cand[q]
        if candW[q] > nw and (PX[c] - estX) ^ 2 + (PY[c] - estY) ^ 2 < H.keep * H.keep then nb, nw = c, candW[q] end
      end
      if nb and nw >= H.share * bw then best, bw, cx, cy = nb, nw, PX[nb], PY[nb] end
    end
  else
    H.since = nil
  end
  -- el segundo sitio más probable, lejos del primero: si pesa, el motor duda entre los dos
  local w2 = 0
  for q = 1, CANDIDATES do
    local c = cand[q]
    if candW[q] > w2 and (PX[c] - cx) ^ 2 + (PY[c] - cy) ^ 2 > RIVAL2 then w2 = candW[q] end
  end
  rival = w2 / tot
  local ox, oy, oz = estX, estY, HOLD.height
  local sx, sy, sz, sw, s2 = 0, 0, 0, 0, 0
  for i = 1, N do
    local dx, dy = PX[i] - cx, PY[i] - cy
    if dx * dx + dy * dy < CLUSTER2 then
      local w = PW[i]
      sx, sy, sz, sw, s2 = sx + PX[i] * w, sy + PY[i] * w, sz + PZ[i] * w, sw + w, s2 + (dx * dx + dy * dy) * w
    end
  end
  if sw <= 0 then
    -- todas las del grupo sin peso (cabe si las candidatas pesan 0): la mejor sola, sin NaN
    sx, sy, sz, sw, s2 = PX[best], PY[best], PZ[best], 1, 0
  end
  estX, estY, estZ = sx / sw, sy / sw, sz / sw
  -- No promediar dos plantas superpuestas. Entre los puntos de la vecindad
  -- horizontal usamos la banda de alturas con más peso y comprobamos el suelo.
  local low, high, below, above = 0, 0, 0, 0
  for i = 1, N do
    if (PX[i]-cx)^2 + (PY[i]-cy)^2 < CLUSTER2 then
      if PZ[i] < estZ then
        low, below = low + PW[i], below + PW[i]*PZ[i]
      else
        high, above = high + PW[i], above + PW[i]*PZ[i]
      end
    end
  end
  HOLD.competingFloor, HOLD.height = false, estZ
  if low > 0 and high > 0 and above/high - below/low > 9 then
    HOLD.competingFloor = min(low, high) > 0.25 * sw
    HOLD.height = low > high and below/low or above/high
  end
  HOLD.height = floorAt(estX, estY, HOLD.height, 3, 3) or HOLD.height
  -- Varianza respecto al centro ponderado, independiente del candidato sorteado.
  core = sqrt(s2 / sw)  -- margen conservador para descontar enemigos ausentes
  HOLD.radius = sqrt(max(0, s2 / sw - (estX-cx)^2 - (estY-cy)^2))
  HOLD.lastEstimate, HOLD.advanceX, HOLD.advanceY = GetTime(), 0, 0
  local acc = 0
  for i = 1, N do
    local dx, dy = PX[i] - estX, PY[i] - estY
    acc = acc + dx * dx + dy * dy
  end
  spread = sqrt(acc / N)
  share = bw / tot
  -- desde cuándo no salta: una posición que acaba de saltar de sitio aún no es buena
  local now = GetTime()
  if not oz or abs(HOLD.height - oz) > 10 then HOLD.floorSince = now end
  if not ox or (estX - ox) ^ 2 + (estY - oy) ^ 2 > JUMP2 then stableSince = now end
end

local function trailKey(cx, cy) return (cx + 8192) * 16384 + cy + 8192 end

local function markTrail(x, y)
  local cx, cy = floor(x / 2), floor(y / 2)
  for dx = -2, 2 do
    for dy = -2, 2 do trail[trailKey(cx + dx, cy + dy)] = true end
  end
end

-- Cuánto cuadra estar en (px, py, pz) con lo que se ve: 1 si todo cuadra, menos por cada
-- enemigo visto que no puede estar a esa distancia y por cada vivo que debería verse y no se ve
-- distancia² de (px, py, pz) a la ruta de patrulla { x, y, z, ... } (tramos rectos)
local PATH_FAR = 60        -- yd: más allá del recuadro de la ruta no se mide tramo a tramo
local function pathDist2(path, px, py, pz)
  local x0 = path.x0
  if not x0 then
    local a, b, c, d = math.huge, -math.huge, math.huge, -math.huge
    for k = 1, #path - 2, 3 do
      a, b, c, d = min(a, path[k]), max(b, path[k]), min(c, path[k + 1]), max(d, path[k + 1])
    end
    path.x0, path.x1, path.y0, path.y1 = a, b, c, d
    x0 = a
  end
  -- lejos del recuadro: basta con la distancia a él (siempre menor o igual que la de verdad)
  local ox = max(x0 - px, px - path.x1, 0)
  local oy = max(path.y0 - py, py - path.y1, 0)
  if ox > PATH_FAR or oy > PATH_FAR then return ox * ox + oy * oy end
  local best = math.huge
  for k = 1, #path - 5, 3 do
    local ax, ay, az, bx, by, bz = path[k], path[k + 1], path[k + 2], path[k + 3], path[k + 4], path[k + 5]
    local vx, vy = bx - ax, by - ay
    local l2 = vx * vx + vy * vy
    local t = l2 > 0 and ((px - ax) * vx + (py - ay) * vy) / l2 or 0
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    local dx, dy, dz = ax + vx * t - px, ay + vy * t - py, az + (bz - az) * t - pz
    local d = dx * dx + dy * dy + dz * dz
    if d < best then best = d end
  end
  return best
end

local function fits(j, px, py, pz, near)
  local d, tol
  local path = mobs.PATH[j]
  if path then
    d, tol = sqrt(pathDist2(path, px, py, pz)), 3       -- patrulla: en cualquier punto de su ruta
    if near == false then return d <= RANGE + tol end
  else
    local dx, dy, dz = mobs.X[j] - px, mobs.Y[j] - py, mobs.Z[j] - pz
    d, tol = sqrt(dx * dx + dy * dy + dz * dz), mobs.D[j] + 3
  end
  if near == nil then return d <= RANGE + tol end
  if near then return d <= NEAR + tol end
  return d <= RANGE + tol and d >= NEAR - tol
end

-- obs agrupado: { {npc, cerca, cuántos}, ... } (ver group)
-- Enemigos sin nombre: dentro de las mazmorras el juego oculta quién es cada uno (GUID y nombre
-- secretos), pero deja ver cuántas barras de nombre hay y cuántas están a menos de NEAR. En cada
-- hipótesis se cuentan los sitios de enemigos vivos que tendrías que ver seguro y los que podrías
-- ver como mucho; lo que ves tiene que caber entre los dos.
-- El tipo de energía (UnitPowerType) solo cuenta después de ver los dos (maná y otro) en esta
-- mazmorra: si el juego da el mismo a todos, no dice nada y no se usa.
local powerSeen = {}
local function powerOn() return powerSeen[0] and powerSeen[1] end

-- Anillos de distancia: C_Item.IsItemInRange(objeto, unidad) dice si un enemigo está al alcance
-- de un objeto de uso (una red, un rayo...). No hace falta llevarlo encima, basta con que el
-- juego lo conozca. Con objetos de alcances distintos cada barra queda en una franja de yardas
-- [lo, hi], y cada franja es un círculo alrededor de un sitio de enemigo: como medir distancias.
-- (Objetos de los datos de la build: los que se usan sobre un enemigo, uno o dos por alcance.)
local RING_ITEMS = {
  { 5, 8149, 3912, 16114 }, { 8, 260829 }, { 10, 9606, 17626, 9618 }, { 15, 4559, 275347 },
  { 20, 10645, 1191, 4388 }, { 25, 13289, 274414 }, { 30, 835, 7734 }, { 35, 18904, 1399 },
  { 40, 8348, 4945 }, { 45, 221316 },
}
local ringItem = {}        -- alcance -> objeto que contesta
local RT = { NEAR }        -- umbrales en uso (yd), de menor a mayor: los anillos y NEAR
local function rebuildRT()
  RT = { NEAR }
  for _, g in ipairs(RING_ITEMS) do
    if ringItem[g[1]] and g[1] < RANGE and g[1] ~= NEAR then RT[#RT + 1] = g[1] end
  end
  table.sort(RT)
end
-- franja de una lectura: la de los anillos (o[7], o[8]) o, sin ellos, la de NEAR
local function obsBand(o)
  if o[7] then return o[7], o[8] end
  if o[2] == nil then return 0, RANGE end
  if o[2] then return 0, NEAR end
  return NEAR, RANGE
end

-- ¿puede ser el enemigo del sitio j uno de ese nivel, élite y energía? (nil: no se sabe;
-- nivel -1: calavera; ma: 1 maná, 0 otra)
local function fitsKind(j, lvl, el, ma)
  local lo = mobs.LO[j]
  if not lo then return true end
  if lvl and lvl > 0 and (lvl < lo - 1 or lvl > mobs.HI[j] + 1) then return false end
  if el ~= nil and mobs.EL[j] ~= el then return false end
  if ma ~= nil and mobs.MA[j] ~= ma and powerOn() then return false end
  return true
end
local function spotFits(j, lvl, el, ma)
  local g = mobs.members[j]
  if not g then return fitsKind(j, lvl, el, ma) end
  for q = 1, #g do
    if fitsKind(g[q], lvl, el, ma) then return true end
  end
  return false
end

local function anonLikelihood(px, py, pz, anon, plates, killed)
  local X, Y, Z, SD = mobs.X, mobs.Y, mobs.Z, mobs.D
  local alive, buckets, members = mobs.alive, mobs.buckets, mobs.members
  local sure, can = 0, 0
  local kinds, nk = anon.kinds, #anon.kinds
  local canK, uncovered = {}, 0
  for q = 1, nk do canK[q] = 0 end
  -- por anillo: sitios que pueden estar dentro, fuera, y los que tendrías dentro seguro
  local rt, nr = anon.rt, #anon.rt
  local canIn, canOut, sureIn = {}, {}, {}
  for k = 1, nr do canIn[k], canOut[k], sureIn[k] = 0, 0, 0 end
  -- casillas (franja y clase de lo que ves): cuántos sitios de esa clase pueden estar a esa distancia
  local cells, nc = anon.cells, #anon.cells
  local canC, fq = {}, {}
  local fc = anon.fc       -- clase -> sitio -> cabe (se guarda durante esta lectura)
  if not fc then
    fc = {}
    for q = 1, nk do fc[q] = {} end
    anon.fc = fc
  end
  for c = 1, nc do canC[c] = 0 end
  local function countCells(dlo, dhi)
    for c = 1, nc do
      local cc = cells[c]
      if dhi >= cc[1] and dlo <= cc[2] and (not cc[3] or fq[cc[3]]) then canC[c] = canC[c] + 1 end
    end
  end
  local bx, by = floor(px / BUCKET), floor(py / BUCKET)
  for gx = bx - 1, bx + 1 do
    for gy = by - 1, by + 1 do
      local b = buckets[(gx + 2048) * 4096 + gy + 2048]
      if b then
        for k = 1, #b do
          local j = b[k]
          local g = members[j]
          local life = alive[j]
          if g then
            life = 0
            for q = 1, #g do life = life + alive[g[q]] end
          end
          if killed[j] then life = 0 end
          if life > 0.02 then
            local dx, dy, dz = X[j] - px, Y[j] - py, Z[j] - pz
            local d2, sd = dx * dx + dy * dy + dz * dz, SD[j]
            local r = RANGE + sd + 3
            if d2 <= r * r then
              can = can + 1
              local covered = false
              for q = 1, nk do
                local ok = fc[q][j]
                if ok == nil then
                  local kq = kinds[q]
                  ok = spotFits(j, kq[1], kq[2], kq[4])
                  fc[q][j] = ok
                end
                fq[q] = ok
                if ok then canK[q] = canK[q] + 1; covered = true end
              end
              -- un enemigo de cualquier clase que te persigue puede venir de aquí
              if not covered and anon.chase > 0 and nk == 0 then covered = true end
              local d = sqrt(d2)
              countCells(d - sd - 3, d + sd + 3)
              for q = 1, nr do
                local t = rt[q]
                if d <= t + sd + 3 then canIn[q] = canIn[q] + 1 end
                if d >= t - sd - 3 then canOut[q] = canOut[q] + 1 end
              end
              r = RANGE - sd - NEG_MARGIN
              if r > 0 and d2 <= r * r then
                sure = sure + life * aliveQ
                if not covered then uncovered = uncovered + life * aliveQ end
                for q = 1, nr do
                  if d <= rt[q] - sd - NEG_MARGIN then sureIn[q] = sureIn[q] + life * aliveQ end
                end
              end
            end
          end
        end
      end
    end
  end
  -- los que patrullan: pueden estar a la vista si su ruta pasa cerca (nunca 'seguro')
  local PATH, plist = mobs.PATH, mobs.patrolLeads
  for k = 1, #plist do
    local j = plist[k]
    local g = members[j]
    local life = alive[j]
    if g then
      life = 0
      for q = 1, #g do life = life + alive[g[q]] end
    end
    if life > 0.02 and not killed[j] then
      local d2 = pathDist2(PATH[j], px, py, pz)
      local r = RANGE + 3
      if d2 <= r * r then
        can = can + 1
        for q = 1, nk do
          local ok = fc[q][j]
          if ok == nil then
            local kq = kinds[q]
            ok = spotFits(j, kq[1], kq[2], kq[4])
            fc[q][j] = ok
          end
          fq[q] = ok
          if ok then canK[q] = canK[q] + 1 end
        end
        local d = sqrt(d2)
        countCells(d - 3, RANGE)
        for q = 1, nr do
          if d <= rt[q] + 3 then canIn[q] = canIn[q] + 1 end
          canOut[q] = canOut[q] + 1       -- su ruta puede llevarlo lejos
        end
      end
    end
  end
  local f = 1
  local free = anon.n - anon.chase
  if free > can then f = f * W_OBS ^ (free - can) end
  for q = 1, nk do
    local c = kinds[q][3]
    if c > canK[q] then f = f * W_OBS ^ (c - canK[q]) end
  end
  -- anillos: lo que ves dentro (o fuera) de cada uno tiene que caber en los sitios que pueden
  -- estar ahí; se cuenta el anillo que peor cuadra, no la suma (miden casi lo mismo)
  local miss, neg = 0, 0
  local inn, out, maybe = anon.inn, anon.out, anon.maybe
  for q = 1, nr do
    local m = inn[q] - canIn[q]
    if m > miss then miss = m end
    m = out[q] - canOut[q]
    if m > miss then miss = m end
    m = sureIn[q] - maybe[q] - anon.chase
    if m > neg then neg = m end
  end
  -- cada casilla por separado: cada enemigo que ves en su franja necesita un sitio a esa distancia
  local cm = 0
  for c = 1, nc do
    local m = cells[c][4] - canC[c]
    if m > 0 then cm = cm + m end
  end
  if cm > miss then miss = cm end
  if miss > 0 then f = f * W_OBS ^ miss end
  if plates then
    local m = max(sure - anon.n, uncovered)
    if m > 0 then f = f * NEG_BASE ^ min(m, NEG_MAX) end
    if neg > 0 then f = f * NEG_BASE ^ min(neg, NEG_MAX) end
  end
  return f, free - can, miss, max(sure - anon.n, uncovered), neg
end

local function likelihood(px, py, pz, groups, seen, plates, anon, killed)
  if anon then return anonLikelihood(px, py, pz, anon, plates, killed or NOKILL) end
  local f = 1
  local bx, by = floor(px / NPC_BUCKET), floor(py / NPC_BUCKET)
  for g = 1, #groups do
    local o = groups[g]
    local idx = mobs.npcCells[o[1]]
    if idx then
      local near, ok = o[2], false
      local wide = idx.wide
      for k = 1, #wide do
        if fits(wide[k], px, py, pz, near) then ok = true; break end
      end
      if not ok then
        local cells = idx.cells
        for gx = bx - 1, bx + 1 do
          for gy = by - 1, by + 1 do
            local c = cells[(gx + 2048) * 4096 + gy + 2048]
            if c then
              for k = 1, #c do
                if fits(c[k], px, py, pz, near) then ok = true; break end
              end
            end
            if ok then break end
          end
          if ok then break end
        end
      end
      if not ok then f = f * W_OBS ^ o[3] end
    end
  end
  if plates then
    local X, Y, Z, SD = mobs.X, mobs.Y, mobs.Z, mobs.D
    local alive, NPC, buckets, members = mobs.alive, mobs.NPC, mobs.buckets, mobs.members
    bx, by = floor(px / BUCKET), floor(py / BUCKET)
    local expect
    local missGroups = 0
    for gx = bx - 1, bx + 1 do
      for gy = by - 1, by + 1 do
        local b = buckets[(gx + 2048) * 4096 + gy + 2048]
        if b then
          for k = 1, #b do
            local j = b[k]
            local g = members[j]
            local life = alive[j]
            if g then
              life = 0
              for q = 1, #g do life = life + alive[g[q]] end
            end
            if life > 0.02 then
              local r = RANGE - SD[j] - NEG_MARGIN
              local dx, dy, dz = X[j] - px, Y[j] - py, Z[j] - pz
              if dx * dx + dy * dy + dz * dz <= r * r then
                if g then
                  -- un sitio de varias criaturas posibles: falta si no se ve ninguna de ellas
                  local any = false
                  for q = 1, #g do
                    if seen[NPC[g[q]]] then any = true; break end
                  end
                  if not any then missGroups = missGroups + life * aliveQ end
                else
                  expect = expect or {}
                  local id = NPC[j]
                  expect[id] = (expect[id] or 0) + life * aliveQ
                end
              end
            end
          end
        end
      end
    end
    if expect then
      -- por cada tipo de enemigo, los que faltan (hasta NEG_MAX)
      for id, c in pairs(expect) do
        local m = c - (seen[id] or 0)
        if m > 0 then f = f * NEG_BASE ^ min(m, NEG_MAX) end
      end
    end
    if missGroups > 0 then f = f * NEG_BASE ^ min(missGroups, NEG_MAX) end
  end
  return f
end

-- Los que murieron antes de que el motor los contara (otro grupo, un /reload a medias): en el
-- sitio que el motor da por bueno se cuentan los enemigos que tendrías que ver y los que ves de
-- verdad; esa parte (aliveQ) rebaja lo que pesa cada uno que falta. Si no, castigaría siempre el
-- sitio bueno, porque ahí 'falta' gente.
local function learnAlive(obs)
  if not mobs or not estX or (share or 0) < ALIVE_SHARE then return end
  local X, Y, Z, SD, alive, buckets, members = mobs.X, mobs.Y, mobs.Z, mobs.D, mobs.alive, mobs.buckets,
    mobs.members
  local want = 0
  local hb, ks = -1, NOKILL      -- los muertos sin nombre de la hipótesis que más pesa
  for i = 1, N do
    if PW[i] > hb then hb, ks = PW[i], PK[i] end
  end
  local bx, by = floor(estX / BUCKET), floor(estY / BUCKET)
  for gx = bx - 1, bx + 1 do
    for gy = by - 1, by + 1 do
      local b = buckets[(gx + 2048) * 4096 + gy + 2048]
      if b then
        for k = 1, #b do
          local j = b[k]
          local r = RANGE - SD[j] - NEG_MARGIN - core
          local dx, dy, dz = X[j] - estX, Y[j] - estY, Z[j] - (estZ or Z[j])
          if r > 0 and not ks[j] and dx * dx + dy * dy + dz * dz <= r * r then
            local g = members[j]
            if g then
              for q = 1, #g do want = want + alive[g[q]] end
            else
              want = want + alive[j]
            end
          end
        end
      end
    end
  end
  if want < 1 then return end
  local q = min(1, (#obs + 0.5) / (want + 0.5))
  aliveQ = max(ALIVE_MIN, aliveQ + ALIVE_RATE * (q - aliveQ))
end

---------------------------------------------------------------------------
-- Un paso del filtro
--   moving, speed: si andas y a cuánto (yd/s)
--   sub: texto de la subzona ("" si no hay)
--   obs: nil si este paso no se miró; si no, lista de { npc, cerca } (cerca: true / false / nil)
--   plates: true si las barras de nombre de enemigos están a la vista (para lo que NO se ve)
--   falling: si estás cayendo
---------------------------------------------------------------------------
-- Odómetro: si alguna fuente del juego dice cuánto te has movido sobre el mapa (dx, dy en yd),
-- cada hipótesis se mueve eso mismo (con un poco de error de escala y de giro) en vez de ir a
-- ciegas con la velocidad: entonces el dibujo del camino contra las paredes basta para situarte.
local ODO_SCALE, ODO_ROT, ODO_JIT = 0.03, 0.03, 0.15
local ODO_GAP, ODO_OFF = 4, 0.8  -- yd fuera del suelo que se perdonan, y lo que pesa cada paso así
local odometer             -- function() -> dx, dy (o nil si no sabe)
local odoSumX, odoSumY, odoSeen = 0, 0, false
local odoAt = -1e9           -- cuándo dio el odómetro su última lectura
local ODO_HOLD = 120         -- s tras ella en que, sin moverte, se da por buena "no te has movido"
local odoX, odoY           -- lo de este paso
function M.SetOdometer(fn) odometer = fn end

-- Líneas de la brújula (Brujula.lua): dos puntos de vuelo vistos casi a la vez con la cámara
-- quieta. Desde el sitio bueno, el rumbo de la cámara que da cada uno es el mismo; desde otro
-- sitio, el cercano señala hacia otra parte. { norte, oeste, ángulo } de cada ancla, el desvío de
-- la cámara (detrás de ti) y el error.
local BEAR_FLOOR = 0.03     -- lo que pesa como mínimo (por si la lectura venía mal)
local bearQ = {}
function M.Bearings(p) if #bearQ < 8 then bearQ[#bearQ + 1] = p end end
-- Una posición de la brújula (Ajuste.lua: varios puntos de vuelo vistos a la vez con la cámara
-- quieta): x, y, z del motor (pies) y su error en yd. Pesa como una campana alrededor; si el motor
-- cree otra cosa, trae unas hipótesis allí.
function M.Fix(x, y, z, sig, sigZ)
  if ns.Maps and ns.Maps[mapID] and not ns.ValidPoint(ns.Maps[mapID], x, y, z) then return end
  if #bearQ < 8 then bearQ[#bearQ + 1] = { fix = true, at = GetTime(), x = x, y = y, z = z, sig = max(sig or 10, 3), sigZ = max(1, sigZ or 10) } end
end
local BEAR_INJECT = 0.05    -- parte de hipótesis nuevas en la línea de cada par
local BEAR_TRIES = 40       -- sitios al azar del suelo que se prueban por hipótesis nueva
local function bearResid(b, X, Y)
  local r = (atan2(b[2] - Y, b[1] - X) + b[3]) - (atan2(b[5] - Y, b[4] - X) + b[6])
  return (r + pi) % (2 * pi) - pi
end
-- Un par dice en qué línea estás aunque ninguna hipótesis esté en ella (tras un /reload, o si el
-- motor se fue lejos): se traen unas pocas a la línea, de todo el suelo (de tu subzona si se sabe),
-- y lo demás (otros pares, los enemigos) decide en qué punto de ella.
local BEAR_AGREE = 0.25     -- con más de este peso a menos de 2 errores del par, el par ya cuadra
HOLD.pairsOf = function(q)   -- los pares de la cola (sin las posiciones)
  local t = {}
  for _, b in ipairs(q) do if not b.fix then t[#t + 1] = b end end
  return t
end
HOLD.fixInject = 0.1   -- parte de hipótesis nuevas alrededor de una posición de la brújula
HOLD.fixIn = function(b, wsum, wmean)
  local s2 = b.sig * b.sig
  local fit = 0
  for i = 1, N do
    if (PX[i] - b.x) ^ 2 + (PY[i] - b.y) ^ 2 < 4 * s2 and abs(PZ[i] - b.z) < 2 * b.sigZ + 6 then fit = fit + PW[i] end
  end
  -- El filtro puede haber clonado una única hipótesis. A dos sigmas
  -- todavía "encaja", pero ninguna partícula puede acercarse más. Con dos
  -- medidas independientes y próximas recuperamos diversidad local.
  local prev = HOLD.previousFix
  HOLD.previousFix = b
  if fit >= wsum * BEAR_AGREE then
    if not (prev and b.sig <= 12 and prev.sig <= 12 and estX and core < 4
        and b.at - prev.at >= 0.7 and b.at - prev.at < 3
        and (prev.x-b.x)^2 + (prev.y-b.y)^2 < 36 and abs(prev.z-b.z) < 5
        and ((estX-b.x)^2 + (estY-b.y)^2 > max(4, b.sig)^2 or abs(estZ-b.z) > 9)) then return end
  end
  for _ = 1, floor(N * HOLD.fixInject) do
    for _ = 1, 20 do
      local px, py = b.x + gauss() * b.sig, b.y + gauss() * b.sig
      local h, a
      for q = 1, #DZ do
        h, a = floorAt(px, py, b.z + DZ[q], STEP_Z, STEP_Z)
        if h then break end
      end
      if h then
        local j = random(1, N)
        PX[j], PY[j], PZ[j], PA[j], PH[j], PW[j], POFF[j] = px, py, h, a, random() * 2 * pi, wmean, 0
        PK[j] = PK[random(1, N)]
        break
      end
    end
  end
end
HOLD.fixW = function(b)
  local k, kz = 1 / (2 * b.sig * b.sig), 1 / (2 * (b.sigZ + 4) ^ 2)
  for i = 1, N do
    local d2 = (PX[i] - b.x) ^ 2 + (PY[i] - b.y) ^ 2
    local dz = PZ[i] - b.z
    PW[i] = PW[i] * (BEAR_FLOOR + (1 - BEAR_FLOOR) * exp(-d2 * k - dz * dz * kz))
  end
end
local function bearingInject(sub)
  local name = sub and knownName[sub] and sub or nil
  local wsum = 0
  for i = 1, N do wsum = wsum + PW[i] end
  local wmean = max(wsum / N, 1e-3)
  for _, b in ipairs(bearQ) do
    if b.fix then HOLD.fixIn(b, wsum, wmean) end
  end
  for _, b in ipairs(HOLD.pairsOf(bearQ)) do
    local k = 1 / (2 * b[9] * b[9])
    -- solo si el par lleva la contraria a lo que cree el motor: si ya cuadra, sembrar por toda su
    -- franja (ancha si el marcador está lejos del centro) solo trae hipótesis a salas vacías
    local lim, fit = 2 * b[9], 0
    for i = 1, N do
      if abs(bearResid(b, -PY[i] + b[7], -PX[i] + b[8])) < lim then fit = fit + PW[i] end
    end
    for _ = 1, (fit < wsum * BEAR_AGREE) and floor(N * BEAR_INJECT) or 0 do
      for _ = 1, BEAR_TRIES do
        local x, y, z, a = randomCell(name)
        if not x then break end
        local r = bearResid(b, -y + b[7], -x + b[8])
        if random() < exp(-r * r * k) then
          local j = random(1, N)
          PX[j], PY[j], PZ[j], PA[j], PH[j], PW[j] = x, y, z, a, random() * 2 * pi, wmean
          PK[j] = PK[random(1, N)]
          break
        end
      end
    end
  end
end
local function bearingWeights(sub)
  bearingInject(sub)
  for _, b in ipairs(bearQ) do
    if b.fix then HOLD.fixW(b) end
  end
  for _, b in ipairs(HOLD.pairsOf(bearQ)) do
    local oN, oW, sig = b[7], b[8], b[9]
    local k = 1 / (2 * sig * sig)
    for i = 1, N do
      local X, Y = -PY[i] + oN, -PX[i] + oW
      local r = bearResid(b, X, Y)
      PW[i] = PW[i] * (BEAR_FLOOR + (1 - BEAR_FLOOR) * exp(-r * r * k))
    end
  end
  bearQ = {}
end

function HOLD.measure(sub, obs, moving, speed, dt)
  -- Las barras anónimas pueden coincidir en salas distintas. Acumular
  -- recorrido sin dirección, no tiempo parado. Una referencia identificada
  -- o la brújula vuelven a limitar el error. El punto tenue se sigue viendo.
  if #bearQ > 0 then
    bearingWeights(sub)
    HOLD.blind = 0
  elseif obs and #obs > 0 and not lastAnon and mobs and mobs.n > 0 then
    HOLD.blind = 0
  elseif moving and not odoX then
    HOLD.blind = min(100, HOLD.blind + speed * dt)
  end
end

local function stepFilter(dt, moving, speed, sub, obs, plates, falling, quiet)
  if odoX then
    local len = sqrt(odoX * odoX + odoY * odoY)
    if len > 0.02 then
      local down = falling and FALL_Z or STEP_Z
      local h0 = atan2(odoY, odoX)
      for i = 1, N do
        local h = h0 + gauss() * ODO_ROT
        local d = len * (1 + gauss() * ODO_SCALE)
        local nx = PX[i] + cos(h) * d + gauss() * ODO_JIT * len
        local ny = PY[i] + sin(h) * d + gauss() * ODO_JIT * len
        local z, a = floorAt(nx, ny, PZ[i], STEP_Z + len, down)
        PX[i], PY[i], PH[i] = nx, ny, h
        if z then
          PZ[i], PA[i], POFF[i] = z, a, 0
        else
          -- fuera del suelo de los datos: un trocito puede ser un hueco de los datos (o una esquina
          -- que cortas); un buen tramo es atravesar una pared, y esa hipótesis no vale
          POFF[i] = (POFF[i] or 0) + d
          PW[i] = PW[i] * (POFF[i] > ODO_GAP and W_WALL or ODO_OFF)
        end
      end
    end
  elseif moving and speed > 0 then
    local turn = TURN * sqrt(dt)
    local down = falling and FALL_Z or STEP_Z
    for i = 1, N do
      local h = PH[i] + gauss() * turn
      if random() < 0.1 * dt then h = random() * 2 * pi end
      local d = speed * dt * (1 + gauss() * 0.05)
      local nx, ny = PX[i] + cos(h) * d, PY[i] + sin(h) * d
      local z, a = floorAt(nx, ny, PZ[i], STEP_Z, down)
      if z then
        PX[i], PY[i], PZ[i], PA[i], PH[i] = nx, ny, z, a, h
      else
        PW[i] = PW[i] * W_WALL           -- contra una pared: este rumbo no era; prueba otro
        PH[i] = random() * 2 * pi
      end
    end
  end
  -- subzona: solo si el juego da un nombre que es de esta instancia
  if sub and knownName[sub] then
    for i = 1, N do
      local n = areaName[PA[i]]
      if n and n ~= sub then PW[i] = PW[i] * W_AREA end
    end
  end
  -- sin nada a la vista: lo más probable es que vuelvas por donde ya pasaste
  if moving and quiet and next(trail) then
    for i = 1, N do
      if not trail[trailKey(floor(PX[i] / 2), floor(PY[i] / 2))] then PW[i] = PW[i] * TRAIL_W end
    end
  end
  -- (las mazmorras propias de Forever no traen enemigos en los datos: lo que ves no dice dónde
  -- estás, y contarlo haría que ningún sitio cuadrase y el motor se diera por perdido)
  if obs and mobs and mobs.n > 0 then
    local seen, groups, gi = {}, {}, {}
    -- si alguno llega sin nombre se cuentan todos sin nombre (no se mezclan las dos cuentas)
    local anon
    for _, o in ipairs(obs) do
      if o[1] == 0 then anon = { n = 0, rt = RT, inn = {}, out = {}, maybe = {} }; break end
    end
    lastAnon, lastPlates = anon, plates
    if anon then
      -- por anillo: los que están dentro seguro, fuera seguro, y los que pueden estar dentro
      -- (los que te persiguen no están en su sitio: solo cuentan como 'pueden')
      for q = 1, #RT do
        local t, a, b, c = RT[q], 0, 0, 0
        for _, o in ipairs(obs) do
          local lo, hi = obsBand(o)
          if not o[6] then
            if hi <= t then a = a + 1 end
            if lo >= t then b = b + 1 end
            if lo < t then c = c + 1 end
          end
        end
        anon.inn[q], anon.out[q], anon.maybe[q] = a, b, c
      end
      -- por nivel y élite: { nivel, élite, cuántos }
      -- los que están en combate (te persiguen) no están en su sitio: cuentan para tapar huecos,
      -- pero no se buscan alrededor de la hipótesis
      local byKind = {}
      anon.kinds, anon.chase = {}, 0
      for _, o in ipairs(obs) do
        anon.n = anon.n + 1
        if o[6] then anon.chase = anon.chase + 1 end
        if o[3] or o[4] ~= nil or o[5] ~= nil then
          local key = tostring(o[3]) .. ":" .. tostring(o[4]) .. ":" .. tostring(o[5])
          local kq = byKind[key]
          if not kq then kq = { o[3], o[4], 0, o[5], 0 }; byKind[key] = kq; anon.kinds[#anon.kinds + 1] = kq end
          kq[5] = kq[5] + 1
          if not o[6] then kq[3] = kq[3] + 1 end
          o.kq = #anon.kinds
          for q = 1, #anon.kinds do if anon.kinds[q] == kq then o.kq = q end end
        end
      end
      -- casillas: { desde, hasta, clase, cuántos } de los que no te persiguen
      local byCell = {}
      anon.cells = {}
      for _, o in ipairs(obs) do
        if not o[6] then
          local lo, hi = obsBand(o)
          local key = lo .. ":" .. hi .. ":" .. tostring(o.kq)
          local c = byCell[key]
          if not c then c = { lo, hi, o.kq, 0 }; byCell[key] = c; anon.cells[#anon.cells + 1] = c end
          c[4] = c[4] + 1
        end
      end
    end
    for _, o in ipairs(anon and {} or obs) do
      seen[o[1]] = (seen[o[1]] or 0) + 1
      local key = o[1] .. (o[2] == nil and "?" or o[2] and "<" or ">")
      local g = gi[key]
      if g then g[3] = g[3] + 1 else g = { o[1], o[2], 1 }; gi[key] = g; groups[#groups + 1] = g end
    end
    -- hipótesis casi en el mismo sitio (misma casilla de 2 yd y altura) comparten la cuenta
    -- (sin nombres, solo si además llevan la misma lista de muertos)
    local memos = {}
    local W0, tw = {}, 0
    for i = 1, N do
      W0[i] = PW[i]
      local key = ((floor(PX[i] / 2) + 8192) * 16384 + floor(PY[i] / 2) + 8192) * 128 + floor(PZ[i] / 3) % 128
      local ks = anon and PK[i] or NOKILL
      local memo = memos[ks]
      if not memo then memo = {}; memos[ks] = memo end
      local l = memo[key]
      if not l then
        l = likelihood(PX[i], PY[i], PZ[i], groups, seen, plates, anon, ks)
        memo[key] = l
      end
      PW[i] = PW[i] * l
      tw = tw + PW[i]
    end
    -- nada cuadra con lo que ves: si el sitio era seguro, esta lectura no cuenta (enemigos que se
    -- han movido, que faltan en los datos...); si sigue así LOST_PATIENCE s, sí te has perdido
    local ignored = false
    if tw < N * LOST then
      if spread and spread < LOST_SURE and lostT < LOST_PATIENCE then
        lostT = lostT + dt
        ignored = true
        for i = 1, N do PW[i] = W0[i] end
      end
    else
      lostT = 0
    end
    -- recolocarse: unas pocas hipótesis nuevas alrededor de donde aparece lo que ves, que
    -- cuadren con TODO lo que ves (si no, en mazmorras con cien enemigos iguales se iría a otro)
    local usable = {}
    for _, o in ipairs(ignored and {} or obs) do
      if mobs.byNpc[o[1]] then usable[#usable + 1] = o end
    end
    -- sin nombres: alrededor de cualquier sitio de enemigo vivo, a la distancia de lo que ves
    local anyList
    if anon and anon.n > 0 and not ignored then
      local o = obs[random(1, #obs)]
      anyList = {}
      for j = 1, mobs.n do
        if mobs.alive[j] > 0.02 and fitsKind(j, o[3], o[4], o[5]) then anyList[#anyList + 1] = j end
      end
      if #anyList > 0 then usable[1] = { 0, o[2], nil, nil, nil, nil, obsBand(o) } else anyList = nil end
    end
    if #usable > 0 then
      local X, Y, Z = mobs.X, mobs.Y, mobs.Z
      local wmean = 0
      for i = 1, N do wmean = wmean + PW[i] end
      wmean = max(wmean / N, 1e-3)
      local rx, ry, r2 = injectReach()
      for _ = 1, floor(N * (odoX and (TUNE.odoInject or ODO_INJECT) or INJECT)) do
        for _ = 1, INJECT_TRIES do
          local o = usable[random(1, #usable)]
          local list = anyList or mobs.byNpc[o[1]]
          local j = list[random(1, #list)]
          local lo, hi = obsBand(o)
          local r = lo + random() * (hi - lo)
          local ang = random() * 2 * pi
          local nx, ny = X[j] + cos(ang) * r, Y[j] + sin(ang) * r
          local h, a
          if rx and (nx - rx) ^ 2 + (ny - ry) ^ 2 > r2 then nx = nil end
          for q = 1, nx and #DZ or 0 do
            h, a = floorAt(nx, ny, Z[j] + DZ[q], STEP_Z, STEP_Z)
            if h then break end
          end
          if h and not (sub and knownName[sub] and areaName[a] and areaName[a] ~= sub)
            and random() < likelihood(nx, ny, h, groups, seen, plates, anon, PK[random(1, N)]) then
            local k = random(1, N)
            PX[k], PY[k], PZ[k], PA[k], PH[k], PW[k], POFF[k] = nx, ny, h, a, random() * 2 * pi, wmean, 0
            PK[k] = PK[random(1, N)]
            break
          end
        end
      end
    end
  end
  HOLD.measure(sub, obs, moving, speed, dt)
  local tot, tot2 = 0, 0
  for i = 1, N do
    local w = PW[i]
    tot, tot2 = tot + w, tot2 + w * w
  end
  -- los pesos llegan con media 1: si en este paso todas las hipótesis han caído a casi nada,
  -- ninguna cuadra con lo que se ve y se empieza de nuevo por la subzona
  -- (primero se busca cerca de lo último enseñado, que no te teletransportas; si al rato sigue
  -- sin cuadrar nada, por toda la mazmorra)
  if tot < N * LOST then
    lostAgain(sub)
    return
  end
  if tot * tot / tot2 < N * 0.5 then
    resample(tot)
  else
    local k = N / tot
    for i = 1, N do PW[i] = PW[i] * k end
  end
end

---------------------------------------------------------------------------
-- Lo que se ve en el juego
---------------------------------------------------------------------------
local function npcOf(guid)
  if type(guid) ~= "string" then return nil end
  local kind, id = match(guid, "^(%a+)%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
  if kind == "Creature" or kind == "Vehicle" then return tonumber(id) end
  return nil
end

local function cvarOn(name)
  local v
  if C_CVar and C_CVar.GetCVar then v = Call(C_CVar.GetCVar, name) elseif GetCVar then v = Call(GetCVar, name) end
  return v == "1"
end

-- hasta dónde salen las barras de nombre: lo que tengas en nameplateMaxDistance (en clásico suele
-- ser 20); hasta 48, lo que mira la rejilla de enemigos
local function readRange()
  local v
  if C_CVar and C_CVar.GetCVar then v = tonumber(Call(C_CVar.GetCVar, "nameplateMaxDistance"))
  elseif GetCVar then v = tonumber(Call(GetCVar, "nameplateMaxDistance")) end
  if v and v >= 10 then RANGE = min(v, 48) end
  return RANGE
end

-- ¿salen las barras de nombre de todos los enemigos cercanos? (si no, lo que no se ve no dice nada)
local function platesLive()
  if not cvarOn("nameplateShowEnemies") then return false end
  if cvarOn("nameplateShowAll") then return true end
  return Call(UnitAffectingCombat, "player") and true or false
end

-- Un enemigo de ese tipo ha muerto (y lo tenías cerca). No se sabe cuál de sus sitios era:
-- cada hipótesis vota por el más cercano a ella, con su peso, y a cada sitio se le quita esa
-- parte de vida. Así una estimación mala no da por muerto al que sigue vivo delante de ti.
local function newCopy(guid)
  local z = type(guid) == "string" and match(guid, "^%a+%-%d+%-%d+%-%d+%-(%d+)%-")
  if not z or z == zoneUid or not mobs then return end
  if zoneUid then
    for j = 1, mobs.n do mobs.alive[j] = mobs.init[j] end
    for i = 1, N do PK[i] = NOKILL end
    deadGuid = {}
    aliveQ = 1
  end
  zoneUid = z
end

local function markDead(guid, npc)
  newCopy(guid)
  if not mobs or deadGuid[guid] then return end
  local list = mobs.byNpc[npc]
  if not list then return end
  deadGuid[guid] = true
  local X, Y, Z, life, group = mobs.X, mobs.Y, mobs.Z, mobs.alive, mobs.group
  local vote, tot = {}, 0
  for i = 1, N do
    local px, py, pz = PX[i], PY[i], PZ[i]
    local best, bd
    for k = 1, #list do
      local j = list[k]
      if life[j] > 0.02 then
        local d = (X[j] - px) ^ 2 + (Y[j] - py) ^ 2 + (Z[j] - pz) ^ 2
        if not bd or d < bd then best, bd = j, d end
      end
    end
    if best then
      vote[best] = (vote[best] or 0) + PW[i]
      tot = tot + PW[i]
    end
  end
  if tot <= 0 then return end
  for j, v in pairs(vote) do
    local g = group[j]
    if g then   -- en un sitio de varias criaturas posibles muere el sitio entero
      for q = 1, #g do life[g[q]] = max(0, life[g[q]] - v / tot / #g) end
    else
      life[j] = max(0, life[j] - v / tot)
    end
  end
end
M.MarkDead = markDead

-- Un enemigo sin nombre ha muerto a tu lado: lo mismo, pero vale el sitio vivo más cercano de
-- cualquier tipo.
local function markDeadAnon(lvl, el, ma)
  if not mobs then return end
  local X, Y, Z, life, buckets, members = mobs.X, mobs.Y, mobs.Z, mobs.alive, mobs.buckets, mobs.members
  local next_ = {}     -- lista vieja -> { sitio -> lista nueva }, para que las compartidas sigan juntas
  for i = 1, N do
    local px, py, pz, ks = PX[i], PY[i], PZ[i], PK[i]
    local bx, by = floor(px / BUCKET), floor(py / BUCKET)
    local best, bd
    for gx = bx - 1, bx + 1 do
      for gy = by - 1, by + 1 do
        local b = buckets[(gx + 2048) * 4096 + gy + 2048]
        if b then
          for k = 1, #b do
            local j = b[k]
            if not ks[j] and spotFits(j, lvl, el, ma) then
              local g = members[j]
              local l = life[j]
              if g then
                l = 0
                for q = 1, #g do l = l + life[g[q]] end
              end
              if l > 0.02 then
                local d = (X[j] - px) ^ 2 + (Y[j] - py) ^ 2 + (Z[j] - pz) ^ 2
                if not bd or d < bd then best, bd = j, d end
              end
            end
          end
        end
      end
    end
    local plist = mobs.patrolLeads
    for q = 1, #plist do
      local j = plist[q]
      if not ks[j] and life[j] > 0.02 and spotFits(j, lvl, el, ma) then
        local d = pathDist2(mobs.PATH[j], px, py, pz)
        if not bd or d < bd then best, bd = j, d end
      end
    end
    if best then
      local t = next_[ks]
      if not t then t = {}; next_[ks] = t end
      local nk = t[best]
      if not nk then
        nk = {}
        for q in pairs(ks) do nk[q] = true end
        nk[best] = true
        t[best] = nk
      end
      PK[i] = nk
    end
  end
end

-- Registro (DungeonMapsDB.motorLog): lo que ve el motor cada medio segundo, para repetir el
-- recorrido fuera del juego (tests/sim_motor.lua) y ver qué entrada falla. Una línea por lectura:
--   t;anda;velocidad;subzona;fuera;x,y,grupo,dispersión;npc:c4c3,...   (c = 1 / 0 / - sin dato)
-- y sueltas: S;t;mapa;llegada  D;t;npc (muerte)  E;t;encuentro (empieza un jefe)
local LOG_MAX = 8000
local LOG_DROP = 1000      -- lleno, se quitan de golpe las más viejas (una a una movía 8000 cada vez)
local log
local function logLine(line)
  if not log then return end
  local l = log.lines
  local n = #l
  if n >= LOG_MAX then
    for i = 1, n - LOG_DROP do l[i] = l[i + LOG_DROP] end
    for i = n - LOG_DROP + 1, n do l[i] = nil end
  end
  l[#l + 1] = line
end
local function bit(v) return v == nil and "-" or (v and "1" or "0") end
-- otras piezas (la brújula) también apuntan en el registro: tipo;t;...
function M.LogLine(line)
  if log then logLine((line:gsub("^(%w+);", "%1;" .. ("%.1f"):format(GetTime() - log.t0) .. ";", 1))) end
end

-- ¿qué devuelve el juego de verdad? (s = secreto, x = error, - = nada, 1 = dato)
local function probe(fn, ...)
  if type(fn) ~= "function" then return "x" end
  local ok, v = pcall(fn, ...)
  if not ok then return "x" end
  if ns.IsSecret(v) then return "s" end
  return v == nil and "-" or "1"
end

local function plateUnits()
  local list = {}
  if C_NamePlate and C_NamePlate.GetNamePlates then
    for _, p in ipairs(Call(C_NamePlate.GetNamePlates) or {}) do
      local ok, unit = pcall(function() return p.namePlateUnitToken or (p.UnitFrame and p.UnitFrame.unit) end)
      if ok and type(unit) == "string" and not ns.IsSecret(unit) then list[#list + 1] = unit end
    end
  end
  if #list == 0 then for i = 1, 40 do list[#list + 1] = "nameplate" .. i end end
  return list
end

-- barras que estaban a menos de NEAR en la lectura anterior: si una desaparece de golpe (no le
-- da tiempo a irse a RANGE en medio segundo) es que ha muerto
local prevNear = {}
local wasFighting = false

-- Qué objetos de RING_ITEMS contestan. Los que el juego aún no tiene cargados dan nil: se piden y
-- se vuelve a mirar cada 5 s (un minuto como mucho). Solo fuera de combate: en combate el juego
-- puede negar este dato con enemigos, y no se le pregunta.
local RR = {}              -- { {yd, objeto}, ... } de menor a mayor
local ringNext, ringTries = 0, 0
local function itemInRange()
  local f = C_Item and C_Item.IsItemInRange or IsItemInRange
  return type(f) == "function" and f or nil
end
local function resolveRings(unit)
  local now = GetTime()
  if now < ringNext or ringTries >= 12 then return end
  ringNext, ringTries = now + 5, ringTries + 1
  local f = itemInRange()
  if not f then return end
  local changed, missing = false, false
  for _, g in ipairs(RING_ITEMS) do
    if not ringItem[g[1]] then
      for q = 2, #g do
        local ok, v = pcall(f, g[q], unit)
        if ok and v ~= nil and not ns.IsSecret(v) then ringItem[g[1]] = g[q]; changed = true; break end
        if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, g[q]) end
      end
      if not ringItem[g[1]] then missing = true end
    end
  end
  if not missing then ringTries = 12 end
  if changed then
    rebuildRT()
    RR = {}
    for _, g in ipairs(RING_ITEMS) do
      if ringItem[g[1]] then RR[#RR + 1] = { g[1], ringItem[g[1]] } end
    end
  end
end

-- franja [lo, hi] de yardas a la que está la unidad: búsqueda binaria por los anillos (si está al
-- alcance de uno, lo está de todos los mayores)
local function ringBand(unit, near)
  local lo, hi = 0, RANGE
  if near == true then hi = NEAR elseif near == false then lo = NEAR end
  local f = #RR > 0 and itemInRange()
  if not f then return lo, hi end
  local a, b = 1, #RR
  while a <= b do
    local m = floor((a + b) / 2)
    local ok, v = pcall(f, RR[m][2], unit)
    if not ok or v == nil or ns.IsSecret(v) then break end
    if v then
      if RR[m][1] < hi then hi = RR[m][1] end
      b = m - 1
    else
      if RR[m][1] > lo then lo = RR[m][1] end
      a = m + 1
    end
  end
  if lo > hi then lo, hi = hi, lo end
  return lo, hi
end

local function gather()
  local obs, seenGuid = {}, {}
  local raw = log and {}
  local nowNear, anyAnon = {}, false
  local lockdown = Call(InCombatLockdown) ~= false
  local function look(unit, plate)
    if not Call(UnitExists, unit) then
      -- existe pero no se puede leer: se apunta qué parte llega secreta, para el registro
      if raw and probe(UnitExists, unit) == "s" then raw[#raw + 1] = "?" .. unit .. "/e" .. probe(UnitGUID, unit) end
      return
    end
    local guid = Call(UnitGUID, unit)
    local npc = npcOf(guid)
    if not npc and plate and probe(UnitGUID, unit) == "s" and not Call(UnitIsPlayer, unit)
      and Call(UnitCanAttack, "player", unit) ~= false then
      -- un enemigo sin nombre (dentro de las mazmorras): cuenta, y si está cerca
      local near = Call(CheckInteractDistance, unit, 4)
      if near ~= nil then near = near and true or false end
      local lvl = Call(UnitLevel, unit)
      if type(lvl) ~= "number" then lvl = nil end
      local cls, el = Call(UnitClassification, unit), nil
      if type(cls) == "string" then
        el = (cls == "elite" or cls == "rareelite" or cls == "worldboss") and 1 or 0
      end
      local pt = Call(UnitPowerType, unit)
      local ma
      if type(pt) == "number" then
        ma = pt == 0 and 1 or 0
        powerSeen[ma] = true
      end
      local fight = Call(UnitAffectingCombat, unit) == true
      local lo, hi
      if not lockdown then
        resolveRings(unit)
        if #RR > 0 then lo, hi = ringBand(unit, near) end
      end
      obs[#obs + 1] = { 0, near, lvl, el, ma, fight or nil, lo, hi }
      anyAnon = true
      if near then nowNear[unit] = { lvl, el, ma } end
      if raw then
        raw[#raw + 1] = "0:" .. bit(near) .. bit(Call(CheckInteractDistance, unit, 3)) .. "L" .. tostring(lvl or "-")
          .. (el == 1 and "e" or el == 0 and "n" or "-") .. "P" .. tostring(type(pt) == "number" and pt or "-")
          .. (fight and "c" or "") .. (lo and ("R%d-%d"):format(lo, hi) or "")
      end
      return
    end
    if not npc or seenGuid[guid] then return end
    seenGuid[guid] = true
    newCopy(guid)
    if Call(UnitIsDead, unit) then markDead(guid, npc); return end
    local near = Call(CheckInteractDistance, unit, 4)
    if near ~= nil then near = near and true or false end
    obs[#obs + 1] = { npc, near }
    if raw then raw[#raw + 1] = npc .. ":" .. bit(near) .. bit(Call(CheckInteractDistance, unit, 3)) end
  end
  for _, unit in ipairs(plateUnits()) do look(unit, true) end
  look("target"); look("focus"); look("mouseover")
  -- muertes sin nombre: la barra que tenías al lado ya no está (o sigue, pero muerta)
  -- solo en combate: fuera de él una barra que se va no es un muerto (uno que se mueve, una puerta)
  local fighting = Call(UnitAffectingCombat, "player") and true or false
  local gone = 0
  if not (fighting or wasFighting) then prevNear = {} end
  wasFighting = fighting
  for unit, k in pairs(prevNear) do
    if not nowNear[unit] and (not Call(UnitExists, unit) or Call(UnitIsDead, unit)) then
      gone = gone + 1
      markDeadAnon(k[1], k[2], k[3])
    end
  end
  if gone > 0 then
    if log then logLine(("D;%.1f;0x%d"):format(GetTime() - log.t0, gone)) end
  end
  prevNear = nowNear
  return obs, platesLive(), raw
end

---------------------------------------------------------------------------
-- Bucle
---------------------------------------------------------------------------
local running = false
local moving = false
local acc, obsAcc = 0, 0
local status = ""
local dispX, dispY, dispT, dirX, dirY, heading
local lastSpeed = 0
local lastEnter, enterWasReload = 0, true
local startedAt, curD = -100, nil
local hintPlates = false
local wasOut = false
local lastRaw
local lastSeenN = 0
local lastError

local function readSpeed()
  local v = Call(GetUnitSpeed, "player")
  if type(v) == "number" then return v, true end
  return moving and SPEED or 0, false
end

-- ¿al aire libre? En casi todas las mazmorras el suelo del motor es el de las salas cerradas:
-- fuera no sabe dónde estás, y al volver dentro empieza por la subzona. Las que traen también el
-- suelo de fuera (D.outdoor: la cala de las Minas, las calles de Stratholme, Zul'Gurub) siguen.
local function outdoors()
  if curD and curD.outdoor then return false end
  local o = Call(IsOutdoors)
  if o ~= nil then return o and true or false end
  local i = Call(IsIndoors)
  if i ~= nil then return not i end
  return false
end

local function tick(dt)
  if outdoors() then
    -- fuera el motor se para, pero al odómetro se le sigue preguntando: la brújula corre sus
    -- lecturas con lo andado y, sin esto, al volver dentro faltaría el camino de fuera
    if odometer then
      local speed, known = readSpeed()
      pcall(odometer, known and speed or nil, dt)
    end
    if not wasOut then wasOut = true end
    prevNear = {}
    estX, bearQ, HOLD.previousFix, HOLD.height = nil, {}, nil, nil
    status = T("motor_out")
    return
  elseif wasOut then
    wasOut = false
    local sub = Call(GetSubZoneText) or ""
    spreadAll(knownName[sub] and sub or nil)
    trail = {}
  end
  local speed, known = readSpeed()
  local isMoving = known and speed > 0.1 or (not known and moving)
  if not known and isMoving then speed = SPEED end
  lastSpeed = isMoving and speed or 0
  local sub = Call(GetSubZoneText) or ""
  lastSub = sub
  obsAcc = obsAcc + dt
  local obs, plates
  if obsAcc >= OBS_EVERY then
    obsAcc = 0
    obs, plates, lastRaw = gather()
    lastSeenN = #obs
    -- solo si las barras sirven: en las mazmorras de Forever no hay enemigos en los datos
    hintPlates = mobs and mobs.n > 0 and not cvarOn("nameplateShowEnemies") or false
  end
  odoX, odoY = nil, nil
  if odometer then
    local ok, dx, dy = pcall(odometer, known and speed or nil, dt)
    if ok and type(dx) == "number" and type(dy) == "number" then
      odoX, odoY = dx, dy
      odoAt = GetTime()
    elseif not isMoving and GetTime() - odoAt < ODO_HOLD then
      -- quieto (en combate el juego no da la velocidad y el odómetro no sabe): no te has movido.
      -- Si no, vuelve a sembrar alrededor de los enemigos y en La Masacre (élites 59-60 por todas
      -- partes) el mapa saltaba de sala en sala mientras peleabas sin moverte
      odoX, odoY = 0, 0
    end
    if odoX then
      HOLD.advanceX, HOLD.advanceY = HOLD.advanceX + odoX, HOLD.advanceY + odoY
      odoSumX, odoSumY, odoSeen = odoSumX + odoX, odoSumY + odoY, true
    end
  end
  stepFilter(dt, isMoving, lastSpeed, sub, obs, plates, Call(IsFalling) and true or false, lastSeenN == 0)
  if obs then
    estimate()
    if plates then learnAlive(obs) end
    if spread and spread < TRAIL_SPREAD then markTrail(estX, estY) end
    if log then
      -- lo que dijo el odómetro desde la línea anterior (para repetir la partida con él)
      if odoSeen then
        logLine(("O;%.1f;%.2f;%.2f"):format(GetTime() - log.t0, odoSumX, odoSumY))
        odoSumX, odoSumY, odoSeen = 0, 0, false
      end
      local sp = Call(GetUnitSpeed, "player")
      logLine(("%.1f;%s;%s;%s;%s;%.1f,%.1f,%.2f,%.0f;%s"):format(GetTime() - log.t0, isMoving and 1 or 0,
        type(sp) == "number" and ("%.1f"):format(sp) or "-", sub, plates and 1 or 0,
        estX or 0, estY or 0, share or 0, spread or 0, table.concat(lastRaw or {}, ",")))
    end
  end
end

local driver = CreateFrame("Frame")
driver:Hide()
driver:SetScript("OnUpdate", function(_, elapsed)
  if not running then return end
  acc = acc + (elapsed or 0)
  if acc < DT then return end
  local dt = min(acc, 0.5)
  acc = 0
  local ok, err = pcall(tick, dt)
  if not ok then
    lastError = err
    if ns.db and ns.db.debug then ns.Print("motor: %s", tostring(err)) end
  end
end)

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_STARTED_MOVING")
events:RegisterEvent("PLAYER_STOPPED_MOVING")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
-- (el registro de combate ya no se puede escuchar: pedirlo es ADDON_ACTION_FORBIDDEN)
pcall(events.RegisterEvent, events, "ENCOUNTER_START")
events:SetScript("OnEvent", function(_, event, a1, a2)
  if event == "PLAYER_STARTED_MOVING" then moving = true
  elseif event == "PLAYER_STOPPED_MOVING" then moving = false
  elseif event == "PLAYER_ENTERING_WORLD" then
    lastEnter = GetTime()
    enterWasReload = (a1 or a2) and true or false   -- al conectar o recargar no estás en la entrada
    -- el localizador pudo arrancar el motor un instante antes de este evento: a la llegada
    if running and not enterWasReload and lastEnter - startedAt < 2 and curD and curD.entry then
      seedEntries(curD, Call(GetSubZoneText) or "")
      trail = {}
      estimate()
    end
  elseif event == "ENCOUNTER_START" and running then
    local enc = tonumber(ns.Plain(a1))
    if enc then
      local hit = M.AnchorBoss(enc)
      if log then logLine(("E;%.1f;%d;%s"):format(GetTime() - log.t0, enc, hit and 1 or 0)) end
    end
  end
end)

-- Empieza un jefe (ENCOUNTER_START dice cuál): estás a unas yardas de su sitio o de su ruta
-- (Data/Bosses.lua). Las hipótesis lejos pierden peso y buena parte pasa a su alrededor.
local BOSS_SIGMA = 25      -- yd: a cuánto del jefe se suele empezar
local BOSS_SEED = 0.4      -- parte de las hipótesis que se ponen a su alrededor
function M.AnchorBoss(enc)
  local data = ns.BossData and mapID and ns.BossData[mapID]
  if not (data and data.bosses and map) then return false end
  local pts = {}
  for _, b in ipairs(data.bosses) do
    if b[1] == enc then
      local at = b[5]
      if (mapID == 2981 or mapID == 3052) and ns.Bosses and ns.Bosses.List then
        for _, mark in ipairs(ns.Bosses.List(mapID)) do
          if mark.enc == enc then at = mark.at break end
        end
      end
      for _, p in ipairs(at or {}) do pts[#pts + 1] = p end
      local path = b[6]
      if type(path) == "table" then
        for k = 1, #path - 2, 3 do pts[#pts + 1] = { path[k], path[k + 1], path[k + 2] } end
      end
    end
  end
  if #pts == 0 then return false end
  HOLD.blind = 0
  local s2 = 2 * BOSS_SIGMA * BOSS_SIGMA
  for i = 1, N do
    local bd
    for q = 1, #pts do
      local p = pts[q]
      local d = (PX[i] - p[1]) ^ 2 + (PY[i] - p[2]) ^ 2
      if not bd or d < bd then bd = d end
    end
    PW[i] = PW[i] * max(0.02, exp(-bd / s2))
  end
  local tot = 0
  for i = 1, N do tot = tot + PW[i] end
  local mean = tot / N
  for _ = 1, floor(N * BOSS_SEED) do
    for _ = 1, 10 do
      local p = pts[random(1, #pts)]
      local px, py = p[1] + gauss() * BOSS_SIGMA * 0.6, p[2] + gauss() * BOSS_SIGMA * 0.6
      local h, a
      for q = 1, #DZ do
        h, a = floorAt(px, py, p[3] + DZ[q], STEP_Z, STEP_Z)
        if h then break end
      end
      if h then
        local k = random(1, N)
        PX[k], PY[k], PZ[k], PA[k], PH[k], PW[k], POFF[k] = px, py, h, a, random() * 2 * pi, mean, 0
        PK[k] = PK[random(1, N)]
        break
      end
    end
  end
  estimate()
  return true
end

---------------------------------------------------------------------------
-- API (mismas devoluciones que ns.Locator.Get)
---------------------------------------------------------------------------
function M.Has(id) return ns.MotorData and ns.MotorData[id] and true or false end

function HOLD.resetMotion()
  HOLD.height, HOLD.floorSince, HOLD.blind = nil, 0, 0
  lastAnon, lastPlates = nil, nil
  bearQ, HOLD.previousFix, hintPlates, lastSpeed, lastError = {}, nil, false, 0, nil
  odoSumX, odoSumY, odoSeen, odoX, odoY = 0, 0, false, nil, nil
end

-- fresh: por la puerta se empieza en la llegada, al recargar en toda la subzona.
function M.Start(id, fresh)
  local D = ns.MotorData and ns.MotorData[id]
  if not D then return false end
  if running and mapID == id then return true end
  if mapID ~= id or not map then
    map = decodeFloor(D)
    mobs = decodeMobs(D)
    buildNames(id, D)
    deadGuid = {}
    zoneUid = nil
    for i = 1, N do PK[i] = NOKILL end
  end
  if fresh == nil then fresh = (GetTime() - lastEnter) < 15 and not enterWasReload end
  aliveQ = fresh and 1 or min(aliveQ, NOT_FRESH_ALIVE)
  if mapID ~= id then powerSeen = {} end
  mapID, curD, startedAt = id, D, GetTime()
  readRange()
  rebuildRT()
  ringNext, ringTries = 0, 0
  if ns.Odometro then ns.Odometro.Start() end
  trail = {}
  prevNear = {}
  local sub = Call(GetSubZoneText) or ""
  -- registro: uno nuevo al entrar por la puerta o en otra instancia; si no, sigue el que había
  if ns.db then
    local L = ns.db.motorLog
    if fresh or not L or L.map ~= id then
      L = { map = id, t0 = GetTime(), lines = {} }
      ns.db.motorLog = L
    end
    log = L
    logLine(("S;%.1f;%d;%s;%g"):format(GetTime() - L.t0, id, fresh and 1 or 0, RANGE))
  end
  if not (fresh and seedEntries(D, sub)) then
    spreadAll(knownName[sub] and sub or nil)
  end
  estX, estY, estZ, spread, share = nil, nil, nil, nil, nil
  HOLD.resetMotion()
  lostT, odoAt, HOLD.lostAt, HOLD.since = 0, -1e9, -1e9, nil
  estimate()
  dispX, dispY, dispT, dirX, dirY, heading = nil, nil, nil, 0, 0, nil
  acc, obsAcc = 0, OBS_EVERY
  wasOut, lastSeenN = false, 0
  running = true
  status = T("motor_calc")
  driver:Show()
  return true
end

function M.Stop()
  running = false
  driver:Hide()
end

-- deja el mapa descodificado de otra instancia (al salir de la mazmorra)
function M.Release()
  M.Stop()
  map, mobs, mapID = nil, nil, nil
end

function M.IsRunning() return running end

-- una posición buena de otra fuente (el localizador por distancias): todas las hipótesis allí
function M.Anchor(x, y, z, sigma)
  if not map or not running or wasOut or outdoors() then return end
  HOLD.blind, HOLD.previousFix = 0, nil
  if estX and abs(estZ - (z or estZ)) < 7 and spread and spread < 2 * (sigma or 5) + 10 and (estX - x) ^ 2 + (estY - y) ^ 2 < (2 * (sigma or 5) + 10) ^ 2 then return end
  seedAround({ x, y, z or estZ or 0 }, max(sigma or 5, 3))
  estimate()
end

function M.Get()
  if not running or not estX then return nil end
  local now = GetTime()
  -- El radio interno y las hipótesis rivales dan una incertidumbre aproximada.
  if now - HOLD.lastEstimate > 2 then status = T("motor_calc"); return nil end
  local sigma = max(3, sqrt(HOLD.radius^2 + max(0, 1 - (share or 0)) * spread * spread))
  sigma = max(sigma, HOLD.blind * 0.6)
  local recent = HOLD.previousFix
  if recent and now - recent.at < 2 then
    local gap = sqrt((estX-recent.x)^2 + (estY-recent.y)^2)
    sigma = max(sigma, min(recent.sig, 10) * 0.6, gap - lastSpeed * (now - recent.at) - recent.sig)
  end
  local fixed = (share or 0) > FIX_SHARE and rival < FIX_RIVAL and now - stableSince >= FIX_STABLE
    and not HOLD.competingFloor and now - HOLD.floorSince >= 1 and sigma <= 25
  local x, y = estX + HOLD.advanceX, estY + HOLD.advanceY
  local m = (ns.Locator and ns.Locator.SmoothFactor and ns.Locator.SmoothFactor()) or 1
  local gap = dispT and min(now - dispT, 0.5) or 0
  if dispX and gap <= 0 then
    -- otra lectura en el mismo fotograma (minimapa, mapa, atlas...): lo mismo, sin tocar nada
  elseif not dispX or now-dispT > 1.5 or (x - dispX) ^ 2 + (y - dispY) ^ 2 > SNAP2 then
    dispX, dispY, dirX, dirY = x, y, 0, 0
  else
    local k = 1 - exp(-gap / (SMOOTH * m))
    local ox, oy = dispX, dispY
    dispX, dispY = dispX + (x - dispX) * k, dispY + (y - dispY) * k
    local kd = 1 - exp(-gap / SMOOTH_DIR)
    dirX = dirX + ((dispX - ox) / gap - dirX) * kd
    dirY = dirY + ((dispY - oy) / gap - dirY) * kd
  end
  dispT = now
  -- rumbo: el del juego si lo da; si no, hacia donde avanza la posición (pantalla -> mundo)
  local facing = Call(GetPlayerFacing) or (ns.Brujula and ns.Brujula.Facing())
  if facing then
    heading = facing
  elseif lastSpeed > 0 and dirX * dirX + dirY * dirY > 1 then
    heading = atan2(-dirX, -dirY)
  end
  if wasOut then status = T("motor_out")
  elseif HOLD.competingFloor then status = T("floor_uncertain")
  elseif hintPlates then status = T("motor_plates")
  elseif fixed then status = T("motor_fixed", floor(sigma + 0.5))
  else status = T("motor_calc") end
  return dispX, dispY, HOLD.height, heading, sigma, fixed, lastSpeed
end

function M.Status()
  if running and estX then M.Get() end
  return status
end

function M.Debug()
  local alive, n = 0, 0
  if mobs then
    for j = 1, mobs.n do
      n = n + 1
      alive = alive + mobs.alive[j]
    end
  end
  return ("motor: mapa %s · %d tiras · enemigos %.0f/%d vivos · dispersión %.1f · grupo %.0f %% · subzona %q"):format(
    tostring(mapID), map and map.runs or 0, alive, n, spread or -1, (share or 0) * 100, lastSub or "")
end

-- Para las pruebas: un paso con lo que se quiera y acceso a las hipótesis
M._Step = function(dt, moving_, speed, sub, obs, plates, falling)
  stepFilter(dt, moving_, speed, sub, obs, plates, falling, not obs or #obs == 0)
  if obs then
    estimate()
    if plates then learnAlive(obs) end
    if spread and spread < TRAIL_SPREAD then markTrail(estX, estY) end
  end
end
M._TruthLike = function(x, y, z)
  if not lastAnon then return nil end
  return anonLikelihood(x, y, z, lastAnon, lastPlates, NOKILL)
end
M._Ambig = function(n)
  if not lastAnon or not map then return nil end
  local ok = 0
  for _ = 1, n do
    local x, y, z = randomCell(nil)
    if x and anonLikelihood(x, y, z, lastAnon, lastPlates, NOKILL) >= 0.5 then ok = ok + 1 end
  end
  return ok / n
end
M._Estimate = function() return estX, estY, estZ, spread, share end
M._Mobs = function() return mobs end
M._gather = function() return gather() end
M._P = function() return PX, PY, PW, N end
M._RT = function() return RT end
M._Map = function() return map end
M._Driver = function() return driver end
M._Events = function() return events end
M._LastError = function() return lastError end
