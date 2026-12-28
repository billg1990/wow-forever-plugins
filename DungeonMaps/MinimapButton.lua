-- Dungeon Maps · icono del minimapa
-- Icono de Dungeon Maps en el borde del minimapa: la brújula con el portal (Media/Icon.tga, PhotoCraft).
-- Clic izquierdo: ventana de opciones. Clic derecho: atlas. Arrastrar: lo mueve alrededor del
-- minimapa (redondo o cuadrado). Se puede ocultar en las opciones.

local _, ns = ...
local T = ns.T

local B = {}
ns.MinimapButton = B

local ICON = "Interface\\AddOns\\DungeonMaps\\Media\\Icon"   -- brújula con portal (tools/make_addon_icon.py P)
local button

local function settings()
  ns.db.minimapButton = ns.db.minimapButton or {}
  local s = ns.db.minimapButton
  if s.angle == nil then s.angle = 215 end
  return s
end

local function place()
  if not (button and Minimap) then return end
  local a = math.rad(settings().angle)
  local x, y = math.cos(a), math.sin(a)
  local rw = (Minimap:GetWidth() or 140) / 2 + 8
  local rh = (Minimap:GetHeight() or 140) / 2 + 8
  local shape = GetMinimapShape and GetMinimapShape() or "ROUND"
  if shape == "SQUARE" then
    -- al borde del cuadrado en la misma dirección
    local m = math.max(math.abs(x), math.abs(y))
    if m > 0 then x, y = x / m, y / m end
    rw, rh = rw - 4, rh - 4
  end
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", x * rw, y * rh)
end

local function onDragUpdate()
  local mx, my = Minimap:GetCenter()
  local cx, cy = GetCursorPosition()
  local s = Minimap:GetEffectiveScale()
  if not (mx and cx and s and s > 0) then return end
  settings().angle = math.deg(math.atan2(cy / s - my, cx / s - mx))
  place()
end

local function build()
  button = CreateFrame("Button", "DungeonMapsMinimapButton", Minimap)
  button:SetSize(34, 34)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel((Minimap:GetFrameLevel() or 1) + 8)
  button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  button:RegisterForDrag("LeftButton")

  local disc = button:CreateTexture(nil, "ARTWORK")
  disc:SetTexture(ICON)
  disc:SetAllPoints()
  local shine = button:CreateTexture(nil, "HIGHLIGHT")
  shine:SetTexture(ICON)
  shine:SetAllPoints()
  shine:SetBlendMode("ADD")
  shine:SetAlpha(0.35)

  button:SetScript("OnClick", function(_, which)
    if which == "RightButton" then ns.Atlas.Toggle() else ns.Options.Toggle() end
  end)
  button:SetScript("OnMouseDown", function() disc:SetPoint("TOPLEFT", 1, -1); disc:SetPoint("BOTTOMRIGHT", 1, -1) end)
  button:SetScript("OnMouseUp", function() disc:ClearAllPoints(); disc:SetAllPoints() end)
  button:SetScript("OnDragStart", function(self)
    if GameTooltip then GameTooltip:Hide() end
    self:SetScript("OnUpdate", onDragUpdate)
  end)
  button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
    disc:ClearAllPoints()
    disc:SetAllPoints()
  end)
  button:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(ns.NAME, 0.95, 0.78, 0.40)
    local id, map = ns.CurrentInstance()
    if id and map then
      local state = ns.Locator.IsRunning() and ns.Locator.Status() or T("locator_off")
      GameTooltip:AddLine(ns.MapName(map) .. " · " .. state, 1, 1, 1)
    end
    GameTooltip:AddLine(T("mm_left"), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(T("mm_right"), 0.8, 0.8, 0.8)
    GameTooltip:AddLine(T("mm_drag"), 0.8, 0.8, 0.8)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

function B.Refresh()
  if not Minimap then return end
  if not button then build() end
  if settings().hide then button:Hide() else button:Show(); place() end
end

B.Init = B.Refresh
