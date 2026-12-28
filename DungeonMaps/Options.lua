-- Dungeon Maps · ventana de opciones propia, diseño "Piedra rúnica"
-- Granito oscuro con borde de bronce, el título en una placa de piedra, pestañas de piedra
-- arriba (la abierta con filo de ámbar), casillas en rombo y deslizadores de ámbar. El arte
-- está en Media/Rune.tga, diseñado con PhotoCraft (tools/make_rune_ui.py).
--
-- Tamaño de la ventana: un zoom del 50 al 150 % en pasos del 5 %, nunca más del 95 % de la
-- pantalla. Se cambia con el deslizador de la barra de abajo (arrastrando, con la rueda o
-- escribiendo el porcentaje) o con Ctrl + rueda en cualquier parte de la ventana; el cambio
-- se desliza 0,15 s y el punto bajo el ratón (o el centro) se queda quieto.
--
-- La primera pestaña es el atlas (Atlas.lua): listado de instancias con miniaturas, galería y
-- el mapa de cada una. El fondo es el de las colecciones de Forever (collections-background-c60);
-- sin los atlas de Forever, Media/Background.tga (tools/make_background.py).
--
-- Se abre con el icono del minimapa, con /dmaps opciones, con el engranaje del mapa M, desde el
-- compartimento de addons y desde Opciones > AddOns > Dungeon Maps.

local ADDON, ns = ...
local T = ns.T

local O = {}
ns.Options = O

local ART = "Interface\\AddOns\\DungeonMaps\\Media\\Rune"
local BACKGROUND = "Interface\\AddOns\\DungeonMaps\\Media\\Background"
local LOGO = "Interface\\AddOns\\DungeonMaps\\Media\\Logo"   -- 512x256: aro, mapa, brújula y cinta
local ICON = "Interface\\AddOns\\DungeonMaps\\Media\\Icon"
local WIDTH, HEIGHT = 1220, 720
local SIDE_W = 214     -- barra lateral con el logo y las pestañas
local SIDE_MIN = 66    -- la barra plegada (db.sideCollapsed): solo los iconos de las pestañas
local function sideW() return (ns.db and ns.db.sideCollapsed) and SIDE_MIN or SIDE_W end
local TOP_H = 30       -- barra de título del marco metálico
local RIBBON_H = 36    -- la cinta «DUNGEON MAPS» en la barra de título, con la barra lateral plegada
local CONTENT_TOP = 78 -- donde empiezan las páginas (bajo su título)
local RIGHT_PAD = 10   -- aire entre el contenido y el marco a la derecha
-- icono de cada pestaña: atlas del cliente o archivo de Interface\Icons
local TAB_ICON = {
  atlas = { atlas = "dungeon" },
  tiers = { file = "Interface\\Icons\\INV_Chest_Plate03" },
  onyxia = { file = "Interface\\Icons\\INV_Misc_Head_Dragon_Red" },
  general = { file = "Interface\\Icons\\Trade_Engineering" },
  worldmap = { file = "Interface\\Icons\\INV_Misc_Map02" },
  minimap = { file = "Interface\\Icons\\INV_Misc_Map_01" },
  locator = { file = "Interface\\Icons\\INV_Misc_EngGizmos_20" },
  about = { file = "Interface\\Icons\\INV_Misc_Book_09" },
}
local AMBER = { 0.95, 0.78, 0.40 }
local INK = { 0.91, 0.87, 0.80 }
local INK_SOFT = { 0.63, 0.59, 0.53 }
local SCALE_MIN, SCALE_MAX, SCALE_STEP = 0.5, 1.5, 0.05
local LATIN_FONT = "Fonts\\FRIZQT__.TTF"
local SCREEN_FIT, GLIDE = 0.95, 0.15

local frame, panel, category, current
local pages, tabs, controls = {}, {}, {}
local fill = {}   -- pestaña -> { alto usado por la columna más larga, alto de la página }

---------------------------------------------------------------------------
-- Aplicar cambios
---------------------------------------------------------------------------
local function apply(key)
  if key == "minimap" or key == "miniAlpha" or key == "miniLabel" then ns.MinimapLayer.Refresh()
  elseif key == "worldMap" or key == "floors" then ns.WorldMapLayer.Update()
  elseif key == "portals" or key == "exteriorAlpha" or key == "zoneBorders" then
    ns.MinimapLayer.Refresh(); ns.WorldMapLayer.Update()
  elseif key == "locate" then ns.Refresh()
  elseif key == "bosses" then ns.WorldMapLayer.RefreshLabels(); ns.WorldMapLayer.Update()
  elseif key == "rares" or key == "patrols" or key == "route" or key == "questMarks" or key == "allies" then
    -- lo que se pinta en el mapa del mundo y en el minimapa: se vuelve a dibujar ya
    ns.MinimapLayer.Refresh(); ns.WorldMapLayer.Update()
  elseif key == "bossModel" then
    if ns.db.bossModel == false and ns.BossModel and ns.BossModel.Hide then ns.BossModel.Hide() end
  elseif key == "minimapButton" then ns.MinimapButton.Refresh()
  elseif key == "arrowScale" then ns.ApplyArrowScale()
  elseif key == "highContrast" then O.ApplyContrast()
  elseif key == "giverMarks" then
    if ns.QuestMarkers then ns.QuestMarkers._dirty() end
    if ns.QuestLoot and ns.QuestLoot.Refresh then ns.QuestLoot.Refresh() end
    ns.MinimapLayer.Refresh(); ns.WorldMapLayer.Update()
  elseif key == "bossTracker" then
    -- marcarla también lo reabre si lo cerraste con su X
    if ns.DungeonTracker then
      if ns.db.bossTracker ~= false then ns.DungeonTracker.Open()
      else ns.DungeonTracker.Refresh(); ns.DungeonTracker.Update(true) end
    end
  elseif key == "questTracker" or key == "extraClass" then
    if ns.QuestLoot and ns.QuestLoot.Refresh then ns.QuestLoot.Refresh() end
    if ns.QuestTracker and ns.QuestTracker.Refresh then ns.QuestTracker.Refresh() end
  end
  -- el atlas: sus botones (plantas, rastro, 3D) dicen lo mismo que las opciones
  if ns.Atlas.IsShown() then ns.Atlas.Refresh(); ns.Atlas.Redraw() end
end

local function click()
  if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856) end
end

---------------------------------------------------------------------------
-- Piezas de arte
---------------------------------------------------------------------------
local function cell(t, x, y, w, h)
  t:SetTexture(ART)
  t:SetTexCoord(x / 256, (x + w) / 256, y / 256, (y + h) / 256)
end

local function art(parent, layer, x, y, w, h, sub)
  local t = parent:CreateTexture(nil, layer or "ARTWORK", nil, sub or 0)
  cell(t, x, y, w, h)
  return t
end

local function label(parent, size, color, font)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(font or ns.FONT_TEXT, size, "")
  fs:SetTextColor(unpack(color or INK))
  fs:SetShadowColor(0, 0, 0, 0.95)
  fs:SetShadowOffset(2, -2)
  fs:SetJustifyH("LEFT")
  return fs
end

local function tooltip(owner, title, body)
  owner:HookScript("OnEnter", function(self)
    if not (GameTooltip and title) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(title, AMBER[1], AMBER[2], AMBER[3])
    if body then GameTooltip:AddLine(body, 1, 1, 1, true) end
    GameTooltip:Show()
  end)
  owner:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

-- Marco de 9 piezas a partir de la región cuadrada (x, y, s) de la hoja; esquinas de c píxeles
-- en la hoja y de d en pantalla; sin centro si noCenter
local function nineSlice(f, x, y, s, c, d, noCenter)
  local function piece(u0, v0, u1, v1)
    local t = f:CreateTexture(nil, "BACKGROUND")
    t:SetTexture(ART)
    t:SetTexCoord((x + u0) / 256, (x + u1) / 256, (y + v0) / 256, (y + v1) / 256)
    return t
  end
  local tl = piece(0, 0, c, c); tl:SetSize(d, d); tl:SetPoint("TOPLEFT")
  local tr = piece(s - c, 0, s, c); tr:SetSize(d, d); tr:SetPoint("TOPRIGHT")
  local bl = piece(0, s - c, c, s); bl:SetSize(d, d); bl:SetPoint("BOTTOMLEFT")
  local br = piece(s - c, s - c, s, s); br:SetSize(d, d); br:SetPoint("BOTTOMRIGHT")
  local function span(t, a, pa, b, pb) t:SetPoint("TOPLEFT", a, pa); t:SetPoint("BOTTOMRIGHT", b, pb) end
  span(piece(c, 0, s - c, c), tl, "TOPRIGHT", tr, "BOTTOMLEFT")
  span(piece(c, s - c, s - c, s), bl, "TOPRIGHT", br, "BOTTOMLEFT")
  span(piece(0, c, c, s - c), tl, "BOTTOMLEFT", bl, "TOPRIGHT")
  span(piece(s - c, c, s, s - c), tr, "BOTTOMLEFT", br, "TOPRIGHT")
  if not noCenter then span(piece(c, c, s - c, s - c), tl, "BOTTOMRIGHT", br, "TOPLEFT") end
end

-- Placa de 3 piezas (extremos fijos, centro estirado) sobre una fila de 128x32 de la hoja
local function threeSlice(f, x, cap, capD, layer)
  local L = f:CreateTexture(nil, layer or "BACKGROUND")
  local M = f:CreateTexture(nil, layer or "BACKGROUND")
  local R = f:CreateTexture(nil, layer or "BACKGROUND")
  L:SetPoint("TOPLEFT"); L:SetPoint("BOTTOMLEFT"); L:SetWidth(capD)
  R:SetPoint("TOPRIGHT"); R:SetPoint("BOTTOMRIGHT"); R:SetWidth(capD)
  M:SetPoint("TOPLEFT", L, "TOPRIGHT"); M:SetPoint("BOTTOMRIGHT", R, "BOTTOMLEFT")
  local o = {}
  function o.Row(y)
    cell(L, x, y, cap, 32)
    cell(M, x + cap, y, 128 - 2 * cap, 32)
    cell(R, x + 128 - cap, y, cap, 32)
  end
  return o
end

---------------------------------------------------------------------------
-- Piezas de Forever para los controles (Data/ForeverArt.lua)
---------------------------------------------------------------------------
local function hasArt(...)
  for i = 1, select("#", ...) do
    if not (ns.ForeverArt and ns.ForeverArt[select(i, ...)]) then return false end
  end
  return true
