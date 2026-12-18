-- Easy Fishing: one key to fish. Press it to cast Fishing, press it again to reel in.
-- While Easy Fishing is on, the key (F by default) is taken over on top of your normal
-- binding. Turning it off gives the key back. Your saved key bindings are never changed.
-- /easyfishing or /ef turns it on and off; /ef help lists the commands.

local DEFAULT_KEY = "F"
local DEFAULT_SOUND = 1.0 -- sound effects volume while fishing; 1.0 is the game's maximum (100%)

local MAINHAND = INVSLOT_MAINHAND or 16
local OFFHAND = INVSLOT_OFFHAND or 17
local WEAPON_CLASS = (Enum.ItemClass and Enum.ItemClass.Weapon) or 2
local FISHING_POLE = (Enum.ItemWeaponSubclass and Enum.ItemWeaponSubclass.Fishingpole) or 20

local GetSpellName = (C_Spell and C_Spell.GetSpellName) or function(id) return (GetSpellInfo(id)) end
local GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
local EquipItemByName = (C_Item and C_Item.EquipItemByName) or EquipItemByName
local GetCVar = (C_CVar and C_CVar.GetCVar) or GetCVar
local SetCVar = (C_CVar and C_CVar.SetCVar) or SetCVar

-- Cast by name so the game picks the right rank; the name is in your game's language.
local FISHING = GetSpellName(7620) or "Fishing"

local db, charDB      -- saved settings: account-wide and per character
local fishing = false -- true while the line is in the water
local weaponsWaitingForCombatEnd = false

local function Print(text)
   print("|cff33ff99Easy Fishing|r: " .. text)
end

local function KeyName()
   return "|cffffd100" .. db.key .. "|r"
end

local function Percent(volume)
   return math.floor(volume * 100 + 0.5) .. "%"
end

------------------------------------------------------------------------------------------
-- The key
------------------------------------------------------------------------------------------

local frame = CreateFrame("Frame")

local castButton = CreateFrame("Button", "EasyFishingCastButton", nil, "SecureActionButtonTemplate")
castButton:RegisterForClicks("AnyUp", "AnyDown") -- the template casts on whichever one your settings use
castButton:SetAttribute("type", "spell")
castButton:SetAttribute("spell", FISHING)

-- mode: "cast" (key casts Fishing), "reel" (key is the Interact key) or nil (key is yours again).
-- Override bindings sit on top of your normal ones; clearing them brings your own binding back.
-- WoW doesn't allow binding changes in combat, so this returns false then.
local function SetKeyMode(mode)
   if InCombatLockdown() then
      return false
   end
   ClearOverrideBindings(frame)
   if mode == "cast" then
      SetOverrideBindingClick(frame, true, db.key, castButton:GetName(), "LeftButton")
   elseif mode == "reel" then
      SetOverrideBinding(frame, true, db.key, "INTERACTTARGET")
   end
   return true
end

local function CurrentMode()
   return fishing and "reel" or "cast"
end

------------------------------------------------------------------------------------------
-- Game settings changed while fishing (sound, interact key); the originals are saved so
-- they come back on turning off, or on your next login if the game closed while fishing.
------------------------------------------------------------------------------------------

local function SetTempCVar(name, value)
   db.saved = db.saved or {}
   if db.saved[name] == nil then
      local original = GetCVar(name)
      if original == nil then
         return -- this client doesn't have the setting
      end
      db.saved[name] = original
   end
   SetCVar(name, value)
end

local function RestoreCVars()
   if not db.saved then
      return
   end
   for name, value in pairs(db.saved) do
      SetCVar(name, value)
   end
   db.saved = nil
end

------------------------------------------------------------------------------------------
-- Fishing pole
------------------------------------------------------------------------------------------

local function IsFishingPole(item)
   if not item then
      return false
   end
   local _, _, _, _, _, classID, subclassID = GetItemInfoInstant(item)
   return classID == WEAPON_CLASS and subclassID == FISHING_POLE
end

