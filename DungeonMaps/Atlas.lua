-- Dungeon Maps · Atlas (pestaña de la ventana principal)
-- A la izquierda, el listado de instancias con buscador, filtros y una miniatura de cada mapa;
-- a la derecha, la galería de miniaturas grandes o el mapa elegido con tu posición (flecha del
-- juego), el rastro de tus pasos, rosa de los vientos, escala gráfica y las espirales de entrada.
-- Las miniaturas están en Media/PreviewsN.tga (tools/make_previews.py, texturas reales del juego).

local _, ns = ...
local Call, T = ns.Call, ns.T

local A = {}
ns.Atlas = A

local SIDE = 250            -- ancho del índice
local SEARCH_W = SIDE - 30  -- el buscador, con el botón de plegar el índice a su derecha
local GAP = 16              -- separación entre índice y panel derecho
local CARD_H, CARD_GAP = 32, 3   -- filas del índice: solo el nombre (las imágenes van en la galería)
local HEAD_H = 26
local GCARD_W, GCARD_IMG, GCARD_H, GCARD_GAP = 218, 112, 142, 12
local LOCK_ART = "groupfinder-icon-lock"
local LOCK_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-LOCK"
local BRONZE = { 0.54, 0.42, 0.18 }
local KIND_KEY = { [1] = "dungeons", [2] = "raids", [3] = "battlegrounds" }
local FILTERS = { { id = "all", key = "filter_all" }, { id = 1, key = "dungeons" }, { id = 2, key = "raids" },
                  { id = 3, key = "filter_bg" } }

local UI                    -- piezas de arte de Options.lua (ns.UI)
local page, built
local list, gallery, viewer
local entries = {}          -- { id, map, name, kind, search, card, gcard }
local filter, query = "all", ""
local selected
local canvas, mapArea, marker, arrow, scaleBar, scaleText, mapTitle, mapSub
local maq, compass, hintText -- maqueta 3D (Maqueta.lua), rosa de los vientos y ayuda del ratón
local bossList
local sortBtn               -- orden de la galería y el índice (db.atlasSort)
local listToggle, listTools -- plegar el índice (db.atlasListHidden): su botón y el buscador con los filtros
-- el índice de texto va plegado salvo que lo despliegues (db.atlasListHidden == false)
local function listHidden() return not (ns.db and ns.db.atlasListHidden == false) end
local drawer, drawerMode    -- panel de misiones y botín (QuestLoot.lua): "quests", "loot" o nil
local foot = {}
local trail, trailDots = {}, {}
local follow = true
local dragging
-- capas por encima del mapa: la maqueta ocupa varios niveles de marco (ns.Maqueta.LEVELS)
local OVER = 20

-- lienzo activo: la maqueta en 3D, el plano en 2D
local function is3D() return ns.db and ns.db.atlas3d and true or false end
local function view() return is3D() and maq or canvas end

---------------------------------------------------------------------------
-- Piezas
---------------------------------------------------------------------------
local function kindOf(map) return (map.kind == 1 or map.kind == 2) and map.kind or 3 end

local function solid(parent, layer, r, g, b, a, sub)
  local t = parent:CreateTexture(nil, layer, nil, sub or 0)
  t:SetColorTexture(r, g, b, a or 1)
  return t
end

-- filete de 1 px alrededor de un marco
local function outline(f, r, g, b, a, layer)
  local lines = {}
  local function edge(p1, p2, horizontal)
    local t = solid(f, layer or "BORDER", r, g, b, a)
    t:SetPoint(p1); t:SetPoint(p2)
    if horizontal then t:SetHeight(1) else t:SetWidth(1) end
    lines[#lines + 1] = t
  end
  edge("TOPLEFT", "TOPRIGHT", true)
  edge("BOTTOMLEFT", "BOTTOMRIGHT", true)
  edge("TOPLEFT", "BOTTOMLEFT", false)
  edge("TOPRIGHT", "BOTTOMRIGHT", false)
  return function(r2, g2, b2, a2) for _, t in ipairs(lines) do t:SetColorTexture(r2, g2, b2, a2) end end
end

local function circle(parent, layer, size, r, g, b, a)
  local t = parent:CreateTexture(nil, layer)
  t:SetTexture("Interface\\Buttons\\WHITE8X8")
  t:SetVertexColor(r, g, b, a or 1)
  t:SetSize(size, size)
  local m = parent:CreateMaskTexture()
  m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(t)
  t:AddMaskTexture(m)
  return t
end

-- miniatura de la instancia (o un fondo liso si no hay)
local function setPreview(tex, id)
  local p = ns.Previews and ns.Previews[id]
  local s = ns.PreviewSheet
  if p and s then
    tex:SetTexture("Interface\\AddOns\\DungeonMaps\\Media\\Previews" .. p[1])
    tex:SetTexCoord(p[2] * s.cw / s.w, (p[2] + 1) * s.cw / s.w, p[3] * s.ch / s.h, (p[3] + 1) * s.ch / s.h)
    tex:SetVertexColor(1, 1, 1)
  else
    tex:SetColorTexture(0.08, 0.065, 0.05, 1)
  end
end

-- pantalla de carga de la instancia (Data/LoadScreens.lua), recortada por el centro de su parte con
-- dibujo (sin el logo de World of Warcraft, la barra de pergamino ni las franjas vacías) para llenar
-- w x h sin deformarla; false si no tiene
local FULL_ART = { 0, 0, 1, 1 }
local function setLoadScreen(tex, id, w, h)
  local ls = ns.LoadScreens and ns.LoadScreens[id]
  if not ls then return false end
  tex:SetTexture(ls[1])
  local r = type(ls[3]) == "table" and ls[3] or FULL_ART
  local rw, rh = r[3] - r[1], r[4] - r[2]
  local img, box = (ls[2] or 16 / 9) * rw / rh, w / h   -- proporción de la parte con dibujo
  if box > img then
    local f = rh * img / box
    local v0 = r[2] + (rh - f) / 2
    tex:SetTexCoord(r[1], r[3], v0, v0 + f)
  else
    local f = rw * box / img
    local u0 = r[1] + (rw - f) / 2
    tex:SetTexCoord(u0, u0 + f, r[2], r[4])
  end
  tex:SetVertexColor(1, 1, 1)
  return true
end

-- velo en degradado (oscuro a un lado) para que el texto se lea sobre la imagen
local function fade(parent, layer, orient, a1, a2)
  local t = parent:CreateTexture(nil, layer)
  t:SetColorTexture(1, 1, 1, 1)
  if CreateColor and t.SetGradient then
    t:SetGradient(orient, CreateColor(0, 0, 0, a1), CreateColor(0, 0, 0, a2))
  else
    t:SetColorTexture(0, 0, 0, (a1 + a2) / 2)
  end
  return t
end

-- Botón de Forever (common-button-tertiary-*-c60, partido en tres para estirarlo) con un icono del
-- micromenú a la izquierda y el texto en Friz Quadrata con sombra. Misiones y botín.
local TERTIARY = { normal = "common-button-tertiary-normal-c60", hover = "common-button-tertiary-hover-c60",
  pressed = "common-button-tertiary-pressed-c60", selected = "common-button-tertiary-selected-c60" }
local function sliceAtlas(tex, name, part)
  local info = ns.ForeverArtInfo(name) or (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name))
  local file = info and (info.file or info.filename)
  if not file then return false end
  local l, r = info.leftTexCoord, info.rightTexCoord
  local cap = (r - l) * 0.34
  if part == "L" then r = l + cap elseif part == "R" then l = r - cap else l, r = l + cap, r - cap end
  tex:SetTexture(file)
  tex:SetTexCoord(l, r, info.topTexCoord, info.bottomTexCoord)
  return true
end

-- Pieza de Forever estirada a lo ancho en tres partes: los extremos (frac del ancho de la pieza)
-- conservan su forma, el centro se estira. o.Set(nombre) cambia de pieza (normal, encima, elegida);
-- false si el addon no la trae.
local function hslice(f, frac, layer, sub)
  local L = f:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
  local C = f:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
  local R = f:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0)
  L:SetPoint("TOPLEFT"); L:SetPoint("BOTTOMLEFT")
  R:SetPoint("TOPRIGHT"); R:SetPoint("BOTTOMRIGHT")
  C:SetPoint("TOPLEFT", L, "TOPRIGHT"); C:SetPoint("BOTTOMRIGHT", R, "BOTTOMLEFT")
  local o = { L = L, C = C, R = R }
  function o.Set(name)
    local info = ns.ForeverArtInfo(name)
    if not info then L:Hide(); C:Hide(); R:Hide() return false end
    local h = f:GetHeight() or 0
    if h <= 0 then h = info.height end
    local cap = math.max(2, math.floor(info.width * frac * h / info.height + 0.5))
    L:SetWidth(cap); R:SetWidth(cap)
    ns.SetForeverArtPart(L, name, 0, 0, frac, 1)
    ns.SetForeverArtPart(C, name, frac, 0, 1 - frac, 1)
    ns.SetForeverArtPart(R, name, 1 - frac, 0, 1, 1)
    L:Show(); C:Show(); R:Show()
    return true
  end
  function o.SetShown(on) L:SetShown(on); C:SetShown(on); R:SetShown(on) end
  return o
end

-- filas del índice, filtros y buscador: las piezas de las listas de Forever
local LIST_ART = { normal = "common-button-list-small-c60", hover = "common-button-list-small-hover-c60",
  selected = "common-button-list-small-selected-c60" }
local CHIP_ART = { normal = "common-button-tertiary-normal-small-c60", hover = "common-button-tertiary-hover-small-c60",
  selected = "common-button-tertiary-selected-small-c60", pressed = "common-button-tertiary-pressed-small-c60" }

-- icono: un atlas, o { atlas, {x0, y0, x1, y1} recorte en fracciones, archivo de respaldo }
local function setIcon(tex, spec)
  if type(spec) == "string" then spec = { spec } end
  local info = ns.ForeverArtInfo(spec[1]) or (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(spec[1]))
  local file = info and (info.file or info.filename)
  if file then
    local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local c = spec[2] or { 0, 0, 1, 1 }
    tex:SetTexture(file)
    tex:SetTexCoord(l + (r - l) * c[1], l + (r - l) * c[3], t + (b - t) * c[2], t + (b - t) * c[4])
    return true
  end
  if spec[3] then tex:SetTexture(spec[3]); return true end
  return false
end

