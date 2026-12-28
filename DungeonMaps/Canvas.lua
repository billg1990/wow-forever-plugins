-- Dungeon Maps · Lienzo
-- Dibuja la geometría de una instancia (terreno y teselas interiores, sin contornos)
-- dentro de un marco, con escala, centro y rotación libres. Lo usan el minimapa, el mapa
-- del mundo y el atlas.

local _, ns = ...
local cos, sin, sqrt, abs = math.cos, math.sin, math.sqrt, math.abs

local Canvas = {}
Canvas.__index = Canvas
ns.Canvas = Canvas

local TILE = 533.3333
local CLAMP = "CLAMPTOBLACKADDITIVE"
local BG_R, BG_G, BG_B = 20 / 255, 16 / 255, 13 / 255   -- fondo del mapa (el de las miniaturas)

-- Coloca una textura como paralelogramo: centro (dx, dy) en píxeles desde el centro del
-- marco (y hacia abajo); ax, ay = eje de las columnas de la imagen (s) y bx, by = eje de
-- las filas (t), ambos de longitud completa en píxeles. Usa el rectángulo envolvente y
-- SetTexCoord de 8 valores; fuera de la imagen la textura queda transparente.
local function placeAffine(tex, frame, dx, dy, ax, ay, bx, by)
  local ex = (abs(ax) + abs(bx)) / 2
  local ey = (abs(ay) + abs(by)) / 2
  local det = ax * by - ay * bx
  if det == 0 then tex:Hide() return end
  -- p = (s-0.5)*a + (t-0.5)*b  ->  s, t
  local function st(px, py)
    return (px * by - py * bx) / det + 0.5, (ax * py - ay * px) / det + 0.5
  end
  local ulS, ulT = st(-ex, -ey)
  local llS, llT = st(-ex, ey)
  local urS, urT = st(ex, -ey)
  local lrS, lrT = st(ex, ey)
  tex:ClearAllPoints()
  tex:SetPoint("CENTER", frame, "CENTER", dx, -dy)
  tex:SetSize(2 * ex, 2 * ey)
  tex:SetTexCoord(ulS, ulT, llS, llT, urS, urT, lrS, lrT)
end
ns.PlaceAffine = placeAffine

-- style: "paper" (atlas de pergamino), "world" (dentro del mapa del mundo) o "mini" (minimapa)
-- Espiral azul de entrada/salida (Media/Icons.tga, celda columna 1 fila 2), tamaño fijo en
-- pantalla según el estilo, girando despacio como la del juego
local ICONS = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"
local PORTAL_PX = { world = 26, paper = 24, mini = 15 }

local function newPortalTexture(f)
  local tex = f:CreateTexture(nil, "OVERLAY", nil, 5)
  tex:SetTexture(ICONS)
  tex:SetTexCoord(0.25, 0.5, 0.5, 0.75)
  local ok, ag = pcall(tex.CreateAnimationGroup, tex)
  if ok and ag then
    local spin = ag:CreateAnimation("Rotation")
    if spin then
      spin:SetDegrees(-360)
      spin:SetDuration(7)
      ag:SetLooping("REPEAT")
      ag:Play()
    end
  end
  return tex
end

function Canvas.New(parent, style)
  local self = setmetatable({}, Canvas)
  local f = CreateFrame("Frame", nil, parent)
  f:SetClipsChildren(true)
  self.frame = f
  self.style = style
  self.scale = 1          -- píxeles por yarda
  self.ox, self.oy = 0, 0 -- yarda de pantalla en el centro del marco
  self.rot = 0            -- rotación del mapa (rad, horaria) para minimapa giratorio
  self.terrain, self.quads, self.lines, self.portals = {}, {}, {}, {}
  self.extRects = {}
  self.zFilter = nil
  self.alpha = 1
  return self
end

