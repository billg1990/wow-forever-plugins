-- Dungeon Maps · Subzonas
-- Bordes entre las subzonas de una instancia, sus nombres y la subzona en la que estás,
-- remarcada en el ámbar de la interfaz (nunca en rojo). Datos: Data/Zones.lua (tools/zones.py).
--   lines    = { área1, área2, z0, z1, x1, y1, x2, y2, ... }
--   labels   = { área, x, y, z0, z1 }
--   outlines = { área, z0, z1, x1, y1, ... } (cerrado)
-- z0/z1 ya llevan el margen de las plantas: algo se ve si z0 <= z < z1.

local _, ns = ...
local Z = {}
ns.ZoneLayer = Z

Z.stats = {}            -- estilo -> { líneas, nombres, trazos remarcados } del último dibujo
Z.highlightColor = {}   -- estilo -> { r, g, b } del remarcado (para las pruebas)

local HOLD = 2          -- segundos que se mantiene la última subzona al salir de todas
local FADE = 0.3        -- fundido al cambiar de subzona
local MAX_SEGS = 4500
local MAX_NAMES = 60

-- aspecto de los bordes: línea azul claro nítida sobre un resplandor azul (trazos anchos,
-- translúcidos y aditivos) que la separa de cualquier textura; nombres con borde negro
Z.LINE = { color = { 0.72, 0.90, 1.00 }, alpha = 1, thick = 2 }
Z.GLOW = {
  { color = { 0.30, 0.65, 1.00 }, alpha = 0.22, thick = 10, blend = "ADD" },
  { color = { 0.45, 0.78, 1.00 }, alpha = 0.45, thick = 5, blend = "ADD" },
}
Z.NAME = { color = { 0.80, 0.93, 1.00 }, alpha = 1, size = 11, flags = "OUTLINE" }

local last = {}         -- mapa -> { área, momento en que se vio }
local boxes = {}        -- contorno -> { x0, y0, x1, y1, superficie }
local pools = {}

local function now() return (GetTime and GetTime()) or 0 end

local function colors()
  local ui = ns.UI or {}
  return ui.AMBER or { 0.95, 0.78, 0.40 }, ui.INK or { 0.91, 0.87, 0.80 }
end

