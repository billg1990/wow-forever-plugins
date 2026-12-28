-- Dungeon Maps · pergamino de misiones en el mapa M
-- Dentro de una instancia, pegado por fuera al borde derecho de la ventana del mapa (a la derecha
-- del registro de misiones del juego, nunca encima del plano; con el mapa a pantalla completa, o
-- sin sitio a la derecha, no sale), un pergamino de misión
-- (Media/QuestParchment.tga, montado en PhotoCraft con el questbg-parchment de Forever) con las
-- misiones de la instancia que son para ti, por las mismas secciones que el panel del atlas (en tu
-- registro, con sus objetivos; empiezan dentro, fuera, con un objeto; de clase; aún no; repetibles y
-- hechas), cada una con su cabecera plegable y cuántas lleva; si no caben, se desplaza. Cada fila lleva el hexágono de misión ("!" para coger, "?"
-- para entregar) y "[nivel] Título" en el color del juego con sombra, azul en las misiones propias
-- de Forever. El pergamino llega hasta abajo de la ventana del mapa aunque haya pocas misiones.
-- Clic en una fila: marca en el mapa dónde se coge o se entrega (la misma marca que el panel del
-- atlas). La pestaña lateral del registro de misiones de Forever (questlog-tab-side), pegada al
-- canto de fuera, lo pliega; plegado se sigue viendo el lomo del pergamino.

local _, ns = ...
local T = ns.T

local QT = {}
ns.QuestTracker = QT

local PARCHMENT = "Interface\\AddOns\\DungeonMaps\\Media\\QuestParchment"
local OPEN_W, SPINE_W, MIN_W = 300, 20, 200
local TAB_W, TAB_H, TAB_ICON, TAB_Y = 36, 42, 22, -34
local TAB_ART = { base = "questlog-tab-side", hover = "questlog-tab-side-glow-hover",
  select = "questlog-tab-side-glow-select", on = "questlog-tab-icon-quest", off = "questlog-tab-icon-quest-inactive" }
local PAD_L, PAD_R, PAD_T = 26, 16, 14
local ROW_GAP = 7
local ICON = 24
-- texto claro con sombra, como el seguimiento de misiones del juego
local INK = { 1, 0.82, 0 }                 -- títulos (dorado)
local INK_SOFT = { 0.92, 0.90, 0.84 }      -- objetivos
local INK_DONE = { 0.35, 0.95, 0.35 }      -- objetivo cumplido / lista para entregar
local INK_FOREVER = { 0.45, 0.72, 1 }      -- el toque azul de las misiones de Forever
local HILITE = { 0.95, 0.70, 0.25 }

local panel, arrowBtn, tab, title, more, closeBtn, body
local host   -- el plano del mapa M: el pergamino solo sale con él a la vista
local CLOSE_SIZE = 24
local rows, heads = {}, {}
local HEAD_H, STEP_INDENT = 22, 12
local CLASS_TEX = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local mapID, dirty, wait = nil, true, 0
local openW = OPEN_W      -- ancho abierto: menos si a la derecha del mapa no cabe entero

local function db() return ns.db or {} end
local function enabled() return db().questTracker ~= false end
local function isOpen() return db().questTrackerOpen ~= false end

local function ink(c)
  return c[1], c[2], c[3]
end

-- letra del pergamino: sin contorno, solo una sombra marcada para leerse sobre el papel
local function styleText(fs, font, size)
  fs:SetFont(font, size, "")
  fs:SetShadowOffset(1, -1)
  fs:SetShadowColor(0, 0, 0, 1)
end

-- pieza de Forever de Data/ForeverArt.lua, volteada en horizontal si flip
local function foreverArt(tex, name, flip)
  local p = ns.ForeverArt and ns.ForeverArt[name]
  if not p then return false end
  tex:SetTexture(p[1])
  if flip then tex:SetTexCoord(p[3], p[2], p[4], p[5]) else tex:SetTexCoord(p[2], p[3], p[4], p[5]) end
  return true
end

local function hasTabArt()
  for _, name in pairs(TAB_ART) do
    if not (ns.ForeverArt and ns.ForeverArt[name]) then return false end
  end
  return true
end

