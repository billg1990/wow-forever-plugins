-- Gathering: shows on the world map where an ore or herb can spawn in the zone you're in.
--   /gt                    what you can look for
--   /gt mining             the ores, and how many spots each has in this zone
--   /gt mining silver      show the silver spots on this zone's map
--   /gt clear              remove the spots
-- Only one kind is shown at a time, and the spots go away when you leave the zone.
-- /gathering works the same as /gt.

local _, ns = ...

local TEMPLATE = "GatheringMapPinTemplate"
local PIN_SIZE = 10
local COLORS = {
   mining = { 1.0, 0.72, 0.15 },
   herbalism = { 0.35, 1.0, 0.35 },
}

local GetSpellName = (C_Spell and C_Spell.GetSpellName) or function(id) return (GetSpellInfo(id)) end
local isEnglishClient = GetLocale() == "enUS" or GetLocale() == "enGB"

local shown -- what's on the map: { mapID, category, kind, points = { x1, y1, x2, y2, ... } }

local function Print(text)
   print("|cff33ff99Gathering|r: " .. text)
end

local function Highlight(text)
   return "|cffffd100" .. text .. "|r"
end

------------------------------------------------------------------------------------------
-- Names: English, or the player's language (from the item each node gives)
------------------------------------------------------------------------------------------

local function LocalName(kind)
   local name = C_Item.GetItemNameByID(kind.item)
   if not name and C_Item.RequestLoadItemDataByID then
      C_Item.RequestLoadItemDataByID(kind.item) -- ready next time
   end
   return name
end

local function KindLabel(kind)
   local localName = not isEnglishClient and LocalName(kind)
   if localName and localName ~= kind.english then
      return kind.english .. " (" .. localName .. ")"
   end
   return kind.english
end

local function CategoryLabel(category)
   local localName = not isEnglishClient and GetSpellName(category.spell)
   if localName and localName ~= category.english then
      return category.english .. " (" .. localName .. ")"
   end
   return category.english
end