-- la bolsita del cursor al despojar (sin la punta de la flecha) y el libro de misiones del micromenú
local LOOT_ICON = { "cursor_lootall_128", { 0.19, 0.19, 0.97, 0.97 }, "Interface\\CURSOR\\LootAll" }
local QUEST_ICON = "questlog-up-c60"

-- opts: { h = alto, font = tamaño del texto, min = ancho mínimo, icon = lado del icono o
-- iconW/iconH } (sin opts, los de Misiones y Botín). b:SetCompact(true) deja solo el icono (el
-- texto sale al pasar el ratón), para cuando la fila no cabe.
local function foreverButton(parent, iconAtlas, onClick, opts)
  opts = opts or {}
  local H = opts.h or 36
  local IW, IH = opts.iconW or opts.icon or 26, opts.iconH or opts.icon or 26
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(H)
  local L = b:CreateTexture(nil, "BACKGROUND")
  local C = b:CreateTexture(nil, "BACKGROUND")
  local R = b:CreateTexture(nil, "BACKGROUND")
  local cap = math.floor(H * 46 / 34 * 0.34 + 0.5)
  L:SetPoint("TOPLEFT"); L:SetPoint("BOTTOMLEFT"); L:SetWidth(cap)
  R:SetPoint("TOPRIGHT"); R:SetPoint("BOTTOMRIGHT"); R:SetWidth(cap)
  C:SetPoint("TOPLEFT", L, "TOPRIGHT"); C:SetPoint("BOTTOMRIGHT", R, "BOTTOMLEFT")
  local forever = sliceAtlas(L, TERTIARY.normal, "L")
  local plate
  if not forever then                       -- sin los atlas de Forever, la placa de siempre
    L:Hide(); C:Hide(); R:Hide()
    plate = UI.threeSlice(b, 128, 12, 10)
    plate.Row(192)
  end
  local function look(state)
    if forever then
      local n = TERTIARY[state] or TERTIARY.normal
      sliceAtlas(L, n, "L"); sliceAtlas(C, n, "C"); sliceAtlas(R, n, "R")
    else
      plate.Row((state == "normal") and 192 or 224)
    end
  end
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetSize(IW, IH)
  icon:SetPoint("LEFT", 10, 0)
  local hasIcon = iconAtlas and setIcon(icon, iconAtlas) or false
  icon:SetShown(hasIcon and true or false)
  local fs = b:CreateFontString(nil, "OVERLAY")
  fs:SetFont(ns.FONT_TEXT or "Fonts\\FRIZQT__.TTF", opts.font or 15, "")
  fs:SetShadowOffset(1, -1)
  fs:SetShadowColor(0, 0, 0, 1)
  if hasIcon then fs:SetPoint("LEFT", icon, "RIGHT", 6, 0) else fs:SetPoint("CENTER", 0, 1) end
  if fs.SetWordWrap then fs:SetWordWrap(false) end
  fs:SetTextColor(unpack(UI.GOLD or { 1, 0.82, 0 }))
  b.icon = icon
  function b:Fit()
    local w
    if self.compact and hasIcon then
      w = 20 + IW
    else
      local tw = fs:GetStringWidth() or 60
      w = math.max(opts.min or 110, hasIcon and (10 + IW + 6 + tw + 16) or (tw + 32))
    end
    fs:SetShown(not (self.compact and hasIcon))
    self:SetWidth(w)
  end
  function b:SetLabel(text)
    fs:SetText(text)
    self.label = text
    self:Fit()
  end
  function b:SetCompact(on)
    on = on and hasIcon and true or false
    if self.compact ~= on then self.compact = on; self:Fit() end
  end
  function b:SetActive(on)
    self.active = on and true or false
    look(on and "selected" or "normal")
    if on then fs:SetTextColor(1, 1, 1) else fs:SetTextColor(unpack(UI.GOLD or { 1, 0.82, 0 })) end
  end
  b:SetScript("OnEnter", function(self)
    if not self.active then look("hover") end
    -- solo con el icono, el texto sale en la ayuda
    if self.compact and self.label and GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:SetText(self.label, 1, 0.82, 0)
      GameTooltip:Show()
    end
  end)
  b:SetScript("OnLeave", function(self)
    look(self.active and "selected" or "normal")
    if self.compact and GameTooltip then GameTooltip:Hide() end
  end)
  b:SetScript("OnMouseDown", function() look("pressed") end)
  b:SetScript("OnMouseUp", function(self) look(self.active and "selected" or "normal") end)
  b:SetScript("OnClick", function() UI.click(); onClick() end)
  look("normal")
  return b
end

-- botones de la barra de encima del plano: el mismo botón de Forever, sin icono y más bajo
local ROW_H = 30
local ROW_Y = -44          -- la barra de botones, bajo el nombre y el estado
local MAP_TOP = ROW_Y - ROW_H - 6
local TITLE_INSET = 36     -- a los lados del nombre (cabe el botón de volver a mostrar el índice)
local function plateButton(parent, onClick)
  return foreverButton(parent, nil, onClick, { h = ROW_H, font = 13, min = 64 })
end
-- la flecha dorada de Forever para volver a la galería
local BACK_ICON = "mode-selection-arrow-left-c60"

-- Panel con desplazamiento vertical: rueda, barra fina de ámbar que se puede arrastrar.
local function scrollPanel(parent)
  local sf = CreateFrame("ScrollFrame", nil, parent)
  local child = CreateFrame("Frame", nil, sf)
  child:SetSize(1, 1)
  sf:SetScrollChild(child)
  sf:EnableMouseWheel(true)
  local track = solid(parent, "ARTWORK", 0, 0, 0, 0.45)
  track:SetWidth(4)
  track:SetPoint("TOPRIGHT", sf, "TOPRIGHT", 8, 0)
  track:SetPoint("BOTTOMRIGHT", sf, "BOTTOMRIGHT", 8, 0)
  local thumb = CreateFrame("Button", nil, parent)
  thumb:SetWidth(8)
  local tt = solid(thumb, "OVERLAY", UI.AMBER[1], UI.AMBER[2], UI.AMBER[3], 0.75)
  tt:SetPoint("TOPLEFT", 2, 0); tt:SetPoint("BOTTOMRIGHT", -2, 0)
  local o = { frame = sf, child = child, height = 0 }

  local function maxScroll() return math.max(0, o.height - (sf:GetHeight() or 0)) end
  local function paint()
    local h = sf:GetHeight() or 0
    local m = maxScroll()
    if m <= 0 or h <= 0 then thumb:Hide(); track:Hide() return end
    thumb:Show(); track:Show()
    local th = math.max(24, h * h / o.height)
    thumb:SetHeight(th)
    thumb:ClearAllPoints()
    thumb:SetPoint("TOP", track, "TOP", 0, -((sf:GetVerticalScroll() or 0) / m) * (h - th))
  end
  function o.SetScroll(v)
    sf:SetVerticalScroll(math.max(0, math.min(maxScroll(), v)))
    paint()
  end
  function o.SetContentHeight(hh)
    o.height = hh
    child:SetHeight(math.max(1, hh))
    o.SetScroll(sf:GetVerticalScroll() or 0)
  end
  sf:SetScript("OnMouseWheel", function(_, delta)
    if IsControlKeyDown and IsControlKeyDown() and ns.Options.WheelScale then
      ns.Options.WheelScale(delta) return
    end
    o.SetScroll((sf:GetVerticalScroll() or 0) - delta * 64)
  end)
  sf:SetScript("OnSizeChanged", function(self, w) child:SetWidth(w or self:GetWidth() or 1); paint() end)
  thumb:SetScript("OnMouseDown", function(self)
    local _, cy = GetCursorPosition()
    local start = sf:GetVerticalScroll() or 0
    self:SetScript("OnUpdate", function()
      local _, y = GetCursorPosition()
      local s = self:GetEffectiveScale()
      local h = sf:GetHeight() or 1
      local room = math.max(1, h - self:GetHeight())
      o.SetScroll(start + (cy - y) / s * maxScroll() / room)
    end)
  end)
  thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
  thumb:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
  o.Paint = paint
  return o
end

-- el mismo panel con desplazamiento para otras pestañas (Tiers.lua)
function A.ScrollPanel(parent)
  UI = UI or ns.UI
  return scrollPanel(parent)
end

-- instancia que no consta en Forever (Data/LoadScreens.lua, ns.ForeverConfirmed)
local function unconfirmed(id) return ns.ForeverConfirmed and not ns.ForeverConfirmed[id] or false end

-- candado de Forever (o el del buscador de grupos)
local function lockIcon(parent, layer, size)
  local t = parent:CreateTexture(nil, layer or "OVERLAY")
  t:SetSize(size * 63 / 76, size)
  if not ns.SetForeverArt(t, LOCK_ART) then t:SetTexture(LOCK_FILE) end
  return t
end

local function lockTooltip(owner)
  UI.tooltip(owner, T("unconfirmed"), T("unconfirmed_tip"))
end

-- abierta en Forever pero sin plano todavía (Data/LoadScreens.lua, ns.PendingMaps)
local function pendingTooltip(owner)
  UI.tooltip(owner, T("pending_map"), T("pending_map_tip"))
end

---------------------------------------------------------------------------
-- Datos
---------------------------------------------------------------------------
local function collect()
  wipe(entries)
  for id, m in pairs(ns.Maps or {}) do
    local name = ns.MapName(m)
    entries[#entries + 1] = { id = id, map = m, name = name, kind = kindOf(m), locked = unconfirmed(id),
      level = ns.Levels and ns.Levels[id], search = (name .. " " .. (m.name or "")):lower() }
  end
  for id, m in pairs(ns.PendingMaps or {}) do
    if not (ns.Maps and ns.Maps[id]) then
      local name = ns.MapName(m)
      entries[#entries + 1] = { id = id, map = m, name = name, kind = kindOf(m), pending = true,
        level = ns.Levels and ns.Levels[id], search = (name .. " " .. (m.name or "")):lower() }
    end
  end
end

-- orden (db.atlasSort): por tipo y dentro de cada uno por nivel de entrada (Data/Levels.lua; las que no
-- tienen nivel, al final) o por nombre
local function sortByLevel() return not (ns.db and ns.db.atlasSort == "name") end
local function sortEntries()
  local byLevel = sortByLevel()
  table.sort(entries, function(a, b)
    if a.kind ~= b.kind then return a.kind < b.kind end
    if byLevel and (a.level or b.level) then
      if not a.level or not b.level then return a.level ~= nil end
      if a.level[1] ~= b.level[1] then return a.level[1] < b.level[1] end
      if a.level[2] ~= b.level[2] then return a.level[2] < b.level[2] end
    end
    return a.name < b.name
  end)