end

-- placa de tres piezas de un atlas de Forever: extremos de capL y capR (fracción del ancho de la
-- pieza) a su proporción, el centro estirado. Devuelve paint(nombre) para cambiar de estado.
local function foreverThree(f, capL, capR, ratio, layer)
  local L = f:CreateTexture(nil, layer or "BACKGROUND")
  local M = f:CreateTexture(nil, layer or "BACKGROUND")
  local R = f:CreateTexture(nil, layer or "BACKGROUND")
  local h = f:GetHeight() or 30
  L:SetPoint("TOPLEFT"); L:SetPoint("BOTTOMLEFT"); L:SetWidth(math.floor(h * ratio * capL + 0.5))
  R:SetPoint("TOPRIGHT"); R:SetPoint("BOTTOMRIGHT"); R:SetWidth(math.floor(h * ratio * capR + 0.5))
  M:SetPoint("TOPLEFT", L, "TOPRIGHT"); M:SetPoint("BOTTOMRIGHT", R, "BOTTOMLEFT")
  return function(name)
    ns.SetForeverArtPart(L, name, 0, 0, capL, 1)
    ns.SetForeverArtPart(M, name, capL, 0, 1 - capR, 1)
    ns.SetForeverArtPart(R, name, 1 - capR, 0, 1, 1)
  end
end

-- marco de nueve piezas de un atlas de Forever: esquinas de frac (del lado de la pieza) y px en pantalla
local function foreverNine(f, name, frac, px, layer)
  local function part(x0, y0, x1, y1)
    local t = f:CreateTexture(nil, layer or "BACKGROUND")
    ns.SetForeverArtPart(t, name, x0, y0, x1, y1)
    return t
  end
  local a, b = frac, 1 - frac
  local tl = part(0, 0, a, a); tl:SetSize(px, px); tl:SetPoint("TOPLEFT")
  local tr = part(b, 0, 1, a); tr:SetSize(px, px); tr:SetPoint("TOPRIGHT")
  local bl = part(0, b, a, 1); bl:SetSize(px, px); bl:SetPoint("BOTTOMLEFT")
  local br = part(b, b, 1, 1); br:SetSize(px, px); br:SetPoint("BOTTOMRIGHT")
  local function span(t, p, pp, q, qp) t:SetPoint("TOPLEFT", p, pp); t:SetPoint("BOTTOMRIGHT", q, qp) end
  span(part(a, 0, b, a), tl, "TOPRIGHT", tr, "BOTTOMLEFT")
  span(part(a, b, b, 1), bl, "TOPRIGHT", br, "BOTTOMLEFT")
  span(part(0, a, a, b), tl, "BOTTOMLEFT", bl, "TOPRIGHT")
  span(part(b, a, 1, b), tr, "BOTTOMLEFT", br, "TOPRIGHT")
  span(part(a, a, b, b), tl, "BOTTOMRIGHT", br, "TOPLEFT")
end

local CHECK_ART = { "profession-checkbox-c60", "talents-checkmark-c60" }
local SLIDER_ART = { "minimal_sliderbar_left-c60", "_minimal_sliderbar_middle-c60", "minimal_sliderbar_right-c60",
  "minimal_sliderbar_button-c60" }
local DROP_ART = { normal = "common-dropdown-b-button-c60", hover = "common-dropdown-b-button-hover-c60",
  open = "common-dropdown-b-button-open-c60", bg = "common-dropdown-bg-c60" }
local BUTTON_ART = { normal = "common-button-tertiary-normal-c60", hover = "common-button-tertiary-hover-c60",
  pressed = "common-button-tertiary-pressed-c60" }
local GOLD = { 1, 0.82, 0 }

-- raya bajo un título: la barra de bronce con rombos de Forever (o la de antes)
local function sectionRule(parent, h)
  if hasArt("bank-divider-c60") then
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(h)
    local paint = foreverThree(f, 0.04, 0.04, 432 / 16, "ARTWORK")
    paint("bank-divider-c60")
    return f
  end
  local t = art(parent, "ARTWORK", 128, 176, 128, 16)
  t:SetHeight(12)
  return t
end

---------------------------------------------------------------------------
-- Controles
---------------------------------------------------------------------------
-- casilla en rombo con su texto
local function check(parent, text, tip, get, set, key, width)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width or 300, 28)
  -- casilla de Forever con su marca dorada (o el rombo de antes)
  local box = b:CreateTexture(nil, "ARTWORK")
  local mark = b:CreateTexture(nil, "OVERLAY")
  local forever = hasArt(CHECK_ART[1], CHECK_ART[2])
  if forever then
    box:SetSize(24, 24)
    box:SetPoint("LEFT", 0, 0)
    ns.SetForeverArt(box, CHECK_ART[1])
    mark:SetSize(22, 17)
    mark:SetPoint("CENTER", box, "CENTER", 2, 2)
    ns.SetForeverArt(mark, CHECK_ART[2])
  else
    box:SetSize(26, 26)
    box:SetPoint("LEFT", -2, 0)
    mark:Hide()
  end
  local fs = label(b, 14, INK)
  fs:SetPoint("LEFT", box, "RIGHT", forever and 8 or 6, 0)
  -- un texto largo (alemán, francés, ruso...) se parte en líneas y la casilla crece con él
  local gap = forever and 32 or 30
  fs:SetWidth((width or 300) - gap)
  fs:SetText(text)
  local th = fs:GetStringHeight() or 16
  if th > 20 then b:SetHeight(math.ceil(th) + 8) end
  local hover = false
  local function paint()
    local on = get() and true or false
    if forever then mark:SetShown(on)
    elseif on then cell(box, 96, 128, 32, 32) else cell(box, 64, 128, 32, 32) end
    if hover then fs:SetTextColor(unpack(AMBER))
    elseif on then fs:SetTextColor(unpack(INK))
    else fs:SetTextColor(unpack(INK_SOFT)) end
  end
  b:SetScript("OnClick", function()
    set(not get())
    click()
    paint()
    apply(key)
  end)
  b:SetScript("OnEnter", function() hover = true; paint() end)
  b:SetScript("OnLeave", function() hover = false; paint() end)
  tooltip(b, tip and text, tip)
  b.refresh = paint
  function b:GetChecked() return get() and true or false end
  controls[#controls + 1] = b
  paint()
  return b
end

-- deslizador de ámbar: ranura, relleno y pomo en rombo; onSet(v) aplica el valor
local function slider(parent, width, lo, hi, step, onSet)
  local s = CreateFrame("Slider", nil, parent)
  s:SetOrientation("HORIZONTAL")
  s:SetSize(width, 16)
  local forever = hasArt(unpack(SLIDER_ART))
  local fill, knob
  if forever then
    -- ranura fina de Forever (extremos y centro), un hilo dorado dentro y su botón
    local l = s:CreateTexture(nil, "BACKGROUND")
    ns.SetForeverArt(l, SLIDER_ART[1])
    l:SetSize(10, 15)
    l:SetPoint("LEFT", 0, 0)
    local r = s:CreateTexture(nil, "BACKGROUND")
    ns.SetForeverArt(r, SLIDER_ART[3])
    r:SetSize(10, 15)
    r:SetPoint("RIGHT", 0, 0)
    local m = s:CreateTexture(nil, "BACKGROUND")
    ns.SetForeverArt(m, SLIDER_ART[2])
    m:SetPoint("TOPLEFT", l, "TOPRIGHT")
    m:SetPoint("BOTTOMRIGHT", r, "BOTTOMLEFT")
    fill = s:CreateTexture(nil, "BORDER")
    fill:SetColorTexture(GOLD[1], GOLD[2] * 0.85, 0.15, 0.6)
    fill:SetHeight(3)
    fill:SetPoint("LEFT", 5, 0)
    knob = s:CreateTexture(nil, "OVERLAY")
    ns.SetForeverArt(knob, SLIDER_ART[4])
    knob:SetSize(20, 19)
  else
    local track = art(s, "BACKGROUND", 128, 96, 128, 16)
    track:SetAllPoints()
    fill = art(s, "BORDER", 128, 112, 128, 16)
    fill:SetPoint("TOPLEFT")
    fill:SetPoint("BOTTOMLEFT")
    knob = s:CreateTexture(nil, "OVERLAY")
    cell(knob, 64, 160, 32, 32)
    knob:SetSize(22, 22)
  end
  s:SetThumbTexture(knob)
  s:SetMinMaxValues(lo, hi)
  s:SetValueStep(step)
  if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
  s:EnableMouseWheel(true)
  function s.Paint(v)
    local k = math.max(0, math.min(1, ((v or lo) - lo) / (hi - lo)))
    if forever then
      fill:SetWidth(math.max(1, (width - 10) * k))
    else
      fill:SetWidth(math.max(1, width * k))
      fill:SetTexCoord(0.5, 0.5 + 0.5 * math.max(k, 0.01), 112 / 256, 128 / 256)
    end
  end
  s:SetScript("OnMouseWheel", function(self, delta)
    local v = (self:GetValue() or lo) + (delta > 0 and step or -step)
    self:SetValue(math.max(lo, math.min(hi, v)))
  end)
  s:SetScript("OnValueChanged", function(self, v)
    v = math.floor(v / step + 0.5) * step
    s.Paint(v)
    if not s.syncing then onSet(v) end
  end)
  function s.Sync(v)
    s.syncing = true
    s:SetValue(v)
    s.syncing = false
    s.Paint(v)
  end
  return s
end

-- opción numérica: nombre, valor y deslizador
local function numeric(parent, text, key, lo, hi, step, fmt, width)
  local show = type(fmt) == "function" and fmt or function(v) return fmt:format(v) end
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(width or 300, 46)
  -- con ratón, para que salga su ayuda (la de la opción) al pasar por el nombre
  f:EnableMouse(true)
  local name = label(f, 14, INK)
  name:SetPoint("TOPLEFT")
  -- el nombre no pisa el valor de la derecha: si no cabe, se parte y la opción crece
  name:SetWidth((width or 300) - 64)
  name:SetText(text)
  local nh = name:GetStringHeight() or 16
  if nh > 20 then f:SetHeight(46 + math.ceil(nh) - 17) end
  local value = label(f, 14, AMBER)
  value:SetPoint("TOPRIGHT")
  value:SetJustifyH("RIGHT")
  local s = slider(f, (width or 300) - 8, lo, hi, step, function(v)
    ns.db[key] = math.max(lo, math.min(hi, v))
    value:SetText(show(ns.db[key]))
    apply(key)
  end)
  s:SetPoint("BOTTOMLEFT", 4, 2)
  f.refresh = function()
    local v = ns.db[key] or lo
    s.Sync(v)
    value:SetText(show(v))
  end
  controls[#controls + 1] = f
  return f
end

-- botón de piedra con filo de bronce (ámbar al pasar el ratón)
local function button(parent, text, onClick, width)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width or 180, 32)
  -- botón de Forever (oscuro con canto dorado); sin sus piezas, la placa de piedra de antes
  local forever = hasArt(BUTTON_ART.normal, BUTTON_ART.hover, BUTTON_ART.pressed)
  local plate, paintArt
  if forever then
    paintArt = foreverThree(b, 0.34, 0.34, 46 / 34)
    paintArt(BUTTON_ART.normal)
  else
    plate = threeSlice(b, 128, 12, 10)
    plate.Row(192)
  end
  local base = forever and GOLD or INK
  local fs = label(b, 14, base)
  fs:SetPoint("CENTER")
  fs:SetText(text)
  if not width then b:SetWidth(math.max(160, (fs:GetStringWidth() or 100) + 40)) end
  local function over() return b.IsMouseOver and b:IsMouseOver() end
  b:SetScript("OnEnter", function()
    if forever then paintArt(BUTTON_ART.hover); fs:SetTextColor(1, 1, 1)
    else plate.Row(224); fs:SetTextColor(unpack(AMBER)) end
  end)
  b:SetScript("OnLeave", function()
    if forever then paintArt(BUTTON_ART.normal) else plate.Row(192) end
    fs:SetTextColor(unpack(base))
  end)
  b:SetScript("OnMouseDown", function()
    if forever then paintArt(BUTTON_ART.pressed) end
    fs:SetPoint("CENTER", 1, -1)
  end)
  b:SetScript("OnMouseUp", function()
    if forever then paintArt(over() and BUTTON_ART.hover or BUTTON_ART.normal) end
    fs:SetPoint("CENTER", 0, 0)
  end)
  b:SetScript("OnClick", function() click(); onClick() end)
  b.textLabel = fs
  return b
end

-- Atajo de teclado: botón que muestra la tecla de una acción de Bindings.xml. Clic: espera
-- la tecla (con Mayús, Ctrl o Alt); Esc cancela; clic derecho la quita. Se guarda en los
-- atajos de la cuenta o del personaje, igual que en el menú Teclado del juego.
local MODIFIER_KEYS = { LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true, LALT = true, RALT = true,
  LMETA = true, RMETA = true, UNKNOWN = true }

local function saveBindings()
  if SaveBindings and GetCurrentBindingSet then pcall(SaveBindings, GetCurrentBindingSet()) end
end

local function keybind(parent, action, width)
  local b = button(parent, "", function() end, width or 220)
  local waiting = false
  local function refresh()
    local key = GetBindingKey and GetBindingKey(action)
    if waiting then
      b.textLabel:SetText(T("keybind_press"))
    elseif key then
      b.textLabel:SetText((GetBindingText and GetBindingText(key, "KEY_")) or key)
    else
      b.textLabel:SetText(T("keybind_none"))
    end
  end
  local function stop()
    waiting = false
    b:EnableKeyboard(false)
    refresh()
  end
  local function assign(key)
    if InCombatLockdown and InCombatLockdown() then ns.Print(T("keybind_combat")) return end
    local old = GetBindingAction and GetBindingAction(key)
    if old and old ~= "" and old ~= action then
      ns.Print(T("keybind_replaced", (GetBindingText and GetBindingText(key, "KEY_")) or key, _G["BINDING_NAME_" .. old] or old))
    end
    -- una sola tecla por acción
    local prev = { GetBindingKey(action) }
    for _, k in ipairs(prev) do SetBinding(k) end
    SetBinding(key, action)
    saveBindings()
  end
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", function(_, mouse)
    click()
    if mouse == "RightButton" then
      if InCombatLockdown and InCombatLockdown() then ns.Print(T("keybind_combat")) return end
      for _, k in ipairs({ GetBindingKey(action) }) do SetBinding(k) end
      saveBindings()
      stop()
      return
    end
    -- en combate no se puede cambiar un atajo: ni se empieza a esperar la tecla
    if not waiting and InCombatLockdown and InCombatLockdown() then ns.Print(T("keybind_combat")) return end
    waiting = not waiting
    b:EnableKeyboard(waiting)
    refresh()
  end)
  b:SetScript("OnKeyDown", function(_, key)
    if not waiting or MODIFIER_KEYS[key] then return end
    if key ~= "ESCAPE" then
      local combo = (IsAltKeyDown and IsAltKeyDown() and "ALT-" or "") .. (IsControlKeyDown and IsControlKeyDown() and "CTRL-" or "")
        .. (IsShiftKeyDown and IsShiftKeyDown() and "SHIFT-" or "") .. key
      assign(combo)
    end
    stop()
  end)
  b:SetScript("OnHide", stop)
  b:RegisterEvent("UPDATE_BINDINGS")
  b:SetScript("OnEvent", refresh)
  tooltip(b, T("keybind_label"), T("keybind_tip"))
  b.Refresh = refresh
  refresh()
  return b