-- Lower case, single spaces, no spaces at the ends.
local function Normalize(text)
   return (text:lower():gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

local function CategoryNames(category)
   local names = { category.key, category.english }
   if category.key == "mining" then
      names[#names + 1] = "mine"
      names[#names + 1] = "ore"
   else
      names[#names + 1] = "herbs"
      names[#names + 1] = "herb"
   end
   names[#names + 1] = GetSpellName(category.spell)
   return names
end

local function KindNames(kind)
   return { kind.english, LocalName(kind) }
end

-- Finds what the player typed among the choices: an exact name first, then the start of a
-- name. Returns the match, or nil and the list of choices that start with it.
local function Find(choices, getNames, typed)
   typed = Normalize(typed)
   local starts = {}
   for _, choice in ipairs(choices) do
      for _, name in pairs(getNames(choice)) do
         name = Normalize(name)
         if name == typed then
            return choice
         end
         if name:sub(1, #typed) == typed and starts[#starts] ~= choice then
            starts[#starts + 1] = choice
         end
      end
   end
   if #starts == 1 then
      return starts[1]
   end
   return nil, starts
end

------------------------------------------------------------------------------------------
-- Where the player is
------------------------------------------------------------------------------------------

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

local function SpotCount(kind, mapID)
   local packed = kind.maps[mapID]
   return packed and #packed / 8 or 0
end

local function Unpack(packed)
   local points = {}
   for i = 1, #packed, 8 do
      points[#points + 1] = tonumber(packed:sub(i, i + 3)) / 10000
      points[#points + 1] = tonumber(packed:sub(i + 4, i + 7)) / 10000
   end
   return points
end

------------------------------------------------------------------------------------------
-- The world map
------------------------------------------------------------------------------------------

GatheringMapPinMixin = CreateFromMixins(MapCanvasPinMixin)

function GatheringMapPinMixin:OnLoad()
   self:UseFrameLevelType("PIN_FRAME_LEVEL_AREA_POI")
   self:SetSize(PIN_SIZE, PIN_SIZE)
   self:EnableMouse(false) -- clicks go through to the map
   local border = self:CreateTexture(nil, "BACKGROUND")
   border:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
   border:SetVertexColor(0, 0, 0, 0.9)
   border:SetAllPoints()
   self.Dot = self:CreateTexture(nil, "ARTWORK")
   self.Dot:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
   self.Dot:SetPoint("TOPLEFT", 2, -2)
   self.Dot:SetPoint("BOTTOMRIGHT", -2, 2)
end

function GatheringMapPinMixin:OnAcquired(x, y, color)
   self:SetPosition(x, y)
   self.Dot:SetVertexColor(color[1], color[2], color[3])
end

local provider = CreateFromMixins(MapCanvasDataProviderMixin)

function provider:RemoveAllData()
   self:GetMap():RemoveAllPinsByTemplate(TEMPLATE)
end

function provider:RefreshAllData()
   self:RemoveAllData()
   local map = self:GetMap()
   if not shown or map:GetMapID() ~= shown.mapID then
      return
   end
   local color = COLORS[shown.category.key]
   for i = 1, #shown.points, 2 do
      map:AcquirePin(TEMPLATE, shown.points[i], shown.points[i + 1], color)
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
-- Showing and clearing
------------------------------------------------------------------------------------------

local function Clear()
   shown = nil
   RefreshMap()
end

local function Show(category, kind)
   Clear() -- a new command replaces whatever was shown
   local mapID = PlayerZoneMap()
   local zone = MapName(mapID)
   local count = mapID and SpotCount(kind, mapID) or 0
   if count == 0 then
      Print("no " .. Highlight(KindLabel(kind)) .. " spots in " .. zone .. ".")
      return
   end
   shown = { mapID = mapID, category = category, kind = kind, points = Unpack(kind.maps[mapID]) }
   RefreshMap()
   Print("showing " .. count .. " " .. Highlight(KindLabel(kind)) .. " spots on the " .. zone
      .. " map. They go away when you leave the zone or type /gt clear.")
end

-- Leaving the zone takes the spots away.
local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function()
   if not shown then
      return
   end
   local mapID = PlayerZoneMap()
   if mapID and mapID ~= shown.mapID then
      Print(KindLabel(shown.kind) .. " spots cleared: you left " .. MapName(shown.mapID) .. ".")
      Clear()
   end
end)
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")

------------------------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------------------------

local function ListCategories()
   local names = {}
   for _, category in ipairs(ns.categories) do
      names[#names + 1] = Highlight(CategoryLabel(category))
   end
   Print("you can look for: " .. table.concat(names, ", ") .. ".")
   if shown then
      print("  Showing now: " .. KindLabel(shown.kind) .. " in " .. MapName(shown.mapID) .. ".")
   end
   print("  Type /gt mining to list the ores in this zone, or /gt help for all commands.")
end

local function HelpLine(command, text)
   print("  |cffffd100" .. command .. "|r  " .. text)
end

local function ShowHelp()
   Print("shows on the world map where an ore or herb can spawn in the zone you're in, so you can"
      .. " plan a route. One kind at a time; the spots go away when you leave the zone.")
   HelpLine("/gt", "list what you can look for")
   HelpLine("/gt mining", "list the ores in this zone, with how many spots each has (or /gt herbs)")
   HelpLine("/gt mining silver", "show the silver spots on this zone's map (or just /gt silver)")
   HelpLine("/gt herbs peacebloom", "the same for herbs")
   HelpLine("/gt clear", "remove the spots")
   HelpLine("/gt help", "show this help")
   print("  Names work in English or your game's language, and the start of a name is enough (/gt thor)."
      .. " /gathering works the same as /gt.")
   if shown then
      print("  Showing now: " .. KindLabel(shown.kind) .. " in " .. MapName(shown.mapID) .. ".")
   end
end

local function ListKinds(category)
   local mapID = PlayerZoneMap()
   local here, elsewhere = {}, {}
   for _, kind in ipairs(category.kinds) do
      local count = mapID and SpotCount(kind, mapID) or 0
      if count > 0 then
         here[#here + 1] = Highlight(KindLabel(kind)) .. " " .. count
      else
         elsewhere[#elsewhere + 1] = KindLabel(kind)
      end
   end
   Print(CategoryLabel(category) .. " in " .. MapName(mapID) .. " (spots):")
   print("  " .. (#here > 0 and table.concat(here, ", ") or "none"))
   if #elsewhere > 0 then
      print("  Not in this zone: " .. table.concat(elsewhere, ", "))
   end
   print("  Show one with /gt " .. category.key .. " <name>")
end

local function ChoiceList(choices, label)
   local names = {}
   for _, choice in ipairs(choices) do
      names[#names + 1] = label(choice)
   end
   return table.concat(names, ", ")
end

local function ShowByName(category, typed)
   local kind, matches = Find(category.kinds, KindNames, typed)
   if kind then
      Show(category, kind)
   elseif #matches > 1 then
      Print("which one? " .. ChoiceList(matches, KindLabel))
   else
      Print("no " .. CategoryLabel(category) .. " called \"" .. typed .. "\". Type /gt "
         .. category.key .. " to see the list.")
   end
end

-- "/gt silver" without the category: look through every category.
local function ShowByNameAnywhere(typed)
   local all = {}
   for _, category in ipairs(ns.categories) do
      for _, kind in ipairs(category.kinds) do
         all[#all + 1] = { category = category, kind = kind }
      end
   end
   local found, matches = Find(all, function(entry) return KindNames(entry.kind) end, typed)
   if found then
      Show(found.category, found.kind)
   elseif #matches > 1 then
      Print("which one? " .. ChoiceList(matches, function(entry) return KindLabel(entry.kind) end))
   else
      Print("\"" .. typed .. "\" isn't something I know. Type /gt to see what you can look for.")
   end
end

local function OnCommand(msg)
   local text = Normalize(msg or "")
   if text == "" then
      ListCategories()
      return
   end
   if text == "help" then
      ShowHelp()
      return
   end
   if text == "clear" then
      if shown then
         Print(KindLabel(shown.kind) .. " spots cleared.")
      else
         Print("nothing is shown on the map.")
      end
      Clear()
      return
   end
   -- The category may be more than one word in some languages, so try each split point.
   local words = {}
   for word in text:gmatch("%S+") do
      words[#words + 1] = word
   end
   for split = #words, 1, -1 do
      local first = table.concat(words, " ", 1, split)
      for _, category in ipairs(ns.categories) do
         for _, name in pairs(CategoryNames(category)) do
            if Normalize(name) == first then
               local rest = table.concat(words, " ", split + 1)
               if rest == "" then
                  ListKinds(category)
               else
                  ShowByName(category, rest)
               end
               return
            end
         end
      end
   end
   ShowByNameAnywhere(text)
end

SLASH_GATHERING1 = "/gathering"
SLASH_GATHERING2 = "/gt"
SlashCmdList["GATHERING"] = OnCommand

-- Ask the game for the item names now, so they're ready in your language when you type.
for _, category in ipairs(ns.categories) do
   for _, kind in ipairs(category.kinds) do
      LocalName(kind)
   end
end
