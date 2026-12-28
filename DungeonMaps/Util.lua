-- Dungeon Maps · utilidades comunes
local ADDON, ns = ...

ns.NAME = "Dungeon Maps"
ns.VERSION = "1.8.2"

-- Los datos (Data/*.lua) se cargan antes; si faltan, el addon sigue funcionando sin mapas
ns.Maps = ns.Maps or {}
ns.Anchors = ns.Anchors or {}
ns.BossData = ns.BossData or {}

-- «Nivel 52-60» (o «Nivel 60») de una instancia (Data/Levels.lua); nil si no se sabe
function ns.LevelText(id)
  local lv = ns.Levels and id and ns.Levels[id]
  if not lv then return nil end
  if lv[1] == lv[2] then return ns.T("lvl_one", lv[1]) end
  return ns.T("lvl_range", lv[1], lv[2])
end

-- Paleta del cartógrafo
ns.INK       = { 0.24, 0.16, 0.09 }   -- tinta sepia oscura
ns.INK_SOFT  = { 0.42, 0.31, 0.19 }
ns.INK_RED   = { 0.62, 0.09, 0.06 }   -- tinta roja "estás aquí"
ns.PAPER     = { 0.93, 0.86, 0.70 }
ns.PAPER_DK  = { 0.80, 0.70, 0.52 }
ns.SEPIA     = { 0.92, 0.80, 0.58 }   -- tinte para las teselas del juego
ns.FONT_TITLE = ns.FONT_OVERRIDE or "Fonts\\MORPHEUS.TTF"
ns.FONT_TEXT  = ns.FONT_OVERRIDE or "Fonts\\FRIZQT__.TTF"

function ns.IsSecret(v)
  local issecretvalue = issecretvalue
  if not issecretvalue then return false end
  local ok, r = pcall(issecretvalue, v)
  return (not ok) or (r and true or false)
end

-- ¿Se puede leer esta tabla? En campo de batalla el juego da algunas (la lista de barras de nombre)
-- que no se pueden recorrer desde un addon: ipairs sobre ellas es un error en cada lectura.
function ns.Open(t)
  local f = canaccesstable
  if type(f) ~= "function" then return true end
  local ok, r = pcall(f, t)
  return ok and r and true or false
end

-- Devuelve v solo si es legible (no secreto, y si es una tabla, que se pueda leer)
function ns.Plain(v)
  if ns.IsSecret(v) then return nil end
  if type(v) == "table" and not ns.Open(v) then return nil end
  return v
end

-- Llama a fn de forma protegida y devuelve solo valores legibles
function ns.Call(fn, ...)
  if type(fn) ~= "function" then return nil end
  local ok, a, b, c, d, e, f, g, h, i, j = pcall(fn, ...)
  if not ok then return nil end
  local P = ns.Plain
  return P(a), P(b), P(c), P(d), P(e), P(f), P(g), P(h), P(i), P(j)
end

-- Piezas de la interfaz de Forever (Data/ForeverArt.lua, hojas TGA de Media): el cliente no deja
-- pedir sus atlas por nombre, así que se pintan desde las hojas del addon por coordenadas.
-- Devuelve false si la pieza no está (y el que llama usa su respaldo).
function ns.SetForeverArt(tex, name)
  local p = tex and ns.ForeverArt and ns.ForeverArt[name]
  if not p then return false end
  tex:SetTexture(p[1])
  tex:SetTexCoord(p[2], p[3], p[4], p[5])
  return true
end

-- lo mismo que da C_Texture.GetAtlasInfo: archivo, coordenadas y tamaño de la pieza
function ns.ForeverArtInfo(name)
  local p = ns.ForeverArt and ns.ForeverArt[name]
  if not p then return nil end
  return { file = p[1], leftTexCoord = p[2], rightTexCoord = p[3], topTexCoord = p[4],
    bottomTexCoord = p[5], width = p[6], height = p[7] }
end

-- parte de una pieza: fracciones (x0, y0, x1, y1) de su rectángulo
function ns.SetForeverArtPart(tex, name, x0, y0, x1, y1)
  local p = tex and ns.ForeverArt and ns.ForeverArt[name]
  if not p then return false end
  local l, r, t, b = p[2], p[3], p[4], p[5]
  tex:SetTexture(p[1])
  tex:SetTexCoord(l + (r - l) * x0, l + (r - l) * x1, t + (b - t) * y0, t + (b - t) * y1)
  return true
end

function ns.Print(msg, ...)
  if select("#", ...) > 0 then msg = msg:format(...) end
  DEFAULT_CHAT_FRAME:AddMessage("|cffc8a46e[Dungeon Maps]|r " .. msg)
end

-- Mundo (X norte, Y oeste) <-> pantalla del mapa (x este, y sur), en yardas
function ns.WorldToScreen(X, Y) return -Y, -X end
function ns.ScreenToWorld(x, y) return -y, -x end

-- Un solo criterio para los puntos del jugador, del grupo y del filtro.
-- Los planos pueden terminar unos metros antes del portal o de una rampa.
function ns.ValidPoint(map, x, y, z)
  local b = map and map.bounds
  return b and type(x) == "number" and type(y) == "number" and type(z) == "number"
    and math.abs(z) < 5000 and x >= b[1] - 25 and x <= b[3] + 25
    and y >= b[2] - 25 and y <= b[4] + 25
end

function ns.UnitPoint(unit, id, map)
  local X, Y, Z, inst = ns.Call(UnitPosition, unit)
  if inst ~= id or type(X) ~= "number" or type(Y) ~= "number" then return end
  if X == 0 and Y == 0 and Z == 0 then return end
  local x, y = ns.WorldToScreen(X, Y)
  if ns.ValidPoint(map, x, y, Z) then return x, y, Z end
end

-- ¿Cae el punto sobre la geometría del mapa? Sobre una pieza (en planta y altura) o sobre una
-- tesela de terreno: la misma regla que inside() de tools/find_bosses.py
function ns.MapContains(map, x, y, z)
  if not (map and x and y) then return false end
  z = z or 0
  for _, t in ipairs(map.terrain or {}) do
    if math.abs(x - t[2]) <= 267 and math.abs(y - t[3]) <= 267 then return true end
  end
  for _, q in ipairs(map.quads or {}) do
    local r = math.max(q[4], q[5]) * 0.75
    if math.abs(x - q[2]) <= r and math.abs(y - q[3]) <= r and z >= q[7] - 12 and z <= q[8] + 12 then return true end
  end
  return false
end

-- En campo de batalla y en arena el addon se aparta: el juego ya da allí el mapa, tu posición y
-- la de los tuyos, y algunas de sus tablas no se pueden leer desde un addon (con 40 barras de
-- nombre, miles de errores). Se mira una vez por fotograma como mucho.
local SLEEP = { pvp = true, arena = true }
local sleepAt, sleeping = nil, false
function ns.Asleep()
  local t = GetTime and GetTime() or 0
  if t ~= sleepAt then
    sleepAt = t
    local _, kind = ns.Call(GetInstanceInfo)
    sleeping = SLEEP[kind] or false
  end
  return sleeping
end

-- Instancia actual con datos de mapa (en campo de batalla y arena, ninguna: ver ns.Asleep)
function ns.CurrentInstance()
  local name, instanceType, _, _, _, _, _, instanceID = ns.Call(GetInstanceInfo)
  if not instanceID or instanceType == "none" or not instanceType then return nil end
  if SLEEP[instanceType] then return nil, nil, instanceType end
  if ns.Maps and ns.Maps[instanceID] then return instanceID, ns.Maps[instanceID], instanceType end
  return nil, nil, instanceType
end

-- Pequeña cola de eventos interna
ns.callbacks = {}
function ns.On(event, fn)
  ns.callbacks[event] = ns.callbacks[event] or {}
  table.insert(ns.callbacks[event], fn)
end
function ns.Fire(event, ...)
  for _, fn in ipairs(ns.callbacks[event] or {}) do
    local ok, err = pcall(fn, ...)
    if not ok and ns.db and ns.db.debug then ns.Print("%s: %s", event, tostring(err)) end
  end
end

-- Flecha del jugador al estilo de la del juego (plateada, contorno oscuro y gema azul),
-- dibujada con líneas y un círculo enmascarado: no depende de ninguna textura del cliente.
-- Rotación: rumbo en radianes (0 = norte, antihorario), igual que GetPlayerFacing.
-- Devuelve un objeto con SetRotation, Show y Hide.
local ARROW_SHAPE = {                  -- puntas en unidades del tamaño (y hacia arriba)
  tip = { 0, 0.50 }, left = { -0.34, -0.40 }, notch = { 0, -0.18 }, right = { 0.34, -0.40 },
}
-- color de la clase del jugador (gris claro si el juego no lo da)
function ns.PlayerClassColor()
  local _, class = ns.Call(UnitClass, "player")
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then return c.r, c.g, c.b end
  return 0.85, 0.85, 0.9
end

-- Sin ajuste a la rejilla de píxeles: la flecha se desliza y gira sin saltos de un píxel
local function noSnap(t)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  return t
end

-- fill = color del relleno {r, g, b} (nil = plateado del juego)
local function buildDrawnArrow(parent, size, fillColor)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(size, size)
  f:SetPoint("CENTER")
  local sh = ARROW_SHAPE
  local INSET = 0.86                   -- el relleno algo hacia dentro: el contorno lo cubre
  local tipX, tipY = sh.tip[1] * size * INSET, sh.tip[2] * size * INSET
  -- relleno: abanico de líneas desde la punta hasta la base (izquierda -> muesca -> derecha)
  local base = {}
  local N = 7
  for i = 0, N do
    local k = i / N
    base[#base + 1] = { sh.left[1] + (sh.notch[1] - sh.left[1]) * k, sh.left[2] + (sh.notch[2] - sh.left[2]) * k }
  end
  for i = 1, N do
    local k = i / N
    base[#base + 1] = { sh.notch[1] + (sh.right[1] - sh.notch[1]) * k, sh.notch[2] + (sh.right[2] - sh.notch[2]) * k }
  end
  local fill = {}
  for i, b in ipairs(base) do
    local l = noSnap(f:CreateLine(nil, "OVERLAY", nil, 2))
    -- sombreado: el lado izquierdo un poco más claro, como el arte del juego
    if fillColor then
      local k = (b[1] < 0) and 1 or 0.78
      l:SetColorTexture(fillColor[1] * k, fillColor[2] * k, fillColor[3] * k, 1)
    else
      local shade = (b[1] < 0) and 0.95 or 0.78
      l:SetColorTexture(shade, shade, shade * 1.03, 1)
    end
    l:SetThickness(math.max(2, size * 0.075))
    fill[i] = { line = l, x = b[1] * size * INSET, y = b[2] * size * INSET }
  end
  -- contorno
  local outlinePts = { sh.tip, sh.left, sh.notch, sh.right }
  local outline = {}
  for i = 1, 4 do
    local a, b = outlinePts[i], outlinePts[i % 4 + 1]
    local l = noSnap(f:CreateLine(nil, "OVERLAY", nil, 4))
    l:SetColorTexture(0.08, 0.08, 0.1, 0.95)
    l:SetThickness(math.max(1.5, size * 0.06))
    outline[i] = { line = l, x1 = a[1] * size, y1 = a[2] * size, x2 = b[1] * size, y2 = b[2] * size }
  end
  -- gema azul
  local gem = noSnap(f:CreateTexture(nil, "OVERLAY", nil, 6))
  gem:SetTexture("Interface\\Buttons\\WHITE8X8")
  if fillColor then gem:SetVertexColor(1, 1, 1, 1) else gem:SetVertexColor(0.25, 0.45, 0.95, 1) end
  gem:SetSize(size * 0.16, size * 0.16)
  local gm = f:CreateMaskTexture()
  gm:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  gm:SetAllPoints(gem)
  gem:AddMaskTexture(gm)
  local gemX, gemY = 0, -0.05 * size

  local arrow = { root = f }
  function arrow:SetRotation(r)
    local c, s = math.cos(r), math.sin(r)
    local function rot(x, y) return x * c - y * s, x * s + y * c end
    local tx, ty = rot(tipX, tipY)
    for _, p in ipairs(fill) do
      local bx, by = rot(p.x, p.y)
      p.line:SetStartPoint("CENTER", f, tx, ty)
      p.line:SetEndPoint("CENTER", f, bx, by)
    end
    for _, o in ipairs(outline) do
      local x1, y1 = rot(o.x1, o.y1)
      local x2, y2 = rot(o.x2, o.y2)
      o.line:SetStartPoint("CENTER", f, x1, y1)
      o.line:SetEndPoint("CENTER", f, x2, y2)
    end
    local gx, gy = rot(gemX, gemY)
    gem:ClearAllPoints()
    gem:SetPoint("CENTER", f, "CENTER", gx, gy)
  end
  function arrow:Show() f:Show() end
  function arrow:Hide() f:Hide() end
  arrow:SetRotation(0)
  return arrow
end

-- Flecha con una textura del juego (FileDataID de la build de Forever). scale ajusta el tamaño de la
-- textura para que la flecha visible mida lo mismo que la dibujada; coords = recorte {l, r, t, b}.
-- Con recorte no se usa SetAtlas ni SetRotation (juntos no pintan nada en el cliente de
-- Forever): el giro se hace a mano moviendo las 4 esquinas del recorte alrededor de su centro.
local function buildTextureArrow(parent, size, fdid, scale, color, coords)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(size, size)
  f:SetPoint("CENTER")
  local tex = noSnap(f:CreateTexture(nil, "OVERLAY", nil, 4))
  local s = size * scale
  tex:SetSize(s, s)
  tex:SetPoint("CENTER")
  if coords then tex:SetTexture(fdid, "CLAMP", "CLAMP") else tex:SetTexture(fdid) end
  if color then
    if tex.SetDesaturated then tex:SetDesaturated(true) end
    tex:SetVertexColor(color[1], color[2], color[3], 1)
  end
  local arrow = { root = f }
  if coords then
    local cx, cy = (coords[1] + coords[2]) / 2, (coords[3] + coords[4]) / 2
    local hw, hh = (coords[2] - coords[1]) / 2, (coords[4] - coords[3]) / 2
    function arrow:SetRotation(r)
      local c, sn = math.cos(r), math.sin(r)
      -- esquina de pantalla (px, py), y hacia arriba -> punto de la textura (v hacia abajo)
      local function at(px, py) return cx + (px * c + py * sn) * hw, cy - (-px * sn + py * c) * hh end
      local ulx, uly = at(-1, 1)
      local llx, lly = at(-1, -1)
      local urx, ury = at(1, 1)
      local lrx, lry = at(1, -1)
      tex:SetTexCoord(ulx, uly, llx, lly, urx, ury, lrx, lry)
    end
    arrow:SetRotation(0)
    function arrow:Show() f:Show() end
    function arrow:Hide() f:Hide() end
    return arrow
  end
  function arrow:SetRotation(r) tex:SetRotation(r) end
  function arrow:Show() f:Show() end
  function arrow:Hide() f:Hide() end
  arrow:SetRotation(0)
  return arrow
end

-- Estilos de la flecha del jugador (db.arrowStyle). kind: "minimap" o "map".
-- Todos miden lo mismo que la flecha del minimapa del juego (MinimapArrow a su tamaño de
-- 32 px, con la flecha visible de ~20 px de alto); el tamaño se ajusta con db.arrowScale.
-- Escala de cada textura = alto visible de la del juego / alto visible de esa textura.
local HD = { 1 / 128, 65 / 128, 1 / 128, 65 / 128 }
local DRAWN = 0.69                      -- la dibujada (0,9 de alto) al alto de la del juego
local function classFill() return { ns.PlayerClassColor() } end
local ARROW_STYLES = {
  { id = "wow", build = function(p, kind, size)
      if kind == "map" then return buildTextureArrow(p, size, 803894, 0.68) end
      return buildTextureArrow(p, size, 136431, 1.0)
    end },
  { id = "wowhd", build = function(p, kind, size)
      return buildTextureArrow(p, size, 6152823, 0.68, nil, HD)
    end },
  { id = "wowclass", build = function(p, kind, size)
      return buildTextureArrow(p, size, 136431, 1.0, classFill())
    end },
  { id = "dmaps", build = function(p, kind, size) return buildDrawnArrow(p, size * DRAWN) end },
  { id = "class", build = function(p, kind, size) return buildDrawnArrow(p, size * DRAWN, classFill()) end },
  { id = "gold", build = function(p, kind, size) return buildTextureArrow(p, size, 457291, 0.9) end },
}
local DEFAULT_STYLE = "wow"
ns.DEFAULT_ARROW_STYLE = DEFAULT_STYLE

-- tamaño elegido (db.arrowScale), entre el 50 y el 200 %
local function arrowScale()
  local v = tonumber(ns.db and ns.db.arrowScale) or 1
  if v < 0.5 then v = 0.5 elseif v > 2 then v = 2 end
  return v
end
local STYLE_BY_ID = {}
for _, s in ipairs(ARROW_STYLES) do STYLE_BY_ID[s.id] = s end
ns.ARROW_STYLES = ARROW_STYLES

local arrowErrorShown = false
local function reportArrowError(err)
  if not arrowErrorShown and ns.db and ns.db.debug then
    arrowErrorShown = true
    ns.Print("arrow error: %s", tostring(err))
  end
end

-- clase del jugador ("WARRIOR"…), o nil si el juego aún no la da
local function playerClassToken()
  local _, class = ns.Call(UnitClass, "player")
  return class
end

-- Todas las flechas creadas, para cambiarlas de estilo en vivo
local allArrows = setmetatable({}, { __mode = "k" })

-- Flecha del jugador con el estilo elegido. Devuelve un objeto estable (root, SetRotation, Show,
-- Hide) que cambia de estilo por dentro sin que quien la usa tenga que rehacerla. Versión
-- protegida: si un estilo falla al construirse, se usa la dibujada; si también falla, sin flecha.
function ns.NewPlayerArrow(parent, kind, size, styleOverride)
  local root = CreateFrame("Frame", nil, parent)
  root:SetSize(size, size)
  root:SetPoint("CENTER")
  local arrow = { root = root, built = {}, builtClass = {}, rot = 0, override = styleOverride }
  function arrow:Apply()
    root:SetScale(arrowScale())
    local id = self.override or (ns.db and ns.db.arrowStyle) or DEFAULT_STYLE
    if not STYLE_BY_ID[id] then id = DEFAULT_STYLE end
    if self.current == id then return end
    local inner = self.built[id]
    if not inner then
      local ok, res = pcall(STYLE_BY_ID[id].build, root, kind, size)
      -- si una textura del juego falla, la dibujada (no depende de ninguna)
      if not (ok and res) and id ~= "dmaps" then
        reportArrowError(res)
        id = "dmaps"
        inner = self.built.dmaps
        if not inner then ok, res = pcall(STYLE_BY_ID.dmaps.build, root, kind, size) end
      end
      if not inner then
        if not (ok and res) then reportArrowError(res); return end
        inner, self.built[id] = res, res
        self.builtClass[id] = playerClassToken()   -- con qué clase se coloreó (nil si aún no se sabía)
      end
      if self.current == id then return end
    end
    if self.inner and self.inner ~= inner then self.inner:Hide() end
    self.inner, self.current = inner, id
    inner:Show()
    inner:SetRotation(self.rot)
  end
  function arrow:SetStyle(id) self.override = id; self:Apply() end
  function arrow:SetRotation(r)
    self.rot = r or 0
    if self.inner then self.inner:SetRotation(self.rot) end
  end
  function arrow:Show() root:Show() end
  function arrow:Hide() root:Hide() end
  -- rehacer las de color de clase (la clase no se sabe hasta que el jugador entra al mundo).
  -- Solo las que se hicieron sin clase o con otra: si ya tienen el color bueno no se tocan, para
  -- no crear marcos nuevos en cada pantalla de carga.
  function arrow:Rebuild()
    local class = playerClassToken()
    if not class then return end
    local dropped = false
    for id, inner in pairs(self.built) do
      if (id == "class" or id == "wowclass") and self.builtClass[id] ~= class then
        inner:Hide(); self.built[id], self.builtClass[id] = nil, nil
        if self.current == id then self.current, self.inner = nil, nil end
        dropped = true
      end
    end
    if dropped then self:Apply() end
  end
  arrow:Apply()
  allArrows[arrow] = true
  return arrow
end

-- Cambia el estilo de todas las flechas
function ns.SetArrowStyle(id)
  if ns.db then ns.db.arrowStyle = id end
  for a in pairs(allArrows) do a:Apply() end
end

-- Aplica el tamaño elegido a todas las flechas
function ns.ApplyArrowScale()
  for a in pairs(allArrows) do a:Apply() end
end

function ns.RebuildClassArrows()
  for a in pairs(allArrows) do a:Rebuild() end
end