end

local function levelText(e) return ns.LevelText(e.id) end

local function visible(e)
  if filter ~= "all" and e.kind ~= filter then return false end
  if query ~= "" and not e.search:find(query, 1, true) then return false end
  return true
end

---------------------------------------------------------------------------
-- Listado (izquierda)
---------------------------------------------------------------------------
local hereID


local paintBadge   -- (más abajo, junto al libro de misiones)

local function paintCard(e)
  local c = e.card
  if not c then return end
  local nQuests = ns.QuestLoot.Count(e.id)
  local hasQuests = nQuests > 0
  if c.quests then c.quests:SetShown(hasQuests); paintBadge(c.quests, e.id) end
  if e.gcard and e.gcard.quests then
    local g = e.gcard
    g.quests:SetShown(hasQuests)
    paintBadge(g.quests, e.id)
    if g.qnum then g.qnum:SetText(hasQuests and (nQuests == 1 and T("gal_quest") or T("gal_quests", nQuests)) or "") end
    -- el nivel: debajo del número de misiones, «(Nivel 52-60)», o solo en la esquina si no tiene misiones
    local lvl = levelText(e)
    if g.lvl then
      g.lvl:ClearAllPoints()
      g.qnum:ClearAllPoints()
      g.lvlFade:SetShown(lvl ~= nil and not hasQuests)
      if lvl and hasQuests then
        g.qnum:SetPoint("BOTTOMLEFT", g.quests, "RIGHT", 5, -1)
        g.lvl:SetPoint("TOPLEFT", g.quests, "RIGHT", 5, -1)
        g.lvl:SetText("(" .. lvl .. ")")
        local wq, wl = g.qnum:GetStringWidth() or 0, g.lvl:GetStringWidth() or 0
        g.qfade:SetPoint("RIGHT", wl > wq and g.lvl or g.qnum, "RIGHT", 16, 0)
      else
        g.qnum:SetPoint("LEFT", g.quests, "RIGHT", 5, 0)
        g.qfade:SetPoint("RIGHT", g.qnum, "RIGHT", 16, 0)
        g.lvl:SetPoint("BOTTOMLEFT", g.img, "BOTTOMLEFT", 8, 9)
        g.lvl:SetText(lvl or "")
      end
      g.lvl:SetShown(lvl ~= nil)
    end
  end
  local on, here = selected == e.id, hereID == e.id
  if c.plate then
    if not c.plate.Set(on and LIST_ART.selected or (c.hover and LIST_ART.hover) or LIST_ART.normal) then
      c.plate.SetShown(false)
      c.bar:SetShown(on or c.hover)
      c.bar:SetAlpha(on and 1 or 0.5)
    end
  end
  local soft = (e.locked or e.pending) and not (on or c.hover)
  c.name:SetTextColor(unpack(on and { 1, 1, 1 } or (c.hover and UI.AMBER) or (soft and UI.INK_SOFT or UI.INK)))
  c.here:SetShown(here)
  if e.gcard then
    local g = e.gcard
    g.edge(UI.AMBER[1], UI.AMBER[2], UI.AMBER[3], (g.hover or here) and 0.9 or 0)
    g.name:SetTextColor(unpack((g.hover or here) and UI.AMBER or UI.INK))
    g.here:SetShown(here)
  end
end

-- botón de misiones de una instancia (índice y galería): despliega la lista de sus misiones
local function questsButton(parent, e, size)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(size, size)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetAllPoints()
  setIcon(b.icon, QUEST_ICON)
  b.hl = b:CreateTexture(nil, "HIGHLIGHT")
  b.hl:SetAllPoints()
  setIcon(b.hl, QUEST_ICON)
  b.hl:SetBlendMode("ADD")
  -- el número se cuenta al pasar el ratón (cambia con la clase de más de las opciones)
  b:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T("ql_menu_title", e.name), UI.AMBER[1], UI.AMBER[2], UI.AMBER[3])
    GameTooltip:AddLine(T("ql_menu_tip", ns.QuestLoot.Count(e.id)), 1, 1, 1, true)
    local n = ns.Route and ns.Route.Missing(e.id)
    if n and n > 0 then GameTooltip:AddLine(T("rt_missing", n), 1, 0.78, 0.25, true) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  b:SetScript("OnClick", function(self)
    UI.click()
    ns.QuestLoot.QuestMenu(self, e.id, function(qid) A.OpenQuest(e.id, qid) end)
  end)
  b:SetShown(ns.QuestLoot.Count(e.id) > 0)
  -- en la esquina: cuántas faltan por coger fuera (Route.lua), o un tick si ya las tienes
  b.badge = b:CreateFontString(nil, "OVERLAY")
  b.badge:SetFont(ns.FONT_TEXT, math.max(9, math.floor(size * 0.45)), "OUTLINE")
  b.badge:SetPoint("BOTTOMRIGHT", 3, -2)
  b.badge:SetTextColor(1, 0.78, 0.25)
  b.tick = b:CreateTexture(nil, "OVERLAY")
  b.tick:SetSize(math.floor(size * 0.55), math.floor(size * 0.55))
  b.tick:SetPoint("BOTTOMRIGHT", 3, -2)
  b.tick:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
  b.tick:Hide()
  return b
end

-- el número (o el tick) de la esquina del libro
function paintBadge(b, id)
  if not (b and b.badge) then return end
  local n = ns.Route and ns.Route.Missing(id)
  b.badge:SetText((n and n > 0) and tostring(n) or "")
  b.badge:SetShown(n ~= nil and n > 0)
  b.tick:SetShown(n == 0)
end

-- fila del índice: solo el nombre (las imágenes están en la galería), en el botón de lista de
-- Forever (normal, encima y elegido); "aquí" si estás dentro, el candado si no consta en Forever
-- y el libro de misiones si tiene misiones, que despliega su lista
local function buildCard(parent, e)
  local c = CreateFrame("Button", nil, parent)
  c:SetSize(SIDE - 12, CARD_H)
  c.plate = hslice(c, 0.06)
  c.hover = false
  c.bar = c:CreateTexture(nil, "BACKGROUND", nil, 1)
  c.bar:SetAllPoints()
  if not ns.SetForeverArt(c.bar, "options_list_hover-c60") then c.bar:SetColorTexture(0.95, 0.78, 0.4, 0.16) end
  c.bar:Hide()
  local right = -6
  c.quests = questsButton(c, e, 22)
  c.quests:SetPoint("RIGHT", right, 0)
  if c.quests:IsShown() then right = right - 24 end
  if e.locked then
    local lock = lockIcon(c, "OVERLAY", 16)
    lock:SetPoint("RIGHT", right, 0)
    right = right - 20
  end
  c.here = UI.label(c, 11, UI.AMBER)
  c.here:SetPoint("RIGHT", right, 0)
  c.here:SetJustifyH("RIGHT")
  c.here:SetText(T("here_now"))
  c.here:Hide()
  c.name = UI.label(c, 13, UI.INK)
  c.name:SetPoint("LEFT", 10, 0)
  c.name:SetPoint("RIGHT", right - 4, 0)
  c.name:SetJustifyH("LEFT")
  if c.name.SetWordWrap then c.name:SetWordWrap(false) end
  c.name:SetText(e.name)
  c:SetScript("OnEnter", function() c.hover = true; paintCard(e) end)
  c:SetScript("OnLeave", function() c.hover = false; paintCard(e) end)
  if e.pending then
    c:SetScript("OnClick", function() UI.click() end)
    pendingTooltip(c)
  else
    c:SetScript("OnClick", function() UI.click(); A.Select(e.id) end)
  end
  if e.locked then lockTooltip(c) end
  e.card = c
end