end

-- Desplegable de piedra: items = { { valor, texto, fuente? }, ... }
local function dropdown(parent, width, items, get, set)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(width, 32)
  -- desplegable de Forever (con su flecha dorada); sin sus piezas, la placa de antes
  local forever = hasArt(DROP_ART.normal, DROP_ART.hover, DROP_ART.open, DROP_ART.bg)
  local plate, paintArt
  if forever then
    paintArt = foreverThree(b, 0.1, 0.3, 97 / 26)
    paintArt(DROP_ART.normal)
  else
    plate = threeSlice(b, 0, 12, 10)
    plate.Row(192)
  end
  local fs = label(b, 14, INK)
  fs:SetPoint("LEFT", 12, 0)
  fs:SetPoint("RIGHT", -30, 0)
  local knob = art(b, "OVERLAY", 64, 160, 32, 32)
  knob:SetSize(18, 18)
  knob:SetPoint("RIGHT", -8, 0)
  knob:SetShown(not forever)
  local list = CreateFrame("Frame", nil, b)
  list:SetFrameStrata("FULLSCREEN_DIALOG")
  list:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -2)
  list:SetWidth(width)
  list:EnableMouse(true)
  if forever then
    foreverNine(list, DROP_ART.bg, 0.2, 14)
    list:SetScript("OnShow", function() paintArt(DROP_ART.open) end)
    list:SetScript("OnHide", function() paintArt(DROP_ART.normal) end)
  else
    local back = list:CreateTexture(nil, "BACKGROUND")
    back:SetAllPoints()
    back:SetColorTexture(0.05, 0.04, 0.035, 0.97)
    for i, pts in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
      local e = list:CreateTexture(nil, "BORDER")
      e:SetColorTexture(0.54, 0.42, 0.18, 0.95)
      e:SetPoint(pts[1]); e:SetPoint(pts[2])
      if i <= 2 then e:SetHeight(1) else e:SetWidth(1) end
    end
  end
  local function textOf(v)
    for _, it in ipairs(items) do if it[1] == v then return it[2], it[3] end end
    return items[1][2], items[1][3]
  end
  local function paint()
    local t, font = textOf(get())
    fs:SetFont(font or ns.FONT_TEXT, 14, "")
    fs:SetText(t)
  end
  local ROW = 24
  for i, it in ipairs(items) do
    local r = CreateFrame("Button", nil, list)
    r:SetHeight(ROW)
    r:SetPoint("TOPLEFT", 4, -4 - (i - 1) * ROW)
    r:SetPoint("TOPRIGHT", -4, -4 - (i - 1) * ROW)
    local hl = r:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(0.95, 0.78, 0.40, 0.15)
    local t = label(r, 13, INK)
    t:SetFont(it[3] or ns.FONT_TEXT, 13, "")
    t:SetPoint("LEFT", 8, 0)
    t:SetText(it[2])
    r:SetScript("OnShow", function() t:SetTextColor(unpack(get() == it[1] and AMBER or INK)) end)
    r:SetScript("OnClick", function()
      click()
      list:Hide()
      set(it[1])
      paint()
    end)
  end
  list:SetHeight(#items * ROW + 8)
  list:Hide()
  b:SetScript("OnEnter", function()
    if forever then
      if not list:IsShown() then paintArt(DROP_ART.hover) end
    else plate.Row(192) end
    fs:SetTextColor(unpack(AMBER))
  end)
  b:SetScript("OnLeave", function()
    if forever and not list:IsShown() then paintArt(DROP_ART.normal) end
    fs:SetTextColor(unpack(INK))
  end)
  b:SetScript("OnClick", function()
    click()
    if list:IsShown() then list:Hide() return end
    -- se abre hacia arriba si por debajo no cabe dentro de la página
    list:ClearAllPoints()
    local bottom, floor = b:GetBottom(), parent:GetBottom()
    if bottom and floor and bottom - list:GetHeight() < floor then
      list:SetPoint("BOTTOMLEFT", b, "TOPLEFT", 0, 2)
    else
      list:SetPoint("TOPLEFT", b, "BOTTOMLEFT", 0, -2)
    end
    list:Show()
  end)
  b:SetScript("OnHide", function() list:Hide() end)
  b.refresh = paint
  controls[#controls + 1] = b
  paint()
  return b
end

-- Enlace que se puede copiar (el juego no abre páginas web): caja de texto de solo lectura
local function linkBox(parent, url, width)
  local box = CreateFrame("EditBox", nil, parent)
  box:SetSize(width, 30)
  box:SetAutoFocus(false)
  box:SetFont(ns.FONT_TEXT, 12, "")
  box:SetTextColor(unpack(AMBER))
  box:SetTextInsets(10, 10, 0, 0)
  local plate = threeSlice(box, 0, 12, 10)
  plate.Row(192)
  box:SetText(url)
  box:SetCursorPosition(0)
  box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  box:SetScript("OnMouseUp", function(self) self:SetFocus(); self:HighlightText() end)
  box.url = url
  box:SetScript("OnTextChanged", function(self, user) if user then self:SetText(self.url); self:HighlightText() end end)
  box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
  return box
end

-- Pieza de atlas del cliente de Forever; devuelve false si esta versión no la tiene
-- pieza de Forever: de las hojas del addon (Data/ForeverArt.lua); si no está, el atlas del juego
local function useAtlas(t, name)
  if ns.SetForeverArt(t, name) then return true end
  if not (t and t.SetAtlas) then return false end
  if C_Texture and C_Texture.GetAtlasInfo and not C_Texture.GetAtlasInfo(name) then return false end
  return pcall(t.SetAtlas, t, name, false) and true or false
end

-- Marco metálico de las ventanas de Forever (ui-frame-metal-*-c60, a media escala), un poco por
-- fuera de la ventana como en el juego. Devuelve false si falta alguna pieza.
local METAL = {
  { "ui-frame-metal-cornertopleft-c60-2x", 95, 95, "TOPLEFT" },
  { "ui-frame-metal-cornertopright-c60-2x", 95, 95, "TOPRIGHT" },
  { "ui-frame-metal-cornerbottomleft-c60-2x", 95, 100, "BOTTOMLEFT" },
  { "ui-frame-metal-cornerbottomright-c60-2x", 95, 100, "BOTTOMRIGHT" },
}
local function metalFrame(f)
  if not (ns.ForeverArtInfo(METAL[1][1]) or (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(METAL[1][1]))) then
    return false
  end
  local holder = CreateFrame("Frame", nil, f)
  holder:SetPoint("TOPLEFT", -8, 8)
  holder:SetPoint("BOTTOMRIGHT", 8, -8)
  holder:SetFrameLevel(f:GetFrameLevel() + 20)
  local c = {}
  for i, p in ipairs(METAL) do
    local t = holder:CreateTexture(nil, "BORDER")
    if not useAtlas(t, p[1]) then return false end
    t:SetSize(p[2], p[3])
    t:SetPoint(p[4])
    c[i] = t
  end
  local function edge(name, a, pa, b, pb, horiz)
    local t = holder:CreateTexture(nil, "BORDER")
    if not useAtlas(t, name) then return end
    t:SetPoint("TOPLEFT", a, pa)
    t:SetPoint("BOTTOMRIGHT", b, pb)
    if not (ns.ForeverArt and ns.ForeverArt[name]) then   -- el atlas del juego se repite; la hoja, se estira
      if horiz then t:SetHorizTile(true) else t:SetVertTile(true) end
    end
  end
  edge("_ui-frame-metal-edgetop-c60-2x", c[1], "TOPRIGHT", c[2], "BOTTOMLEFT", true)
  edge("_ui-frame-metal-edgebottom-c60-2x", c[3], "TOPRIGHT", c[4], "BOTTOMLEFT", true)
  edge("!ui-frame-metal-edgeleft-c60-2x", c[1], "BOTTOMLEFT", c[3], "TOPRIGHT", false)
  edge("!ui-frame-metal-edgeright-c60-2x", c[2], "BOTTOMLEFT", c[4], "TOPRIGHT", false)
  f.metal = holder
  return true
end

-- Fondo de Forever (el de las colecciones, recortado al ancho de la ventana sin deformarlo), velo
-- para el contraste y el marco metálico; sin esas piezas, el basalto pintado de antes.
local BACKDROP = "collections-background-c60"
local function dressForever(f)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -2)
  bg:SetPoint("TOPLEFT", 2, -2)
  bg:SetPoint("BOTTOMRIGHT", -2, 2)
  if not useAtlas(bg, BACKDROP) then return false end
  local info = ns.ForeverArtInfo(BACKDROP) or (C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(BACKDROP))
  -- recorte del fondo a la proporción de la ventana; f.FitBackdrop() lo rehace si cambia su tamaño
  function f.FitBackdrop()
    if not (info and info.width and info.height and info.width > 0 and info.height > 0) then return end
    local l, r, t, b = info.leftTexCoord, info.rightTexCoord, info.topTexCoord, info.bottomTexCoord
    local fw, fh = f:GetWidth(), f:GetHeight()
    if not (fw and fh and fw > 8 and fh > 8) then fw, fh = WIDTH, HEIGHT end
    local want = (fw - 4) / (fh - 4)
    local have = info.width / info.height
    if want > have then          -- ventana más ancha: se recorta arriba y abajo
      local k = (1 - have / want) / 2 * (b - t)
      t, b = t + k, b - k
    else                         -- más alta: se recorta a los lados
      local k = (1 - want / have) / 2 * (r - l)
      l, r = l + k, r - k
    end
    bg:SetTexCoord(l, r, t, b)
  end
  f.FitBackdrop()
  -- velo: más fuerte con alto contraste (Accesibilidad)
  local veil = f:CreateTexture(nil, "BACKGROUND", nil, -1)
  veil:SetAllPoints(bg)
  veil:SetColorTexture(0, 0, 0, 1)
  f.veil = veil
  veil:SetAlpha(ns.db.highContrast and 0.62 or 0.22)
  if not metalFrame(f) then return false end
  return true
end

-- Fondo pintado (basalto con vetas de ámbar), velo satinado y marco de bronce encima
local function dress(f, forever)
  if forever and dressForever(f) then return end
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -1)
  bg:SetTexture(BACKGROUND)
  bg:SetPoint("TOPLEFT", 6, -6)
  bg:SetPoint("BOTTOMRIGHT", -6, 6)
  bg:SetTexCoord(0, 1, 0, 660 / 1024)   -- solo la parte pintada, con la proporción de la ventana
  -- acabado satinado: oscurece el fondo (más abajo que arriba) para que no compita con el texto
  local satin = f:CreateTexture(nil, "BACKGROUND", nil, 0)
  satin:SetPoint("TOPLEFT", 6, -6)
  satin:SetPoint("BOTTOMRIGHT", -6, 6)
  satin:SetColorTexture(1, 1, 1, 1)
  if CreateColor and satin.SetGradient then
    satin:SetGradient("VERTICAL", CreateColor(0.015, 0.012, 0.01, 0.82), CreateColor(0.05, 0.038, 0.028, 0.62))
  else
    satin:SetColorTexture(0.02, 0.015, 0.012, 0.72)
  end
  nineSlice(f, 0, 0, 128, 24, 26, true)
