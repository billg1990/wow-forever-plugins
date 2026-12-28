-- Dungeon Maps · aliados dentro de la instancia
-- Dentro de las instancias el juego no da la posición de nadie, tampoco la del grupo. Cada
-- Dungeon Maps calcula la suya (Locator.lua) y la comparte con el grupo por mensajes de addon;
-- así cada miembro que lo use aparece, con el color de su clase, en el minimapa, el mapa del
-- mundo y el atlas de los demás. Si el juego sí diera UnitPosition de un miembro (fuera de
-- las restricciones), se usa directamente.
--
-- Mensaje: "2:<firma>:<mapa>:<x*10>:<y*10>:<z>:<rumbo*100>" en yardas de pantalla (x este, y sur).
-- La firma es un código al azar de esta sesión: así nunca te dibujas a ti mismo aunque el juego
-- esconda tu nombre (en combate dentro de una instancia UnitName puede llegar como valor secreto).
-- Se envía como mucho una vez por segundo si te mueves o giras, y cada 4 s si estás quieto.

local _, ns = ...
local Call, T = ns.Call, ns.T

local A = {}
ns.Allies = A

local PREFIX = "DungeonMaps"
local SEND_MIN, SEND_IDLE, EXPIRE, STALE = 1.0, 4.0, 12, 6
local DOT = { mini = 9, world = 13, paper = 13 }

-- firma de sesión -> { x, y, z, h, t, class, name }. Por la firma y no por el nombre: en combate
-- dentro de una instancia el juego puede esconder el nombre de quien envía (valor secreto), y
-- entonces se sigue con el último nombre conocido en vez de perder al aliado en plena pelea.
local allies = {}
local registered = false
local lastSend, lastX, lastY, lastH, lastZ = -100
local currentID, lastChannel, rosterRetry
local roster, byName, byShort = {}, {}, {}
local SELF = ("%06x"):format(math.random(0, 0xffffff))
local pools = {}            -- estilo -> marcas creadas

local function now() return GetTime and GetTime() or 0 end