local function FindPoleInBags()
   for bag = 0, NUM_BAG_SLOTS or 4 do
      for slot = 1, C_Container.GetContainerNumSlots(bag) do
         local link = C_Container.GetContainerItemLink(bag, slot)
         if IsFishingPole(link) then
            return link
         end
      end
   end
end

local function EquipPole()
   if IsFishingPole(GetInventoryItemLink("player", MAINHAND)) then
      return
   end
   local pole = FindPoleInBags()
   if not pole then
      Print("no fishing pole in your bags.")
      return
   end
   if InCombatLockdown() then
      Print("can't swap weapons in combat. Equip your pole yourself.")
      return
   end
   -- Remember what to put back, unless we're still holding on to weapons from last time.
   if not charDB.weapons then
      charDB.weapons = {
         main = GetInventoryItemLink("player", MAINHAND),
         off = GetInventoryItemLink("player", OFFHAND),
      }
   end
   EquipItemByName(pole)
end

local function RestoreWeapons()
   local weapons = charDB.weapons
   if not weapons then
      return
   end
   if InCombatLockdown() then
      weaponsWaitingForCombatEnd = true
      return
   end
   charDB.weapons = nil
   if weapons.main then
      EquipItemByName(weapons.main, MAINHAND)
   end
   if weapons.off then
      -- Give the main hand a moment to swap first, so the off hand has a free slot.
      C_Timer.After(0.5, function()
         if not InCombatLockdown() then
            EquipItemByName(weapons.off, OFFHAND)
         end
      end)
   end
end

------------------------------------------------------------------------------------------
-- On and off
------------------------------------------------------------------------------------------

local function ApplyFishingSettings()
   SetTempCVar("SoftTargetInteract", "3") -- lets the Interact key reach the bobber
   SetTempCVar("SoftTargetInteractRange", "30") -- a long cast lands farther away than the usual reach
   SetTempCVar("Sound_EnableSFX", "1")
   SetTempCVar("Sound_SFXVolume", tostring(db.sound))
end

local function TurnOn()
   charDB.on = true
   fishing = false
   ApplyFishingSettings()
   EquipPole()
   if SetKeyMode("cast") then
      Print("|cff00ff00on|r. Press " .. KeyName() .. " to cast, and again to reel in.")
   else
      Print("|cff00ff00on|r. " .. KeyName() .. " switches to fishing when combat ends.")
   end
end

local function TurnOff()
   charDB.on = false
   fishing = false
   SetKeyMode(nil) -- in combat the key was already given back when combat started
   RestoreCVars()
   RestoreWeapons()
   Print("|cffff0000off|r. " .. KeyName() .. " is back to normal.")
end

------------------------------------------------------------------------------------------
-- Events
------------------------------------------------------------------------------------------

local function IsFishingSpell(spellID)
   return spellID and GetSpellName(spellID) == FISHING
end

local events = {}

function events.ADDON_LOADED(name)
   if name ~= "EasyFishing" then
      return
   end
   EasyFishingDB = EasyFishingDB or {}
   EasyFishingCharDB = EasyFishingCharDB or {}
   db, charDB = EasyFishingDB, EasyFishingCharDB
   db.key = db.key or DEFAULT_KEY
   db.sound = db.sound or DEFAULT_SOUND
   frame:UnregisterEvent("ADDON_LOADED")
end

function events.PLAYER_ENTERING_WORLD(isInitialLogin, isReloadingUi)
   if not (isInitialLogin or isReloadingUi) then
      return -- just changing zones
   end
   if isReloadingUi and charDB.on then
      -- /reload while fishing: carry on. The key binding is lost on reload, so put it back.
      ApplyFishingSettings()
      SetKeyMode("cast")
      return
   end
   -- Fresh login: undo anything left from last time (logged out or the game closed while on).
   charDB.on = false
   RestoreCVars()
   if charDB.weapons then
      C_Timer.After(3, RestoreWeapons)
   end
end