end

-- Columna de una página: va colocando cabeceras y controles de arriba abajo
local function column(page, x, width)
  local col = { y = 0, width = width }
  local function place(w, h, gap)
    w:SetPoint("TOPLEFT", page, "TOPLEFT", x, -col.y)
    col.y = col.y + h + (gap or 6)
    return w
  end
  function col:Header(text)
    if self.y > 0 then self.y = self.y + 14 end
    local fs = label(page, 18, AMBER, ns.FONT_TITLE)
    fs:SetPoint("TOPLEFT", page, "TOPLEFT", x, -self.y)
    fs:SetText(text)
    local rule = sectionRule(page, 10)
    rule:SetWidth(width)
    rule:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", -4, -3)
    self.y = self.y + 38
  end
  function col:Check(text, tip, get, set, key)
    local b = check(page, text, tip, get, set, key, width)
    return place(b, math.max(28, b:GetHeight() or 28))
  end
  function col:Number(text, key, lo, hi, step, fmt)
    local f = numeric(page, text, key, lo, hi, step, fmt, width)
    return place(f, math.max(46, f:GetHeight() or 46), 8)
  end
  function col:Dropdown(items, get, set) return place(dropdown(page, math.min(width, 240), items, get, set), 32, 8) end
  function col:Link(url) return place(linkBox(page, url, width), 30, 4) end
  -- botones de dos en dos: list = { { texto, alPulsar }, ... }
  function col:Buttons(list)
    self.y = self.y + 4
    local bw = math.floor((width - 10) / 2)
    local made = {}
    for i, it in ipairs(list) do
      local b = button(page, it[1], it[2], bw)
      b:SetPoint("TOPLEFT", page, "TOPLEFT", x + ((i - 1) % 2) * (bw + 10), -self.y)
      if i % 2 == 0 or i == #list then self.y = self.y + 40 end
      made[i] = b
    end
    self.y = self.y + 2
    return made
  end
  function col:Button(text, onClick) self.y = self.y + 4; return place(button(page, text, onClick), 32, 10) end
  function col:KeyBind(text, action)
    local fs = label(page, 14, INK)
    fs:SetPoint("TOPLEFT", page, "TOPLEFT", x, -self.y - 9)
    fs:SetText(text)
    local b = keybind(page, action, math.max(150, width - (fs:GetStringWidth() or 120) - 16))
    b:SetPoint("TOPLEFT", page, "TOPLEFT", x + width - b:GetWidth(), -self.y)
    -- el nombre no se mete bajo el botón: si no cabe, se parte en líneas
    fs:SetWidth(width - b:GetWidth() - 12)
    local h = fs:GetStringHeight() or 16
    self.y = self.y + math.max(42, math.ceil(h) + 18)
    return b
  end
  function col:Text(text, color)
    local fs = label(page, 13, color or INK_SOFT)
    fs:SetWidth(width)
    fs:SetSpacing(3)
    fs:SetText(text)
    place(fs, (fs:GetStringHeight() or 14), 10)
    return fs
  end
  return col
end


-- piezas compartidas con el atlas y la bienvenida
ns.UI = { ART = ART, AMBER = AMBER, INK = INK, INK_SOFT = INK_SOFT, cell = cell, art = art, label = label,
  dress = function(f) return dress(f, true) end, column = column, ICON = ICON,
  tooltip = tooltip, threeSlice = threeSlice, button = button, click = click, foreverNine = foreverNine }

---------------------------------------------------------------------------
-- Páginas
---------------------------------------------------------------------------
local db = function() return ns.db end
local function mmButtonDB()
  ns.db.minimapButton = ns.db.minimapButton or {}
  return ns.db.minimapButton
end