local function buildGalleryCard(parent, e)
  local g = CreateFrame("Button", nil, parent)
  g:SetSize(GCARD_W, GCARD_H)
  g.hover = false
  local img = g:CreateTexture(nil, "ARTWORK")
  img:SetSize(GCARD_W, GCARD_IMG)
  img:SetPoint("TOP")
  g.img = img
  -- la pantalla de carga y, en la esquina, la planta
  if setLoadScreen(img, e.id, GCARD_W, GCARD_IMG) then
    local inset = g:CreateTexture(nil, "ARTWORK", nil, 2)
    inset:SetSize(84, 42)
    inset:SetPoint("BOTTOMRIGHT", img, "BOTTOMRIGHT", -6, 6)
    setPreview(inset, e.id)
    local insetF = CreateFrame("Frame", nil, g)
    insetF:SetAllPoints(inset)
    outline(insetF, BRONZE[1], BRONZE[2], BRONZE[3], 0.95, "OVERLAY")
  else
    setPreview(img, e.id)
  end
  local frameF = CreateFrame("Frame", nil, g)
  frameF:SetAllPoints(img)
  outline(frameF, BRONZE[1], BRONZE[2], BRONZE[3], 0.9, "OVERLAY")
  local glowF = CreateFrame("Frame", nil, g)
  glowF:SetPoint("TOPLEFT", img, "TOPLEFT", -2, 2)
  glowF:SetPoint("BOTTOMRIGHT", img, "BOTTOMRIGHT", 2, -2)
  g.edge = outline(glowF, UI.AMBER[1], UI.AMBER[2], UI.AMBER[3], 0, "OVERLAY")
  local shine = g:CreateTexture(nil, "HIGHLIGHT")
  shine:SetAllPoints(img)
  shine:SetColorTexture(1, 0.85, 0.5, 0.08)
  g.name = UI.label(g, 12, UI.INK)
  g.name:SetPoint("TOPLEFT", img, "BOTTOMLEFT", 2, -6)
  g.name:SetPoint("TOPRIGHT", img, "BOTTOMRIGHT", -2, -6)
  g.name:SetJustifyH("CENTER")
  g.name:SetText(e.name)
  g.here = UI.label(g, 10, UI.AMBER)
  g.here:SetPoint("TOPRIGHT", img, "TOPRIGHT", -6, -5)
  g.here:SetText(T("here_now"))
  g.here:Hide()
  if e.pending then
    -- abierta pero sin plano todavía: el aviso sobre el fondo, en vez de la planta
    local note = UI.label(frameF, 12, UI.INK_SOFT)
    note:SetPoint("CENTER", img, "CENTER", 0, 0)
    note:SetWidth(GCARD_W - 24)
    note:SetJustifyH("CENTER")
    note:SetText(T("pending_map"))
  end
  if e.locked then
    -- sin confirmar en Forever: la imagen apagada y el candado en la esquina
    img:SetDesaturated(true)
    img:SetVertexColor(0.6, 0.6, 0.6)
    local badge = lockIcon(frameF, "OVERLAY", 30)
    badge:SetPoint("TOPLEFT", img, "TOPLEFT", 6, -6)
  end
  -- el libro de misiones abajo a la izquierda, sobre un velo para que se vea en cualquier imagen
  g.quests = questsButton(g, e, 30)
  g.quests:SetFrameLevel((frameF:GetFrameLevel() or 1) + 2)
  g.quests:SetPoint("BOTTOMLEFT", img, "BOTTOMLEFT", 4, 4)
  local disc = circle(g.quests, "BACKGROUND", 34, 0, 0, 0, 0.6)
  disc:SetPoint("CENTER")
  local ring = g.quests:CreateTexture(nil, "OVERLAY")
  ring:SetSize(40, 40)
  ring:SetPoint("CENTER")
  if not ns.SetForeverArt(ring, "talents-main-ring-c60") then ring:Hide() end
  -- y a su derecha cuántas misiones tiene («14 misiones»), sobre un difuminado oscuro que se pierde en la imagen
  g.qnum = g.quests:CreateFontString(nil, "OVERLAY")
  g.qnum:SetFont(ns.FONT_TEXT, 13, "OUTLINE")
  g.qnum:SetShadowOffset(1, -1)
  g.qnum:SetShadowColor(0, 0, 0, 1)
  g.qnum:SetTextColor(1, 0.90, 0.62)
  g.qnum:SetPoint("LEFT", g.quests, "RIGHT", 5, 0)
  -- Media/SoftShadow: una mancha negra ovalada de bordes difuminados (128x64)
  local fade = g.quests:CreateTexture(nil, "BACKGROUND", nil, -1)
  fade:SetTexture("Interface\\AddOns\\DungeonMaps\\Media\\SoftShadow")
  fade:SetVertexColor(1, 1, 1, 0.85)
  fade:SetHeight(34)
  fade:SetPoint("LEFT", g.quests, "CENTER", -6, 0)
  fade:SetPoint("RIGHT", g.qnum, "RIGHT", 16, 0)
  g.qfade = fade
  -- el rango de nivel (Data/Levels.lua): paintCard lo pone bajo el número de misiones o, sin misiones, solo
  local lvlF = CreateFrame("Frame", nil, g)
  lvlF:SetAllPoints(img)
  lvlF:SetFrameLevel(g.quests:GetFrameLevel() + 1)
  g.lvl = lvlF:CreateFontString(nil, "OVERLAY")
  g.lvl:SetFont(ns.FONT_TEXT, 11, "OUTLINE")
  g.lvl:SetShadowOffset(1, -1)
  g.lvl:SetShadowColor(0, 0, 0, 1)
  g.lvl:SetTextColor(0.86, 0.80, 0.66)
  g.lvl:Hide()
  local lfade = lvlF:CreateTexture(nil, "BACKGROUND")
  lfade:SetTexture("Interface\\AddOns\\DungeonMaps\\Media\\SoftShadow")
  lfade:SetVertexColor(1, 1, 1, 0.85)
  lfade:SetHeight(26)
  lfade:SetPoint("LEFT", g.lvl, "LEFT", -12, 0)
  lfade:SetPoint("RIGHT", g.lvl, "RIGHT", 14, 0)
  lfade:Hide()
  g.lvlFade = lfade
  g:SetScript("OnEnter", function() g.hover = true; paintCard(e) end)
  g:SetScript("OnLeave", function() g.hover = false; paintCard(e) end)
  g:SetScript("OnClick", function() UI.click(); if not e.pending then A.Select(e.id) end end)
  -- (los avisos se enganchan después de SetScript, que quitaría el gancho)
  if e.pending then pendingTooltip(g) end
  if e.locked then lockTooltip(g) end
  e.gcard = g
end

local headers = { list = {}, gallery = {} }
local function header(kind, where, parent)
  local h = headers[where][kind]
  if not h then
    h = CreateFrame("Frame", nil, parent)
    h:SetHeight(HEAD_H)
    local fs = UI.label(h, 14, UI.AMBER, ns.FONT_TITLE)
    fs:SetPoint("BOTTOMLEFT", 2, 8)
    fs:SetText(T(KIND_KEY[kind]))
    h.count = UI.label(h, 10, UI.INK_SOFT)
    h.count:SetPoint("BOTTOMRIGHT", -4, 9)
    local rule = UI.art(h, "ARTWORK", 128, 176, 128, 16)
    rule:SetHeight(10)
    rule:SetPoint("BOTTOMLEFT", -2, 0)
    rule:SetPoint("BOTTOMRIGHT", 0, 0)
    headers[where][kind] = h
  end
  return h
end

local function layoutList()
  local y = 0
  local counts = {}
  for _, e in ipairs(entries) do if visible(e) then counts[e.kind] = (counts[e.kind] or 0) + 1 end end
  local lastKind
  for _, h in pairs(headers.list) do h:Hide() end
  for _, h in pairs(headers.gallery) do h:Hide() end
  -- listado
  for _, e in ipairs(entries) do
    if visible(e) then
      if e.kind ~= lastKind then
        local h = header(e.kind, "list", list.child)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", list.child, "TOPLEFT", 0, -y)
        h:SetPoint("RIGHT", list.child, "LEFT", SIDE - 12, 0)
        h.count:SetText(counts[e.kind])
        h:Show()
        y = y + HEAD_H + 6
        lastKind = e.kind
      end
      e.card:ClearAllPoints()
      e.card:SetPoint("TOPLEFT", list.child, "TOPLEFT", 0, -y)
      e.card:Show()
      y = y + CARD_H + CARD_GAP
    else
      e.card:Hide()
    end
    paintCard(e)
  end
  list.SetContentHeight(y)
  list.empty:SetShown(y == 0)

  -- galería: tantas columnas como quepan (más con el índice plegado)
  local gw = gallery.root and gallery.root:GetWidth() or 0
  local cols = (gw and gw > 0) and math.max(1, math.floor((gw - 10 + GCARD_GAP) / (GCARD_W + GCARD_GAP))) or 3
  local gy, col = 0, 0
  lastKind = nil
  for _, e in ipairs(entries) do
    if visible(e) then
      if e.kind ~= lastKind then
        if col > 0 then gy = gy + GCARD_H + GCARD_GAP; col = 0 end
        local h = header(e.kind, "gallery", gallery.child)
        h:ClearAllPoints()
        h:SetPoint("TOPLEFT", gallery.child, "TOPLEFT", 0, -gy)
        h:SetPoint("RIGHT", gallery.child, "LEFT", cols * GCARD_W + (cols - 1) * GCARD_GAP, 0)
        h.count:SetText(counts[e.kind])
        h:Show()
        gy = gy + HEAD_H + 10
        lastKind = e.kind
      end
      e.gcard:ClearAllPoints()
      e.gcard:SetPoint("TOPLEFT", gallery.child, "TOPLEFT", col * (GCARD_W + GCARD_GAP), -gy)
      e.gcard:Show()
      col = col + 1
      if col >= cols then col = 0; gy = gy + GCARD_H + GCARD_GAP end
    else
      e.gcard:Hide()
    end
  end
  if col > 0 then gy = gy + GCARD_H end
  gallery.SetContentHeight(gy)
end

local function buildSearch(parent)
  local box = CreateFrame("EditBox", "DungeonMapsAtlasSearch", parent)
  box:SetSize(SEARCH_W, 28)
  box:SetPoint("TOPLEFT")
  box:SetAutoFocus(false)
  box:SetFont(ns.FONT_TEXT, 12, "")
  box:SetTextColor(unpack(UI.INK))
  box:SetTextInsets(28, 10, 0, 0)
  box:SetMaxLetters(40)
  -- el marco del buscador de Forever (izquierda, centro y derecha); sin él, la placa de siempre
  local bl, bm, br = box:CreateTexture(nil, "BACKGROUND"), box:CreateTexture(nil, "BACKGROUND"), box:CreateTexture(nil, "BACKGROUND")
  if ns.SetForeverArt(bl, "common-search-border-left-c60") and ns.SetForeverArt(bm, "common-search-border-middle-c60")
      and ns.SetForeverArt(br, "common-search-border-right-c60") then
    local cap = math.floor(16 * 28 / 40 + 0.5)
    bl:SetPoint("TOPLEFT"); bl:SetPoint("BOTTOMLEFT"); bl:SetWidth(cap)
    br:SetPoint("TOPRIGHT"); br:SetPoint("BOTTOMRIGHT"); br:SetWidth(cap)
    bm:SetPoint("TOPLEFT", bl, "TOPRIGHT"); bm:SetPoint("BOTTOMRIGHT", br, "BOTTOMLEFT")
  else
    bl:Hide(); bm:Hide(); br:Hide()
    local plate = UI.threeSlice(box, 0, 12, 10)
    plate.Row(192)
  end
  -- lupa dibujada: aro y mango
  local lens = circle(box, "OVERLAY", 11, UI.AMBER[1], UI.AMBER[2], UI.AMBER[3], 0.9)
  lens:SetPoint("LEFT", 9, 1)
  local hole = circle(box, "OVERLAY", 7, 0.07, 0.065, 0.06, 1)
  hole:SetPoint("CENTER", lens, "CENTER")
  local handle = box:CreateLine(nil, "OVERLAY")
  handle:SetColorTexture(UI.AMBER[1], UI.AMBER[2], UI.AMBER[3], 0.9)
  handle:SetThickness(2)
  handle:SetStartPoint("CENTER", lens, 4, -4)
  handle:SetEndPoint("CENTER", lens, 8, -8)
  local hint = UI.label(box, 12, UI.INK_SOFT)
  hint:SetPoint("LEFT", 28, 0)
  hint:SetText(T("search"))
  local clear = CreateFrame("Button", nil, box)
  clear:SetSize(18, 18)
  clear:SetPoint("RIGHT", -6, 0)
  local x = UI.label(clear, 14, UI.INK_SOFT)
  x:SetPoint("CENTER")
  x:SetText("×")
  clear:SetScript("OnClick", function() box:SetText(""); box:ClearFocus() end)
  clear:SetScript("OnEnter", function() x:SetTextColor(unpack(UI.AMBER)) end)
  clear:SetScript("OnLeave", function() x:SetTextColor(unpack(UI.INK_SOFT)) end)
  local function sync()
    local t = box:GetText() or ""
    hint:SetShown(t == "" and not box:HasFocus())
    clear:SetShown(t ~= "")
  end
  box:SetScript("OnTextChanged", function(self)
    query = (self:GetText() or ""):lower():match("^%s*(.-)%s*$") or ""
    sync()
    list.SetScroll(0); gallery.SetScroll(0)
    layoutList()
  end)
  box:SetScript("OnEditFocusGained", sync)
  box:SetScript("OnEditFocusLost", sync)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  box:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
    -- Intro abre la primera instancia que coincida
    for _, e in ipairs(entries) do if visible(e) then A.Select(e.id) break end end
  end)
  sync()
  return box