-- Combat is starting. This is the last moment binding changes are allowed, so give the key
-- back now: you'll want your normal spell on it, not Fishing.
function events.PLAYER_REGEN_DISABLED()
   if charDB.on and SetKeyMode(nil) then
      Print("combat! " .. KeyName() .. " is back to normal until combat ends.")
   end
end

function events.PLAYER_REGEN_ENABLED()
   if charDB.on then
      SetKeyMode(CurrentMode())
   end
   if weaponsWaitingForCombatEnd then
      weaponsWaitingForCombatEnd = false
      RestoreWeapons()
   end
end

-- The line is in the water: the next press reels in.
function events.UNIT_SPELLCAST_CHANNEL_START(_, _, spellID)
   if charDB.on and IsFishingSpell(spellID) then
      fishing = true
      SetKeyMode("reel")
   end
end

-- Caught something, gave up, or moved: the next press casts again. The short wait stops the
-- key press that reeled in from also casting a new line when you let go of the key.
function events.UNIT_SPELLCAST_CHANNEL_STOP(_, _, spellID)
   if not fishing or not IsFishingSpell(spellID) then
      return
   end
   fishing = false
   C_Timer.After(0.3, function()
      if charDB.on and not fishing then
         SetKeyMode("cast")
      end
   end)
end

frame:SetScript("OnEvent", function(_, event, ...)
   events[event](...)
end)
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")

------------------------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------------------------

local function HelpLine(command, text)
   print("  |cffffd100" .. command .. "|r  " .. text)
end

local function ShowHelp()
   Print("one key to fish: press it to cast, press it again to reel in. Your key goes back to normal"
      .. " when you turn it off or combat starts. Now " .. (charDB.on and "|cff00ff00on|r" or "|cffff0000off|r") .. ".")
   HelpLine("/ef", "turn Easy Fishing on or off (or /ef on, /ef off)")
   HelpLine("/ef key F", "choose the fishing key (now " .. KeyName() .. ")")
   HelpLine("/ef sound 80", "sound effects volume while fishing, 0 to 100% (now " .. Percent(db.sound) .. ")")
   HelpLine("/ef help", "show this help")
   print("  /easyfishing works the same as /ef.")
end

local function SetKeyCommand(arg)
   if arg == "" then
      Print("fishing key is " .. KeyName() .. ". Change it with /ef key <key>, e.g. /ef key G")
      return
   end
   if charDB.on and InCombatLockdown() then
      Print("can't change the key during combat.")
      return
   end
   db.key = arg:upper()
   if charDB.on then
      SetKeyMode(CurrentMode()) -- clears the old key, sets the new one
   end
   Print("fishing key is now " .. KeyName() .. ".")
end

local function SetSoundCommand(arg)
   if arg == "" then
      Print("sound effects go to " .. Percent(db.sound) .. " while fishing. Change it with /ef sound <0-100>")
      return
   end
   local volume = tonumber((arg:gsub("%%", "")))
   if not volume or volume < 0 then
      Print("usage: /ef sound 80 (a percentage from 0 to 100)")
      return
   end
   if volume > 1 then
      volume = volume / 100 -- given as a percentage
   end
   if volume > 1 then
      volume = 1
      Print("100% is the game's maximum.")
   end
   db.sound = volume
   if charDB.on then
      SetTempCVar("Sound_SFXVolume", tostring(volume))
   end
   Print("sound effects go to " .. Percent(volume) .. " while fishing.")
end

SLASH_EASYFISHING1 = "/easyfishing"
SLASH_EASYFISHING2 = "/ef"
SlashCmdList["EASYFISHING"] = function(msg)
   local command, arg = msg:match("^%s*(%S*)%s*(.-)%s*$")
   command = command:lower()
   if command == "" then
      if charDB.on then TurnOff() else TurnOn() end
   elseif command == "on" then
      TurnOn()
   elseif command == "off" then
      TurnOff()
   elseif command == "key" then
      SetKeyCommand(arg)
   elseif command == "sound" then
      SetSoundCommand(arg)
   else
      ShowHelp()
   end
end
