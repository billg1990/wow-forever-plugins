-- EnglishLinks: shift-clicking an item or quest into chat inserts its English name,
-- whatever language the game client is set to.
-- Hold Alt as well (Shift+Alt+click) to keep the link in your own language.
-- /englinks toggles it on or off.

local _, ns = ...

local locale = GetLocale()
ns.isEnglishClient = (locale == "enUS" or locale == "enGB")

local function IsSecret(value)
   return issecretvalue ~= nil and issecretvalue(value)
end

local function IsEnabled()
   return not (EnglishLinksDB and EnglishLinksDB.disabled)
end

local function EnglishName(kind, id, shownName)
   if kind == "item" then
      local english = ns.items and ns.items[id]
      if not english then
         return nil
      end
      -- Only swap a plain item name. If the link shows something else (e.g. a name with a
      -- suffix like "of the Bear"), leave it alone rather than send a wrong name.
      local localName = C_Item.GetItemNameByID(id)
      if localName and localName ~= shownName then
         return nil
      end
      return english
   elseif kind == "quest" then
      return ns.quests and ns.quests[id]
   end
end

-- Matches |Hitem:19019:...|h[Name]|h and |Hquest:2:12|h[Name]|h
local LINK_PATTERN = "|H(%a+):(%d+)([^|]*)|h%[(.-)%]|h"

local function TranslateLinks(text)
   return (text:gsub(LINK_PATTERN, function(kind, id, rest, name)
      local english = EnglishName(kind, tonumber(id), name)
      if english and english ~= name then
         return "|H" .. kind .. ":" .. id .. rest .. "|h[" .. english .. "]|h"
      end
   end))
end

local function ReplacePlain(text, old, new)
   local parts, pos = {}, 1
   while true do
      local s, e = text:find(old, pos, true)
      if not s then break end
      parts[#parts + 1] = text:sub(pos, s - 1)
      parts[#parts + 1] = new
      pos = e + 1
   end
   parts[#parts + 1] = text:sub(pos)
   return table.concat(parts)
end

local function SwapInEditBox(editBox, nativeText, englishText)
   local text = editBox:GetText()
   local cursor = editBox:GetCursorPosition()
   if type(text) ~= "string" or IsSecret(text) or IsSecret(cursor) then
      return
   end
   local newText = ReplacePlain(text, nativeText, englishText)
   if newText == text then
      return
   end

   -- The link was inserted just before the cursor, so the text after the cursor doesn't change.
   -- Keep the cursor the same distance from the end, measured with the edit box's own positions.
   editBox:SetCursorPosition(#text)
   local distanceFromEnd = editBox:GetCursorPosition() - cursor

   editBox:SetText(newText)
   if editBox:GetText() ~= newText then
      -- The English text didn't fit (chat length limit), so keep the original.
      editBox:SetText(text)
   end
   local finalText = editBox:GetText()
   editBox:SetCursorPosition(#finalText)
   editBox:SetCursorPosition(math.max(0, editBox:GetCursorPosition() - distanceFromEnd))
end

local function TargetEditBox()
   local communities = CommunitiesFrame and CommunitiesFrame.ChatEditBox
   if communities and communities:HasFocus() then
      return communities
   end
   return ChatFrameUtil.GetActiveWindow()
end

local function OnLinkInserted(text)
   if ns.isEnglishClient or not IsEnabled() or IsAltKeyDown() then
      return
   end
   if type(text) ~= "string" or IsSecret(text) or not text:find("|H", 1, true) then
      return
   end
   local english = TranslateLinks(text)
   if english == text then
      return
   end
   local editBox = TargetEditBox()
   if editBox then
      SwapInEditBox(editBox, text, english)
   end
end

-- Every shift-click link (bags, character panel, quest log, tracker, chat links...) goes through
-- ChatFrameUtil.InsertLink, or ChatFrameUtil.OpenChat when the chat box isn't open yet.
-- Secure post-hooks: they run after Blizzard's code and don't taint it.
hooksecurefunc(ChatFrameUtil, "InsertLink", OnLinkInserted)
hooksecurefunc(ChatFrameUtil, "OpenChat", OnLinkInserted)

local function StateText()
   return IsEnabled() and "|cff00ff00on|r" or "|cffff0000off|r"
end

local function HelpLine(command, text)
   print("  |cffffd100" .. command .. "|r  " .. text)
end

local function ShowHelp()
   print("|cff33ff99EnglishLinks|r: shift-clicking an item or quest into chat inserts its English name,"
      .. " whatever language your game is in. Now " .. StateText() .. ".")
   HelpLine("Shift+click", "insert the English name")
   HelpLine("Shift+Alt+click", "insert the name in your own language")
   HelpLine("/englinks", "turn on or off")
   HelpLine("/englinks help", "show this help")
   if ns.isEnglishClient then
      print("  Your client is already English, so links are unchanged.")
   end
end

SLASH_ENGLISHLINKS1 = "/englinks"
SlashCmdList["ENGLISHLINKS"] = function(msg)
   if (msg or ""):match("%S") then
      ShowHelp()
      return
   end
   EnglishLinksDB = EnglishLinksDB or {}
   EnglishLinksDB.disabled = IsEnabled()
   print("|cff33ff99EnglishLinks|r: " .. StateText() .. ". Type /englinks help for how to use it.")
   if ns.isEnglishClient then
      print("|cff33ff99EnglishLinks|r: your client is already English, so links are unchanged.")
   end
end
