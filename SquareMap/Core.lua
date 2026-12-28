-- SquareMap: a square minimap with a thin dark border instead of the round frame.
-- The game's header bar (tracking, zone name, clock, calendar) stays, sitting just above the
-- square; the mail icon ends up in the map's corner. Zoom with the mouse wheel.
-- /squaremap turns it on or off.
--
-- Written against the Forever client's own minimap code (Blizzard_Minimap, "Camelot" files):
-- MinimapCluster.UpdateMinimapConfig sets the round mask and frame art, and
-- MinimapCluster.SetHeaderUnderneath places the header, so both are re-done after the game runs them.

local SQUARE_MASK = "Interface\\Buttons\\WHITE8X8"
local ROUND_MASK = "ui-hud-minimap-frame-generic-mask" -- what the game uses
local BORDER = 2      -- thickness of the dark line
local HEADER_GAP = 5  -- space between the map and the header bar
local COORDS_ROOM = 14 -- extra space when the header is below the map and coordinates are shown

local db
local headerUnder = false -- Edit Mode's "header underneath" setting
local border

local function Print(text)
   print("|cff33ff99SquareMap|r: " .. text)
end

-- Addons that put buttons around the minimap ask this to follow its edge.
if not GetMinimapShape then
   function GetMinimapShape()
      return (db and db.square) and "SQUARE" or "ROUND"
   end
end

------------------------------------------------------------------------------------------
-- The pieces
------------------------------------------------------------------------------------------

local function CreateBorder()
   local frame = CreateFrame("Frame", nil, Minimap)
   frame:SetAllPoints(Minimap)
   local function Line(point1, x1, y1, point2, x2, y2)
      local line = frame:CreateTexture(nil, "OVERLAY")
      line:SetColorTexture(0, 0, 0, 0.9)
      line:SetPoint(point1, frame, point1, x1, y1)
      line:SetPoint(point2, frame, point2, x2, y2)
      return line
   end
   -- Drawn just outside the map's edges, so the border doesn't cover any of the map.
   Line("TOPLEFT", -BORDER, BORDER, "TOPRIGHT", BORDER, BORDER):SetHeight(BORDER)
   Line("BOTTOMLEFT", -BORDER, -BORDER, "BOTTOMRIGHT", BORDER, -BORDER):SetHeight(BORDER)
   Line("TOPLEFT", -BORDER, 0, "BOTTOMLEFT", -BORDER, 0):SetWidth(BORDER)
   Line("TOPRIGHT", BORDER, 0, "BOTTOMRIGHT", BORDER, 0):SetWidth(BORDER)
   return frame
end

-- Invisible but still there: the mouse wheel zooms by clicking these buttons.
local function SetZoomButtonsVisible(visible)
   for _, button in ipairs({ Minimap.ZoomIn, Minimap.ZoomOut }) do
      button:SetAlpha(visible and 1 or 0)
      button:EnableMouse(visible)
   end
end

local function ApplyShape()
   Minimap:SetMaskTexture(SQUARE_MASK)
   MinimapCompassTexture:Hide()
   MinimapCompassTextureUnderlay:Hide()
end

local function RestoreShape()
   Minimap:SetMaskTexture(ROUND_MASK)
   MinimapCompassTexture:Show()
   MinimapCompassTextureUnderlay:SetShown(GetCVarBool("rotateMinimap"))
end

-- The header bar sits right above the square (or right below it, with "header underneath").
-- Tracking, clock, calendar and mail are attached to the header, so they move with it.
local function PlaceHeader()
   local header = MinimapCluster.ZoneTextButton
   header:ClearAllPoints()
   if headerUnder then
      local room = GetCVarBool("minimapShowPlayerCoords") and COORDS_ROOM or 0
      header:SetPoint("TOP", Minimap, "BOTTOM", 0, -(HEADER_GAP + room))
   else
      header:SetPoint("BOTTOM", Minimap, "TOP", 0, HEADER_GAP)
   end
end

local function RestoreHeader()
   local header = MinimapCluster.ZoneTextButton
   if headerUnder then
      header:ClearAllPoints()
      header:SetPoint("BOTTOM", MinimapCluster, "BOTTOM", -1, 8) -- the game's own values
   else
      MinimapCluster:ResetFramePoints(header)
   end
end

-- Some indoor areas draw the map with a second, separate minimap that has its own round mask.
local function SquareHybridMinimap()
   local hybrid = HybridMinimap
   if db.square and hybrid and hybrid.MapCanvas and hybrid.CircleMask then
      hybrid.MapCanvas:SetUseMaskTexture(false)
      hybrid.CircleMask:SetTexture(SQUARE_MASK)
      hybrid.MapCanvas:SetUseMaskTexture(true)
   end
end

------------------------------------------------------------------------------------------
-- On and off
------------------------------------------------------------------------------------------

local function Apply()
   if db.square then
      border = border or CreateBorder()
      border:Show()
      ApplyShape()
      SetZoomButtonsVisible(false)
      PlaceHeader()
      SquareHybridMinimap()
   else
      if border then
         border:Hide()
      end
      RestoreShape()
      SetZoomButtonsVisible(true)
      RestoreHeader()
   end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
   SquareMapDB = SquareMapDB or {}
   db = SquareMapDB
   if db.square == nil then
      db.square = true
   end

   headerUnder = MinimapCluster.ZoneTextButton:GetPoint(1) == "BOTTOM"

   -- The game re-does the round shape and the header position when settings change
   -- (rotate minimap, Edit Mode); put ours back afterwards.
   hooksecurefunc(MinimapCluster, "UpdateMinimapConfig", function()
      if db.square then
         ApplyShape()
      end
   end)
   hooksecurefunc(MinimapCluster, "SetHeaderUnderneath", function(_, underneath)
      headerUnder = underneath and true or false
      if db.square then
         PlaceHeader()
      end
   end)
   hooksecurefunc(MinimapCluster, "SetShowPlayerCoords", function()
      if db.square then
         PlaceHeader()
      end
   end)
   EventUtil.ContinueOnAddOnLoaded("Blizzard_HybridMinimap", SquareHybridMinimap)

   if db.square then
      Apply()
   end
end)

------------------------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------------------------

local function StateText()
   return db.square and "|cff00ff00on|r" or "|cffff0000off|r"
end

local function ShowHelp()
   Print("makes the minimap square with a thin dark border, so you see the corners the round one"
      .. " cuts off. Zoom with the mouse wheel over the map. Now " .. StateText() .. ".")
   print("  |cffffd100/squaremap|r  switch between the square and the normal round minimap")
   print("  |cffffd100/squaremap help|r  show this help")
end

SLASH_SQUAREMAP1 = "/squaremap"
SlashCmdList["SQUAREMAP"] = function(msg)
   if (msg or ""):match("%S") then
      ShowHelp()
      return
   end
   db.square = not db.square
   Apply()
   Print(StateText() .. (db.square and ". The minimap is square." or ". The minimap is round again."))
end
