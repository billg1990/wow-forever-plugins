SLASH_WAY1 = "/way"
SlashCmdList["WAY"] = function(msg)
   local x, y = string.match(msg, "^%s*([%d.]+)[,%s]+([%d.]+)")
   local mapID = C_Map.GetBestMapForUnit("player")
   local pos = C_Map.GetPlayerMapPosition(mapID, "player")
   local mapPoint = UiMapPoint.CreateFromVector2D(mapID, CreateVector2D(x/100, y/100))
   C_Map.SetUserWaypoint(mapPoint)
end