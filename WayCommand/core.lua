SLASH_WAY1 = "/way"
SlashCmdList["WAY"] = function(msg)
   local x, y = string.match(msg, "^%s*([%d.]+)[,%s]+([%d.]+)")
   x, y = tonumber(x), tonumber(y)
   if not x or not y then
      print("Usage: /way 45.2 67.8")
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
