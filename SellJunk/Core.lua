-- SellJunk: when you open a merchant, sells every grey (junk) item in your bags.
-- /selljunk turns it on or off.

local POOR = (Enum.ItemQuality and Enum.ItemQuality.Poor) or 0
local DELAY = 0.1 -- seconds between sales; the server can ignore sales sent all at once

local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local MoneyText = GetMoneyString or GetCoinTextureString

local merchantOpen = false
local selling = false

local function Print(text)
   print("|cff33ff99SellJunk|r: " .. text)
end

local function IsEnabled()
   return not (SellJunkDB and SellJunkDB.disabled)
end

-- Every junk stack in your bags that a merchant will pay for: { bag, slot, value }.
local function FindJunk()
   local junk = {}
   for bag = 0, NUM_BAG_SLOTS or 4 do
      for slot = 1, C_Container.GetContainerNumSlots(bag) do
         local info = C_Container.GetContainerItemInfo(bag, slot)
         if info and info.quality == POOR and not info.hasNoValue and not info.isLocked then
            local sellPrice = select(11, GetItemInfo(info.itemID)) or 0
            if sellPrice > 0 then
               junk[#junk + 1] = { bag = bag, slot = slot, value = sellPrice * (info.stackCount or 1) }
            end
         end
      end
   end
   return junk
end

local function SellAll()
   local junk = FindJunk()
   if #junk == 0 then
      return
   end
   selling = true
   local sold, earned = 0, 0
   local function SellNext()
      local item = junk[sold + 1]
      if not merchantOpen or not item then
         selling = false
         if sold > 0 then
            Print("sold " .. sold .. " junk item" .. (sold == 1 and "" or "s") .. " for " .. MoneyText(earned) .. ".")
         end
         return
      end
      -- Using an item while a merchant is open sells it.
      C_Container.UseContainerItem(item.bag, item.slot)
      sold, earned = sold + 1, earned + item.value
      C_Timer.After(DELAY, SellNext)
   end
   SellNext()
end

local frame = CreateFrame("Frame")
frame:SetScript("OnEvent", function(_, event)
   if event == "MERCHANT_SHOW" then
      merchantOpen = true
      if IsEnabled() and not selling then
         SellAll()
      end
   else
      merchantOpen = false
   end
end)
frame:RegisterEvent("MERCHANT_SHOW")
frame:RegisterEvent("MERCHANT_CLOSED")

local function StateText()
   return IsEnabled() and "|cff00ff00on|r" or "|cffff0000off|r"
end

local function HelpLine(command, text)
   print("  |cffffd100" .. command .. "|r  " .. text)
end

local function ShowHelp()
   Print("when you talk to a merchant, sells all your grey (junk) items and tells you how much you got."
      .. " Sold something by mistake? Buy it back on the merchant's Buyback tab. Now " .. StateText() .. ".")
   HelpLine("/selljunk", "turn on or off")
   HelpLine("/selljunk help", "show this help")
end

SLASH_SELLJUNK1 = "/selljunk"
SlashCmdList["SELLJUNK"] = function(msg)
   if (msg or ""):match("%S") then
      ShowHelp()
      return
   end
   SellJunkDB = SellJunkDB or {}
   SellJunkDB.disabled = IsEnabled()
   Print(StateText() .. ". Type /selljunk help for how to use it.")
end
