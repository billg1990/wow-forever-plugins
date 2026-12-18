local function ShowHelp()
   print("|cff33ff99WayCommand|r: puts a pin on your current map at the coordinates you give. No TomTom needed.")
   print("  |cffffd100/way 45.2 67.8|r  put a pin at those coordinates (a comma works too: /way 45.2, 67.8)")
   print("  |cffffd100/way help|r  show this help")
end

SLASH_WAY1 = "/way"
SlashCmdList["WAY"] = function(msg)
   local x, y = string.match(msg, "^%s*([%d.]+)[,%s]+([%d.]+)")
   x, y = tonumber(x), tonumber(y)
   if not x or not y then
      if msg:match("^%s*$") or msg:lower():match("^%s*help%s*$") then
         ShowHelp()
      else
         print("Usage: /way 45.2 67.8 (type /way help for more)")
      end
      return
   end
   local mapID = C_Map.GetBestMapForUnit("player")
   if not mapID or not C_Map.CanSetUserWaypointOnMap(mapID) then
      print("/way: can't place a waypoint on this map.")
      return
   end
   local mapPoint = UiMapPoint.CreateFromVector2D(mapID, CreateVector2D(x/100, y/100))
   C_Map.SetUserWaypoint(mapPoint)
end
