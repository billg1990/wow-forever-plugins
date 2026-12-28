-- MyAddons: /myaddons lists your addons, one per line, with their main command.
-- Our addons name their command in their .toc file (## X-Command). For other addons, the
-- command is looked up among the game's slash commands by the addon's name.

local GetNumAddOns = (C_AddOns and C_AddOns.GetNumAddOns) or GetNumAddOns
local GetAddOnInfo = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
local IsAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
local GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata

local function StripColors(text)
   return (text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
end

-- Lower case letters and digits only, so "Gather Mate 2" and "GATHERMATE2" compare equal.
local function Squash(text)
   return (text:lower():gsub("[^%w]", ""))
end

-- A slash command whose name contains the addon's name, e.g. /gathermate2 for GatherMate2.
local function FindCommand(addonName)
   local wanted = Squash(addonName)
   if #wanted < 4 then
      return nil -- too short to match safely
   end
   local best
   for key in pairs(SlashCmdList) do
      if type(key) == "string" and Squash(key):find(wanted, 1, true) then
         local command = _G["SLASH_" .. key .. "1"]
         if type(command) == "string" and (not best or #command < #best) then
            best = command
         end
      end
   end
   return best and best:lower()
end

local function ListAddons()
   local loaded, off = {}, {}
   for i = 1, GetNumAddOns() do
      local name, title = GetAddOnInfo(i)
      if name and not name:find("^Blizzard_") then
         local shownName = StripColors(title or name)
         if IsAddOnLoaded(i) then
            local command = GetAddOnMetadata(name, "X-Command") or FindCommand(name)
            loaded[#loaded + 1] = { name = shownName, command = command }
         else
            off[#off + 1] = shownName
         end
      end
   end
   table.sort(loaded, function(a, b) return a.name:lower() < b.name:lower() end)
   table.sort(off, function(a, b) return a:lower() < b:lower() end)

   print("|cff33ff99MyAddons|r: your addons and their commands:")
   for _, addon in ipairs(loaded) do
      print("  " .. addon.name .. "  " .. (addon.command and ("|cffffd100" .. addon.command .. "|r") or "(no command)"))
   end
   if #off > 0 then
      print("  Not loaded: " .. table.concat(off, ", "))
   end
   print("  Most commands show their help with \"help\" after them, e.g. /rares help.")
end

SLASH_MYADDONS1 = "/myaddons"
SlashCmdList["MYADDONS"] = ListAddons