end

local chips = {}
local function buildChips(parent, below)
  local prev
  local total = 0
  for _, f in ipairs(FILTERS) do
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(24)
    -- el botón pequeño de Forever (normal, encima, pulsado y elegido); sin él, la placa de siempre
    local art = hslice(b, 0.15)
    local plate
    if not art.Set(CHIP_ART.normal) then
      plate = UI.threeSlice(b, 128, 12, 8)
    end
    local fs = UI.label(b, 11, UI.INK_SOFT)
    fs:SetPoint("CENTER", 0, 1)
    fs:SetText(T(f.key))
    b:SetWidth((fs:GetStringWidth() or 40) + 24)
    function b.Paint()
      local on = filter == f.id
      if plate then
        plate.Row(on and 64 or (b.hover and 32 or 0))
      else
        art.Set((b.down and CHIP_ART.pressed) or (on and CHIP_ART.selected) or (b.hover and CHIP_ART.hover) or CHIP_ART.normal)
      end
      fs:SetTextColor(unpack((on and { 1, 1, 1 }) or (b.hover and UI.AMBER) or UI.GOLD or UI.INK_SOFT))
    end
    b:SetScript("OnEnter", function() b.hover = true; b.Paint() end)
    b:SetScript("OnLeave", function() b.hover = false; b.down = false; b.Paint() end)
    b:SetScript("OnMouseDown", function() b.down = true; b.Paint() end)
    b:SetScript("OnMouseUp", function() b.down = false; b.Paint() end)
    b:SetScript("OnClick", function()
      UI.click()
      filter = f.id
      for _, c in ipairs(chips) do c.Paint() end
      list.SetScroll(0); gallery.SetScroll(0)
      layoutList()
    end)
    if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", below, "BOTTOMLEFT", 0, -6) end
    total = total + b:GetWidth() + (prev and 4 or 0)
    prev = b
    chips[#chips + 1] = b
    b.Paint()
  end
  -- si no caben, se estrechan por igual
  if total > SIDE then
    local k = (SIDE - 4 * (#chips - 1)) / (total - 4 * (#chips - 1))
    for _, c in ipairs(chips) do c:SetWidth(c:GetWidth() * k) end
  end
  return chips[1]
end

-- botón de orden junto al título de la galería: dice el orden de ahora («Por nivel» o «A-Z») y lo
-- cambia al pulsarlo (db.atlasSort, por defecto por nivel); ordena el índice y la galería
local function buildSortButton(parent)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(24)
  local art = hslice(b, 0.15)
  local plate
  if not art.Set(CHIP_ART.normal) then plate = UI.threeSlice(b, 128, 12, 8) end
  local fs = UI.label(b, 11, UI.INK_SOFT)
  fs:SetPoint("CENTER", 0, 1)
  function b.Paint()
    fs:SetText(T(sortByLevel() and "sort_level" or "sort_name"))
    b:SetWidth((fs:GetStringWidth() or 40) + 24)
    if plate then
      plate.Row(b.hover and 32 or 0)
    else
      art.Set((b.down and CHIP_ART.pressed) or (b.hover and CHIP_ART.hover) or CHIP_ART.normal)
    end
    fs:SetTextColor(unpack((b.hover and UI.AMBER) or UI.GOLD or UI.INK_SOFT))
  end
  b:SetScript("OnEnter", function(self)
    b.hover = true; b.Paint()
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T(sortByLevel() and "sort_level" or "sort_name"), UI.AMBER[1], UI.AMBER[2], UI.AMBER[3])
    GameTooltip:AddLine(T("sort_tip"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function()
    b.hover = false; b.down = false; b.Paint()
    if GameTooltip then GameTooltip:Hide() end
  end)
  b:SetScript("OnMouseDown", function() b.down = true; b.Paint() end)
  b:SetScript("OnMouseUp", function() b.down = false; b.Paint() end)
  b:SetScript("OnClick", function(self)
    UI.click()
    ns.db.atlasSort = sortByLevel() and "name" or "level"
    sortEntries()
    b.Paint()
    list.SetScroll(0); gallery.SetScroll(0)
    layoutList()
    if GameTooltip and GameTooltip:IsOwned(self) then self:GetScript("OnEnter")(self) end
  end)
  b.Paint()
  return b
end

---------------------------------------------------------------------------
-- Visor del mapa (derecha)
---------------------------------------------------------------------------
-- rosa de los vientos: esfera de pergamino con bisel de latón y la rosa dorada del logo
-- (Media/MapCompass.tga, tools/make_map_compass.py)
local COMPASS = "Interface\\AddOns\\DungeonMaps\\Media\\MapCompass"
local COMPASS_SIZE = 78
local function buildCompass(parent)
  local c = CreateFrame("Frame", nil, parent)
  c:SetSize(COMPASS_SIZE, COMPASS_SIZE)
  c:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -12, 12)
  c:SetFrameLevel(parent:GetFrameLevel() + OVER + 6)
  local t = c:CreateTexture(nil, "OVERLAY")
  t:SetAllPoints()
  t:SetTexture(COMPASS)
  c.tex = t
  return c
end

-- escala gráfica: placa oscura con filo de bronce, una regla de cuatro tramos (pergamino y bronce)
-- con sus marcas, el 0 a la izquierda y la distancia total a la derecha
local PARCH = { 0.93, 0.85, 0.66 }
local DARK_BRONZE = { 0.36, 0.25, 0.10 }
local SCALE_PAD = 10
local function buildScaleBar(parent)
  local bar = CreateFrame("Frame", nil, parent)
  bar:SetSize(150, 36)
  bar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 12, 12)
  bar:SetFrameLevel(parent:GetFrameLevel() + OVER + 6)
  local bg = solid(bar, "BACKGROUND", 0.03, 0.025, 0.02, 0.72)
  bg:SetAllPoints()
  local glow = fade(bar, "BACKGROUND", "VERTICAL", 0, 0)
  glow:SetAllPoints()
  if CreateColor and glow.SetGradient then
    glow:SetGradient("VERTICAL", CreateColor(0.55, 0.40, 0.16, 0.0), CreateColor(0.55, 0.40, 0.16, 0.22))
  else
    glow:Hide()
  end
  outline(bar, BRONZE[1], BRONZE[2], BRONZE[3], 0.95, "BORDER")
  local track = CreateFrame("Frame", nil, bar)
  track:SetHeight(7)
  track:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", SCALE_PAD, 8)
  bar.track = track
  outline(track, 0.08, 0.05, 0.02, 1, "OVERLAY")
  bar.segments, bar.ticks = {}, {}
  for i = 1, 4 do
    local col = (i % 2 == 1) and PARCH or DARK_BRONZE
    local seg = solid(track, "ARTWORK", col[1], col[2], col[3], 1)
    seg:SetPoint("TOP"); seg:SetPoint("BOTTOM")
    bar.segments[i] = seg
  end
  for i = 1, 5 do
    local tk = solid(bar, "OVERLAY", PARCH[1], PARCH[2], PARCH[3], 0.95)
    tk:SetWidth(1)
    tk:SetHeight((i == 1 or i == 5) and 6 or 3)
    bar.ticks[i] = tk
  end
  bar.zero = UI.label(bar, 10, PARCH)
  bar.zero:SetPoint("BOTTOMLEFT", track, "TOPLEFT", -2, 5)
  bar.zero:SetText("0")
  scaleText = UI.label(bar, 11, PARCH)
  scaleText:SetPoint("BOTTOMRIGHT", track, "TOPRIGHT", 2, 5)
  scaleText:SetJustifyH("RIGHT")
  return bar
end

local NICE = { 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000 }
local function updateScaleBar()
  -- la regla más corta de las redondas que mida al menos ~66 px y deje sitio a su texto sin
  -- pisar el 0
  local yd = NICE[#NICE]
  for _, v in ipairs(NICE) do
    scaleText:SetText(T("yards", v))
    local need = math.max(66, (scaleText:GetStringWidth() or 60) + 22)
    if v * canvas.scale >= need then yd = v break end
  end
  local segW = yd * canvas.scale / 4
  local track = scaleBar.track
  track:SetWidth(segW * 4)
  for i, seg in ipairs(scaleBar.segments) do
    seg:ClearAllPoints()
    seg:SetPoint("TOPLEFT", track, "TOPLEFT", (i - 1) * segW, 0)
    seg:SetPoint("BOTTOMLEFT", track, "BOTTOMLEFT", (i - 1) * segW, 0)
    seg:SetWidth(segW)
  end
  for i, tk in ipairs(scaleBar.ticks) do
    tk:ClearAllPoints()
    tk:SetPoint("BOTTOM", track, "TOPLEFT", (i - 1) * segW, 0)
  end
  scaleText:SetText(T("yards", yd))
  -- la placa abarca la regla y el texto de la distancia
  local tw = scaleText:GetStringWidth() or 60
  scaleBar:SetWidth(math.max(segW * 4, tw + 20) + 2 * SCALE_PAD)
end

local function trailDot(i)
  local d = trailDots[i]
  if not d then
    d = circle(mapArea.dots, "OVERLAY", 4, 1, 0.86, 0.45, 0.8)
    trailDots[i] = d
  end
  return d
end

local function fitMap()
  local map = canvas.map
  if not map then return end
  if maq and maq.map == map then
    maq:SetView(ns.Maqueta.DEFAULT_YAW, ns.Maqueta.DEFAULT_PITCH)
    maq:Fit()
  end
  local b = map.focus or map.bounds   -- la parte propia de la instancia, sin el exterior
  local aw, ah = mapArea:GetWidth() or 600, mapArea:GetHeight() or 400
  canvas.ox, canvas.oy = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2
  canvas.scale = math.min(aw / math.max(10, b[3] - b[1]), ah / math.max(10, b[4] - b[2])) * 0.92
end

local function updateFooter()
  foot.floors:SetLabel(ns.db.floors == "all" and T("all_floors") or T("my_floor"))
  foot.follow:SetLabel(follow and T("following") or T("follow_me"))
  foot.trail:SetLabel(ns.db.trail ~= false and T("trail_on") or T("trail_off"))
  foot.route:SetLabel(ns.EditorRuta.Editing(selected) and T("route_editing") or T("route_edit"))
  foot.route:SetActive(ns.EditorRuta.Editing(selected))
  foot.follow:SetShown(hereID ~= nil and hereID == selected)
  foot.view:SetLabel(is3D() and T("view_2d") or T("view_3d"))
  if hintText then
    hintText:SetText(is3D() and T("hint_3d") or T("hint"))
    -- con el panel de misiones o de botín encima, la ayuda del mapa no asoma bajo su pie
    hintText:SetShown(not drawerMode)
  end
  local nq = selected and ns.QuestLoot.Count(selected) or 0
  foot.quests:SetLabel(nq > 0 and T("ql_quests_n", nq) or T("ql_quests"))
  foot.loot:SetLabel(T("ql_loot"))
  foot.quests:SetActive(drawerMode == "quests")
  foot.loot:SetActive(drawerMode == "loot")
  -- el panel sale por la izquierda: con él abierto, la escala y "Seguirme" se apartan a su derecha
  local lx = drawerMode and (drawer:GetWidth() + 4) or 12
  if scaleBar then
    scaleBar:ClearAllPoints()
    scaleBar:SetPoint("BOTTOMLEFT", mapArea, "BOTTOMLEFT", lx, 12)
  end
  if foot.follow then
    foot.follow:ClearAllPoints()
    foot.follow:SetPoint("BOTTOMLEFT", mapArea, "BOTTOMLEFT", lx, 56)
  end
  -- si la barra de botones no cabe a lo ancho, botín, misiones y galería se quedan en su icono
  local avail = viewer and viewer:GetWidth() or 0
  local function need()
    return foot.back:GetWidth() + foot.view:GetWidth() + foot.floors:GetWidth() + foot.trail:GetWidth() + 18
      + foot.route:GetWidth() + 6
      + foot.quests:GetWidth() + foot.loot:GetWidth() + 6 + 16
  end
  for _, b in ipairs({ foot.loot, foot.quests, foot.back }) do b:SetCompact(false) end
  if avail > 0 then
    for _, b in ipairs({ foot.loot, foot.quests, foot.back }) do
      if need() <= avail then break end
      b:SetCompact(true)
    end
  end
  if compass then compass:SetShown(not is3D()) end
  if scaleBar then scaleBar:SetShown(not is3D()) end
end

-- abre o cierra el panel de misiones o de botín ("quests"/"loot"); el mismo otra vez lo cierra
local function toggleDrawer(mode)
  drawerMode = (drawerMode ~= mode) and mode or nil
  drawer:SetMap(selected)
  drawer:SetMode(drawerMode)
  updateFooter(); A.Redraw()
end

-- el panel abierto en el botín de un jefe (clic en su icono del plano o en su retrato)
local function showBossLoot(m)
  local key = m and ((m.enc and "b" .. m.enc) or (m.kind == "rare" and m.id and "r" .. m.id))
  if not (drawer and key) then return end
  UI.click()
  drawerMode = "loot"
  drawer:SetMap(selected)
  drawer:ShowLoot(key)
  updateFooter(); A.Redraw()
end
A.ShowBossLoot = showBossLoot
ns.Bosses.onBossClick = function(m) showBossLoot(m) end

local function buildViewer(parent)
  viewer = CreateFrame("Frame", nil, parent)
  viewer:SetAllPoints()
  -- el nombre de la instancia y su estado, arriba en el centro
  mapTitle = UI.label(viewer, 20, UI.AMBER, ns.FONT_TITLE)
  mapTitle:SetPoint("TOPLEFT", TITLE_INSET, -2)
  mapTitle:SetPoint("TOPRIGHT", -TITLE_INSET, -2)
  mapTitle:SetJustifyH("CENTER")
  mapSub = UI.label(viewer, 11, UI.INK_SOFT)
  mapSub:SetPoint("TOPLEFT", mapTitle, "BOTTOMLEFT", 0, -3)
  mapSub:SetPoint("TOPRIGHT", mapTitle, "BOTTOMRIGHT", 0, -3)
  mapSub:SetJustifyH("CENTER")

  mapArea = CreateFrame("Frame", "DungeonMapsAtlasMap", viewer)
  mapArea:SetPoint("TOPLEFT", 0, MAP_TOP)
  mapArea:SetPoint("BOTTOMRIGHT", 0, 0)
  mapArea:SetClipsChildren(true)
  mapArea:EnableMouse(true)
  mapArea:EnableMouseWheel(true)
  local dark = mapArea:CreateTexture(nil, "BACKGROUND", nil, -8)
  dark:SetAllPoints()
  dark:SetColorTexture(0.035, 0.03, 0.028, 0.92)
  local edgeF = CreateFrame("Frame", nil, viewer)
  edgeF:SetAllPoints(mapArea)
  edgeF:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 9)
  outline(edgeF, BRONZE[1], BRONZE[2], BRONZE[3], 0.9, "OVERLAY")
  canvas = ns.Canvas.New(mapArea, "paper")
  canvas.frame:SetAllPoints(mapArea)
  maq = ns.Maqueta.New(mapArea)
  maq.frame:SetAllPoints(mapArea)
  maq.frame:SetFrameLevel(mapArea:GetFrameLevel() + 1)
  maq.frame:Hide()
  -- los jefes, arriba a la derecha (las misiones salen por la izquierda), sin pisar la rosa
  bossList = ns.BossList.Attach(mapArea, "paper", "right", COMPASS_SIZE + 16)
  bossList:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 10)
  mapArea.dots = CreateFrame("Frame", nil, mapArea)
  mapArea.dots:SetAllPoints(mapArea)
  mapArea.dots:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 3)
  marker = CreateFrame("Frame", nil, mapArea)
  marker:SetSize(1, 1)
  marker:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 8)
  arrow = ns.NewPlayerArrow(marker, "map", 30)
  compass = buildCompass(mapArea)
  scaleBar = buildScaleBar(mapArea)
  local hintHolder = CreateFrame("Frame", nil, mapArea)
  hintHolder:SetAllPoints(mapArea)
  hintHolder:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 7)
  local hint = UI.label(hintHolder, 10, ns.PAPER)
  hint:SetPoint("BOTTOM", mapArea, "BOTTOM", 0, 8)
  hint:SetAlpha(0.7)
  hint:SetText(T("hint"))
  hintText = hint

  mapArea:SetScript("OnMouseWheel", function(_, delta)
    if IsControlKeyDown and IsControlKeyDown() and ns.Options.WheelScale then
      ns.Options.WheelScale(delta) return
    end
    local cx, cy = GetCursorPosition()
    local s = mapArea:GetEffectiveScale()
    local mx, my = mapArea:GetCenter()
    local dx, dy = cx / s - mx, my - cy / s
    local v = view()
    local wx, wy = v:Unproject(dx, dy)
    v.scale = math.max(0.15, math.min(12, v.scale * (delta > 0 and 1.25 or 0.8)))
    if v == maq then
      local nx, ny = v:Unproject(dx, dy)
      v.ox, v.oy = v.ox + wx - nx, v.oy + wy - ny
    else
      v.ox, v.oy = wx - dx / v.scale, wy - dy / v.scale
    end
    if follow then follow = false; updateFooter() end
    A.Redraw()
  end)
  mapArea:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
      local cx, cy = GetCursorPosition()
      local v = view()
      local pan = v ~= maq or (IsShiftKeyDown and IsShiftKeyDown())
      dragging = { cx, cy, v.ox, v.oy, v.yaw, v.pitch, pan = pan }
    elseif button == "RightButton" then
      -- editando tu ruta, el clic derecho quita el último punto
      if ns.EditorRuta.Editing(selected) then ns.EditorRuta.Undo() else fitMap(); A.Redraw() end
    end
  end)
  mapArea:SetScript("OnMouseUp", function(_, button)
    -- editando tu ruta: un clic sin arrastrar pone un punto (en el plano, no en la maqueta)
    if button == "LeftButton" and dragging and not dragging.moved and not is3D() and ns.EditorRuta.Editing(selected) then
      local cx, cy = GetCursorPosition()
      local s = mapArea:GetEffectiveScale()
      local mx, my = mapArea:GetCenter()
      local x, y = canvas:Unproject(cx / s - mx, my - cy / s)
      ns.EditorRuta.Add(x, y, canvas.zFilter)
    end
    dragging = nil
  end)
  mapArea:SetScript("OnHide", function() dragging = nil end)

  -- barra de encima del plano: a la izquierda, volver a la galería, 3D, plantas y rastro; a la
  -- derecha, misiones y botín
  foot.back = foreverButton(viewer, BACK_ICON, function() A.Select(nil) end,
    { h = ROW_H, font = 13, min = 64, iconW = 13, iconH = 20 })
  foot.back:SetLabel(T("gallery"))
  foot.back:SetPoint("TOPLEFT", viewer, "TOPLEFT", 0, ROW_Y)
  UI.tooltip(foot.back, T("gallery"), T("gallery_tip"))
  foot.view = plateButton(viewer, function() A.Set3D(not is3D()) end)
  foot.view:SetPoint("LEFT", foot.back, "RIGHT", 6, 0)
  foot.floors = plateButton(viewer, function()
    ns.db.floors = (ns.db.floors == "all") and "mine" or "all"
    updateFooter(); A.Redraw()
    if ns.WorldMapLayer and ns.WorldMapLayer.Update then ns.WorldMapLayer.Update() end
  end)
  foot.trail = plateButton(viewer, function()
    ns.db.trail = not (ns.db.trail ~= false)
    if ns.db.trail == false then wipe(trail) end
    updateFooter(); A.Redraw()
  end)
  foot.floors:SetPoint("LEFT", foot.view, "RIGHT", 6, 0)
  foot.trail:SetPoint("LEFT", foot.floors, "RIGHT", 6, 0)
  -- tu propia ruta: el editor (EditorRuta.lua) con su panel sobre el plano
  foot.route = plateButton(viewer, function()
    if is3D() then A.Set3D(false) end
    ns.EditorRuta.Toggle(selected)
  end)
  foot.route:SetPoint("LEFT", foot.trail, "RIGHT", 6, 0)
  UI.tooltip(foot.route, T("route_edit"), T("route_edit_tip"))
  ns.EditorRuta.AttachPanel(mapArea, plateButton, mapArea:GetFrameLevel() + OVER + 13)
  ns.EditorRuta.onChange = function() updateFooter() end
  -- "Seguirme" (solo dentro de la instancia): sobre el plano, encima de la escala
  foot.follow = plateButton(viewer, function() follow = true; updateFooter(); A.Redraw() end)
  foot.follow:SetPoint("BOTTOMLEFT", mapArea, "BOTTOMLEFT", 12, 56)
  foot.follow:SetFrameLevel(mapArea:GetFrameLevel() + OVER + 11)
  -- misiones y botín: los botones van arriba a la derecha y abren el panel sobre el lado izquierdo
  -- del mapa (la lista de jefes queda a la derecha)
  drawer = ns.QuestLoot.AttachDrawer(mapArea, scrollPanel, mapArea:GetFrameLevel() + OVER + 12, "left")
  drawer.onChange = function() A.Redraw() end
  -- en la ficha de una misión, el icono de la mazmorra de un sitio de dentro cierra el panel y
  -- centra el plano en él (ya marcado); "Mostrar en el mapa" de un sitio de fuera abre el mapa del
  -- juego en su zona, con la marca y el punto de ruta
  drawer.onCenter = function(pt)
    if drawerMode then toggleDrawer(drawerMode) end
    if type(pt) == "table" and pt[1] then
      canvas.ox, canvas.oy = pt[1], pt[2]
      if maq then maq.ox, maq.oy = pt[1], pt[2] end
      follow = false
    end
    updateFooter(); A.Redraw()
  end
  drawer.onWorld = function(q, place, role)
    if ns.QuestPin and ns.QuestPin.Show(q, place, role) then
      if ns.Options and ns.Options.Close then ns.Options.Close() end
    end
  end
  local small = { h = ROW_H, font = 13, min = 64, icon = 22 }
  foot.loot = foreverButton(viewer, LOOT_ICON, function() toggleDrawer("loot") end, small)
  foot.loot:SetPoint("TOPRIGHT", viewer, "TOPRIGHT", 0, ROW_Y)
  foot.quests = foreverButton(viewer, QUEST_ICON, function() toggleDrawer("quests") end, small)
  foot.quests:SetPoint("RIGHT", foot.loot, "LEFT", -6, 0)
  mapTitle:SetWordWrap(false)
  mapSub:SetWordWrap(false)
  viewer:SetScript("OnSizeChanged", function() if selected then updateFooter() end end)

  viewer:SetScript("OnUpdate", function()
    if dragging then
      local cx, cy = GetCursorPosition()
      local s = mapArea:GetEffectiveScale()
      local v = view()
      local mx, my = (cx - dragging[1]) / s, (cy - dragging[2]) / s
      -- un clic sin arrastrar (menos de 4 px) no mueve el mapa ni quita "Seguirme"
      if not dragging.moved and mx * mx + my * my >= 16 then dragging.moved = true end
      if not dragging.moved then
        -- quieto
      elseif not dragging.pan and v == maq then
        v:SetView(dragging[5] - mx * 0.01, dragging[6] - my * 0.008)
      elseif v == maq then
        -- desplazar en el plano: el movimiento de pantalla vuelto a yardas del suelo
        local u, w = -mx / v.scale, my / v.scale / math.max(0.05, math.cos(v.pitch))
        local c, sn = math.cos(v.yaw), math.sin(v.yaw)
        v.ox = dragging[3] + u * c + w * sn
        v.oy = dragging[4] - u * sn + w * c
        if follow then follow = false; updateFooter() end
      else
        v.ox = dragging[3] - mx / v.scale
        v.oy = dragging[4] + my / v.scale
        if follow then follow = false; updateFooter() end
      end
    end
    A.Redraw()
  end)
  viewer:Hide()
