-- Rares: a silver star on zone maps wherever a rare can spawn (hover for its name and level),
-- and an alert (sound, big text, chat line) when a rare is actually near you.
--   /rares          list the rares in the zone you're in
--   /rares map      turn the map stars on or off
--   /rares alerts   turn the alerts on or off
--   /rares test     play a test alert
--   /rares help     show the commands
--
-- The stars come from data built into the addon: where a rare CAN spawn, not where it is now.
-- The alerts come from the game itself: they only fire for a rare the game shows you
-- (its nameplate appears, or you target it or put your mouse over it).

local _, ns = ...

local TEMPLATE = "RaresMapPinTemplate"
local PIN_SIZE = 14
local NAMEPLATE_RANGE = "41" -- the most Classic-style clients allow; the client keeps it in its own limits

local GetCVar = (C_CVar and C_CVar.GetCVar) or GetCVar
local SetCVar = (C_CVar and C_CVar.SetCVar) or SetCVar

local db
local alerted = {} -- GUIDs already alerted this session: each rare spawn alerts once

local function Print(text)
   print("|cff33ff99Rares|r: " .. text)
end

local function Highlight(text)
   return "|cffffd100" .. text .. "|r"
end

local function StateText(on)
   return on and "|cff00ff00on|r" or "|cffff0000off|r"
end

local function IsSecret(value)
   return issecretvalue ~= nil and issecretvalue(value)
end

------------------------------------------------------------------------------------------
-- Rare data
------------------------------------------------------------------------------------------

local function LevelText(rare)
   local low, high = rare[2], rare[3]
   local level = (low == high or high == 0) and tostring(low) or (low .. "-" .. high)
   return "level " .. level .. (rare[4] and ", elite" or "")
end