-- Flecha del jugador: desplegable con una muestra al lado que gira despacio
local function arrowPicker(page, R)
  R:Header(T("arrow_title"))
  local styles = {}
  for _, s in ipairs(ns.ARROW_STYLES) do styles[#styles + 1] = { s.id, T("arrow_" .. s.id) } end
  local add = R:Dropdown(styles, function() return db().arrowStyle or ns.DEFAULT_ARROW_STYLE end,
    function(v) ns.SetArrowStyle(v) end)
  tooltip(add, T("arrow_title"), T("arrow_tip"))
  local sample = CreateFrame("Frame", nil, page)
  sample:SetSize(40, 40)
  sample:SetPoint("LEFT", add, "RIGHT", 18, 0)
  local spin = ns.NewPlayerArrow(sample, "map", 34)
  local angle = 0
  sample:SetScript("OnUpdate", function(_, elapsed)
    if ns.db.reduceMotion then angle = 0 else angle = (angle + (elapsed or 0) * 0.8) % (2 * math.pi) end
    spin:SetRotation(angle)
  end)
  local pct = function(v) return ("%d %%"):format(math.floor(v * 100 + 0.5)) end
  R:Number(T("arrow_size"), "arrowScale", 0.5, 2, 0.05, pct)
  local smooth = R:Number(T("arrow_smooth"), "smoothing", 0.5, 2, 0.05, pct)
  if smooth and smooth.HookScript then tooltip(smooth, T("arrow_smooth"), T("arrow_smooth_tip")) end
end

local BUILD = {}

function BUILD.general(page, L, R)
  L:Header(T("opt_maps"))
  L:Check(T("opt_worldmap"), T("opt_worldmap_tip"),
    function() return db().worldMap ~= false end, function(v) db().worldMap = v end, "worldMap")
  L:Check(T("opt_minimap"), T("opt_minimap_tip"),
    function() return db().minimap ~= false end, function(v) db().minimap = v end, "minimap")
  L:Check(T("opt_portals"), T("opt_portals_tip"),
    function() return db().portals ~= false end, function(v) db().portals = v end, "portals")
  L:Header(T("bosses_title"))
  L:Check(T("opt_bosses"), T("opt_bosses_tip"),
    function() return db().bosses ~= false end, function(v) db().bosses = v end, "bosses")
  L:Check(T("opt_rares"), T("opt_rares_tip"),
    function() return db().rares ~= false end, function(v) db().rares = v end, "rares")
  L:Check(T("opt_patrols"), T("opt_patrols_tip"),
    function() return db().patrols ~= false end, function(v) db().patrols = v end, "patrols")
  L:Check(T("opt_route"), T("opt_route_tip"),
    function() return db().route ~= false end, function(v) db().route = v end, "route")
  L:Check(T("opt_boss_model"), T("opt_boss_model_tip"),
    function() return db().bossModel ~= false end, function(v) db().bossModel = v end, "bossModel")
  L:Check(T("share_check"), T("share_note"),
    function() return db().shareBosses ~= false end, function(v) ns.Contribute.SetSharing(v) end, "shareBosses")
  L:Header(T("allies_title"))
  L:Check(T("opt_allies"), T("opt_allies_tip"),
    function() return db().allies ~= false end, function(v) db().allies = v end, "allies")
  L:Check(T("opt_share"), T("opt_share_tip"),
    function() return db().shareMe ~= false end, function(v) db().shareMe = v end, "shareMe")

  R:Header(ns.NAME)
  R:Text(T("opt_subtitle"), INK)
  R:Check(T("opt_minimap_button"), T("opt_minimap_button_tip"),
    function() return not mmButtonDB().hide end, function(v) mmButtonDB().hide = not v end, "minimapButton")
  R:Check(T("opt_trail"), T("opt_trail_tip"),
    function() return db().trail ~= false end, function(v) db().trail = v end, "trail")

  R:Header(T("a11y_title"))
  R:Check(T("opt_high_contrast"), T("opt_high_contrast_tip"),
    function() return db().highContrast and true or false end, function(v) db().highContrast = v end, "highContrast")
  R:Check(T("opt_reduce_motion"), T("opt_reduce_motion_tip"),
    function() return db().reduceMotion and true or false end, function(v) db().reduceMotion = v end, "reduceMotion")

  R:Header(T("keybind_title"))
  R:KeyBind(T("keybind_label"), "DUNGEONMAPS_OPTIONS")
  R:Text(T("keybind_help"))

  -- idioma: cada nombre con una fuente que tenga sus letras
  R:Header(T("language"))
  local items = { { "auto", T("language_auto") } }
  for _, l in ipairs(ns.LANGUAGES) do
    items[#items + 1] = { l[1], l[2], ns.SCRIPT_FONT[l[1]] or STANDARD_TEXT_FONT or LATIN_FONT }
  end
  local loaded = db().language or "auto"
  local reload
  local dd = R:Dropdown(items, function() return db().language or "auto" end, function(v)
    db().language = v
    reload:SetShown(v ~= loaded)
  end)
  tooltip(dd, T("language"), T("language_tip"))
  -- el botón de recargar aparece al lado del desplegable cuando el idioma cambia
  reload = button(page, T("reload_now"), function() if ReloadUI then ReloadUI() end end)
  reload:SetPoint("LEFT", dd, "RIGHT", 12, 0)
  tooltip(reload, T("reload_now"), T("reload_needed"))
  reload:Hide()
end

function BUILD.worldmap(page, L, R)
  L:Header(T("tab_worldmap"))
  L:Check(T("opt_worldmap"), T("opt_worldmap_tip"),
    function() return db().worldMap ~= false end, function(v) db().worldMap = v end, "worldMap")
  L:Check(T("my_floor"), T("opt_floors_tip"),
    function() return db().floors ~= "all" end, function(v) db().floors = v and "mine" or "all" end, "floors")
  L:Check(T("opt_portals"), T("opt_portals_tip"),
    function() return db().portals ~= false end, function(v) db().portals = v end, "portals")
  L:Check(T("opt_bosses"), T("opt_bosses_tip"),
    function() return db().bosses ~= false end, function(v) db().bosses = v end, "bosses")
  L:Check(T("opt_zone_borders"), T("opt_zone_borders_tip"),
    function() return db().zoneBorders ~= false end, function(v) db().zoneBorders = v end, "zoneBorders")
  L:Check(T("opt_quest_marks"), T("opt_quest_marks_tip"),
    function() return db().questMarks ~= false end, function(v) db().questMarks = v end, "questMarks")
  L:Check(T("opt_atlas3d"), T("opt_atlas3d_tip"),
    function() return db().atlas3d and true or false end, function(v) ns.Atlas.Set3D(v) end, "atlas3d")
  local ext = L:Number(T("opt_exterior"), "exteriorAlpha", 0.1, 1, 0.05,
    function(v) return ("%d %%"):format(math.floor(v * 100 + 0.5)) end)
  if ext then tooltip(ext, T("opt_exterior"), T("opt_exterior_tip")) end
  R:Header(T("quests_title"))
  R:Check(T("opt_quest_tracker"), T("opt_quest_tracker_tip"),
    function() return db().questTracker ~= false end, function(v) db().questTracker = v end, "questTracker")
  R:Check(T("opt_boss_tracker"), T("opt_boss_tracker_tip"),
    function() return db().bossTracker ~= false end, function(v) db().bossTracker = v end, "bossTracker")
  R:Check(T("opt_giver_marks"), T("opt_giver_marks_tip"),
    function() return db().giverMarks ~= false end, function(v) db().giverMarks = v end, "giverMarks")
  R:Text(T("opt_extra_class"), INK)
  local QL = ns.QuestLoot
  -- sale elegida tu clase (sus misiones se ven siempre); otra clase añade las suyas
  local _, mine = ns.Call(UnitClass, "player")
  local classes = {}
  if not mine then classes[1] = { "none", T("class_none") } end
  for _, c in ipairs(QL and QL.CLASSES or {}) do
    classes[#classes + 1] = { c, c == mine and T("class_yours", QL.ClassName(c)) or QL.ClassName(c) }
  end
  local dd = R:Dropdown(classes, function() return db().extraClass or mine or "none" end, function(v)
    db().extraClass = (v ~= "none" and v ~= mine) and v or nil
    apply("extraClass")
  end)
  tooltip(dd, T("opt_extra_class"), T("opt_extra_class_tip"))
  R:Header(T("hint_title"))
  R:Text(T("worldmap_help"))
end

function BUILD.minimap(page, L, R)
  L:Header(T("tab_minimap"))
  L:Check(T("opt_minimap"), T("opt_minimap_tip"),
    function() return db().minimap ~= false end, function(v) db().minimap = v end, "minimap")
  L:Check(T("opt_minilabel"), T("opt_minilabel_tip"),
    function() return db().miniLabel and true or false end, function(v) db().miniLabel = v end, "miniLabel")
  L:Number(T("opt_minialpha"), "miniAlpha", 0.3, 1, 0.05, "%.2f")
  L:Check(T("opt_zone_borders"), T("opt_zone_borders_tip"),
    function() return db().zoneBorders ~= false end, function(v) db().zoneBorders = v end, "zoneBorders")
  arrowPicker(page, R)
  R:Header(T("opt_minimap_button"))
  R:Check(T("opt_minimap_button"), T("opt_minimap_button_tip"),
    function() return not mmButtonDB().hide end, function(v) mmButtonDB().hide = not v end, "minimapButton")
  R:Text(T("mm_left") .. "\n" .. T("mm_right") .. "\n" .. T("mm_drag"))
end

function BUILD.locator(page, L, R)
  L:Header(T("opt_locator"))
  L:Check(T("opt_locate"), T("opt_locate_tip"),
    function() return db().locate ~= false end, function(v) db().locate = v end, "locate")
  L:Text(T("locator_help"))
  R:Header(T("opt_locator_state"))
  local live = R:Text("", INK)
  page:HookScript("OnShow", function() page.wait = 0 end)
  page:SetScript("OnUpdate", function(self, elapsed)
    self.wait = (self.wait or 0) - elapsed
    if self.wait > 0 then return end
    self.wait = 0.5
    local id, map = ns.CurrentInstance()
    local where = map and ns.MapName(map) or T("other_instance")
    local running = ns.Locator.IsRunning()
    local state = running and ns.Locator.Status() or T("locator_off")
    live:SetText(T("instance", id and tostring(id) or "-", "|cfff2c66a" .. where .. "|r") .. "\n"
      .. T("locator_state", T(running and "running" or "not_running"), "|cfff2c66a" .. state .. "|r"))
  end)
end

function BUILD.about(page, L, R)
  L:Header(ns.NAME)
  local version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version")) or "?"
  L:Text(T("about_text"), INK)
  L:Text(T("version", version))
  L:Button(T("welcome_again"), function() ns.Welcome.Show() end)
  L:Text(T("bosses_credit"))
  R:Header(T("recommend_title"))
  R:Text(T("recommend_text"), INK)
  -- el juego no abre páginas web: cada botón pone su enlace en la caja, listo para Ctrl+C
  local link = R:Link(ns.KUI_URL)
  local function show(url)
    link.url = url
    link:SetText(url)
    link:SetFocus()
    link:HighlightText()
  end
  R:Buttons({
    { "CurseForge", function() show(ns.KUI_URL) end },
    { "Wago", function() show(ns.KUI_WAGO) end },
    { "kullthranui.com", function() show(ns.KUI_WEB) end },
    { T("kui_discord"), function() show(ns.KUI_DISCORD) end },
  })
  R:Text(T("copy_hint"))
  R:Header(T("commands_title"))
  R:Text(T("opt_commands"))
end

local TAB_ORDER = { "atlas", "tiers", "onyxia", "general", "worldmap", "minimap", "locator", "about" }

-- páginas de todo el ancho, como el atlas (Tiers.lua): conjuntos de tier y llave de Onyxia
local FULL = setmetatable({}, { __index = function(_, id)
  return ns.Tiers and ns.Tiers.Builders and ns.Tiers.Builders[id]
end })

local function selectTab(id)
  current = id
  ns.db.lastTab = id
  for tid, page in pairs(pages) do page:SetShown(tid == id) end
  for _, tab in pairs(tabs) do tab.Paint() end
  for _, c in ipairs(controls) do c.refresh() end
  if ns.Tiers and ns.Tiers.Refresh and FULL[id] then ns.Tiers.Refresh() end
  if frame and frame.heading then frame.heading:SetText(T("tab_" .. id)) end
end

-- Accesibilidad: alto contraste oscurece el fondo bajo el texto
function O.ApplyContrast()
  if frame and frame.veil then frame.veil:SetAlpha(ns.db.highContrast and 0.62 or 0.22) end
  if ns.QuestTracker and ns.QuestTracker.Refresh then ns.QuestTracker.Refresh() end
end

---------------------------------------------------------------------------
-- Tamaño de la ventana
---------------------------------------------------------------------------
local function snapScale(v)
  v = tonumber(v) or 1
  v = math.floor(v / SCALE_STEP + 0.5) * SCALE_STEP
  return math.max(SCALE_MIN, math.min(SCALE_MAX, v))
end

local function targetScale(user)
  local scale = snapScale(user)
  local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
  if type(sw) == "number" and type(sh) == "number" and sw > 0 and sh > 0 then
    scale = math.min(scale, sw * SCREEN_FIT / WIDTH, sh * SCREEN_FIT / HEIGHT)
  end
  return scale
end

local function savePosition(f)
  local point, _, rel, x, y = f:GetPoint(1)
  if point then ns.db.window = { point = point, rel = rel, x = x, y = y } end
end

local function placeAtScale(f, scale, sx, sy)
  f:SetScale(scale)
  if sx and sy then
    f:ClearAllPoints()
    f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", sx / scale, sy / scale)
  end
end

-- centro de la ventana tras pasar de la escala `from` a `to` alrededor del punto px, py
local function scaledCenter(cx, cy, from, to, px, py)
  if not (cx and cy and px and py) or not from or from <= 0 then return cx, cy end
  local k = to / from
  return px + (cx - px) * k, py + (cy - py) * k
end

local function cursorPoint()
  if not GetCursorPosition then return nil end
  local x, y = GetCursorPosition()
  local s = UIParent:GetEffectiveScale()
  if type(x) ~= "number" or type(y) ~= "number" or not s or s <= 0 then return nil end
  return x / s, y / s
end

local glider
function O.SetScale(user, animate, px, py)
  user = snapScale(user)
  ns.db.windowScale = user
  if not frame then return end
  local f = frame
  local target = targetScale(user)
  local from = f:GetScale() or target
  local cx, cy = f:GetCenter()
  local sx, sy = cx and cx * from, cy and cy * from
  if glider then glider:SetScript("OnUpdate", nil) end
  if not animate or ns.db.reduceMotion or math.abs(from - target) < 0.0005 then
    placeAtScale(f, target, scaledCenter(sx, sy, from, target, px, py))
    if sx then savePosition(f) end
    return
  end
  glider = glider or CreateFrame("Frame", nil, f)
  local total = 0
  glider:SetScript("OnUpdate", function(self, elapsed)
    total = total + elapsed
    local t = math.min(1, total / GLIDE)
    local eased = 1 - (1 - t) * (1 - t)
    local scale = from + (target - from) * eased
    placeAtScale(f, scale, scaledCenter(sx, sy, from, scale, px, py))
    if t >= 1 then
      self:SetScript("OnUpdate", nil)
      if sx then savePosition(f) end
    end
  end)
end

-- "Tamaño de ventana [ranura] [100%]" en la barra de abajo
local function buildScaleControl(f)
  local minP, maxP, stepP = SCALE_MIN * 100, SCALE_MAX * 100, SCALE_STEP * 100
  local caption = label(f, 12, INK_SOFT)
  caption:SetPoint("BOTTOMLEFT", SIDE_W + 30, 26)
  caption:SetText(T("window_scale"))
  f.scaleCaption = caption

  local value = CreateFrame("EditBox", nil, f)
  value:SetSize(54, 22)
  value:SetFont(ns.FONT_TEXT, 12, "")
  value:SetTextColor(unpack(AMBER))
  value:SetJustifyH("CENTER")
  value:SetAutoFocus(false)
  value:SetMaxLetters(5)
  local box = art(value, "BACKGROUND", 0, 192, 128, 32)
  box:SetAllPoints()

  local dragging, wheeling
  local s
  s = slider(f, 150, minP, maxP, stepP, function(v)
    local held = not wheeling and IsMouseButtonDown and IsMouseButtonDown("LeftButton")
    if dragging or held then
      O.SetScale(v / 100, false, cursorPoint())
    elseif wheeling then
      O.SetScale(v / 100, true, cursorPoint())
    else
      O.SetScale(v / 100, true)
    end
    if not value:HasFocus() then value:SetText(("%d%%"):format(v)) end
  end)
  s:SetPoint("LEFT", caption, "RIGHT", 12, 0)
  value:SetPoint("LEFT", s, "RIGHT", 10, 0)

  local function sync()
    local v = math.floor(snapScale(ns.db.windowScale) * 100 + 0.5)
    s.Sync(v)
    if not value:HasFocus() then value:SetText(("%d%%"):format(v)) end
  end
  s:SetScript("OnMouseDown", function() dragging = true; f:SetClampedToScreen(false) end)
  s:SetScript("OnMouseUp", function()
    dragging = false
    f:SetClampedToScreen(true)
    savePosition(f)
    sync()
  end)
  s:SetScript("OnMouseWheel", function(self, delta)
    wheeling = true
    self:SetValue(math.max(minP, math.min(maxP, (self:GetValue() or 100) + (delta > 0 and stepP or -stepP))))
    wheeling = false
  end)
  value:SetScript("OnEditFocusGained", function(self)
    self:SetText(tostring(math.floor((s:GetValue() or 100) + 0.5)))
    self:HighlightText()
  end)
  value:SetScript("OnEditFocusLost", function() sync() end)
  value:SetScript("OnEnterPressed", function(self)
    local typed = tonumber((self:GetText() or ""):match("%d+"))
    self:ClearFocus()
    if typed then s:SetValue(math.max(minP, math.min(maxP, typed))) end
    sync()
  end)
  value:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
  tooltip(s, T("window_scale"), T("window_scale_tip"))
  tooltip(value, T("window_scale"), T("window_scale_tip"))

  -- Ctrl + rueda en cualquier parte de la ventana (también sobre el atlas, que la reenvía)
  function O.WheelScale(delta)
    O.SetScale(ns.db.windowScale + (delta > 0 and SCALE_STEP or -SCALE_STEP), true, cursorPoint())
    sync()
  end
  f:EnableMouseWheel(true)
  f:SetScript("OnMouseWheel", function(_, delta)
    if IsControlKeyDown and IsControlKeyDown() then O.WheelScale(delta) end
  end)
  f.SyncScale = sync
end

---------------------------------------------------------------------------
-- Ventana
---------------------------------------------------------------------------
-- pestaña de la barra lateral: pestaña de Forever (common-sidetab-c60, con el fondo oscuro), el
-- icono encima y, sobre él, el brillo de pasar el ratón o el aro dorado de la abierta; el nombre al
-- lado y la franja de selección de las opciones del juego
local TAB_H, TAB_FRAME_W, TAB_FRAME_H, TAB_ICON_SIZE = 52, 46, 50, 34
local function buildTab(parent, id)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(SIDE_W - 24, TAB_H)
  local bar = b:CreateTexture(nil, "BACKGROUND")
  bar:SetPoint("TOPLEFT", 0, -1)
  bar:SetPoint("BOTTOMRIGHT", 0, 1)
  if not useAtlas(bar, "options_list_hover-c60") then bar:SetColorTexture(0.95, 0.78, 0.4, 0.16) end
  local base = b:CreateTexture(nil, "ARTWORK", nil, 0)
  base:SetSize(TAB_FRAME_W, TAB_FRAME_H)
  base:SetPoint("LEFT", 4, 0)
  if not useAtlas(base, "common-sidetab-c60") then base:SetColorTexture(0, 0, 0, 0.35) end
  local frameTex = b:CreateTexture(nil, "ARTWORK", nil, 2)
  frameTex:SetAllPoints(base)
  local icon = b:CreateTexture(nil, "ARTWORK", nil, 1)
  icon:SetSize(TAB_ICON_SIZE, TAB_ICON_SIZE)
  icon:SetPoint("CENTER", base, "CENTER", -1, 0)
  local spec = TAB_ICON[id] or {}
  if not (spec.atlas and useAtlas(icon, spec.atlas)) then
    icon:SetTexture(spec.file or ICON)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
  local fs = label(b, 15, INK_SOFT)
  fs:SetPoint("LEFT", base, "RIGHT", 10, 0)
  fs:SetPoint("RIGHT", -4, 0)
  fs:SetText(T("tab_" .. id))
  b.label = fs
  local hover = false
  function b.Paint()
    local on = current == id
    bar:SetShown(on or hover)
    bar:SetAlpha(on and 1 or 0.45)
    local kind = on and "common-sidetab-selected-c60" or (hover and "common-sidetab-hover-c60")
    frameTex:SetShown(kind and useAtlas(frameTex, kind) or false)
    icon:SetDesaturated(false)
    icon:SetVertexColor(unpack((on or hover) and { 1, 1, 1 } or { 0.72, 0.68, 0.62 }))
    fs:SetTextColor(unpack((on or hover) and AMBER or INK))
  end
  b:SetScript("OnEnter", function() hover = true; b.Paint() end)
  b:SetScript("OnLeave", function() hover = false; b.Paint() end)
  b:SetScript("OnClick", function()
    if current ~= id then
      if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB or 841) end
      selectTab(id)
    end
  end)
  tooltip(b, T("tab_" .. id), T("tab_" .. id .. "_tip"))
  tabs[id] = b
  return b
end

-- Logo animado de la barra lateral: las capas de tools/make_logo_compass.py G --animated, en el
-- marco del logo de 512x256 recortado a lo que ocupa a lo ancho (la cinta, x 52..458). El
-- resplandor respira, la rosa de la brújula se mece y se asienta como una aguja de verdad (dentro
-- de su esfera) y el portal de arriba gira despacio. Con "Reducir movimiento" se queda quieto,
-- igual que el logo fijo (Media/Logo.tga, el de la bienvenida).
local LOGO_X0, LOGO_X1 = 52, 458
local LOGO_ROSE = { 281, 110, 128 }      -- centro (x, y) y lado de la pieza en el logo de 512x256
local LOGO_PORTAL = { 256, 15, 64 }
local LOGO_DISC = { 256, 102, 75.85 }    -- esfera de la brújula: centro y radio
local function animatedLogo(parent, width)
  local k = width / (LOGO_X1 - LOGO_X0)
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(width, math.floor(256 * k + 0.5))
  local function layer(name, sub)
    local t = f:CreateTexture(nil, "ARTWORK", nil, sub)
    t:SetTexture(LOGO .. name)
    return t
  end
  local function whole(name, sub)
    local t = layer(name, sub)
    t:SetAllPoints()
    t:SetTexCoord(LOGO_X0 / 512, LOGO_X1 / 512, 0, 1)
    return t
  end
  local function piece(name, spec, sub)
    local t = layer(name, sub)
    t:SetSize(spec[3] * k, spec[3] * k)
    t:SetPoint("CENTER", f, "TOPLEFT", (spec[1] - LOGO_X0) * k, -spec[2] * k)
    return t
  end
  local glow = whole("Glow", 0)
  whole("Base", 1)
  local rose = piece("Rose", LOGO_ROSE, 2)
  local portal = piece("Portal", LOGO_PORTAL, 3)
  -- la rosa no se sale de la esfera al mecerse (sin máscaras, se mece menos)
  local swing = math.rad(10)
  if f.CreateMaskTexture and rose.AddMaskTexture then
    pcall(function()
      local m = f:CreateMaskTexture()
      m:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
      m:SetSize(LOGO_DISC[3] * 2 * k, LOGO_DISC[3] * 2 * k)
      m:SetPoint("CENTER", f, "TOPLEFT", (LOGO_DISC[1] - LOGO_X0) * k, -LOGO_DISC[2] * k)
      rose:AddMaskTexture(m)
      swing = math.rad(20)
    end)
  end
  local TAU, CYCLE = 2 * math.pi, 7
  local t, still = 0, false
  f:SetScript("OnUpdate", function(_, elapsed)
    if ns.db.reduceMotion then
      if not still then
        glow:SetAlpha(1); rose:SetRotation(0); portal:SetRotation(0)
        still, t = true, 0
      end
      return
    end
    still = false
    t = t + (elapsed or 0)
    glow:SetAlpha(0.7 + 0.3 * math.sin(t * TAU / 3.5))
    -- la aguja: cada CYCLE s un vaivén que se apaga, como al mover la brújula, y un leve temblor
    local c = t % CYCLE
    rose:SetRotation(swing * math.exp(-c / 1.3) * math.sin(c * TAU / 1.25) + math.rad(1.2) * math.sin(t * 1.7))
    portal:SetRotation(-(t * TAU / 14) % TAU)
  end)
  return f
end

local function build()
  local f = CreateFrame("Frame", "DungeonMapsWindow", UIParent)
  frame = f
  f:SetSize(WIDTH, HEIGHT)
  f:SetScale(targetScale(ns.db.windowScale or 1))
  f:SetFrameStrata("DIALOG")
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePosition(self) end)
  local pos = ns.db.window
  if pos and pos.point then
    f:SetPoint(pos.point, UIParent, pos.rel or pos.point, pos.x or 0, pos.y or 0)
  else
    f:SetPoint("CENTER")
  end
  f:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, "DungeonMapsWindow") end

  dress(f, true)

  -- barra lateral: bronce de Forever, el logo arriba y las pestañas en columna
  local side = CreateFrame("Frame", nil, f)
  side:SetPoint("TOPLEFT", 2, -TOP_H)
  side:SetPoint("BOTTOMLEFT", 2, 2)
  side:SetWidth(SIDE_W)
  local sideBg = side:CreateTexture(nil, "BACKGROUND", nil, 1)
  sideBg:SetAllPoints()
  if ns.SetForeverArtPart(sideBg, "heavybronze-frame-background-c60", 0, 0, SIDE_W / 1024, (HEIGHT - TOP_H) / 1024) then
    sideBg:SetVertexColor(0.8, 0.8, 0.8)
  elseif useAtlas(sideBg, "heavybronze-frame-background-c60") then
    sideBg:SetHorizTile(true)
    sideBg:SetVertTile(true)
    sideBg:SetVertexColor(0.8, 0.8, 0.8)
  else
    sideBg:SetColorTexture(0.06, 0.045, 0.035, 0.85)
  end
  local divider = side:CreateTexture(nil, "ARTWORK")
  divider:SetWidth(11)
  divider:SetPoint("TOPRIGHT", 5, -12)
  divider:SetPoint("BOTTOMRIGHT", 5, 12)
  if not useAtlas(divider, "common-framedivider-c60") then cell(divider, 128, 176, 128, 16) end
  for _, c in ipairs({ { "tl", "TOPLEFT", 6, -6 }, { "bl", "BOTTOMLEFT", 6, 6 } }) do
    local t = side:CreateTexture(nil, "ARTWORK")
    t:SetSize(32, 32)
    t:SetPoint(c[2], c[3], c[4])
    if not useAtlas(t, "heavybronze-horz-cornerbracket-" .. c[1] .. "-c60") then t:Hide() end
  end

  local logo = animatedLogo(side, SIDE_W - 8)
  logo:SetPoint("TOP", side, "TOP", 0, -2)
  logo:SetFrameLevel(side:GetFrameLevel() + 2)

  local prev, first
  for _, id in ipairs(TAB_ORDER) do
    local b = buildTab(side, id)
    if prev then b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -2) else first = b end
    prev = b
  end

  -- flechita para plegar la barra (solo los iconos de las pestañas) o desplegarla
  local fold = CreateFrame("Button", nil, side)
  fold:SetSize(26, 26)
  fold:SetFrameLevel(side:GetFrameLevel() + 10)
  fold:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
  f.fold = fold
  -- con la barra plegada no hay logo: arriba queda solo el pergamino de la ventana

  -- barra de título: el nombre del addon, como las ventanas del juego
  local title = label(f, 14, AMBER, ns.FONT_TITLE)
  title:SetJustifyH("CENTER")
  title:SetText(ns.NAME)
  -- con la barra plegada, en lugar del nombre: la cinta de pergamino del logo («DUNGEON MAPS»),
  -- la de Media/LogoBase (x 56..452, y 170..254 de 512x256) con una sombra oscura bajo las letras para
  -- que se lean a ese tamaño: Media/LogoRibbon (396x84 arriba a la izquierda de 512x128), en el centro
  -- de la barra de título
  local ribbon = CreateFrame("Frame", nil, f)
  ribbon:SetSize(math.floor(RIBBON_H * 396 / 84 + 0.5), RIBBON_H)
  ribbon:SetFrameLevel(f:GetFrameLevel() + 20)
  ribbon.tex = ribbon:CreateTexture(nil, "ARTWORK")
  ribbon.tex:SetAllPoints()
  ribbon.tex:SetTexture(LOGO .. "Ribbon")
  ribbon.tex:SetTexCoord(0, 396 / 512, 0, 84 / 128)
  ribbon:Hide()
  f.ribbon = ribbon

  local close
  if UIPanelCloseButton or (C_Texture and C_Texture.GetAtlasInfo) then
    local ok, b = pcall(CreateFrame, "Button", nil, f, "UIPanelCloseButton")
    if ok then close = b end
  end
  if close then
    -- centrada en la banda oscura de la barra de título (entre sus dos filos dorados, a 10 y 27
    -- px del borde de arriba) y pegada a la esquina, con el mismo aire arriba, abajo y a la derecha.
    -- El dibujo del botón ocupa ~11/12 de su caja y va 1/16 más arriba que su centro.
    close:SetSize(20, 20)
    close:SetPoint("TOPRIGHT", -2, -10)
    close:SetFrameLevel(f:GetFrameLevel() + 30)
    close:SetScript("OnClick", function() f:Hide() end)
  else
    close = CreateFrame("Button", nil, f)
    close:SetSize(26, 26)
    close:SetPoint("TOPRIGHT", -14, -14)
    local closeArt = art(close, "ARTWORK", 96, 160, 32, 32)
    closeArt:SetAllPoints()
    close:SetScript("OnEnter", function() closeArt:SetVertexColor(1, 0.85, 0.6) end)
    close:SetScript("OnLeave", function() closeArt:SetVertexColor(1, 1, 1) end)
    close:SetScript("OnClick", function() f:Hide() end)
  end
  tooltip(close, CLOSE or "Close")

  -- título de la página abierta, encima del contenido
  local heading = label(f, 22, AMBER, ns.FONT_TITLE)
  f.heading = heading
  local rule = sectionRule(f, 12)

  -- páginas: el atlas ocupa todo el contenido; las demás, dos columnas con aire entre ellas
  local MARGIN, GAP = 46, 56
  local colW = (WIDTH - SIDE_W - 2 * MARGIN - GAP) / 2
  for _, id in ipairs(TAB_ORDER) do
    local page = CreateFrame("Frame", nil, f)
    page:Hide()
    if id == "atlas" then
      -- a la derecha, el mismo aire que a la izquierda tras el divisor de la barra lateral
      page:SetPoint("TOPLEFT", SIDE_W + 18, -CONTENT_TOP)
      page:SetPoint("BOTTOMRIGHT", -RIGHT_PAD, 58)
      ns.Atlas.Build(page)
    elseif FULL[id] then
      page:SetPoint("TOPLEFT", SIDE_W + 30, -CONTENT_TOP - 6)
      page:SetPoint("BOTTOMRIGHT", -RIGHT_PAD - 18, 58)
      FULL[id](page)
    else
      page:SetPoint("TOPLEFT", SIDE_W + MARGIN, -CONTENT_TOP - 10)
      page:SetPoint("BOTTOMRIGHT", -MARGIN, 58)
      local L, R = column(page, 0, colW), column(page, colW + GAP, colW)
      BUILD[id](page, L, R)
      fill[id] = { math.max(L.y, R.y), HEIGHT - CONTENT_TOP - 10 - 58 }
    end
    pages[id] = page
  end

  -- barra de abajo: tamaño de la ventana
  local bottom = art(f, "ARTWORK", 128, 176, 128, 16)
  bottom:SetHeight(12)
  buildScaleControl(f)

  -- todo lo que depende del ancho de la barra lateral (plegada o no)
  local function layout()
    local w = sideW()
    local folded = w < SIDE_W
    side:SetWidth(w)
    if not ns.SetForeverArtPart(sideBg, "heavybronze-frame-background-c60", 0, 0, w / 1024, (HEIGHT - TOP_H) / 1024) then
      sideBg:SetAllPoints()
    end
    logo:SetShown(not folded)
    first:ClearAllPoints()
    if folded then first:SetPoint("TOPLEFT", side, "TOPLEFT", 6, -44)
    else first:SetPoint("TOPLEFT", logo, "BOTTOMLEFT", 8, -8) end
    for _, b in pairs(tabs) do
      b:SetWidth(folded and (TAB_FRAME_W + 8) or (SIDE_W - 24))
      b.label:SetShown(not folded)
    end
    fold:ClearAllPoints()
    if folded then fold:SetPoint("TOP", side, "TOP", 0, -10)
    else fold:SetPoint("TOPRIGHT", side, "TOPRIGHT", -8, -6) end
    local arrow = folded and "NextPage" or "PrevPage"
    fold:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. arrow .. "-Up")
    fold:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. arrow .. "-Down")
    title:ClearAllPoints()
    title:SetPoint("TOP", f, "TOP", w / 2, -7)
    title:SetShown(not folded)
    ribbon:ClearAllPoints()
    ribbon:SetPoint("CENTER", f, "TOP", w / 2, -17)
    ribbon:SetShown(folded)
    heading:ClearAllPoints()
    heading:SetPoint("TOPLEFT", w + 34, -TOP_H - 12)
    rule:ClearAllPoints()
    rule:SetPoint("TOPLEFT", w + 24, -CONTENT_TOP + 14)
    rule:SetPoint("TOPRIGHT", -RIGHT_PAD - 4, -CONTENT_TOP + 14)
    for id, page in pairs(pages) do
      page:ClearAllPoints()
      if id == "atlas" then
        page:SetPoint("TOPLEFT", w + 18, -CONTENT_TOP)
        page:SetPoint("BOTTOMRIGHT", -RIGHT_PAD, 58)
      elseif FULL[id] then
        page:SetPoint("TOPLEFT", w + 30, -CONTENT_TOP - 6)
        page:SetPoint("BOTTOMRIGHT", -RIGHT_PAD - 18, 58)
      else
        -- las dos columnas, centradas en el sitio que queda
        local x = w + MARGIN + math.floor((SIDE_W - w) / 2)
        page:SetPoint("TOPLEFT", x, -CONTENT_TOP - 10)
        page:SetPoint("BOTTOMRIGHT", -MARGIN, 58)
      end
    end
    bottom:ClearAllPoints()
    bottom:SetPoint("BOTTOMLEFT", w + 24, 46)
    bottom:SetPoint("BOTTOMRIGHT", -RIGHT_PAD - 4, 46)
    if f.scaleCaption then
      f.scaleCaption:ClearAllPoints()
      f.scaleCaption:SetPoint("BOTTOMLEFT", w + 30, 26)
    end
    if ns.Atlas and ns.Atlas.Redraw and current == "atlas" then ns.Atlas.Redraw() end
  end
  f.Layout = layout
  fold:SetScript("OnClick", function()
    ns.db.sideCollapsed = not ns.db.sideCollapsed or nil
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB or 841) end
    layout()
    if GameTooltip then GameTooltip:Hide() end
  end)
  fold:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T(ns.db.sideCollapsed and "side_expand" or "side_collapse"), 1, 1, 1)
    GameTooltip:AddLine(T("side_fold_tip"), 0.85, 0.82, 0.75, true)
    GameTooltip:Show()
  end)
  fold:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  layout()
  local hint = label(f, 11, INK_SOFT)
  hint:SetPoint("BOTTOMRIGHT", -RIGHT_PAD - 12, 28)
  hint:SetText(T("window_scale_hint"))

  f:SetScript("OnShow", function(self)
    self:SetScale(targetScale(ns.db.windowScale or 1))
    if self.SyncScale then self.SyncScale() end
    selectTab(current or (pages[ns.db.lastTab or ""] and ns.db.lastTab) or "atlas")
  end)