local function boxOf(o)
  local b = boxes[o]
  if b then return b end
  local x0, y0, x1, y1, a = math.huge, math.huge, -math.huge, -math.huge, 0
  local n = (#o - 3) / 2
  for i = 0, n - 1 do
    local x, y = o[4 + i * 2], o[5 + i * 2]
    if x < x0 then x0 = x end
    if x > x1 then x1 = x end
    if y < y0 then y0 = y end
    if y > y1 then y1 = y end
    local j = (i + 1) % n
    a = a + x * o[5 + j * 2] - o[4 + j * 2] * y
  end
  b = { x0, y0, x1, y1, math.abs(a) / 2 }
  boxes[o] = b
  return b
end

local function inside(o, x, y)
  local n = (#o - 3) / 2
  local hit = false
  local j = n - 1
  for i = 0, n - 1 do
    local xi, yi = o[4 + i * 2], o[5 + i * 2]
    local xj, yj = o[4 + j * 2], o[5 + j * 2]
    if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then hit = not hit end
    j = i
  end
  return hit
end

local function inZ(z, z0, z1)
  return z == nil or (z >= z0 and z < z1)
end

-- subzona en la que cae el punto: la de menor superficie entre las que lo contienen
function Z.Current(mapID, x, y, z)
  local data = ns.Zones and ns.Zones[mapID]
  if not (data and x and y) then return nil end
  local best, bestA
  for _, o in ipairs(data.outlines) do
    if inZ(z, o[2], o[3]) then
      local b = boxOf(o)
      if x >= b[1] and x <= b[3] and y >= b[2] and y <= b[4] and (not bestA or b[5] < bestA) and inside(o, x, y) then
        best, bestA = o[1], b[5]
      end
    end
  end
  if best then
    last[mapID] = { best, now() }
    return best
  end
  local l = last[mapID]
  if l and now() - l[2] <= HOLD then return l[1] end
  return nil
end

-- nombre de una subzona en el idioma del addon (o en inglés si no está traducido)
function Z.Name(mapID, area)
  local data = ns.Zones and ns.Zones[mapID]
  local n = data and data.names[area]
  if not n then return nil end
  return (n[2] and n[2][ns.LOCALE]) or n[1]
end

local function pointInQuad(px, py, r)
  local inside_ = false
  local j = 4
  for i = 1, 4 do
    local xi, yi = r[i * 2 - 1], r[i * 2]
    local xj, yj = r[j * 2 - 1], r[j * 2]
    if ((yi > py) ~= (yj > py)) and (px < (xj - xi) * (py - yi) / (yj - yi) + xi) then inside_ = not inside_ end
    j = i
  end
  return inside_
end

-- la sala en la que estás: la subzona del juego si la da; si no, la de los datos del cliente
-- (Data/Zones.lua) en tu idioma; si no, los nombres internos de las salas (solo en inglés)
function Z.Room(mapID, map, x, y, z)
  local sub = ns.Call(GetSubZoneText)
  if type(sub) == "string" and sub ~= "" then return sub end
  if not (x and y) then return nil end
  local area = Z.Current(mapID, x, y, z)
  if area then return Z.Name(mapID, area) end
  map = map or (ns.Maps and ns.Maps[mapID])
  if ns.LOCALE ~= "enUS" or not (map and map.rooms and z) then return nil end
  local best, bestVol
  for _, r in ipairs(map.rooms) do
    if z >= r[9] - 4 and z <= r[10] + 4 and pointInQuad(x, y, r) then
      local name = map.names and map.names[r[11]]
      if name and name ~= "" then
        local vol = r[10] - r[9]
        if not bestVol or vol < bestVol then best, bestVol = name, vol end
      end
    end
  end
  return best
end

---------------------------------------------------------------------------
-- Dibujo
---------------------------------------------------------------------------
local function poolFor(style, canvas)
  local p = pools[style]
  if not p then
    p = { segs = {}, names = {}, fade = 1 }
    p.layer = CreateFrame("Frame", nil, canvas.frame)
    p.layer:SetAllPoints(canvas.frame)
    pools[style] = p
  end
  if p.layer:GetParent() ~= canvas.frame then
    p.layer:SetParent(canvas.frame)
    p.layer:SetAllPoints(canvas.frame)
  end
  p.layer:SetFrameLevel(canvas.frame:GetFrameLevel() + 1)
  return p
end

function Z.HideAll(style)
  Z.stats[style] = { 0, 0, 0 }
  local p = pools[style]
  if not p then return end
  for _, s in ipairs(p.segs) do s:Hide() end
  for _, t in ipairs(p.names) do t:Hide() end
end

local function mapIDOf(map)
  for id, m in pairs(ns.Maps) do if m == map then return id end end
end

-- style: "world", "paper" o "mini"; x, y, z: tu posición (o nil si no se conoce);
-- round: minimapa redondo (las líneas se recortan al círculo, como Bosses.Draw)
function Z.Draw(style, canvas, x, y, z, round)
  if not (canvas and canvas.map) then Z.HideAll(style) return end
  canvas.zoneID = canvas.zoneID or {}
  local id = canvas.zoneID[canvas.map]
  if id == nil then id = mapIDOf(canvas.map) or false; canvas.zoneID[canvas.map] = id end
  local data = id and ns.Zones and ns.Zones[id]
  if not data or (ns.db and ns.db.zoneBorders == false) then Z.HideAll(style) return end

  local p = poolFor(style, canvas)
  local f = canvas.frame
  local W, H = f:GetWidth() or 0, f:GetHeight() or 0
  local reach = math.sqrt(W * W + H * H) / 2
  -- radio del círculo del minimapa redondo (un poco hacia dentro por el grosor de la línea)
  local R = round and (math.min(W, H) / 2 - 2) or nil
  local amber = colors()
  Z.highlightColor[style] = amber

  -- planta que se muestra: la del filtro, la tuya o la del medio del mapa
  local zv = canvas.zFilter or z or canvas.map.zmid

  -- subzona actual y fundido al cambiar
  local cur = x and Z.Current(id, x, y, z)
  local t = now()
  if cur ~= p.area then p.area, p.since = cur, t end
  local fade = math.min(1, (t - (p.since or t)) / FADE)

  local ns_, nl, nh = 0, 0, 0
  -- sub: subcapa de dibujo (lo de abajo primero); blend: "ADD" para el resplandor
  local function seg(x1, y1, x2, y2, thick, c, alpha, sub, blend)
    if ns_ >= MAX_SEGS then return false end
    local ax, ay = canvas:Project(x1, y1)
    local bx, by = canvas:Project(x2, y2)
    if (math.abs(ax) > reach and math.abs(bx) > reach) or (math.abs(ay) > reach and math.abs(by) > reach) then
      return false
    end
    if R then
      -- recorte al círculo: P(t) = A + t (B - A), |P|² = R² => a t² + 2 b t + c = 0
      if R <= 0 then return false end
      local ddx, ddy = bx - ax, by - ay
      local a = ddx * ddx + ddy * ddy
      local b = ax * ddx + ay * ddy
      local c = ax * ax + ay * ay - R * R
      if a < 1e-9 then
        if c > 0 then return false end
      else
        local disc = b * b - a * c
        if disc <= 0 then return false end
        local sq = math.sqrt(disc)
        local t0, t1 = (-b - sq) / a, (-b + sq) / a
        if t0 < 0 then t0 = 0 end
        if t1 > 1 then t1 = 1 end
        if t0 >= t1 then return false end
        ax, ay, bx, by = ax + ddx * t0, ay + ddy * t0, ax + ddx * t1, ay + ddy * t1
      end
    end
    ns_ = ns_ + 1
    local s = p.segs[ns_]
    if not s then
      s = p.layer:CreateLine(nil, "ARTWORK")
      s:SetColorTexture(1, 1, 1, 1)
      p.segs[ns_] = s
    end
    s:SetStartPoint("CENTER", f, ax, -ay)
    s:SetEndPoint("CENTER", f, bx, -by)
    s:SetDrawLayer("ARTWORK", sub or 0)
    s:SetBlendMode(blend or "BLEND")
    s:SetThickness(thick)
    s:SetVertexColor(c[1], c[2], c[3], alpha)
    s:Show()
    return true
  end
  local function poly(rec, first, thick, c, alpha, sub, blend)
    local n = 0
    for i = first, #rec - 2, 2 do
      if seg(rec[i], rec[i + 1], rec[i + 2], rec[i + 3], thick, c, alpha, sub, blend) then n = n + 1 end
    end
    return n
  end

  -- fronteras entre subzonas: el resplandor azul debajo (trazos anchos que suman luz) y la línea
  -- azul claro nítida encima
  local LN = Z.LINE
  for gi, g in ipairs(Z.GLOW) do
    for _, l in ipairs(data.lines) do
      if inZ(zv, l[3], l[4]) then poly(l, 5, g.thick, g.color, g.alpha, gi, g.blend) end
    end
  end
  for _, l in ipairs(data.lines) do
    if inZ(zv, l[3], l[4]) then nl = nl + (poly(l, 5, LN.thick, LN.color, LN.alpha, 4) > 0 and 1 or 0) end
  end
  -- la subzona actual: halo suave debajo y contorno completo en ámbar, por encima de todo
  if cur then
    for _, o in ipairs(data.outlines) do
      if o[1] == cur and inZ(zv, o[2], o[3]) then
        poly(o, 4, 6, amber, 0.25 * fade, 5)
        nh = nh + poly(o, 4, 2.5, amber, 0.9 * fade, 6)
      end
    end
  end
  for i = ns_ + 1, #p.segs do p.segs[i]:Hide() end

  -- nombres (no en el minimapa)
  local nn = 0
  if style ~= "mini" then
    local seen = {}
    for _, lb in ipairs(data.labels) do
      local area = lb[1]
      local show
      if canvas.zFilter or z then show = inZ(zv, lb[4], lb[5]) else show = not seen[area] end
      if show and nn < MAX_NAMES then
        local dx, dy = canvas:Project(lb[2], lb[3])
        if math.abs(dx) <= W / 2 and math.abs(dy) <= H / 2 then
          seen[area] = true
          nn = nn + 1
          local fs = p.names[nn]
          if not fs then
            fs = p.layer:CreateFontString(nil, "OVERLAY")
            fs:SetShadowOffset(1, -1)
            fs:SetShadowColor(0, 0, 0, 0.9)
            p.names[nn] = fs
          end
          local mine = area == cur
          fs:SetFont(ns.FONT_TEXT or "Fonts\\FRIZQT__.TTF", mine and Z.NAME.size + 2 or Z.NAME.size, Z.NAME.flags)
          local NM = Z.NAME
          local c = mine and amber or NM.color
          fs:SetTextColor(c[1], c[2], c[3], mine and math.max(NM.alpha, fade) or NM.alpha)
          fs:SetText(Z.Name(id, area) or "")
          fs:ClearAllPoints()
          fs:SetPoint("CENTER", f, "CENTER", dx, -dy)
          fs:Show()
        end
      end
    end
  end
  for i = nn + 1, #p.names do p.names[i]:Hide() end
  Z.stats[style] = { nl, nn, nh }
end