local function Unpack(packed)
   local points = {}
   for i = 1, #packed, 8 do
      points[#points + 1] = tonumber(packed:sub(i, i + 3)) / 10000
      points[#points + 1] = tonumber(packed:sub(i + 4, i + 7)) / 10000
   end
   return points
end

-- The zone map the player is on (a cave or building inside a zone counts as the zone).
local function PlayerZoneMap()
   local mapID = C_Map.GetBestMapForUnit("player")
   local zoneType = (Enum.UIMapType and Enum.UIMapType.Zone) or 3
   while mapID do
      local info = C_Map.GetMapInfo(mapID)
      if not info or info.mapType <= zoneType or not info.parentMapID or info.parentMapID == 0 then
         break
      end
      mapID = info.parentMapID
   end
   return mapID
end

local function MapName(mapID)
   local info = mapID and C_Map.GetMapInfo(mapID)
   return info and info.name or "this zone"
end

-- The rares with spots on a map, sorted by level then name: { { id, rare, packed }, ... }
local function RaresOnMap(mapID)
   local list = {}
   for npcID, packed in pairs(mapID and ns.spots[mapID] or {}) do
      local rare = ns.rares[npcID]
      if rare then
         list[#list + 1] = { id = npcID, rare = rare, packed = packed }
      end
   end
   table.sort(list, function(a, b)
      if a.rare[2] ~= b.rare[2] then
         return a.rare[2] < b.rare[2]
      end
      return a.rare[1] < b.rare[1]
   end)
   return list
end

------------------------------------------------------------------------------------------
-- The world map. Spots exist only for zone maps, so continent and world maps stay clean.
------------------------------------------------------------------------------------------

RaresMapPinMixin = CreateFromMixins(MapCanvasPinMixin)

function RaresMapPinMixin:OnLoad()
   self:UseFrameLevelType("PIN_FRAME_LEVEL_AREA_POI")
   self:SetSize(PIN_SIZE, PIN_SIZE)
   local star = self:CreateTexture(nil, "ARTWORK")
   star:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1") -- the raid star, made silver
   star:SetDesaturated(true)
   star:SetVertexColor(0.9, 0.92, 1.0)
   star:SetAllPoints()
end

function RaresMapPinMixin:OnAcquired(x, y, rare)
   self:SetPosition(x, y)
   self.rare = rare
end

function RaresMapPinMixin:OnMouseEnter()
   GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
   GameTooltip:SetText(self.rare[1], 0.9, 0.92, 1.0)
   GameTooltip:AddLine("Rare, " .. LevelText(self.rare), 1, 1, 1)
   GameTooltip:AddLine("Can spawn here; it may not be up right now.", 0.6, 0.6, 0.6)
   GameTooltip:Show()
end

function RaresMapPinMixin:OnMouseLeave()
   GameTooltip:Hide()
end

local provider = CreateFromMixins(MapCanvasDataProviderMixin)

function provider:RemoveAllData()
   self:GetMap():RemoveAllPinsByTemplate(TEMPLATE)
end

function provider:RefreshAllData()
   self:RemoveAllData()
   if not db or not db.map then
      return
   end
   local map = self:GetMap()
   for _, entry in ipairs(RaresOnMap(map:GetMapID())) do
      local points = Unpack(entry.packed)
      for i = 1, #points, 2 do
         map:AcquirePin(TEMPLATE, points[i], points[i + 1], entry.rare)
      end
   end
end

local function RefreshMap()
   if provider:GetMap() then
      provider:RefreshAllData()
   end
end

if WorldMapFrame then
   WorldMapFrame:AddDataProvider(provider)
else
   EventUtil.ContinueOnAddOnLoaded("Blizzard_WorldMap", function()
      WorldMapFrame:AddDataProvider(provider)
   end)
end

------------------------------------------------------------------------------------------
-- Alerts
------------------------------------------------------------------------------------------

local function Alert(name, level, elite)
   local text = "Rare: " .. name .. " (level " .. level .. (elite and ", elite" or "") .. ")"
   PlaySound(SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master")
   if RaidNotice_AddMessage and RaidWarningFrame then
      RaidNotice_AddMessage(RaidWarningFrame, text, ChatTypeInfo["RAID_WARNING"])
   else
      UIErrorsFrame:AddMessage(text, 1, 0.82, 0)
   end
   Print("|cffff8000" .. text .. "|r nearby!")
end

local RARE_CLASSES = { rare = true, rareelite = true }

local function CheckUnit(unit)
   if not db.alerts or not UnitExists(unit) or UnitIsPlayer(unit) or UnitIsDead(unit) then
      return
   end
   local classification = UnitClassification(unit)
   if IsSecret(classification) or not RARE_CLASSES[classification] or not UnitCanAttack("player", unit) then
      return
   end
   local guid = UnitGUID(unit)
   if not guid or IsSecret(guid) or alerted[guid] then
      return
   end
   alerted[guid] = true
   local level = UnitLevel(unit)
   Alert(UnitName(unit), (level and level > 0) and level or "??", classification == "rareelite")
end

-- Nameplates reach further when the range is raised. The original is kept and put back when
-- alerts are turned off.
local function RaiseNameplateRange()
   if db.savedRange == nil then
      db.savedRange = GetCVar("nameplateMaxDistance")
   end
   if db.savedRange ~= nil then
      SetCVar("nameplateMaxDistance", NAMEPLATE_RANGE)
   end
end

local function RestoreNameplateRange()
   if db.savedRange ~= nil then
      SetCVar("nameplateMaxDistance", db.savedRange)
      db.savedRange = nil
   end
end

local function NameplatesOff()
   return GetCVar("nameplateShowEnemies") == "0"
end

------------------------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------------------------

local frame = CreateFrame("Frame")
local events = {}

function events.ADDON_LOADED(name)
   if name ~= "Rares" then
      return
   end
   RaresDB = RaresDB or {}
   db = RaresDB
   if db.map == nil then db.map = true end
   if db.alerts == nil then db.alerts = true end
   frame:UnregisterEvent("ADDON_LOADED")
end

function events.PLAYER_LOGIN()
   if db.alerts then
      RaiseNameplateRange()
      if NameplatesOff() then
         Print("enemy nameplates are off, so I can only spot rares you target or mouse over."
            .. " Press V to turn them on.")
      end
   end
   RefreshMap()
end

function events.NAME_PLATE_UNIT_ADDED(unit)
   CheckUnit(unit)
end

function events.PLAYER_TARGET_CHANGED()
   CheckUnit("target")
end

function events.UPDATE_MOUSEOVER_UNIT()
   CheckUnit("mouseover")
end

frame:SetScript("OnEvent", function(_, event, ...)
   events[event](...)
end)
for event in pairs(events) do
   frame:RegisterEvent(event)
end

------------------------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------------------------

local function ListRares()
   local mapID = PlayerZoneMap()
   local list = RaresOnMap(mapID)
   if #list == 0 then
      Print("no rares known in " .. MapName(mapID) .. ".")
      return
   end
   local names = {}
   for _, entry in ipairs(list) do
      names[#names + 1] = Highlight(entry.rare[1]) .. " (" .. LevelText(entry.rare) .. ")"
   end
   Print(#list .. " rares in " .. MapName(mapID) .. ": " .. table.concat(names, ", ") .. ".")
   if not db.map then
      print("  Map stars are off; /rares map turns them on.")
   end
end

local function HelpLine(command, text)
   print("  |cffffd100" .. command .. "|r  " .. text)
end

local function ShowHelp()
   Print("silver stars on zone maps where rares can spawn (hover one for its name and level), and an"
      .. " alert when a rare is near you. Stars " .. StateText(db.map) .. ", alerts " .. StateText(db.alerts) .. ".")
   HelpLine("/rares", "list the rares in the zone you're in")
   HelpLine("/rares map", "turn the map stars on or off")
   HelpLine("/rares alerts", "turn the alerts on or off")
   HelpLine("/rares test", "play a test alert")
   HelpLine("/rares help", "show this help")
   print("  Stars show where a rare can spawn, not whether it's up. Alerts only fire for a rare the game"
      .. " shows you: its nameplate appears (V turns enemy nameplates on), or you target or mouse over it.")
end

SLASH_RARES1 = "/rares"
SlashCmdList["RARES"] = function(msg)
   local command = (msg or ""):lower():match("^%s*(%S*)")
   if command == "" then
      ListRares()
   elseif command == "map" then
      db.map = not db.map
      RefreshMap()
      Print("map stars " .. StateText(db.map) .. ".")
   elseif command == "alerts" or command == "alert" then
      db.alerts = not db.alerts
      if db.alerts then
         RaiseNameplateRange()
      else
         RestoreNameplateRange()
      end
      Print("alerts " .. StateText(db.alerts) .. ".")
      if db.alerts and NameplatesOff() then
         print("  Enemy nameplates are off: press V so I can spot rares around you.")
      end
   elseif command == "test" then
      Alert("Mother Fang", 10, false)
   else
      ShowHelp()
   end
end