end

---------------------------------------------------------------------------
-- Entrada en Opciones > AddOns (una página con un botón que abre la ventana)
---------------------------------------------------------------------------
local function buildSettingsPanel()
  panel = CreateFrame("Frame", "DungeonMapsOptions")
  panel.name = ns.NAME
  local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText(ns.NAME)
  local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  sub:SetText(T("opt_subtitle"))
  local open = button(panel, T("open_window"), function()
    -- cerrar el panel de Blizzard desde un addon en combate puede manchar su gestor de paneles
    if SettingsPanel and SettingsPanel.Close and not (InCombatLockdown and InCombatLockdown()) then
      pcall(SettingsPanel.Close, SettingsPanel)
    end
    O.Open()
  end)
  open:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -16)
  panel:SetScript("OnShow", function() end)
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    category = Settings.RegisterCanvasLayoutCategory(panel, ns.NAME)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end

function O.Init()
  -- nombres del menú Teclado del juego (AddOns → Dungeon Maps), ya en el idioma elegido
  BINDING_HEADER_DUNGEONMAPS = ns.NAME
  BINDING_NAME_DUNGEONMAPS_OPTIONS = T("binding_options")
  if not panel then buildSettingsPanel() end
end

-- la ventana se construye de una vez (todas las pestañas y las tarjetas del atlas), y en combate el
-- juego corta el script que tarda demasiado («script ran too long»). Por eso se construye escondida
-- fuera de combate poco después de entrar; si la pides en combate antes de eso, se abre al acabar.
local pendingTab
local function inCombat() return InCombatLockdown and InCombatLockdown() and true or false end