-- opacidad de lo que no es la instancia (opción exteriorAlpha: 0,1 a 1; 1 = sin atenuar)
function Canvas:ExteriorAlpha()
  local v = tonumber(ns.db and ns.db.exteriorAlpha) or 0.35
  if v < 0.1 then v = 0.1 elseif v > 1 then v = 1 end
  return v
end

-- Pone a la textura la máscara indicada (o ninguna). La textura recuerda en dmMask cuál
-- lleva, para no añadir dos veces la misma al reutilizarla ni dejarle una vieja puesta.
local function setTexMask(tex, mask)
  if tex.dmMask == mask then return end
  if tex.dmMask then pcall(tex.RemoveMaskTexture, tex, tex.dmMask) end
  if mask then pcall(tex.AddMaskTexture, tex, mask) end
  tex.dmMask = mask
end

-- colores reales del juego, sin filtros, en todos los estilos
local function tint(tex)
  tex:SetDesaturated(false)
  tex:SetVertexColor(1, 1, 1)
end

function Canvas:SetMap(map)
  if self.map == map then return end
  self.map = map
  local f = self.frame
  -- reutiliza texturas ya creadas
  self.poolT = self.poolT or {}
  self.poolQ = self.poolQ or {}
  self.poolL = self.poolL or {}
  self.poolP = self.poolP or {}
  self.poolE = self.poolE or {}
  for _, r in ipairs(self.extRects or {}) do r.tex:Hide(); table.insert(self.poolE, r.tex) end
  self.extRects = {}
  for _, pt in ipairs(self.portals or {}) do pt.tex:Hide(); table.insert(self.poolP, pt.tex) end
  for _, t in ipairs(self.terrain) do t.tex:Hide(); table.insert(self.poolT, t.tex) end
  for _, q in ipairs(self.quads) do q.tex:Hide(); table.insert(self.poolQ, q.tex) end
  for _, l in ipairs(self.lines) do l.line:Hide(); table.insert(self.poolL, l.line) end
  self.terrain, self.quads, self.lines, self.portals = {}, {}, {}, {}
  if not map then return end
  for _, pt in ipairs(map.portals or {}) do
    local tex = table.remove(self.poolP) or newPortalTexture(f)
    setTexMask(tex, self.mask)
    self.portals[#self.portals + 1] = { tex = tex, x = pt[1], y = pt[2], z = pt[3] }
  end

  for _, t in ipairs(map.terrain or {}) do
    local tex = table.remove(self.poolT) or f:CreateTexture(nil, "BACKGROUND", nil, 1)
    tex:SetTexture(t[1], CLAMP, CLAMP)
    tex:SetTexCoord(0, 1, 0, 1)
    tex:SetRotation(0)
    tint(tex, self.style)
    tex:SetAlpha(1)
    setTexMask(tex, self.mask)
    self.terrain[#self.terrain + 1] = { tex = tex, x = t[2], y = t[3], ext = t[4] == 1 }
  end
  -- celdas exteriores de las teselas mixtas: velo del color del fondo encima de todo
  for _, e in ipairs(map.ext or {}) do
    local tex = table.remove(self.poolE) or f:CreateTexture(nil, "ARTWORK", nil, 7)
    tex:SetDrawLayer("ARTWORK", 7)
    tex:SetTexture("Interface\\Buttons\\WHITE8X8", CLAMP, CLAMP)   -- recortable al girar el minimapa
    tex:SetVertexColor(BG_R, BG_G, BG_B)
    setTexMask(tex, self.mask)
    self.extRects[#self.extRects + 1] = { tex = tex, x = e[1], y = e[2], w = e[3], h = e[4] }
  end
  for i, q in ipairs(map.quads or {}) do
    local tex = table.remove(self.poolQ) or f:CreateTexture(nil, "ARTWORK")
    -- los rellenos de los pasos entre zonas (décimo campo = 1, tools/fill_gaps.py) van por
    -- debajo de todas las teselas del juego
    tex:SetDrawLayer("ARTWORK", q[10] == 1 and -8 or math.min(7, math.floor((i - 1) / 64) - 8 + 1))
    tex:SetTexture(q[1], CLAMP, CLAMP)
    tex:SetRotation(0)
    tint(tex, self.style)
    setTexMask(tex, self.mask)
    -- ejes de la imagen en yardas de pantalla: b = filas (ancho w), a = columnas (alto h),
    -- la imagen del juego va transpuesta respecto a la pantalla
    local phi = -q[6]
    local c, s = cos(phi), sin(phi)
    self.quads[#self.quads + 1] = { tex = tex, x = q[2], y = q[3], w = q[4], h = q[5], ang = q[6],
      bx = q[4] * c, by = q[4] * s, ax = -q[5] * s, ay = q[5] * c, z0 = q[7], z1 = q[8], ext = q[9] == 1 }
  end
end

function Canvas:SetMask(mask)
  if self.mask == mask then return end
  for _, t in ipairs(self.terrain) do setTexMask(t.tex, mask) end
  for _, q in ipairs(self.quads) do setTexMask(q.tex, mask) end
  for _, pt in ipairs(self.portals) do setTexMask(pt.tex, mask) end
  for _, r in ipairs(self.extRects or {}) do setTexMask(r.tex, mask) end
  -- las de las reservas también: al quitar la máscara no se queda ninguna con la vieja
  for _, pool in ipairs({ self.poolT, self.poolQ, self.poolP, self.poolE }) do
    for _, tex in ipairs(pool) do setTexMask(tex, mask) end
  end
  self.mask = mask
end

-- Proyección de una yarda de pantalla al marco (desplazamiento desde el centro, y hacia abajo).
-- La altura (tercer valor) no cuenta en el plano; la usa la maqueta 3D (Maqueta.lua).
function Canvas:Project(x, y)
  local dx, dy = (x - self.ox) * self.scale, (y - self.oy) * self.scale
  if self.rot ~= 0 then
    local c, s = self.rc, self.rs
    dx, dy = dx * c - dy * s, dx * s + dy * c
  end
  return dx, dy
end

-- Yarda de pantalla bajo un desplazamiento del marco (inversa de Project)
function Canvas:Unproject(dx, dy)
  if self.rot ~= 0 then
    local c, s = self.rc, self.rs
    dx, dy = dx * c + dy * s, -dx * s + dy * c
  end
  return dx / self.scale + self.ox, dy / self.scale + self.oy
end

-- nivel de visibilidad según la planta: 1 = plena, 0 = oculta, intermedio = atenuada
function Canvas:FloorWeight(z0, z1)
  local zf = self.zFilter
  if not zf then return 1 end
  if z1 >= zf - 9 and z0 <= zf + 14 then return 1 end
  return self.style == "mini" and 0 or 0.12
end

function Canvas:Layout()
  local f = self.frame
  local W, H = f:GetWidth(), f:GetHeight()
  if not W or W <= 0 then return end
  self.rc, self.rs = cos(self.rot), sin(self.rot)
  local reach = sqrt(W * W + H * H) / 2
  local sc = self.scale
  local rot = self.rot
  local dim = self:ExteriorAlpha()

  for _, t in ipairs(self.terrain) do
    local dx, dy = self:Project(t.x, t.y)
    local half = TILE * sc * 0.75
    if abs(dx) - half > reach or abs(dy) - half > reach then
      t.tex:Hide()
    else
      local L = TILE * sc
      if rot == 0 then
        t.tex:ClearAllPoints()
        t.tex:SetPoint("CENTER", f, "CENTER", dx, -dy)
        t.tex:SetSize(L, L)
        t.tex:SetTexCoord(0, 1, 0, 1)
      else
        local c, s = self.rc, self.rs
        -- columnas -> este (L,0), filas -> sur (0,L), rotados con el mapa
        placeAffine(t.tex, f, dx, dy, L * c, L * s, -L * s, L * c)
      end
      t.tex:SetAlpha(t.ext and dim or 1)
      t.tex:Show()
    end
  end

  for _, q in ipairs(self.quads) do
    local wgt = self:FloorWeight(q.z0, q.z1)
    local dx, dy = self:Project(q.x, q.y)
    local half = (q.w > q.h and q.w or q.h) * sc * 0.75
    if wgt <= 0 or abs(dx) - half > reach or abs(dy) - half > reach then
      q.tex:Hide()
    else
      local ax, ay, bx, by = q.ax * sc, q.ay * sc, q.bx * sc, q.by * sc
      if rot ~= 0 then
        local c, s = self.rc, self.rs
        ax, ay = ax * c - ay * s, ax * s + ay * c
        bx, by = bx * c - by * s, bx * s + by * c
      end
      if ns.db and ns.db.rotateMode == "rotation" then
        -- alternativa: SetRotation sobre la textura transpuesta
        q.tex:ClearAllPoints()
        q.tex:SetPoint("CENTER", f, "CENTER", dx, -dy)
        q.tex:SetSize(q.w * sc, q.h * sc)
        q.tex:SetTexCoord(0, 0, 1, 0, 0, 1, 1, 1)
        q.tex:SetRotation(q.ang - rot)
      else
        placeAffine(q.tex, f, dx, dy, ax, ay, bx, by)
      end
      q.tex:SetAlpha(self.alpha * wgt * (q.ext and dim or 1))
      q.tex:Show()
    end
  end

  -- velo sobre las celdas exteriores de las teselas mixtas (alpha 1 - dim: igual que atenuarlas)
  for _, r in ipairs(self.extRects) do
    local dx, dy = self:Project(r.x + r.w / 2, r.y + r.h / 2)
    local half = (r.w > r.h and r.w or r.h) * sc * 0.75
    if dim >= 1 or abs(dx) - half > reach or abs(dy) - half > reach then
      r.tex:Hide()
    else
      local ax, ay, bx, by = r.w * sc, 0, 0, r.h * sc
      if rot ~= 0 then
        local c, s = self.rc, self.rs
        ax, ay = ax * c, ax * s
        bx, by = -by * s, by * c
      end
      placeAffine(r.tex, f, dx, dy, ax, ay, bx, by)
      r.tex:SetAlpha(1 - dim)
      r.tex:Show()
    end
  end

  -- espirales de entrada/salida (opción "portals"); en otras plantas, atenuadas
  local showPortals = not (ns.db and ns.db.portals == false)
  local psize = PORTAL_PX[self.style] or 24
  for _, pt in ipairs(self.portals) do
    local wgt = self:FloorWeight(pt.z - 4, pt.z + 4)
    local dx, dy = self:Project(pt.x, pt.y)
    if not showPortals or wgt <= 0 or abs(dx) > reach or abs(dy) > reach then
      pt.tex:Hide()
    else
      pt.tex:ClearAllPoints()
      pt.tex:SetPoint("CENTER", f, "CENTER", dx, -dy)
      pt.tex:SetSize(psize, psize)
      pt.tex:SetAlpha(wgt < 1 and 0.45 or 1)
      pt.tex:Show()
    end
  end

  for _, l in ipairs(self.lines) do
    local wgt = self:FloorWeight(l.z0, l.z1)
    local x1, y1 = self:Project(l.x1, l.y1)
    local x2, y2 = self:Project(l.x2, l.y2)
    if wgt <= 0 or (abs(x1) > reach and abs(x2) > reach) or (abs(y1) > reach and abs(y2) > reach) then
      l.line:Hide()
    else
      l.line:SetStartPoint("CENTER", f, x1, -y1)
      l.line:SetEndPoint("CENTER", f, x2, -y2)
      l.line:SetThickness(sc > 2 and 2 or 1.2)
      l.line:SetAlpha(0.55 * wgt)
      l.line:Show()
    end
  end
end
