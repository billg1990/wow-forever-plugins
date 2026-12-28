-- Dungeon Maps · Maqueta 3D
-- Vista de la instancia como una maqueta de mesa: cada pieza del mapa va a su altura real y
-- con grosor (copias oscurecidas de la misma pieza bajo ella, así el canto sigue la forma
-- de la sala), en proyección ortográfica con giro y inclinación libres. Con proyección
-- ortográfica una pieza plana se ve como un paralelogramo, que se dibuja exacto con
-- ns.PlaceAffine. El orden de dibujo (de lo lejano a lo cercano) se hace repartiendo las
-- piezas entre marcos por niveles y subcapas.
-- Se usa como un lienzo más (frame, map, Project, FloorWeight, Layout), así los jefes, los
-- aliados y la flecha se dibujan encima igual que en 2D, pasando la altura a Project.

local _, ns = ...
local cos, sin, abs, floor, max, min = math.cos, math.sin, math.abs, math.floor, math.max, math.min

local M3 = {}
M3.__index = M3
ns.Maqueta = M3

local TILE = 533.3333
local CLAMP = "CLAMPTOBLACKADDITIVE"
local BUCKETS = 16          -- marcos de profundidad; cada uno con 16 subcapas
M3.LEVELS = BUCKETS + 2     -- niveles de marco que ocupa la maqueta (para poner cosas encima)
local SHADES = 3            -- copias oscuras bajo cada pieza
local THICK = 6             -- grosor de cada pieza en yardas
local PITCH_MIN, PITCH_MAX = 0.12, 1.30
M3.DEFAULT_YAW, M3.DEFAULT_PITCH = 0.45, 0.88

function M3.New(parent)
  local self = setmetatable({}, M3)
  local f = CreateFrame("Frame", nil, parent)
  f:SetClipsChildren(true)
  self.frame = f
  self.buckets = {}
  for i = 1, BUCKETS do
    local b = CreateFrame("Frame", nil, f)
    b:SetAllPoints(f)
    self.buckets[i] = b
  end
  self.yaw, self.pitch = M3.DEFAULT_YAW, M3.DEFAULT_PITCH
  self.scale, self.ox, self.oy, self.oz = 1, 0, 0, 0
  self.zFilter = nil
  self.pieces, self.terrain, self.portals = {}, {}, {}
  self.pool = {}
  return self
end

local function takeTex(self, parent)
  local tex = table.remove(self.pool)
  if tex then tex:SetParent(parent) else tex = parent:CreateTexture(nil, "ARTWORK") end
  tex:SetTexCoord(0, 1, 0, 1)
  tex:SetRotation(0)
  tex:SetDesaturated(false)
  tex:SetAlpha(1)
  return tex
end