function O.Prebuild()
  if frame or inCombat() then return end
  build()
  frame:Hide()
end

local regen = CreateFrame("Frame")
regen:RegisterEvent("PLAYER_REGEN_ENABLED")
regen:SetScript("OnEvent", function(_, event)
  if event ~= "PLAYER_REGEN_ENABLED" then return end
  if frame then return end
  local tab = pendingTab
  pendingTab = nil
  if tab == "atlas" and ns.Atlas and ns.Atlas.Toggle then ns.Atlas.Toggle()
  elseif tab then O.Open(tab ~= true and tab or nil)
  else O.Prebuild() end
end)

-- devuelve si la ventana se abrió (en combate y sin construir, se queda para después)
function O.Open(tab)
  if not frame then
    if inCombat() then
      if not pendingTab then ns.Print(T("open_after_combat")) end
      pendingTab = tab or true
      return false
    end
    build()
  end
  if tab and pages[tab] then current = tab end
  frame:Show()
  if tab and pages[tab] then selectTab(tab) end
  return true
end

function O.Toggle()
  if frame and frame:IsShown() then frame:Hide() else O.Open() end
end

function O.Close() if frame then frame:Hide() end end
O._apply = apply   -- para las pruebas: lo que hace cada casilla al cambiarla

function O.CurrentTab() return frame and frame:IsShown() and current or nil end

