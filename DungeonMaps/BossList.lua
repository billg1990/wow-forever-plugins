-- Dungeon Maps · Lista de jefes
-- Columna de casillas cuadradas en un lado del mapa (a la derecha en el atlas, con las misiones a
-- la izquierda; a la izquierda en el mapa del mundo), en el orden de los encuentros: el
-- retrato de cada jefe con su número. Derrotados en gris con una marca, sin localizar
-- atenuados con un interrogante. Nombre y estado en el tooltip; un clic en un jefe con sitio
-- centra el mapa en él. Si no caben en una columna, siguen en otra al lado. Detrás, tras un hueco y
-- con canto plateado y sin número, los raros (las criaturas raras y los encuentros raros, como Skul),
-- si están a la vista (Opciones › Bosses y raros).

local _, ns = ...
local L = {}
ns.BossList = L

local T = function(...) return ns.T(...) end
local target = setmetatable({}, { __mode = "k" })   -- botón -> { x, y } del jefe
local SIZE = { world = 34, paper = 32 }
local GAP = 4
local ICONS = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"
local DONE = "Interface\\RaidFrame\\ReadyCheck-Ready"
local BRONZE = { 0.80, 0.60, 0.30 }
local DIM = { 0.38, 0.35, 0.31 }
local SILVER = { 0.70, 0.78, 0.92 }

local function name(m)
  return (m.lname and m.lname[ns.LOCALE]) or m.name or "?"
end

-- parent: el área del mapa; style: "paper" (atlas) o "world" (mapa del mundo); side: "left"
-- (por defecto) o "right"; bottom: alto que deja libre abajo (la rosa de los vientos del atlas)
function L.Attach(parent, style, side, bottom)
  local list = CreateFrame("Frame", nil, parent)
  list.top = style == "world" and -54 or -8     -- en el mundo, bajo el nombre y el estado
  list.side = side == "right" and "right" or "left"
  list.bottom = bottom or 0
  if list.side == "right" then
    list:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -8, list.top)
  else
    list:SetPoint("TOPLEFT", parent, "TOPLEFT", 8, list.top)
  end
  list:SetFrameLevel(parent:GetFrameLevel() + 10)
  list:SetSize(SIZE[style] or 32, 1)
  list.parent, list.style, list.size = parent, style, SIZE[style] or 32
  list.buttons, list.rows = {}, {}
  return list
end

