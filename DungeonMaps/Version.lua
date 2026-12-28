-- Dungeon Maps · versión en el chat y aviso de versiones nuevas
-- Al entrar se escribe en el chat la versión instalada. Los que usan Dungeon Maps se dicen su
-- versión por mensajes de addon (hermandad y grupo); si alguien tiene una más nueva, sale un
-- aviso en el chat una vez, y se recuerda en las siguientes sesiones hasta que actualices.

local ADDON, ns = ...
local T = ns.T

local V = {}
ns.Version = V

local PREFIX = "DungeonMaps"   -- el de Allies: sus mensajes empiezan por "2:", estos por "V:"
local GROUP_GAP = 30           -- segundos mínimos entre avisos al grupo
local REPLY_GAP = 300          -- y entre respuestas a una misma persona

local current                  -- versión instalada (texto del .toc)
local notified                 -- la versión más nueva avisada en esta sesión
local announced = false
local lastGroup = -GROUP_GAP
local replied = {}

local function now() return (GetTime and GetTime()) or 0 end

-- "1.2.3", "v1.2.3-beta" -> {1, 2, 3}; "@project-version@" u otro texto sin números -> nil
function V.Parse(s)
  if type(s) ~= "string" then return nil end
  local core = s:match("^[vV]?(%d+[%.%d]*)")
  if not core then return nil end
  local t = {}
  for n in core:gmatch("%d+") do t[#t + 1] = tonumber(n) end
  return t
end

-- -1 si a es más vieja que b, 1 si es más nueva, 0 si igual; nil si alguna no se entiende
function V.Compare(a, b)
  local pa, pb = V.Parse(a), V.Parse(b)
  if not (pa and pb) then return nil end
  for i = 1, math.max(#pa, #pb) do
    local x, y = pa[i] or 0, pb[i] or 0
    if x ~= y then return x < y and -1 or 1 end
  end
  return 0
end

function V.Current()
  if not current then
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local v = get and ns.Call(get, ADDON, "Version")
    current = (type(v) == "string" and v ~= "") and v or ns.VERSION
  end
  return current
end

-- texto para mostrar: "0.1.0", o "dev" si se ejecuta desde el repositorio sin empaquetar
function V.Display()
  local v = V.Current()
  return V.Parse(v) and (v:gsub("^[vV]", "")) or "dev"
end

local function groupChannel()
  if not IsInGroup then return nil end
  if LE_PARTY_CATEGORY_INSTANCE and IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
  if IsInRaid and IsInRaid() then return "RAID" end
  if IsInGroup() then return "PARTY" end
end

local function send(channel, target)
  if not channel or not V.Parse(V.Current()) then return end   -- una versión de desarrollo no se anuncia
  if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  pcall(C_ChatInfo.SendAddonMessage, PREFIX, "V:" .. V.Display(), channel, target)
end

local function notify(v)
  if notified and V.Compare(v, notified) ~= 1 then return end
  notified = v
  if ns.db then ns.db.newestSeen = v end
  ns.Print(T("new_version", v, V.Display()))
end

function V.OnMessage(prefix, text, _, sender)
  if ns.Plain(prefix) ~= PREFIX then return end
  text = ns.Plain(text)
  local v = type(text) == "string" and text:match("^V:([%w%.%-]+)$")
  if not v or #v > 24 then return end
  local c = V.Compare(v, V.Current())
  if c == 1 then
    notify(v)
  elseif c == -1 then
    -- tiene una más vieja: se lo decimos solo a esa persona, para que le salga el aviso
    sender = ns.Plain(sender)
    if type(sender) == "string" and sender ~= "" and (not replied[sender] or now() - replied[sender] > REPLY_GAP) then
      replied[sender] = now()
      send("WHISPER", sender)
    end
  end
end

local function shareWithGroup()
  if now() - lastGroup < GROUP_GAP then return end
  lastGroup = now()
  C_Timer.After(3, function() send(groupChannel()) end)
end

-- Al entrar (y tras /reload): la versión en el chat, el recordatorio si ya se vio otra más nueva
-- y el aviso a la hermandad y al grupo de cuál tienes
function V.OnLogin()
  if announced then return end
  announced = true
  ns.Print(T("version_loaded", V.Display()))
  local seen = ns.db and ns.db.newestSeen
  if seen and V.Compare(seen, V.Current()) == 1 then
    notified = seen
    ns.Print(T("new_version", seen, V.Display()))
  elseif ns.db then
    ns.db.newestSeen = nil   -- ya actualizaste
  end
  C_Timer.After(10, function()
    if IsInGuild and IsInGuild() then send("GUILD") end
    send(groupChannel())
  end)
end

local frame
function V.Init()
  if frame then return end
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
    pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
  end
  frame = CreateFrame("Frame")
  frame:RegisterEvent("CHAT_MSG_ADDON")
  frame:RegisterEvent("GROUP_ROSTER_UPDATE")
  frame:SetScript("OnEvent", function(_, event, ...)
    if ns.Asleep() then return end   -- campo de batalla o arena
    if event == "CHAT_MSG_ADDON" then V.OnMessage(...) else shareWithGroup() end
  end)
end
