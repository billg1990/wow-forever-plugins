-- Dungeon Maps · tu propia ruta de una mazmorra
-- En el atlas, "Editar ruta": cada clic en el plano pone un punto (en la planta que se ve) y el clic
-- derecho quita el último. Guardada, se dibuja en lugar de la del addon (Camino.lua) en todos los
-- mapas; se puede volver a la del addon cuando quieras. Se envía al grupo o a la hermandad por
-- mensajes de addon, y quien la recibe decide si la guarda.
--
-- Mensajes (prefijo "DungeonMaps"):
--   RT1:<firma>:<mapa>:<trozo>/<trozos>:<x,y,z;x,y,z;...>   (yardas enteras, x este, y sur)
-- La firma (al azar por envío) junta los trozos de un mismo envío.

local _, ns = ...
local E = {}
ns.EditorRuta = E
local T = function(...) return ns.T(...) end
local Call = ns.Call

local PREFIX = "DungeonMaps"
local PER_MSG = 12          -- puntos por mensaje (un mensaje de addon admite 255 caracteres)
local MAX_POINTS = 400
local MAX_GOT = 10          -- rutas recibidas que se recuerdan

local active, mapID, pts, lastZ
local panel
local incoming = {}         -- firma -> { map, n, parts = {}, from }

local function db()
  ns.db.myRoutes = ns.db.myRoutes or {}
  return ns.db.myRoutes
end

-- la ruta propia de una mazmorra que se dibuja (o la que estás editando), como { x, y, z, ... }
function E.Custom(id)
  if active and id == mapID then return pts end
  local r = ns.db and ns.db.myRoutes and ns.db.myRoutes[id]
  if r and r.on and r.pts and #r.pts >= 6 then return r.pts end
  return nil
end
function E.IsActive() return active and true or false end
function E.Editing(id) return active and id == mapID end
function E.Has(id) local r = ns.db and ns.db.myRoutes and ns.db.myRoutes[id]; return r and r.pts and #r.pts >= 6 end

local function redraw()
  if ns.Atlas and ns.Atlas.Redraw then ns.Atlas.Redraw() end
  if ns.WorldMapLayer and ns.WorldMapLayer.Update then ns.WorldMapLayer.Update() end
  if ns.MinimapLayer and ns.MinimapLayer.Refresh then ns.MinimapLayer.Refresh() end
  if E.onChange then E.onChange() end
end

