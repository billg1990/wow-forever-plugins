-- ItemLevelTooltip: adds "Item Level N" to the tooltip of any gear item.

local ITEM_LEVEL_LINE = Enum.TooltipDataLineType.ItemLevel

-- Only the tooltips players look at; other addons' hidden scanning tooltips are left alone.
local TOOLTIPS = {
   "GameTooltip",
   "ItemRefTooltip",
   "ShoppingTooltip1",
   "ShoppingTooltip2",
   "ItemRefShoppingTooltip1",
   "ItemRefShoppingTooltip2",
}

local function IsWatchedTooltip(tooltip)
   for _, name in ipairs(TOOLTIPS) do
      if tooltip == _G[name] then
         return true
      end
   end
   return false
end

local function IsGear(item)
   local _, _, _, equipLoc = C_Item.GetItemInfoInstant(item)
   return equipLoc ~= nil and equipLoc ~= "" and equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE" and equipLoc ~= "INVTYPE_BAG"
end

local function AlreadyShowsItemLevel(data)
   for _, line in ipairs(data.lines or {}) do
      if line.type == ITEM_LEVEL_LINE then
         return true
      end
   end
   return false
end

-- Same lookup order as Blizzard's TooltipUtil.GetDisplayedItem.
local function GetItemLink(data)
   if data.guid then
      local link = C_Item.GetItemLinkByGUID(data.guid)
      if link then
         return link
      end
   end
   return data.hyperlink or data.id
end

local function AddItemLevel(tooltip, data)
   if not data or not IsWatchedTooltip(tooltip) or AlreadyShowsItemLevel(data) then
      return
   end
   local item = GetItemLink(data)
   if not item or (issecretvalue and issecretvalue(item)) or not IsGear(item) then
      return
   end
   local itemLevel = C_Item.GetDetailedItemLevelInfo(item) or select(4, C_Item.GetItemInfo(item))
   if itemLevel and itemLevel > 0 then
      tooltip:AddLine(ITEM_LEVEL:format(itemLevel), NORMAL_FONT_COLOR:GetRGB())
   end
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, AddItemLevel)