local function release(self, tex)
  tex:Hide()
  self.pool[#self.pool + 1] = tex
end

function M3:SetMap(map)
  if self.map == map then return end
  self.map = map
  for _, p in ipairs(self.pieces) do
    release(self, p.top)
    for _, s in ipairs(p.shades) do release(self, s) end
  end
  for _, t in ipairs(self.terrain) do release(self, t.tex) end
  for _, pt in ipairs(self.portals) do pt.tex:Hide(); pt.on = false end
  self.pieces, self.terrain = {}, {}
  self.sortedFor, self.last = nil, nil
  if not map then return end
  -- espirales de entrada y salida, por encima de todo
  for i, pt in ipairs(map.portals or {}) do
    local slot = self.portals[i]
    if not slot then
      local tex = self.buckets[BUCKETS]:CreateTexture(nil, "OVERLAY", nil, 5)
      tex:SetTexture("Interface\\AddOns\\DungeonMaps\\Media\\Icons")
      tex:SetTexCoord(0.25, 0.5, 0.5, 0.75)
      slot = { tex = tex }
      self.portals[i] = slot
    end
    slot.x, slot.y, slot.z, slot.on = pt[1], pt[2], pt[3], true
  end
  for i = #(map.portals or {}) + 1, #self.portals do self.portals[i].on = false end
  local f = self.buckets[1]
  -- la mesa: el terreno, plano, por debajo de la pieza más baja
  local zLow
  for _, q in ipairs(map.quads or {}) do if not zLow or q[7] < zLow then zLow = q[7] end end
  self.zTable = (zLow or map.zmid or 0) - THICK
  for _, t in ipairs(map.terrain or {}) do
    local tex = takeTex(self, f)
    tex:SetDrawLayer("BACKGROUND", 0)
    tex:SetTexture(t[1], CLAMP, CLAMP)
    tex:SetVertexColor(1, 1, 1)
    self.terrain[#self.terrain + 1] = { tex = tex, x = t[2], y = t[3], ext = t[4] == 1 }
  end
  for _, q in ipairs(map.quads or {}) do
    local phi = -q[6]
    local c, s = cos(phi), sin(phi)
    local p = { x = q[2], y = q[3], w = q[4], h = q[5], z0 = q[7], z1 = q[8], ext = q[9] == 1,
      bx = q[4] * c, by = q[4] * s, ax = -q[5] * s, ay = q[5] * c, shades = {} }
    p.top = takeTex(self, f)
    p.top:SetTexture(q[1], CLAMP, CLAMP)
    p.top:SetVertexColor(1, 1, 1)
    for k = 1, SHADES do
      local tex = takeTex(self, f)
      tex:SetTexture(q[1], CLAMP, CLAMP)
      -- cuanto más abajo, más oscuro: el canto de la sala
      local v = 0.42 - 0.08 * k
      tex:SetVertexColor(v, v * 0.92, v * 0.85)
      p.shades[k] = tex
    end
    self.pieces[#self.pieces + 1] = p
  end
end

-- No hace nada: la maqueta no recorta con máscara (está dentro de un marco recortado)
function M3:SetMask() end

function M3:SetView(yaw, pitch)
  self.yaw = yaw % (2 * math.pi)
  self.pitch = max(PITCH_MIN, min(PITCH_MAX, pitch))
end

-- Encaja la instancia entera en el marco
function M3:Fit()
  local map = self.map
  if not map then return end
  local b = map.focus or map.bounds
  local W, H = self.frame:GetWidth() or 600, self.frame:GetHeight() or 400
  self.ox, self.oy = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2
  local z0, z1
  for _, q in ipairs(map.quads or {}) do
    if not q[9] or q[9] ~= 1 then
      z0 = (not z0 or q[7] < z0) and q[7] or z0
      z1 = (not z1 or q[7] > z1) and q[7] or z1
    end
  end
  self.oz = z0 and (z0 + z1) / 2 or (map.zmid or 0)
  -- lo que hay que ver, ya girado e inclinado (a escala 1): las esquinas del recuadro de la
  -- instancia y las piezas que caen dentro; la escala hace que quepa todo
  local c, s, cp, sp = cos(self.yaw), sin(self.yaw), cos(self.pitch), sin(self.pitch)
  local mu, mv = 1, 1
  local function grow(x, y, z)
    local dx, dy = x - self.ox, y - self.oy
    local u = abs(dx * c - dy * s)
    local v = abs((dx * s + dy * c) * cp - (z - self.oz) * sp)
    if u > mu then mu = u end
    if v > mv then mv = v end
  end
  grow(b[1], b[2], self.oz); grow(b[3], b[2], self.oz); grow(b[1], b[4], self.oz); grow(b[3], b[4], self.oz)
  for _, q in ipairs(map.quads or {}) do
    if q[9] ~= 1 and q[2] >= b[1] and q[2] <= b[3] and q[3] >= b[2] and q[3] <= b[4] then grow(q[2], q[3], q[7]) end
  end
  self.scale = min(W / 2 / mu, H / 2 / mv) * 0.92
end

-- yarda (x este, y sur, z arriba) -> desplazamiento en el marco (y hacia abajo)
function M3:Project(x, y, z)
  local dx, dy = x - self.ox, y - self.oy
  local u = dx * self.c - dy * self.s
  local v = dx * self.s + dy * self.c
  local h = (z or self.oz) - self.oz
  return u * self.scale, (v * self.cp - h * self.sp) * self.scale
end

-- profundidad: mayor = más cerca de quien mira (se dibuja después)
function M3:Depth(x, y, z)
  local dx, dy = x - self.ox, y - self.oy
  local v = dx * self.s + dy * self.c
  return v * self.sp + (z - self.oz) * self.cp
end

-- inversa en el plano de la altura de referencia (para acercar con la rueda hacia el cursor)
function M3:Unproject(px, py)
  local u = px / self.scale
  local v = py / self.scale / max(0.05, self.cp)
  return u * self.c + v * self.s + self.ox, -u * self.s + v * self.c + self.oy
end

-- en la maqueta se ven todas las plantas; con "mi planta", las de encima de ti se vuelven
-- casi transparentes para que no te tapen
function M3:FloorWeight(z0, z1)
  local zf = self.zFilter
  if not zf then return 1 end
  if z0 > zf + 14 then return 0.12 end
  return 1
end

-- reparte las piezas en marcos y subcapas según la profundidad (solo cuando cambia la vista)
function M3:Sort()
  local key = floor(self.yaw * 40) .. ":" .. floor(self.pitch * 40)
  if self.sortedFor == key then return end
  self.sortedFor = key
  local order = {}
  for i, p in ipairs(self.pieces) do
    p.depth = self:Depth(p.x, p.y, p.z0)
    order[i] = p
  end
  table.sort(order, function(a, b) return a.depth < b.depth end)
  local n = #order
  local slots = BUCKETS * 15   -- subcapas -7..7 de ARTWORK en cada marco
  for i, p in ipairs(order) do
    local slot = floor((i - 1) * slots / max(1, n))
    local bucket = self.buckets[floor(slot / 15) + 1]
    local sub = slot % 15 - 7
    p.top:SetParent(bucket)
    p.top:SetDrawLayer("ARTWORK", sub)
    for k, s in ipairs(p.shades) do
      s:SetParent(bucket)
      s:SetDrawLayer("BORDER", min(7, max(-8, sub - k + 1)))
    end
  end
end

function M3:Layout()
  local f = self.frame
  local W, H = f:GetWidth(), f:GetHeight()
  if not W or W <= 0 or not self.map then return end
  local base = f:GetFrameLevel()
  if self.baseLevel ~= base then
    self.baseLevel = base
    for i, b in ipairs(self.buckets) do b:SetFrameLevel(base + i) end
  end
  self.c, self.s = cos(self.yaw), sin(self.yaw)
  self.cp, self.sp = cos(self.pitch), sin(self.pitch)
  -- el atlas redibuja en cada fotograma: si nada ha cambiado, no se recoloca nada
  local dimNow = ns.Canvas.ExteriorAlpha(self)
  local portalsOn = not (ns.db and ns.db.portals == false)
  local st = self.last or {}
  if st.map == self.map and st.yaw == self.yaw and st.pitch == self.pitch and st.scale == self.scale
      and st.ox == self.ox and st.oy == self.oy and st.oz == self.oz and st.zf == self.zFilter
      and st.W == W and st.H == H and st.dim == dimNow and st.portals == portalsOn then
    return
  end
  self.last = { map = self.map, yaw = self.yaw, pitch = self.pitch, scale = self.scale, ox = self.ox, oy = self.oy,
    oz = self.oz, zf = self.zFilter, W = W, H = H, dim = dimNow, portals = portalsOn }
  self:Sort()
  local sc, c, s, cp = self.scale, self.c, self.s, self.cp
  local reachX, reachY = W / 2, H / 2
  local dim = dimNow
  -- eje de la imagen (en yardas del suelo) -> eje en el marco
  local function axis(ax, ay)
    local u = ax * c - ay * s
    local v = ax * s + ay * c
    return u * sc, v * cp * sc
  end
  local function onScreen(dx, dy, half)
    return abs(dx) - half <= reachX and abs(dy) - half <= reachY
  end

  for _, t in ipairs(self.terrain) do
    local dx, dy = self:Project(t.x, t.y, self.zTable)
    local half = TILE * sc * 0.75
    if not onScreen(dx, dy, half) then
      t.tex:Hide()
    else
      local ax, ay = axis(TILE, 0)
      local bx, by = axis(0, TILE)
      ns.PlaceAffine(t.tex, f, dx, dy, ax, ay, bx, by)
      t.tex:SetAlpha(t.ext and dim or 1)
      t.tex:Show()
    end
  end

  local step = THICK / SHADES * self.sp * sc
  for _, p in ipairs(self.pieces) do
    local dx, dy = self:Project(p.x, p.y, p.z0)
    local half = (p.w > p.h and p.w or p.h) * sc * 0.75 + THICK * sc
    local wgt = self:FloorWeight(p.z0, p.z1)
    if not onScreen(dx, dy, half) then
      p.top:Hide()
      for _, sh in ipairs(p.shades) do sh:Hide() end
    else
      local ax, ay = axis(p.ax, p.ay)
      local bx, by = axis(p.bx, p.by)
      local alpha = wgt * (p.ext and dim or 1)
      ns.PlaceAffine(p.top, f, dx, dy, ax, ay, bx, by)
      p.top:SetAlpha(alpha)
      p.top:Show()
      -- canto: con la planta casi vertical (vista desde arriba) no se ve y se ahorra
      local showSides = step >= 0.6 and wgt >= 1
      for k, sh in ipairs(p.shades) do
        if showSides then
          ns.PlaceAffine(sh, f, dx, dy + step * k, ax, ay, bx, by)
          sh:SetAlpha(alpha)
          sh:Show()
        else
          sh:Hide()
        end
      end
    end
  end
  self:LayoutPortals()
end

-- (dentro de Layout, al final) espirales
function M3:LayoutPortals()
  local show = not (ns.db and ns.db.portals == false)
  local W, H = self.frame:GetWidth() or 0, self.frame:GetHeight() or 0
  for _, pt in ipairs(self.portals) do
    if pt.on and show then
      local dx, dy = self:Project(pt.x, pt.y, pt.z)
      if abs(dx) <= W / 2 and abs(dy) <= H / 2 then
        pt.tex:ClearAllPoints()
        pt.tex:SetPoint("CENTER", self.frame, "CENTER", dx, -dy)
        pt.tex:SetSize(24, 24)
        pt.tex:SetAlpha(self:FloorWeight(pt.z - 4, pt.z + 4) < 1 and 0.45 or 1)
        pt.tex:Show()
      else
        pt.tex:Hide()
      end
    else
      pt.tex:Hide()
    end
  end
end

-- Altura del suelo bajo un punto (la pieza más alta que lo cubre y no está por encima de z):
-- para dejar los iconos que no traen altura sobre su sala
function M3:GroundAt(x, y, z)
  local best
  for _, p in ipairs(self.pieces) do
    if abs(x - p.x) <= p.w * 0.6 and abs(y - p.y) <= p.h * 0.6 and (not z or p.z0 <= z + 4) then
      if not best or p.z0 > best then best = p.z0 end
    end
  end
  return best or self.oz
end