local function hex(r, g, b)
  return ("%02x%02x%02x"):format(math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
end

-- color del nivel: el de dificultad del juego
local function levelInk(level)
  local r, g, b = 1, 0.82, 0
  if ns.QuestLoot.LevelColor then r, g, b = ns.QuestLoot.LevelColor(level) end
  return r, g, b
end

local function objectives(id)
  local CQ = C_QuestLog
  if not (CQ and CQ.GetQuestObjectives) then return nil end
  local ok, list = pcall(CQ.GetQuestObjectives, ns.QuestLoot.ActiveID(id))
  return ok and type(list) == "table" and list or nil
end

---------------------------------------------------------------------------
-- Filas
---------------------------------------------------------------------------
local function rowTip(self)
  if not (GameTooltip and self.quest) then return end
  local QL = ns.QuestLoot
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:SetText(self.titleText or "", 1, 0.82, 0)
  local spot = QL.Spot(self.quest)
  local where = spot and QL.PlaceName and QL.PlaceName(spot.place)
  if where then
    GameTooltip:AddLine(T(spot.role == "start" and "ql_giver" or "ql_ender", where), 1, 1, 1, true)
  end
  if QL.IsForever(self.quest) then
    GameTooltip:AddLine(T("ql_forever"), QL.FOREVER[1], QL.FOREVER[2], QL.FOREVER[3], true)
  end
  GameTooltip:AddLine(T("ql_click_mark"), 0.6, 0.6, 0.6, true)
  GameTooltip:AddLine(T("ql_share_click"), 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function row(i)
  local r = rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, body and body.child or panel)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r.hl = r:CreateTexture(nil, "BACKGROUND")
  r.hl:SetPoint("TOPLEFT", -6, 2)
  r.hl:SetPoint("BOTTOMRIGHT", 4, -2)
  r.hl:SetColorTexture(HILITE[1], HILITE[2], HILITE[3], 0.22)
  r.hl:Hide()
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(ICON, ICON)
  r.icon:SetPoint("TOPLEFT", -2, 3)
  r.name = r:CreateFontString(nil, "OVERLAY")
  styleText(r.name, ns.FONT_TEXT, 13)
  r.name:SetJustifyH("LEFT")
  r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 4, -4)
  r.name:SetPoint("RIGHT", r, "RIGHT", 0, 0)
  r.obj = r:CreateFontString(nil, "OVERLAY")
  styleText(r.obj, ns.FONT_TEXT, 12)
  r.obj:SetJustifyH("LEFT")
  r.obj:SetSpacing(2)
  r.obj:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 6, -3)
  r.obj:SetPoint("RIGHT", r, "RIGHT", 0, 0)
  r:SetScript("OnEnter", function(self)
    self.hover = true
    self.hl:Show()
    rowTip(self)
  end)
  r:SetScript("OnLeave", function(self)
    self.hover = false
    self.hl:SetShown(self.focused or false)
    if GameTooltip then GameTooltip:Hide() end
  end)
  r:SetScript("OnClick", function(self, button)
    if not (self.quest and mapID) then return end
    local QL = ns.QuestLoot
    -- clic derecho: compartirla (al grupo si la llevas; si no, su enlace en el chat)
    if button == "RightButton" then QL.Share(self.quest) return end
    local on = QL.focus[mapID] ~= self.quest[1]
    QL.focus[mapID] = on and self.quest[1] or nil
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_QUEST_LOG_OPEN or 875) end
    -- si quien la da o la recoge está fuera, se pasa al mapa del juego con la marca en su sitio
    if ns.QuestPin then
      if on then ns.QuestPin.Show(self.quest) else ns.QuestPin.Clear(self.quest[1]) end
    end
    QT.Update(mapID, true)
  end)
  rows[i] = r
  return r
end