local function paintPanel()
  if not panel then return end
  panel:SetShown(active and true or false)
  if not active then return end
  local r = db()[mapID]
  panel.count:SetText(T("re_points", #pts / 3))
  panel.use:SetLabel((r and r.on) and T("re_use_addon") or T("re_use_mine"))
  panel.use:SetShown(r ~= nil)
end

function E.Start(id)
  if not id then return end
  active, mapID = true, id
  local r = db()[id]
  pts = {}
  for q = 1, (r and r.pts and #r.pts or 0) do pts[q] = r.pts[q] end
  lastZ = nil
  paintPanel()
  redraw()
end

function E.Stop()
  if not active then return end
  active = false
  paintPanel()
  redraw()
end

function E.Toggle(id) if active then E.Stop() else E.Start(id) end end

-- un clic en el plano: x, y en yardas del lienzo; z la planta que se ve (o la del punto anterior)
function E.Add(x, y, z)
  if not active or #pts / 3 >= MAX_POINTS then return end
  z = z or lastZ or 0
  lastZ = z
  pts[#pts + 1], pts[#pts + 2], pts[#pts + 3] = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(z + 0.5)
  paintPanel()
  redraw()
end

function E.Undo()
  if not active or #pts == 0 then return end
  pts[#pts], pts[#pts - 1], pts[#pts - 2] = nil, nil, nil
  paintPanel()
  redraw()
end

function E.Clear()
  if not active then return end
  pts = {}
  paintPanel()
  redraw()
end

function E.Save()
  if not active then return end
  if #pts < 6 then
    db()[mapID] = nil
  else
    local copy = {}
    for q = 1, #pts do copy[q] = pts[q] end
    db()[mapID] = { pts = copy, on = true }
  end
  ns.Print(T("re_saved"))
  E.Stop()
end

-- la tuya o la del addon
function E.SetUse(id, mine)
  local r = db()[id]
  if r then r.on = mine and true or false end
  paintPanel()
  redraw()
end

---------------------------------------------------------------------------
-- Envío y recepción
---------------------------------------------------------------------------
local function encode(p, a, b)
  local t = {}
  for q = a, b, 3 do t[#t + 1] = ("%d,%d,%d"):format(p[q], p[q + 1], p[q + 2]) end
  return table.concat(t, ";")
end

-- envía tu ruta guardada (o la que editas) de una mazmorra: "group" o "guild"
function E.Send(id, where)
  local p = E.Custom(id) or (active and id == mapID and pts) or (db()[id] and db()[id].pts)
  if not p or #p < 6 then ns.Print(T("re_nothing")) return false end
  local ch
  if where == "guild" then
    if not Call(IsInGuild) then ns.Print(T("re_no_guild")) return false end
    ch = "GUILD"
  else
    if Call(IsInRaid) then ch = "RAID"
    elseif Call(IsInGroup) then ch = "PARTY"
    else ns.Print(T("re_no_group")) return false end
  end
  if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return false end
  local sig = ("%x"):format(math.random(0x10000, 0xfffff))
  local n = math.ceil(#p / 3 / PER_MSG)
  for k = 1, n do
    local a = (k - 1) * PER_MSG * 3 + 1
    local b = math.min(#p, k * PER_MSG * 3) - 2
    pcall(C_ChatInfo.SendAddonMessage, PREFIX, ("RT1:%s:%d:%d/%d:%s"):format(sig, id, k, n, encode(p, a, b)), ch)
  end
  ns.Print(T("re_sent"))
  return true
end

local function mapName(id)
  local m = ns.Maps and ns.Maps[id]
  return (m and ns.MapName and ns.MapName(m)) or tostring(id)
end

-- guarda una ruta recibida (la llama la ventana de aceptar)
function E.Accept(id, p, from)
  db()[id] = { pts = p, on = true, from = from }
  ns.db.gotRoutes = ns.db.gotRoutes or {}
  table.insert(ns.db.gotRoutes, 1, { map = id, from = from })
  while #ns.db.gotRoutes > MAX_GOT do table.remove(ns.db.gotRoutes) end
  redraw()
end

local function ask(id, p, from)
  if StaticPopupDialogs and StaticPopup_Show then
    StaticPopupDialogs.DUNGEONMAPS_ROUTE = StaticPopupDialogs.DUNGEONMAPS_ROUTE or {
      button1 = T("re_accept"), button2 = T("re_decline"),
      timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
      OnAccept = function(_, data) if data then E.Accept(data.id, data.pts, data.from) end end,
    }
    StaticPopupDialogs.DUNGEONMAPS_ROUTE.text = T("re_got", from or "?", mapName(id))
    StaticPopup_Show("DUNGEONMAPS_ROUTE", nil, nil, { id = id, pts = p, from = from })
  else
    E.Accept(id, p, from)
  end
end

function E.OnMessage(prefix, text, _, sender)
  if ns.Plain(prefix) ~= PREFIX then return end
  text = ns.Plain(text)
  if type(text) ~= "string" then return end
  local sig, id, k, n, body = text:match("^RT1:(%x+):(%d+):(%d+)/(%d+):(.*)$")
  if not sig then return end
  id, k, n = tonumber(id), tonumber(k), tonumber(n)
  if n < 1 or n > 60 or k < 1 or k > n then return end
  local from = ns.Plain(sender)
  if type(from) == "string" then from = from:match("^([^%-]+)") or from else from = nil end
  -- lo que mandas tú mismo no se te pregunta
  local me = Call(UnitName, "player")
  if from and me and ns.Plain(me) == from then return end
  local inc = incoming[sig]
  if not inc then inc = { map = id, n = n, parts = {}, got = 0, from = from }; incoming[sig] = inc end
  if inc.parts[k] then return end
  local p = {}
  for x, y, z in body:gmatch("(%-?%d+),(%-?%d+),(%-?%d+)") do
    p[#p + 1], p[#p + 2], p[#p + 3] = tonumber(x), tonumber(y), tonumber(z)
  end
  inc.parts[k] = p
  inc.got = inc.got + 1
  if inc.got == inc.n then
    incoming[sig] = nil
    local all = {}
    for q = 1, inc.n do for _, v in ipairs(inc.parts[q]) do all[#all + 1] = v end end
    if #all >= 6 then ask(inc.map, all, inc.from) end
  end
end

---------------------------------------------------------------------------
-- Panel del editor (sobre el plano del atlas, arriba a la izquierda)
---------------------------------------------------------------------------
function E.AttachPanel(mapArea, newButton, level)
  if panel then return panel end
  panel = CreateFrame("Frame", nil, mapArea)
  panel:SetPoint("TOPLEFT", mapArea, "TOPLEFT", 10, -10)
  panel:SetSize(190, 10)
  panel:SetFrameLevel(level)
  local bg = panel:CreateTexture(nil, "BACKGROUND")
  bg:SetAllPoints()
  bg:SetColorTexture(0.05, 0.04, 0.03, 0.85)
  panel.title = panel:CreateFontString(nil, "OVERLAY")
  panel.title:SetFont(ns.FONT_TEXT, 12, "")
  panel.title:SetTextColor(1, 0.82, 0.28)
  panel.title:SetPoint("TOPLEFT", 8, -8)
  panel.title:SetText(T("re_title"))
  panel.hint = panel:CreateFontString(nil, "OVERLAY")
  panel.hint:SetFont(ns.FONT_TEXT, 10, "")
  panel.hint:SetTextColor(0.85, 0.82, 0.75)
  panel.hint:SetPoint("TOPLEFT", panel.title, "BOTTOMLEFT", 0, -4)
  panel.hint:SetWidth(174)
  panel.hint:SetJustifyH("LEFT")
  panel.hint:SetText(T("re_hint"))
  panel.count = panel:CreateFontString(nil, "OVERLAY")
  panel.count:SetFont(ns.FONT_TEXT, 10, "")
  panel.count:SetTextColor(0.7, 0.7, 0.7)
  panel.count:SetPoint("TOPLEFT", panel.hint, "BOTTOMLEFT", 0, -4)
  local prev = panel.count
  local h = 8 + 14 + 4 + 28 + 4 + 12
  local function add(key, fn)
    local b = newButton(panel, fn)
    b:SetLabel(T(key))
    b:ClearAllPoints()
    b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -6)
    b:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
    prev = b
    h = h + 6 + (b:GetHeight() or 22)
    return b
  end
  panel.undo = add("re_undo", E.Undo)
  panel.clear = add("re_clear", E.Clear)
  panel.save = add("re_save", E.Save)
  panel.use = add("re_use_mine", function()
    local r = db()[mapID]
    E.SetUse(mapID, not (r and r.on))
  end)
  panel.group = add("re_send_group", function() E.Send(mapID, "group") end)
  panel.guild = add("re_send_guild", function() E.Send(mapID, "guild") end)
  panel.done = add("re_done", E.Stop)
  panel:SetHeight(h + 8)
  panel:Hide()
  return panel
end

function E.Init()
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX) end
  local f = CreateFrame("Frame")
  f:RegisterEvent("CHAT_MSG_ADDON")
  f:SetScript("OnEvent", function(_, _, ...) E.OnMessage(...) end)
end