function O.IsShown() return frame and frame:IsShown() or false end

-- atajo por defecto: Mayús+J, puesto una sola vez (la primera vez que entras con el addon y sin
-- tecla para él). Si luego lo cambias o lo quitas, se respeta: no se vuelve a poner.
O.DEFAULT_KEY = "SHIFT-J"
function O.ApplyDefaultKey()
  local action = "DUNGEONMAPS_OPTIONS"
  if not ns.db or ns.db.defaultKeyDone or not (GetBindingKey and SetBinding and GetBindingAction) then return end
  if InCombatLockdown and InCombatLockdown() then return end -- en combate no se puede: a la próxima
  ns.db.defaultKeyDone = true
  if GetBindingKey(action) then return end
  local key = O.DEFAULT_KEY
  local text = (GetBindingText and GetBindingText(key, "KEY_")) or key
  local old = GetBindingAction(key)
  if old and old ~= "" and old ~= action then
    ns.Print(T("keybind_replaced", text, _G["BINDING_NAME_" .. old] or old))
  end
  SetBinding(key, action)
  saveBindings()
  ns.Print(T("keybind_default", text))
end

-- atajo de teclado (Bindings.xml): abre la ventana en el Atlas (en la mazmorra en la que estés);
-- con la ventana en otra pestaña pasa al Atlas, y con el Atlas a la vista la cierra
function DungeonMaps_ToggleOptions()
  if frame and frame:IsShown() and current == "atlas" then frame:Hide() return end
  if ns.Atlas and ns.Atlas.Toggle then ns.Atlas.Toggle() else O.Open("general") end
end

-- compartimento de addons (botón de addons junto al minimapa)
function DungeonMaps_OnAddonCompartmentClick(_, btn)
  if btn == "RightButton" then ns.Atlas.Toggle() else O.Toggle() end
end

-- alto usado por la columna más larga de una pestaña y alto disponible (para las pruebas)
function O.PageFill(id)
  local f = fill[id]
  if f then return f[1], f[2] end
end