-- todas las misiones de las secciones, en su orden (plegadas o no)
local function questList(mid)
  local out = {}
  for _, sec in ipairs((ns.QuestLoot.Sections(mid))) do
    for _, u in ipairs(sec) do
      for _, q in ipairs(u) do out[#out + 1] = q end
    end
  end
  return out
end
QT._questList = questList

-- cabecera de sección: más/menos, su icono, el nombre y cuántas lleva; clic la pliega o despliega
-- (la misma sección del panel del atlas: se pliega en los dos)
local function head(i)
  local h = heads[i]
  if h then return h end
  h = CreateFrame("Button", nil, body and body.child or panel)
  h:SetHeight(HEAD_H)
  h.hl = h:CreateTexture(nil, "BACKGROUND")
  h.hl:SetAllPoints()
  h.hl:SetColorTexture(HILITE[1], HILITE[2], HILITE[3], 0.18)
  h.hl:Hide()
  h.line = h:CreateTexture(nil, "BORDER")
  h.line:SetHeight(1)
  h.line:SetPoint("BOTTOMLEFT", 0, 0); h.line:SetPoint("BOTTOMRIGHT", 0, 0)
  h.line:SetColorTexture(0.35, 0.22, 0.08, 0.45)
  h.toggle = h:CreateTexture(nil, "ARTWORK")
  h.toggle:SetSize(14, 14)
  h.toggle:SetPoint("LEFT", -2, 0)
  h.icon = h:CreateTexture(nil, "ARTWORK")
  h.icon:SetSize(16, 16)
  h.icon:SetPoint("LEFT", h.toggle, "RIGHT", 3, 0)
  h.name = h:CreateFontString(nil, "OVERLAY")
  styleText(h.name, ns.FONT_TITLE, 13)
  h.name:SetJustifyH("LEFT")
  h.name:SetPoint("LEFT", h.icon, "RIGHT", 4, 0)
  h.count = h:CreateFontString(nil, "OVERLAY")
  styleText(h.count, ns.FONT_TEXT, 11)
  h.count:SetJustifyH("RIGHT")
  h.count:SetPoint("RIGHT", -2, 0)
  h.name:SetPoint("RIGHT", h.count, "LEFT", -4, 0)
  h:SetScript("OnEnter", function(self)
    self.hl:Show()
    if not (GameTooltip and self.sec) then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(self.sec.title, 1, 0.82, 0)
    GameTooltip:AddLine(T(self.sec.open and "ql_sec_fold" or "ql_sec_unfold"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  h:SetScript("OnLeave", function(self)
    self.hl:Hide()
    if GameTooltip then GameTooltip:Hide() end
  end)
  h:SetScript("OnClick", function(self)
    if not self.sec then return end
    ns.QuestLoot.SetSectionOpen(self.sec.key, not self.sec.open)
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856) end
    ns.QuestLoot.Refresh()
    QT.Update(mapID, true)
  end)
  heads[i] = h
  return h
end

local function paintHead(h, sec)
  h.sec = sec
  local f = sec.open and "Interface\\Buttons\\UI-MinusButton-Up" or "Interface\\Buttons\\UI-PlusButton-Up"
  h.toggle:SetTexture(f)
  local hi = sec.headIcon
  h.icon:SetVertexColor(1, 1, 1)
  if sec.classIcon then
    h.icon:SetTexture(CLASS_TEX)
    h.icon:SetTexCoord(sec.classIcon[1], sec.classIcon[2], sec.classIcon[3], sec.classIcon[4])
  elseif hi then
    if not (hi.atlas and ns.SetForeverArt and ns.SetForeverArt(h.icon, hi.atlas)) then
      h.icon:SetTexture(hi.file)
      if hi.crop then h.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else h.icon:SetTexCoord(0, 1, 0, 1) end
    end
    if hi.color then h.icon:SetVertexColor(hi.color[1], hi.color[2], hi.color[3]) end
  end
  h.name:SetText(sec.title)
  h.name:SetTextColor(ink(sec.color or INK))
  h.count:SetText(sec.right or "")
  h.count:SetTextColor(ink(sec.rightColor or INK_SOFT))
end

local function paintRow(r, q, step)
  local QL = ns.QuestLoot
  local tex, coords, gray, dim = QL.StatusIcon(q[1])
  r.icon:SetTexture(tex)
  if coords then r.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4]) else r.icon:SetTexCoord(0, 1, 0, 1) end
  r.icon:SetDesaturated(gray and true or false)
  r.icon:SetAlpha(dim and 0.75 or 1)
  local level = (q[2] or 0) > 0 and q[2] or nil
  r.titleText = QL.Title(q)
  local st = QL.Status(q[1])
  local lvl = level and ("|cff%s[%d]|r "):format(hex(levelInk(level)), level) or ""
  r.name:SetText((step and (step .. ". ") or "") .. lvl .. r.titleText)
  r.name:SetTextColor(ink((st == "done" and QL.DONE_INK) or (QL.IsForever(q) and INK_FOREVER) or INK))
  -- objetivos de las que llevas (como un rastreador de misiones con todos los objetivos)
  local lines = {}
  if st == "log" or st == "ready" then
    for _, o in ipairs(objectives(q[1]) or {}) do
      if o.text and o.text ~= "" then
        lines[#lines + 1] = ("|cff%s- %s|r"):format(hex(ink(o.finished and INK_DONE or INK_SOFT)), o.text)
      end
    end
    if st == "ready" and #lines == 0 then
      lines[1] = ("|cff%s- %s|r"):format(hex(ink(INK_DONE)), T("ql_ready"))
    end
  end
  r.obj:SetText(table.concat(lines, "\n"))
  r.obj:SetShown(#lines > 0)
  r.focused = QL.focus[mapID] == q[1]
  r.hl:SetShown(r.focused or r.hover or false)
  local h = math.max(ICON, (r.name:GetStringHeight() or 15) + 6)
  if #lines > 0 then h = h + (r.obj:GetStringHeight() or (#lines * 13)) + 4 end
  r:SetHeight(h)
  return h
end

---------------------------------------------------------------------------
-- Pergamino
---------------------------------------------------------------------------
local function layout()
  local open = isOpen()
  panel:SetWidth(open and openW or SPINE_W)
  -- plegado: solo el lomo izquierdo del pergamino
  panel.bg:SetTexCoord(0, open and 1 or (SPINE_W / OPEN_W), 0, 1)
  if tab then
    -- la pestaña va en el canto de fuera, a la derecha
    local flip = false
    tab:ClearAllPoints()
    tab:SetPoint("TOPLEFT", panel, "TOPRIGHT", -3, TAB_Y)
    foreverArt(tab.base, TAB_ART.base, flip)
    foreverArt(tab.glow, TAB_ART.select, flip)
    foreverArt(tab.hl, TAB_ART.hover, flip)
    foreverArt(tab.icon, open and TAB_ART.on or TAB_ART.off)
    tab.icon:ClearAllPoints()
    -- centrada en la cara oscura de la pestaña (su bisel en chaflán la desplaza a la izquierda y el
    -- dibujo de la "!" va algo a la derecha en su pieza): medido en la captura del juego
    tab.icon:SetPoint("CENTER", tab, "CENTER", flip and 1 or -1, 1)
    tab.glow:SetShown(open)
  else
    local dir = open and "Next" or "Prev"
    arrowBtn:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. dir .. "Page-Up")
    arrowBtn:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-" .. dir .. "Page-Down")
  end
  title:SetShown(open)
  if closeBtn then closeBtn:SetShown(open) end
  if body then body.frame:SetShown(open) end
  if not open then
    for _, r in ipairs(rows) do r:Hide() end
    for _, h in ipairs(heads) do h:Hide() end
    more:Hide()
  end
end

-- borde derecho en píxeles de pantalla (cada marco puede tener su propia escala)
local function rightPx(f)
  if not (f and f.GetRight and f.GetEffectiveScale) then return nil end
  local r, s = f:GetRight(), f:GetEffectiveScale()
  return (r and s) and r * s or nil
end

-- Siempre fuera del plano: pegado a la derecha de la ventana del mapa del juego, después del
-- registro de misiones del juego si lo tiene abierto. Si a la derecha no queda sitio para el ancho
-- entero se estrecha; con el mapa a pantalla completa, o sin sitio ni así, no se pone (false).
local function place()
  local map = WorldMapFrame
  if not map then return false end
  if map.IsMaximized then
    local ok, big = pcall(map.IsMaximized, map)
    if ok and big then return false end
  end
  local ps = (panel.GetEffectiveScale and panel:GetEffectiveScale()) or 1
  if not ps or ps <= 0 then ps = 1 end
  local edge = rightPx(map)
  local extra = 0
  local qlog = QuestMapFrame
  local qr = qlog and qlog.IsVisible and qlog:IsVisible() and rightPx(qlog)
  if edge and qr and qr > edge then extra = (qr - edge) / ps end
  local screen = rightPx(UIParent)
  openW = OPEN_W
  if edge and screen then
    local room = (screen - edge) / ps - extra - 2 - (TAB_W - 3)
    if room < MIN_W then return false end
    openW = math.min(OPEN_W, math.floor(room))
  end
  panel:ClearAllPoints()
  panel:SetPoint("TOPLEFT", map, "TOPRIGHT", 2 + extra, -2)
  return true
end

local function build(parent)
  -- hijo de UIParent para poder salir del mapa (la capa del mapa recorta lo que se sale)
  panel = CreateFrame("Frame", "DungeonMapsQuestScroll", UIParent)
  panel:SetSize(OPEN_W, 120)
  host = parent
  if parent.HookScript then parent:HookScript("OnHide", function() panel:Hide() end) end
  panel:EnableMouse(true)
  panel.bg = panel:CreateTexture(nil, "BACKGROUND")
  panel.bg:SetAllPoints()
  panel.bg:SetTexture(PARCHMENT)
  -- sombra suave detrás, para despegarlo del mapa
  local shade = panel:CreateTexture(nil, "BACKGROUND", nil, -1)
  shade:SetPoint("TOPLEFT", -3, 3)
  shade:SetPoint("BOTTOMRIGHT", 3, -5)
  shade:SetColorTexture(0, 0, 0, 0.35)

  arrowBtn = CreateFrame("Button", nil, panel)
  if hasTabArt() then
    -- pestaña lateral del registro de misiones: fondo, brillo de abierta, brillo al pasar y libro
    tab = arrowBtn
    tab:SetSize(TAB_W, TAB_H)
    tab.base = tab:CreateTexture(nil, "BACKGROUND")
    tab.base:SetAllPoints()
    tab.glow = tab:CreateTexture(nil, "ARTWORK", nil, 1)
    tab.glow:SetAllPoints()
    tab.icon = tab:CreateTexture(nil, "ARTWORK", nil, 2)
    tab.icon:SetSize(TAB_ICON, TAB_ICON)
    tab.hl = tab:CreateTexture(nil, "HIGHLIGHT")
    tab.hl:SetAllPoints()
    tab:SetScript("OnMouseDown", function() tab.icon:SetAlpha(0.8) end)
    tab:SetScript("OnMouseUp", function() tab.icon:SetAlpha(1) end)
  else
    arrowBtn:SetSize(26, 26)
    arrowBtn:SetPoint("TOPLEFT", panel, "TOPLEFT", -10, -6)
    arrowBtn:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
  end
  arrowBtn:SetScript("OnClick", function()
    ns.db.questTrackerOpen = not isOpen()
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB or 841) end
    QT.Update(mapID, true)
  end)
  arrowBtn:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(T(isOpen() and "qt_collapse" or "qt_expand"), 1, 1, 1)
    GameTooltip:Show()
  end)
  arrowBtn:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

  -- X en la esquina: pliega el pergamino (la pestaña lo vuelve a abrir)
  local ok, x = false, nil
  if UIPanelCloseButton or (C_Texture and C_Texture.GetAtlasInfo) then
    ok, x = pcall(CreateFrame, "Button", nil, panel, "UIPanelCloseButton")
  end
  if not ok or not x then
    x = CreateFrame("Button", nil, panel)
    x:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    x:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    x:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
  end
  closeBtn = x
  QT.closeButton = x
  x:SetSize(CLOSE_SIZE, CLOSE_SIZE)
  x:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -3, -3)
  x:SetScript("OnClick", function()
    ns.db.questTrackerOpen = false
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_CHARACTER_INFO_TAB or 841) end
    if GameTooltip then GameTooltip:Hide() end
    QT.Update(mapID, true)
  end)
  x:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(T("qt_collapse"), 1, 1, 1)
    GameTooltip:Show()
  end)
  x:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

  title = panel:CreateFontString(nil, "OVERLAY")
  styleText(title, ns.FONT_TITLE, 18)
  title:SetJustifyH("LEFT")
  title:SetPoint("TOPLEFT", PAD_L, -PAD_T)
  title:SetPoint("RIGHT", -(PAD_R + CLOSE_SIZE - 4), 0)

  -- las secciones y sus misiones se desplazan (rueda o la barra) si no caben
  if ns.Atlas and ns.Atlas.ScrollPanel then
    body = ns.Atlas.ScrollPanel(panel)
    body.frame:SetPoint("TOPLEFT", panel, "TOPLEFT", PAD_L, -(PAD_T + 30))
    body.frame:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -(PAD_R + 6), 14)
    QT.body = body
  end

  more = panel:CreateFontString(nil, "OVERLAY")
  styleText(more, ns.FONT_TEXT, 12)
  more:SetJustifyH("RIGHT")
  more:SetPoint("BOTTOMRIGHT", -PAD_R, 10)
  more:Hide()
  QT.frame = panel
  panel:Hide()