local function tooltip(self)
  local m = self.mark
  if not (GameTooltip and m) then return end
  -- el tooltip hacia el centro del mapa
  local list = self:GetParent()
  GameTooltip:SetOwner(self, (list and list.side == "right") and "ANCHOR_LEFT" or "ANCHOR_RIGHT")
  local isRare = ns.Bosses.Look(m) == "rare"
  if isRare then GameTooltip:SetText(name(m), 0.78, 0.86, 1) else GameTooltip:SetText(name(m), 1, 0.74, 0.30) end
  if m.order then GameTooltip:AddLine(T("boss_n", m.order), 0.85, 0.82, 0.75) end
  if isRare then GameTooltip:AddLine(T("rare_not_counted"), 0.78, 0.86, 1) end
  if m.enc and ns.Bosses.IsKilled(m.enc) then GameTooltip:AddLine(T("boss_defeated"), 0.6, 0.6, 0.6) end
  ns.Bosses.AddTip(m.enc)
  if not (m.at and #m.at > 0) then GameTooltip:AddLine(T("boss_unlocated"), 0.62, 0.58, 0.52) end
  if list and list.onBoss and (m.enc or self.hasLoot) then GameTooltip:AddLine(T("boss_click_loot"), 0.55, 0.85, 0.45, true) end
  GameTooltip:Show()
  ns.BossModel.Show(self, m.display, isRare and "rare" or "boss")
end

local function button(list, i)
  local b = list.buttons[i]
  if b then return b end
  local s = list.size
  b = CreateFrame("Button", nil, list)
  b:SetSize(s, s)
  -- canto de bronce, fondo oscuro y el retrato dentro
  b.edge = b:CreateTexture(nil, "BACKGROUND")
  b.edge:SetAllPoints()
  b.inner = b:CreateTexture(nil, "BORDER")
  b.inner:SetPoint("TOPLEFT", 1, -1)
  b.inner:SetPoint("BOTTOMRIGHT", -1, 1)
  b.inner:SetColorTexture(0.04, 0.03, 0.02, 0.92)
  b.portrait = b:CreateTexture(nil, "ARTWORK")
  b.portrait:SetPoint("TOPLEFT", 2, -2)
  b.portrait:SetPoint("BOTTOMRIGHT", -2, 2)
  b.badge = b:CreateTexture(nil, "ARTWORK")             -- placa de calavera si no hay retrato
  b.badge:SetAllPoints(b.portrait)
  b.badge:SetTexture(ICONS)
  b.badge:SetTexCoord(0.75, 1, 0.5, 0.75)
  b.num = b:CreateFontString(nil, "OVERLAY")
  b.num:SetFont(ns.FONT_TEXT or "Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
  b.num:SetPoint("BOTTOMRIGHT", -2, 2)
  b.num:SetTextColor(1, 0.92, 0.7)
  b.done = b:CreateTexture(nil, "OVERLAY")
  b.done:SetSize(13, 13)
  b.done:SetPoint("TOPRIGHT", 1, 1)
  b.done:SetTexture(DONE)
  b.unknown = b:CreateFontString(nil, "OVERLAY")
  b.unknown:SetFont(ns.FONT_TEXT or "Fonts\\FRIZQT__.TTF", 12, "OUTLINE")
  b.unknown:SetPoint("TOPRIGHT", -3, -2)
  b.unknown:SetTextColor(0.85, 0.80, 0.70)
  b.unknown:SetText("?")
  local hl = b:CreateTexture(nil, "HIGHLIGHT")
  hl:SetAllPoints()
  hl:SetColorTexture(1, 0.85, 0.45, 0.22)
  b:SetScript("OnEnter", tooltip)
  b:SetScript("OnLeave", function(self)
    if GameTooltip then GameTooltip:Hide() end
    ns.BossModel.Hide(self)
  end)
  b:SetScript("OnClick", function(self)
    local t = target[self]
    if t and list.onPick then list.onPick(t[1], t[2]) end
    if list.onBoss and self.mark and (self.mark.enc or self.hasLoot) then list.onBoss(self.mark) end
  end)
  list.buttons[i] = b
  return b
end

local function portrait(b, display)
  if b.display == display then return b.hasPortrait end
  b.display = display
  b.hasPortrait = display and display > 0 and SetPortraitTextureFromCreatureDisplayID
    and pcall(SetPortraitTextureFromCreatureDisplayID, b.portrait, display) or false
  if b.hasPortrait then b.portrait:SetTexCoord(0.12, 0.88, 0.10, 0.86) end   -- acerca la cara
  return b.hasPortrait
end

-- vuelve a pintar la lista del mapa; onPick(x, y) al pulsar un jefe con sitio
-- onBoss(m): además, al pulsar cualquier jefe (con sitio o sin él)
function L.Update(list, mapID, onPick, onBoss)
  if not list then return end
  wipe(list.rows)
  if not mapID or (ns.db and ns.db.bosses == false) then list:Hide() return end
  local bosses, rares = {}, {}
  local showRares = not (ns.db and ns.db.rares == false)
  for _, m in ipairs(ns.Bosses.List(mapID)) do
    if ns.Bosses.Look(m) == "boss" then bosses[#bosses + 1] = m
    elseif showRares then rares[#rares + 1] = m end
  end
  if #bosses + #rares == 0 then list:Hide() return end
  table.sort(bosses, function(a, b) return (a.order or 999) < (b.order or 999) end)
  -- los raros detrás, tras una casilla vacía
  local nBoss = #bosses
  if #rares > 0 then
    if nBoss > 0 then bosses[#bosses + 1] = false end
    for _, m in ipairs(rares) do bosses[#bosses + 1] = m end
  end
  local lootOf = ns.QuestLoot and ns.QuestLoot.RareHasLoot
  list.onPick = onPick
  list.onBoss = onBoss

  -- cuántas caben en una columna con el alto del mapa
  local s, step = list.size, list.size + GAP
  local avail = (list.parent:GetHeight() or 0) + list.top - 8 - list.bottom
  local perCol = avail > step and math.floor((avail + GAP) / step) or #bosses
  perCol = math.max(perCol, 1)

  local nb = 0
  for i, m in ipairs(bosses) do
    if m then
      nb = nb + 1
      local b = button(list, nb)
      local isRare = i > nBoss
      local col, row = math.floor((i - 1) / perCol), (i - 1) % perCol
      b:ClearAllPoints()
      -- a la derecha, las columnas de más crecen hacia el centro del mapa
      if list.side == "right" then
        b:SetPoint("TOPRIGHT", list, "TOPRIGHT", -col * step, -row * step)
      else
        b:SetPoint("TOPLEFT", list, "TOPLEFT", col * step, -row * step)
      end
      local located = m.at and #m.at > 0
      local dead = m.enc and ns.Bosses.IsKilled(m.enc) or false
      local has = portrait(b, m.display)
      b.portrait:SetShown(has and true or false)
      b.badge:SetShown(not has)
      b.portrait:SetDesaturated(dead and true or false)
      b.badge:SetDesaturated(dead and true or false)
      local edge = (dead or not located) and DIM or (isRare and SILVER) or BRONZE
      b.edge:SetColorTexture(edge[1], edge[2], edge[3], 1)
      b.num:SetText(isRare and "" or (m.order or i))
      b.done:SetShown(dead and true or false)
      b.unknown:SetShown(not dead and not located)
      b:SetAlpha(dead and 0.6 or (not located and 0.55) or 1)
      b.mark = m
      b.hasLoot = (not m.enc and m.kind == "rare" and lootOf and lootOf(mapID, m.id)) or nil
      target[b] = located and { m.at[1][1], m.at[1][2] } or nil
      b:Show()
      list.rows[nb] = { enc = m.enc, text = isRare and name(m) or ("%d. %s"):format(m.order or i, name(m)),
        located = located and true or false, button = b, rare = isRare or nil }
    end
  end
  for i = nb + 1, #list.buttons do list.buttons[i]:Hide() end
  local cols = math.ceil(#bosses / perCol)
  list:SetSize(cols * step - GAP, math.min(#bosses, perCol) * step - GAP)
  list:Show()
end