local function channel()
  if IsInGroup and LE_PARTY_CATEGORY_INSTANCE and Call(IsInGroup, LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
  if IsInRaid and Call(IsInRaid) then return "RAID" end
  if IsInGroup and Call(IsInGroup) then return "PARTY" end
end

-- el juego corta los mensajes de addon en algunos momentos (C_ChatInfo.InChatMessagingLockdown):
-- entonces no se envía y no se borra a nadie, se le deja atenuado donde se le vio por última vez
local function lockedDown()
  local fn = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
  return fn and Call(fn) == true or false
end

local function simple(name)
  if type(name) == "string" then return name:match("^[^-]+") end
end

local function fullName(unit)
  local full = Call(GetUnitName, unit, true)
  if type(full) == "string" and full ~= "" then return full end
  local n, realm = Call(UnitName, unit)
  if type(n) ~= "string" or n == "" then return end
  if type(realm) == "string" and realm ~= "" then return n .. "-" .. realm end
  return n
end

local function member(full)
  if type(full) ~= "string" or full == "" then return end
  local m = byName[full] or byShort[simple(full)]
  -- Solo admitimos el nombre corto si identifica a una única persona.
  if m and (m.full == full or simple(full) == full or m.short == m.full) then return m end
end

local function refreshRoster()
  local raid = Call(IsInRaid)
  local count = Call(raid and GetNumGroupMembers or GetNumSubgroupMembers)
  local me = fullName("player")
  local hidden = false
  roster, byName, byShort = {}, {}, {}
  for i = 1, math.min(count or 40, raid and 40 or 4) do
    local unit = (raid and "raid" or "party") .. i
    local full = fullName(unit)
    if full and full ~= me and not Call(UnitIsUnit, unit, "player") then
      local short = simple(full)
      local _, class = Call(UnitClass, unit)
      local m = { unit = unit, full = full, short = short, class = class }
      roster[#roster + 1], byName[full] = m, m
      if byShort[short] == nil then byShort[short] = m else byShort[short] = false end
    elseif not full and Call(UnitExists, unit) then hidden = true end
  end
  rosterRetry = hidden and now()+1 or nil
  for _, m in ipairs(roster) do m.name = byShort[m.short] and m.short or m.full end
  for sig, a in pairs(allies) do
    local m = member(a.full)
    if m then
      a.unit, a.class, a.name = m.unit, m.class or a.class, m.name
    elseif not hidden then
      allies[sig] = nil
    else
      a.unit = nil
    end
  end
end

local function context(id, ch)
  if id ~= currentID or ch ~= lastChannel then
    wipe(allies)
    currentID, lastChannel, lastSend, lastX = id, ch, -100, nil
    roster, byName, byShort = {}, {}, {}
    if id and ch then refreshRoster() end
  end
end

local function classColor(class)
  local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
  if c then return c.r, c.g, c.b end
  return 0.35, 0.85, 1
end

---------------------------------------------------------------------------
-- Envío y recepción
---------------------------------------------------------------------------
local function send(id, x, y, z, h)
  local ch = channel()
  if not ch or not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  local msg = ("2:%s:%d:%d:%d:%d:%d"):format(SELF, id, math.floor(x * 10 + 0.5), math.floor(y * 10 + 0.5),
    math.floor((z or 0) + 0.5), math.floor((h or 0) * 100 + 0.5))
  pcall(C_ChatInfo.SendAddonMessage, PREFIX, msg, ch)
end

local function onMessage(prefix, text, distribution, sender)
  if ns.Plain(prefix) ~= PREFIX or not ns.db or ns.db.allies == false then return end
  text = ns.Plain(text)
  if type(text) ~= "string" or #text > 80 then return end
  local sig, id, x, y, z, h = text:match("^2:(%x%x%x%x%x%x):(%d+):(%-?%d+):(%-?%d+):(%-?%d+):(%-?%d+)$")
  if not sig or sig == SELF then return end
  local ch = channel()
  if not ch or ns.Plain(distribution) ~= ch then return end
  local here, map = ns.CurrentInstance()
  context(here, ch)
  if not here then return end
  local old = allies[sig]
  local full = ns.Plain(sender)
  local m = member(full)
  if not full and old then m = member(old.full) end
  if not m and not (not full and old) then return end
  if old and m and old.full ~= m.full then return end
  if tonumber(id) ~= here then allies[sig] = nil; return end
  x, y, z, h = tonumber(x)/10, tonumber(y)/10, tonumber(z), tonumber(h)/100
  if not ns.ValidPoint(map, x, y, z) or math.abs(h) > 100 then return end
  -- Una coordenada directa solo tiene prioridad mientras siga llegando.
  if m then
    for key, a in pairs(allies) do
      if key ~= sig and a.full == m.full then
        if a.direct and now()-a.t < 0.5 then return end
        allies[key] = nil
      end
    end
  end
  local a = old or {}
  if m then a.name, a.full, a.class, a.unit = m.name, m.full, m.class, m.unit end
  a.x, a.y, a.z, a.h, a.t, a.id = x, y, z, h, now(), here
  allies[sig] = a
end

local function state(unit)
  if not unit then return end
  if Call(UnitIsConnected, unit) == false then return "offline" end
  if Call(UnitIsGhost, unit) then return "ghost" end
  local dead = Call(UnitIsDeadOrGhost, unit)
  if dead then return "dead" end
  if dead == false then return "alive" end
end

-- Leemos el grupo una vez cada cuarto de segundo. Los tres mapas comparten
-- la misma instantánea, incluso si un miembro aún no tiene coordenadas.
local function readGroup(id, map, t)
  local lookup = {}
  for key, a in pairs(allies) do lookup[a.full] = key end
  local px, py, pz, _, _, fixed = ns.Locator.Get()
  if ns.Locator.MapID() ~= id then fixed = false end
  for _, m in ipairs(roster) do
    local unit = m.unit
    local st = state(unit)
    local key = lookup[m.full]
    local a = key and allies[key]
    local x, y, z = ns.UnitPoint(unit, id, map)
    if x and st ~= "offline" then
      if key and not a.direct then allies[key] = nil end
      key = "unit:" .. m.full
      a = allies[key] or { full = m.full, direct = true, id = id }
      a.name, a.class, a.unit = m.name, m.class, unit
      a.x, a.y, a.z, a.t = x, y, z, t
      allies[key] = a
    end
    local d, estimated, dz
    if st ~= "offline" then
      local squared, checked = Call(UnitDistanceSquared, unit)
      if checked == true and type(squared) == "number" and squared >= 0 and squared < 1e9 then
        d = math.sqrt(squared)
      end
      if a and fixed and pz and t-a.t <= STALE then
        dz = a.z - pz
        if not d then
          d = math.sqrt((a.x-px)^2 + (a.y-py)^2 + dz^2)
          estimated = true
        end
      end
    end
    m.state, m.distance, m.estimated, m.dz, m.t = st, d, estimated, dz, a and a.t
    if a then a.state, a.distance, a.estimated, a.dz = st, d, estimated, dz end
  end
end

function A.Status()
  local life = state("player")
  local count = 0
  if currentID and ns.db.allies ~= false then
    for _,a in pairs(allies) do
      if a.id == currentID and a.state ~= "offline" and now()-a.t <= STALE then count = count+1 end
    end
  end
  local info = life and (T("ally_" .. life) .. " · ") or ""
  return info .. T("allies_title") .. (" %d/%d"):format(count, #roster)
end

local function detail(a)
  local parts = {}
  local stale = a.t and now() - a.t > STALE
  if a.state then parts[#parts+1] = T("ally_" .. a.state) end
  if a.distance and not (a.estimated and stale) then
    parts[#parts+1] = (a.estimated and "≈" or "") .. ("%.0f yd"):format(a.distance)
  end
  if a.dz and not stale and math.abs(a.dz) >= 9 then
    parts[#parts+1] = (a.dz > 0 and "↑" or "↓") .. ("%.0f yd"):format(math.abs(a.dz))
  end
  if stale then parts[#parts+1] = T("ally_last", math.floor(now()-a.t))
  elseif not a.t then parts[#parts+1] = T("ally_unknown") end
  return table.concat(parts, " · ")
end

function A.Report()
  local id, map = ns.CurrentInstance()
  context(id, channel())
  if not id or not lastChannel or ns.db.allies == false then ns.Print(T("ally_none")); return end
  refreshRoster()
  readGroup(id, map, now())
  if #roster == 0 then ns.Print(T("ally_none")) end
  for _, m in ipairs(roster) do ns.Print("%s  %s", m.name, detail(m)) end
end

local ticker
local waitLeft = 0
local function tick(_, elapsed)
  waitLeft = waitLeft - elapsed
  if waitLeft > 0 then return end
  waitLeft = 0.25
  local id, map = ns.CurrentInstance()
  context(id, channel())
  if not id or not lastChannel then return end
  local t = now()
  local locked = lockedDown()
  for key, a in pairs(allies) do
    if ns.db.allies == false or t-a.t > (locked and 60 or EXPIRE) then allies[key] = nil end
  end
  if ns.db.allies ~= false then
    if #roster == 0 or (rosterRetry and t >= rosterRetry) then refreshRoster() end
    readGroup(id, map, t)
  end
  -- compartir la mía
  if locked or ns.db.shareMe == false or not ns.Locator.IsRunning() then return end
  local x, y, z, h, _, fixed = ns.Locator.Get()
  if not fixed or not ns.ValidPoint(map,x,y,z) or ns.Locator.MapID() ~= id then return end
  local turn = ((h or 0) - (lastH or 0) + math.pi) % (2*math.pi) - math.pi
  local moved = not lastX or (x-lastX)^2 + (y-lastY)^2 + (z-lastZ)^2 > 2.25 or math.abs(turn) > 0.35
  if (moved and t - lastSend >= SEND_MIN) or t - lastSend >= SEND_IDLE then
    send(id, x, y, z, h)
    lastSend, lastX, lastY, lastH, lastZ = t, x, y, h, z
  end
end

function A.Init()
  if not registered and C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
    registered = true
  end
  if not ticker then
    ticker = CreateFrame("Frame")
    ticker:RegisterEvent("CHAT_MSG_ADDON")
    ticker:RegisterEvent("GROUP_ROSTER_UPDATE")
    ticker:RegisterEvent("PLAYER_ENTERING_WORLD")
    ticker:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    -- fuera de las instancias no hay nada que hacer en cada fotograma: el frame se esconde (los
    -- eventos le siguen llegando) y se vuelve a mirar al cambiar de zona
    local function placeTicker()
      local id = ns.CurrentInstance()
      context(id, channel())
      ticker:SetShown(id ~= nil)
    end
    ticker:SetScript("OnEvent", function(_, event, ...)
      if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
        if event == "PLAYER_ENTERING_WORLD" then context(nil, nil) end
        placeTicker()
        -- (al entrar, la instancia a veces se sabe un momento después)
        if C_Timer and C_Timer.After then C_Timer.After(1, placeTicker) end
        return
      end
      if ns.Asleep() then return end   -- campo de batalla o arena
      if event == "CHAT_MSG_ADDON" then
        onMessage(...)
      elseif event == "GROUP_ROSTER_UPDATE" then
        context(ns.CurrentInstance(), channel())
        if currentID and lastChannel then refreshRoster() end
      end
    end)
    ticker:SetScript("OnUpdate", tick)
    placeTicker()
  end
end

-- aliados por nombre (los que aún no tienen nombre conocido, por su firma)
function A.List()
  local out = {}
  if not ns.db or ns.db.allies == false then return out end
  for key, a in pairs(allies) do out[a.name or key] = a end
  return out
end

---------------------------------------------------------------------------
-- Dibujo: un punto del color de la clase con borde oscuro; en el mapa del mundo y el atlas,
-- además el nombre y un tooltip
---------------------------------------------------------------------------
local function circle(parent, layer, sub, size)
  local t = parent:CreateTexture(nil, layer, nil, sub)
  t:SetTexture("Interface\\Buttons\\WHITE8X8")
  t:SetSize(size, size)
  t:SetPoint("CENTER")
  local m = parent:CreateMaskTexture()
  m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(t)
  t:AddMaskTexture(m)
  return t
end

local function newMarker(style, parent)
  local size = DOT[style] or 12
  local f = CreateFrame("Frame", nil, parent)
  f:SetSize(size + 4, size + 4)
  f.ring = circle(f, "OVERLAY", 1, size + 3)
  f.ring:SetVertexColor(0.05, 0.04, 0.03, 0.95)
  f.dot = circle(f, "OVERLAY", 2, size)
  f.shine = circle(f, "OVERLAY", 3, math.max(3, size * 0.35))
  f.shine:ClearAllPoints()
  f.shine:SetPoint("CENTER", -size * 0.15, size * 0.15)
  f.shine:SetVertexColor(1, 1, 1, 0.55)
  f.nameText = false
  if style ~= "mini" then
    f.nameText = f:CreateFontString(nil, "OVERLAY")
    f.nameText:SetFont(ns.FONT_TEXT, 10, "OUTLINE")
    f.nameText:SetPoint("TOP", f, "BOTTOM", 0, -1)
    f:EnableMouse(true)
    f:SetScript("OnEnter", function(self)
      if not (GameTooltip and self.ally) then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(self.ally.name or "?", classColor(self.ally.class))
      local line = detail(self.ally)
      if line ~= "" then GameTooltip:AddLine(line, 1, 0.9, 0.7) end
      GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  end
  return f
end

-- Coloca las marcas de los aliados sobre un lienzo (Canvas.lua). style: "mini", "world" o
-- "paper"; parent: marco donde van (por encima del lienzo); mask: máscara del minimapa redondo.
function A.Draw(style, parent, canvas, mask)
  local pool = pools[style]
  if not pool then pool = {}; pools[style] = pool end
  local n = 0
  if currentID and ns.db and ns.db.allies ~= false and canvas and canvas.map and ns.Maps[currentID] == canvas.map then
    local f = canvas.frame
    local hw, hh = (f:GetWidth() or 0) / 2, (f:GetHeight() or 0) / 2
    local round = style == "mini" and mask
    for _, a in pairs(allies) do
      local dx, dy = canvas:Project(a.x, a.y, a.z)
      local wgt = canvas:FloorWeight((a.z or 0) - 4, (a.z or 0) + 4)
      local inside = math.abs(dx) <= hw and math.abs(dy) <= hh
      if round then inside = dx * dx + dy * dy <= (hw - 4) ^ 2 end
      if wgt > 0 and inside then
        n = n + 1
        local m = pool[n]
        if not m then m = newMarker(style, parent); pool[n] = m end
        m:SetParent(parent)
        m:SetFrameLevel(parent:GetFrameLevel() + 6)
        m:ClearAllPoints()
        m:SetPoint("CENTER", f, "CENTER", dx, -dy)
        local r, g, b = classColor(a.class)
        if a.state == "offline" then r,g,b = 0.55,0.55,0.55 end
        m.ring:SetVertexColor((a.state == "dead" or a.state == "ghost") and 0.95 or 0.05, 0.04, 0.03, 0.95)
        m.dot:SetVertexColor(r, g, b, 1)
        if m.nameText then
          local tag = (a.state == "dead" or a.state == "ghost") and "† " or ""
          if a.dz and math.abs(a.dz) >= 9 and now() - a.t <= STALE then tag = tag .. (a.dz > 0 and "↑ " or "↓ ") end
          m.nameText:SetText(tag .. (a.name or ""))
          m.nameText:SetTextColor(r, g, b)
        end
        m.ally = a
        local stale = now() - (a.t or 0) > STALE
        m:SetAlpha((wgt < 1 or stale or a.state == "offline") and 0.45 or 1)
        m:Show()
      end
    end
  end
  for i = n + 1, #pool do pool[i]:Hide() end
end

function A.HideAll(style)
  for _, m in ipairs(pools[style] or {}) do m:Hide() end
end