end

-- coloca el pergamino en el mapa M (WorldMapLayer lo llama al construir la capa)
function QT.Attach(parent)
  if not panel then build(parent) end
  return panel
end

function QT.Refresh() dirty = true end

-- se llama desde el mapa M cada medio segundo (y al momento con force)
function QT.Update(mid, force)
  if not panel then return end
  if mid ~= mapID then mapID = mid; dirty = true end
  local t = GetTime and GetTime() or 0
  if not force and not dirty and t < wait then return end
  wait = t + 1
  dirty = false
  local sections, shown, nDone = {}, 0, 0
  if enabled() and mid then sections, shown, nDone = ns.QuestLoot.Sections(mid) end
  -- sin el plano no: un clic en una misión de fuera aparta el plano (mapa del juego) y lo volvía a
  -- sacar; al cerrar el mapa se quedaba en pantalla porque el plano ya estaba oculto
  if shown == 0 or not (host and host:IsShown()) or not place() then panel:Hide() return end
  -- alto contraste: el papel más oscuro bajo la letra clara
  local k = db().highContrast and 0.6 or 1
  panel.bg:SetVertexColor(k, k, k)
  panel:Show()
  layout()
  title:SetTextColor(ink(INK))
  title:SetText(T("qt_title") .. "  |cffd8d0c0(" .. nDone .. "/" .. shown .. ")|r")
  -- todo el alto de la ventana del mapa, abierto o plegado, aunque las misiones no lleguen al final
  local parentH = WorldMapFrame and WorldMapFrame:GetHeight() or 600
  local maxH = math.max(160, (parentH or 600) - 4)
  if not isOpen() then
    panel:SetHeight(maxH)
    return
  end
  panel:SetHeight(maxH)
  local parentF = body and body.child or panel
  local x0 = body and 0 or PAD_L
  local y = body and 2 or (PAD_T + (title:GetStringHeight() or 16) + 10)
  local nr, nh = 0, 0
  for _, sec in ipairs(sections) do
    nh = nh + 1
    local h = head(nh)
    h:ClearAllPoints()
    h:SetPoint("TOPLEFT", parentF, "TOPLEFT", x0, -y)
    h:SetPoint("RIGHT", parentF, "RIGHT", body and -4 or -PAD_R, 0)
    paintHead(h, sec)
    h:Show()
    y = y + HEAD_H + 4
    if sec.open then
      for _, u in ipairs(sec) do
        for n, q in ipairs(u) do
          nr = nr + 1
          local r = row(nr)
          local indent = (#u > 1 and n > 1) and STEP_INDENT or 0
          r:ClearAllPoints()
          r:SetPoint("TOPLEFT", parentF, "TOPLEFT", x0 + 4 + indent, -y)
          r:SetPoint("RIGHT", parentF, "RIGHT", body and -4 or -PAD_R, 0)
          r.quest = q
          local rh = paintRow(r, q, #u > 1 and n or nil)
          r:Show()
          y = y + rh + ROW_GAP
        end
      end
    end
    y = y + 4
  end
  for i = nr + 1, #rows do rows[i]:Hide() end
  for i = nh + 1, #heads do heads[i]:Hide() end
  more:Hide()
  if body then body.SetContentHeight(y) end
end

function QT.IsShown() return panel and panel:IsShown() or false end
function QT.IsOpen() return isOpen() end
function QT.Hide() if panel then panel:Hide() end end

---------------------------------------------------------------------------
-- Marca de misión en el mapa normal del juego (ns.QuestPin)
---------------------------------------------------------------------------
-- Al hacer clic en una misión (panel de misiones del atlas o este pergamino) cuyo sitio está
-- fuera de la mazmorra (quien la da o quien la recoge en una ciudad o una zona), se hace como el
-- diario de mazmorras: punto de ruta del juego en ese sitio (seguido fuera de las instancias), el
-- mapa del juego abierto en esa zona sin el plano de la mazmorra encima, y el hexágono de misión
-- ("!" para cogerla, "?" para entregarla) con un aro que late. La marca se queda hasta que la
-- coges, la entregas, la vuelves a pulsar o recargas la interfaz.
-- (Va en este archivo y no en uno propio: los archivos nuevos del .toc solo se leen al arrancar
-- el juego, no con /reload.)
local QP = {}
ns.QuestPin = QP

local SIZE = 34            -- lado del hexágono en pantalla
local PULSE = 1.4          -- segundos por latido del aro

local pin, target          -- target = { qid, map, x, y, role, who }

local function canvas()
  local f = WorldMapFrame
  if not f then return nil end
  if f.GetCanvas then
    local ok, c = pcall(f.GetCanvas, f)
    if ok and type(c) == "table" then return c end
  end
  local c = f.ScrollContainer and f.ScrollContainer.Child
  return type(c) == "table" and c or nil
end

local function shownMap()
  local f = WorldMapFrame
  if not (f and f.IsShown and f:IsShown() and f.GetMapID) then return nil end
  local ok, id = pcall(f.GetMapID, f)
  return ok and id or nil
end

-- nivel por encima de todas las marcas del mapa del juego. El mapa pone las suyas en niveles fijos,
-- no según el lienzo (en Forever el lienzo va a 3 y su punto de ruta a 3005): se le pide a su gestor
-- de capas la más alta (la del tipo superior, con un índice enorme da su último nivel) y, además, se
-- mira lo que cuelga ya del lienzo
local function aboveMapPins(c, skip)
  local top = (c:GetFrameLevel() or 0) + 3000
  local f = WorldMapFrame
  local get = f and f.GetPinFrameLevelsManager
  local okM, mgr = false, nil
  if type(get) == "function" then okM, mgr = pcall(get, f) end
  if okM and type(mgr) == "table" and type(mgr.GetValidFrameLevel) == "function" then
    local ok, lvl = pcall(mgr.GetValidFrameLevel, mgr, "PIN_FRAME_LEVEL_TOPMOST", 100000)
    if ok and type(lvl) == "number" then top = math.max(top, lvl + 1) end
  end
  if type(c.GetChildren) == "function" then
    local kids = { c:GetChildren() }
    for _, k in ipairs(kids) do
      if k ~= pin and k ~= skip and type(k) == "table" and type(k.GetFrameLevel) == "function" then
        local lvl = k:GetFrameLevel()
        if type(lvl) == "number" then top = math.max(top, lvl + 1) end
      end
    end
  end
  return math.min(9900, top)
end

local function raise()
  local c = canvas()
  if pin and c then pin:SetFrameLevel(aboveMapPins(c)) end
end

local function build()
  local c = canvas()
  if not c then return nil end
  pin = CreateFrame("Frame", "DungeonMapsQuestPin", c)
  pin:SetSize(SIZE, SIZE)
  pin:SetFrameLevel(aboveMapPins(c))
  pin:EnableMouse(true)
  -- aro que late debajo del hexágono
  pin.ring = pin:CreateTexture(nil, "BACKGROUND")
  pin.ring:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
  pin.ring:SetVertexColor(1, 0.82, 0.25)
  pin.ring:SetPoint("CENTER")
  pin.shadow = pin:CreateTexture(nil, "BORDER")
  pin.shadow:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask")
  pin.shadow:SetVertexColor(0, 0, 0, 0.55)
  pin.shadow:SetSize(SIZE * 0.95, SIZE * 0.95)
  pin.shadow:SetPoint("CENTER", 1, -2)
  pin.hex = pin:CreateTexture(nil, "ARTWORK")
  pin.hex:SetAllPoints()
  pin.hex:SetTexture(ns.QuestLoot.HEX)
  pin.t = 0
  pin:SetScript("OnUpdate", function(self, elapsed)
    QP.Place()
    self.t = (self.t + elapsed) % PULSE
    local k = self.t / PULSE
    local s = SIZE * (1.1 + 0.9 * k)
    self.ring:SetSize(s, s)
    self.ring:SetAlpha(0.75 * (1 - k))
  end)
  pin:SetScript("OnEnter", function(self)
    if not (GameTooltip and target) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(target.title or "", 1, 0.82, 0)
    if target.who then
      GameTooltip:AddLine(T(target.role == "start" and "ql_giver" or "ql_ender", target.who), 1, 1, 1, true)
    end
    GameTooltip:AddLine(T("qp_clear_tip"), 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  pin:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  pin:SetScript("OnMouseUp", function(_, button)
    if button == "RightButton" then QP.Clear() end
  end)
  pin:Hide()
  return pin
end

-- coloca la marca sobre el mapa abierto (solo si es el de la misión), del mismo tamaño en
-- pantalla con cualquier zoom
function QP.Place()
  if not (pin and target) then return end
  local c = canvas()
  if not c or shownMap() ~= target.map then pin:SetAlpha(0) return end
  pin:SetAlpha(1)
  local s = (c.GetScale and c:GetScale()) or 1
  if s <= 0 then s = 1 end
  pin:SetScale(1 / s)
  pin:ClearAllPoints()
  pin:SetPoint("CENTER", c, "TOPLEFT", target.x * c:GetWidth() * s, -target.y * c:GetHeight() * s)
end

-- ForeverDungeonJournal, dentro de una mazmorra, tapa el mapa del juego con su propio plano sea
-- cual sea la zona pedida: se le pide el mapa del mundo con su botón, como haría el jugador (y con
-- ese mismo botón, o al cambiar de zona, vuelve su plano). Sin su botón, se aparta sin más.
local function uncoverWorldMap()
  local fdj = _G.ForeverDungeonJournal_NS
  local attached = type(fdj) == "table" and fdj.IsWorldMapOverlayAttached
  local function covered()
    local ok, on = pcall(attached)
    return ok and on
  end
  if type(attached) ~= "function" or not covered() then return end
  local b = _G.ForeverDungeonJournalWorldMapToggle
  local click = type(b) == "table" and b.GetScript and b:GetScript("OnClick")
  if click then pcall(click, b) end
  if covered() and type(fdj.DetachWorldMapOverlay) == "function" then pcall(fdj.DetachWorldMapOverlay) end
end
QP._uncoverWorldMap = uncoverWorldMap

-- abre el mapa del juego en la zona de un sitio de la misión (place/role; si no se dan, el que
-- importa ahora: quien la da sin cogerla, quien la recoge si la llevas), la marca y pone el punto de
-- ruta del juego; false si el sitio no está fuera (entonces la marca el plano de la mazmorra)
-- noWaypoint: sin punto de ruta (quien llama ya guía con TomTom)
function QP.Show(q, place, role, noWaypoint)
  local QL = ns.QuestLoot
  if type(q) ~= "table" then return false end
  if type(place) ~= "table" then place = nil end
  local spot = (q and place) and { place = place, role = role or "start" } or (q and QL.Spot(q))
  local w = spot and spot.place and spot.place.w
  if not (w and w[1] and w[2] and w[3]) or not WorldMapFrame then return false end
  target = { qid = q[1], map = w[1], x = w[2], y = w[3], role = spot.role,
    who = QL.PlaceName(spot.place), title = QL.Title(q) }
  if not pin and not build() then return false end
  local coords = spot.role == "start" and QL.HEX_BANG or QL.HEX_ASK
  pin.hex:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
  -- el mapa del juego: abrirlo, apartar el plano de la mazmorra y poner la zona
  if not WorldMapFrame:IsShown() then
    if not (OpenWorldMap and pcall(OpenWorldMap, w[1])) then
      if ShowUIPanel then pcall(ShowUIPanel, WorldMapFrame) else WorldMapFrame:Show() end
    end
  end
  if ns.WorldMapLayer and ns.WorldMapLayer.ShowWorld then ns.WorldMapLayer.ShowWorld(true) end
  uncoverWorldMap()
  -- por si el mapa terminó de abrirse después y lo tapó entonces
  -- (y el punto de ruta del juego, que el mapa pinta después: la marca vuelve a subir por encima)
  if C_Timer and C_Timer.After then
    C_Timer.After(0.1, function() if target and WorldMapFrame:IsShown() then uncoverWorldMap(); raise() end end)
  end
  if WorldMapFrame.SetMapID then pcall(WorldMapFrame.SetMapID, WorldMapFrame, w[1]) end
  pin:Show()
  QP.Place()
  if not noWaypoint then QL.Waypoint(w, target.who) end
  raise()
  if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.MAP_PING or 3175) end
  return true
end

-- quita la marca (todas, o solo la de esa misión)
function QP.Clear(qid)
  if qid and not (target and target.qid == qid) then return end
  target = nil
  if pin then pin:Hide() end
end

function QP.Target() return target end
function QP.Frame() return pin end
-- para la ruta dibujada en el mapa (RouteMap.lua)
QP.Canvas, QP.ShownMap, QP.AboveMapPins = canvas, shownMap, aboveMapPins