end

---------------------------------------------------------------------------
-- Construcción dentro de la pestaña "Atlas" de la ventana (Options.lua)
---------------------------------------------------------------------------
function A.Build(p)
  if built then return end
  built = true
  page = p
  UI = ns.UI
  collect()
  sortEntries()

  local side = CreateFrame("Frame", nil, page)
  side:SetPoint("TOPLEFT")
  side:SetPoint("BOTTOMLEFT")
  side:SetWidth(SIDE)
  -- buscador y filtros: encima del índice o, con el índice plegado, arriba a la derecha de la galería
  local tools = CreateFrame("Frame", nil, page)
  tools:SetSize(SIDE, 58)
  local search = buildSearch(tools)
  buildChips(tools, search)
  local listArea = CreateFrame("Frame", nil, side)
  listArea:SetPoint("TOPLEFT", side, "TOPLEFT", 0, -66)
  listArea:SetPoint("BOTTOMRIGHT", side, "BOTTOMRIGHT", -10, 0)
  list = scrollPanel(side)
  list.frame:SetAllPoints(listArea)
  list.empty = UI.label(side, 12, UI.INK_SOFT)
  list.empty:SetPoint("TOP", listArea, "TOP", 0, -20)
  list.empty:SetText(T("no_results"))
  list.empty:Hide()

  -- separador vertical de bronce
  local sep = solid(page, "ARTWORK", BRONZE[1], BRONZE[2], BRONZE[3], 0.45)
  sep:SetWidth(1)
  sep:SetPoint("TOPLEFT", side, "TOPRIGHT", GAP / 2, 0)
  sep:SetPoint("BOTTOMLEFT", side, "BOTTOMRIGHT", GAP / 2, 0)

  local right = CreateFrame("Frame", nil, page)

  gallery = { root = CreateFrame("Frame", nil, right) }
  gallery.root:SetAllPoints()
  local gTitle = UI.label(gallery.root, 20, UI.AMBER, ns.FONT_TITLE)
  gTitle:SetText(T("atlas_title"))
  sortBtn = buildSortButton(gallery.root)
  sortBtn:SetPoint("LEFT", gTitle, "RIGHT", 14, 0)
  gallery.sub = UI.label(gallery.root, 11, UI.INK_SOFT)
  if gallery.sub.SetWordWrap then gallery.sub:SetWordWrap(false) end
  gallery.root:SetScript("OnSizeChanged", function() layoutList() end)
  local gArea = CreateFrame("Frame", nil, gallery.root)
  gArea:SetPoint("TOPLEFT", 0, -48)
  gArea:SetPoint("BOTTOMRIGHT", -10, 0)
  local gs = scrollPanel(gallery.root)
  gs.frame:SetAllPoints(gArea)
  gallery.child, gallery.SetScroll, gallery.SetContentHeight = gs.child, gs.SetScroll, gs.SetContentHeight

  buildViewer(right)
  for _, e in ipairs(entries) do
    buildCard(list.child, e)
    buildGalleryCard(gallery.child, e)
  end

  -- plegar el índice de texto (solo las tarjetas de la galería) y volver a mostrarlo; se recuerda
  -- en db.atlasListHidden (sin guardar, plegado). La flecha de Forever va junto al buscador o, plegado, arriba a la izquierda.
  local toggle = CreateFrame("Button", nil, page)
  toggle:SetSize(24, 24)
  toggle:SetFrameLevel(page:GetFrameLevel() + 30)
  local tArt = toggle:CreateTexture(nil, "ARTWORK")
  tArt:SetAllPoints()
  local tHl = toggle:CreateTexture(nil, "HIGHLIGHT")
  tHl:SetAllPoints()
  tHl:SetBlendMode("ADD")
  tHl:SetAlpha(0.35)
  listToggle, listTools = toggle, tools
  A._side = side
  local function chipsWidth()
    local w = 0
    for i, c in ipairs(chips) do w = w + c:GetWidth() + (i > 1 and 4 or 0) end
    return w
  end
  local function paintToggle(down)
    local hidden = listHidden()
    local name = "profession-button-arrow-" .. (hidden and "right" or "left") .. (down and "-pressed" or "") .. "-c60"
    if not ns.SetForeverArt(tArt, name) then
      tArt:SetTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. (hidden and "NextPage" or "PrevPage") .. "-Up")
      tArt:SetTexCoord(0, 1, 0, 1)
    end
    ns.SetForeverArt(tHl, name)
  end
  local function applyListMode()
    local hidden = listHidden()
    side:SetShown(not hidden)
    sep:SetShown(not hidden)
    right:ClearAllPoints()
    if hidden then right:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    else right:SetPoint("TOPLEFT", side, "TOPRIGHT", GAP, 0) end
    right:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
    tools:ClearAllPoints()
    chips[1]:ClearAllPoints()
    toggle:ClearAllPoints()
    gTitle:ClearAllPoints()
    gallery.sub:ClearAllPoints()
    if hidden then
      -- buscador y filtros en una fila, arriba a la derecha de la galería
      chips[1]:SetPoint("LEFT", search, "RIGHT", 10, 0)
      tools:SetSize(SEARCH_W + 10 + chipsWidth(), 28)
      tools:SetPoint("TOPRIGHT", right, "TOPRIGHT", -10, -6)
      toggle:SetPoint("TOPLEFT", right, "TOPLEFT", 0, -6)
      gTitle:SetPoint("TOPLEFT", gallery.root, "TOPLEFT", 32, -2)
      gallery.sub:SetPoint("TOPLEFT", gallery.root, "TOPLEFT", 32, -27)
      gallery.sub:SetPoint("TOPRIGHT", gallery.root, "TOPRIGHT", -(tools:GetWidth() + 24), -27)
    else
      chips[1]:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -6)
      tools:SetSize(SIDE, 58)
      tools:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
      toggle:SetPoint("LEFT", search, "RIGHT", 4, 0)
      gTitle:SetPoint("TOPLEFT", gallery.root, "TOPLEFT", 2, -2)
      gallery.sub:SetPoint("TOPLEFT", gallery.root, "TOPLEFT", 2, -27)
      gallery.sub:SetPoint("TOPRIGHT", gallery.root, "TOPRIGHT", -10, -27)
    end
    -- plegado, el buscador solo se ve con la galería (con un mapa abierto, arriba van sus botones)
    tools:SetShown(not hidden or gallery.root:IsShown())
    paintToggle(false)
    layoutList()
  end
  A.ApplyListMode = applyListMode
  toggle:SetScript("OnMouseDown", function() paintToggle(true) end)
  toggle:SetScript("OnMouseUp", function() paintToggle(false) end)
  toggle:SetScript("OnClick", function()
    UI.click()
    ns.db.atlasListHidden = not listHidden()
    applyListMode()
    if GameTooltip then GameTooltip:Hide() end
  end)
  toggle:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    local hidden = listHidden()
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T(hidden and "atlas_show_list" or "atlas_hide_list"), UI.AMBER[1], UI.AMBER[2], UI.AMBER[3])
    GameTooltip:AddLine(T("atlas_list_tip"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  toggle:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  applyListMode()
  page:HookScript("OnShow", function() A.Refresh() end)
end

---------------------------------------------------------------------------
-- Actualización
---------------------------------------------------------------------------
local lastTrailX, lastTrailY
-- lienzo y lista de jefes del atlas (para las pruebas)
function A.Canvas() return canvas end
function A.Drawer() return drawer end
A._entries = function() return entries end   -- para las pruebas
A._foot = foot
A._listToggle = function() return listToggle, listTools end
A._sortButton = function() return sortBtn end
function A.ToggleDrawer(mode) if built and drawer then toggleDrawer(mode) end end
function A.BossList() return bossList end
function A._scaleBar() return scaleBar end

-- clic en un jefe de la lista: el mapa se centra en él y deja de seguirte
local bossListKey, bossListAt = nil, -1   -- última pintura de la lista de jefes (A.Redraw)
local scaleShown                           -- escala con la que se pintó la regla
local function pickBoss(x, y)
  canvas.ox, canvas.oy = x, y
  if maq then maq.ox, maq.oy = x, y end
  follow = false
  A.Redraw()
end

function A.Redraw()
  if not (viewer and viewer:IsVisible() and canvas.map) then return end
  local live = hereID and hereID == selected
  local x, y, z, heading, _, fixed
  if live then x, y, z, heading, _, fixed = ns.Locator.Get() end

  local v = view()
  if v == maq and maq.map ~= canvas.map then
    maq:SetMap(canvas.map)
    maq:SetView(ns.Maqueta.DEFAULT_YAW, ns.Maqueta.DEFAULT_PITCH)
    maq:Fit()
  end
  canvas.frame:SetShown(v == canvas)
  maq.frame:SetShown(v == maq)

  if live and fixed then
    if follow then canvas.ox, canvas.oy = x, y; maq.ox, maq.oy, maq.oz = x, y, z end
    canvas.zFilter = (ns.db.floors ~= "all") and ns.Locator.Floor(z, fixed) or nil
    maq.zFilter = canvas.zFilter
    if ns.db.trail ~= false then
      if not lastTrailX or (x - lastTrailX) ^ 2 + (y - lastTrailY) ^ 2 > 9 then
        trail[#trail + 1] = { x, y, z }
        if #trail > 400 then table.remove(trail, 1) end
        lastTrailX, lastTrailY = x, y
      end
    end
    local name = ns.ZoneLayer.Room(selected, canvas.map, x, y, z)
    mapSub:SetText(((name and name ~= "") and (name .. "  ·  ") or "") .. ns.Locator.Status())
  else
    -- dudando: la planta de la última posición segura (fuera de la instancia, todas)
    canvas.zFilter = (live and ns.db.floors ~= "all") and ns.Locator.Floor() or nil
    maq.zFilter = canvas.zFilter
    if live then
      mapSub:SetText(ns.Locator.IsRunning() and ns.Locator.Status() or T("locator_off"))
    else
      mapSub:SetText(T(KIND_KEY[kindOf(canvas.map)]) .. "  ·  " .. (hereID and T("other_instance") or T("browsing")))
    end
  end
  v:Layout()
  -- los bordes de subzona son del plano: en la maqueta no se dibujan
  if v ~= canvas then ns.ZoneLayer.HideAll("paper")
  elseif live and fixed then ns.ZoneLayer.Draw("paper", canvas, x, y, z) else ns.ZoneLayer.Draw("paper", canvas) end
  ns.Bosses.Draw("paper", mapArea, v, mapArea:GetFrameLevel() + OVER)
  ns.QuestLoot.Draw("paper", mapArea, v, mapArea:GetFrameLevel() + OVER + 2, nil, selected)
  -- la lista de jefes cambia poco (otro mapa, otro alto, un jefe muerto): cada medio segundo basta
  local now = Call(GetTime) or 0
  local key = tostring(selected) .. ":" .. math.floor(mapArea:GetHeight() or 0) .. ":" .. tostring(ns.db.bosses)
  if key ~= bossListKey or now - bossListAt >= 0.5 then
    bossListKey, bossListAt = key, now
    ns.BossList.Update(bossList, selected, pickBoss, showBossLoot)
  end
  if drawer then drawer:SetMap(selected) end
  if live then ns.Allies.Draw("paper", mapArea.dots, v) else ns.Allies.HideAll("paper") end

  local n = 0
  if live and ns.db.trail ~= false then
    for i, p in ipairs(trail) do
      local dx, dy = v:Project(p[1], p[2], p[3])
      n = n + 1
      local d = trailDot(n)
      d:ClearAllPoints()
      d:SetPoint("CENTER", mapArea.dots, "CENTER", dx, -dy)
      d:SetAlpha(0.15 + 0.6 * i / #trail)
      d:Show()
    end
  end
  for i = n + 1, #trailDots do trailDots[i]:Hide() end

  local guess = live and x and not fixed and ns.Locator.UsingMotor and ns.Locator.UsingMotor()
  if (live and fixed) or guess then
    marker:SetAlpha(fixed and 1 or 0.45)
    local dx, dy = v:Project(x, y, z)
    marker:ClearAllPoints()
    marker:SetPoint("CENTER", mapArea, "CENTER", dx, -dy)
    -- en la maqueta el mapa está girado: la flecha gira con él
    arrow:SetRotation((heading or 0) - (v == maq and maq.yaw or 0))
    marker:Show()
  else
    marker:Hide()
  end
  -- la regla de la escala solo cambia con el zoom
  if v == canvas and canvas.scale ~= scaleShown then scaleShown = canvas.scale; updateScaleBar() end
end

-- vuelve a pintar el listado (instancia actual) y la vista abierta
function A.Refresh()
  if not built then return end
  hereID = ns.CurrentInstance()
  bossListKey, scaleShown = nil, nil   -- se vuelven a pintar ya (idioma, jefes muertos, opciones)
  for _, e in ipairs(entries) do paintCard(e) end
  gallery.sub:SetText(hereID and ns.Maps[hereID] and (T("here_now") .. ": " .. ns.MapName(ns.Maps[hereID]))
    or T("choose_place"))
  if selected then updateFooter() end
end

-- abre un mapa en el visor (nil = galería)
function A.Select(id)
  if not built then return end
  if id ~= selected and ns.EditorRuta.Editing(selected) then ns.EditorRuta.Stop() end
  local map = id and ns.Maps[id]
  hereID = ns.CurrentInstance()
  if not map then
    selected = nil
    viewer:Hide()
    gallery.root:Show()
    if listTools then listTools:Show() end
    canvas:SetMap(nil)
    if maq then maq:SetMap(nil) end
    A.Refresh()
    return
  end
  gallery.root:Hide()
  viewer:Show()
  if listTools then listTools:SetShown(not listHidden()) end
  if selected ~= id then
    selected = id
    canvas:SetMap(map)
    if is3D() then maq:SetMap(map); maq:SetView(ns.Maqueta.DEFAULT_YAW, ns.Maqueta.DEFAULT_PITCH) end
    wipe(trail); lastTrailX = nil
    follow = true
    fitMap()
    if hereID == id then canvas.scale = math.max(canvas.scale, 2.2) end
    if is3D() then maq:Fit() end
  end
  mapTitle:SetText(ns.MapName(map))
  A.Refresh()
  updateFooter()
  -- que la tarjeta elegida quede a la vista en el listado
  for _, e in ipairs(entries) do
    if e.id == id and e.card:IsShown() then
      local top = -(select(5, e.card:GetPoint(1)) or 0)
      local h = list.frame:GetHeight() or 0
      local cur = list.frame:GetVerticalScroll() or 0
      if top < cur or top + CARD_H > cur + h then list.SetScroll(top - 40) end
      break
    end
  end
  A.Redraw()
end

---------------------------------------------------------------------------
-- API (el atlas vive en la pestaña "atlas" de la ventana)
---------------------------------------------------------------------------
function A.Show(id)
  ns.Options.Open("atlas")
  A.Select(id)
end

function A.ShowIndex()
  ns.Options.Open("atlas")
  A.Select(nil)
end

-- abre una instancia con la ficha de una de sus misiones en el panel de misiones (la lista de
-- misiones del índice y de la galería)
function A.OpenQuest(id, qid)
  if not (ns.Options.IsShown() and ns.Options.CurrentTab() == "atlas") then ns.Options.Open("atlas") end
  if not built then return end
  A.Select(id)
  if not (drawer and ns.Maps[id]) then return end
  drawer.qsel[id] = qid
  ns.QuestLoot.focus[id] = qid
  if drawerMode ~= "quests" then
    toggleDrawer("quests")
  else
    drawer:SetMap(id)
    drawer.dirty = true
    updateFooter(); A.Redraw()
  end
end

-- la misión marcada en el plano de su mazmorra, centrado en pt (sin el panel de misiones encima)
function A.ShowOnMap(id, qid, pt)
  if not (ns.Options.IsShown() and ns.Options.CurrentTab() == "atlas") then ns.Options.Open("atlas") end
  if not built then return end
  A.Select(id)
  if not (drawer and ns.Maps[id]) then return end
  ns.QuestLoot.focus[id] = qid
  drawer.qsel[id] = qid
  if drawerMode then toggleDrawer(drawerMode) end
  if drawer.onCenter then drawer.onCenter(pt) end
end

-- vista 3D (maqueta) o plano; se guarda en db.atlas3d
function A.Set3D(on)
  ns.db.atlas3d = on and true or false
  if not built then return end
  if not on and maq then maq:SetMap(nil) end   -- libera las texturas de la maqueta
  dragging = nil
  updateFooter()
  A.Redraw()
end
function A.Is3D() return is3D() end
function A.Maqueta() return maq end

function A.Selected() return selected end   -- la mazmorra elegida (para /dmaps ruta)

function A.IsShown()
  return built and ns.Options.CurrentTab() == "atlas" or false
end

function A.Toggle()
  if A.IsShown() then ns.Options.Close() return end
  if ns.Options.Open("atlas") == false then return end   -- en combate, sin construir: al acabar
  local id = ns.CurrentInstance()
  if id then A.Select(id) elseif selected then A.Select(selected) else A.Select(nil) end
end

function A.OnInstanceChanged()
  wipe(trail); lastTrailX = nil
  if not built then return end
  local id = ns.CurrentInstance()
  if A.IsShown() and id and id ~= selected then A.Select(id) else A.Refresh() end
end
