-- Dungeon Maps · marcadores sobre quien da las misiones
-- Al elegir una misión para verla en el mapa (QL.focus), quien la da lleva encima el icono de la
-- estrella de los marcadores de banda y los PNJ de al lado que dan otras misiones que puedes coger,
-- uno distinto cada uno (círculo, rombo, triángulo...). Van sobre su placa de nombre y solo los ves
-- tú; los mismos iconos salen en el mapa, sobre su "!", y en su tarjeta del diario. Se pueden
-- quitar en las opciones (giverMarks).

local _, ns = ...
local Call = ns.Call

local QM = {}
ns.QuestMarkers = QM

QM.TEX = "Interface\\TargetingFrame\\UI-RaidTargetingIcons"
local MAX = 8
local NEAR_W = 0.022   -- de cerca, en una zona de fuera (fracción del mapa)
local NEAR_I = 45      -- de cerca, dentro de una instancia (yardas)

local byNpc = {}       -- id de PNJ -> marcador (1 estrella, 2 círculo, 3 rombo...)
local list = {}        -- { {npc, idx, q, name} } en orden: la elegida primero, luego por cercanía
local prevFocus = {}   -- copia de QL.focus para saber cuál es la última elegida
local lastMid

-- coordenadas de la hoja de los marcadores del juego (4 x 4)
function QM.Coords(idx)
  local c, r = (idx - 1) % 4, math.floor((idx - 1) / 4)
  return c * 0.25, (c + 1) * 0.25, r * 0.25, (r + 1) * 0.25
end

-- el marcador dentro de un texto (cada uno tiene también su archivo suelto en el juego)
function QM.Inline(idx, size)
  return ("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:%d|t"):format(idx, size or 14)
end

-- nombre del marcador en el idioma del juego (RAID_TARGET_1 = "Estrella"...)
function QM.Name(idx)
  return _G["RAID_TARGET_" .. idx] or ("#" .. idx)
end

function QM.Enabled() return not (ns.db and ns.db.giverMarks == false) and not ns.Asleep() end

local function npcOf(guid)
  if type(guid) ~= "string" then return nil end
  -- Creature-0-[servidor]-[instancia]-[zona]-[id]-[aparición]
  return tonumber(guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-"))
end
QM._npcOf = npcOf

local function near(a, b)
  if a.i and b.i then
    local dx, dy = a.i[1] - b.i[1], a.i[2] - b.i[2]
    return dx * dx + dy * dy <= NEAR_I * NEAR_I and math.abs((a.i[3] or 0) - (b.i[3] or 0)) < 20
  end
  if a.w and b.w and a.w[1] == b.w[1] and a.w[2] and b.w[2] then
    local dx, dy = a.w[2] - b.w[2], a.w[3] - b.w[3]
    return dx * dx + dy * dy <= NEAR_W * NEAR_W
  end
  return false
end

local function dist(a, b)
  if a.i and b.i then return (a.i[1] - b.i[1]) ^ 2 + (a.i[2] - b.i[2]) ^ 2 end
  if a.w and b.w then return ((a.w[2] - b.w[2]) ^ 2 + (a.w[3] - b.w[3]) ^ 2) * 1e6 end
  return math.huge
end

-- la misión elegida que manda: la de la instancia en la que estás, si tiene; si no, la última
local function focused()
  local QL = ns.QuestLoot
  if not QL then return nil end
  for mid, qid in pairs(QL.focus) do
    if prevFocus[mid] ~= qid then lastMid = mid end
  end
  wipe(prevFocus)
  for mid, qid in pairs(QL.focus) do prevFocus[mid] = qid end
  local here = ns.CurrentInstance and ns.CurrentInstance()
  local mid = (here and QL.focus[here] and here) or (lastMid and QL.focus[lastMid] and lastMid)
  if not mid then mid = next(QL.focus) end
  if not mid then return nil end
  local qid = QL.focus[mid]
  for _, q in ipairs(QL.Quests(mid)) do if q[1] == qid then return q, mid end end
  return nil
end

-- ¿la puedes coger ya? (sin hacer, sin llevarla, de tu bando y tu clase, sin previas pendientes)
local function available(q)
  local QL = ns.QuestLoot
  if QL.Status(q[1]) then return false end
  if QL._forMe and not QL._forMe(q) then return false end
  if QL.Available and not QL.Available(q) then return false end   -- fuera de temporada o sin la profesión
  return #QL.Blockers(q) == 0
end
QM._available = available

-- quién lleva cada marcador
function QM.Update()
  wipe(byNpc); wipe(list)
  local q, mid = focused()
  if q and QM.Enabled() then
    local QL = ns.QuestLoot
    local s = q.start
    if s and (s.w or s.i) then
      if s.kind == "npc" and s.id then
        byNpc[s.id] = 1
        list[1] = { npc = s.id, idx = 1, q = q, name = QL.PlaceName(s) }
      end
      -- los de al lado: de todas las instancias (un mismo PNJ da misiones de varias)
      local cands, seen = {}, {}
      if s.kind == "npc" and s.id then seen[s.id] = true end
      local mids = {}
      for m in pairs(ns.QuestData or {}) do mids[#mids + 1] = m end
      if mid and not (ns.QuestData or {})[mid] then mids[#mids + 1] = mid end
      table.sort(mids)
      for _, m in ipairs(mids) do
        for _, x in ipairs(QL.Quests(m)) do
          local xs = x.start
          if x ~= q and xs and xs.kind == "npc" and xs.id and not seen[xs.id] and near(s, xs) and available(x) then
            seen[xs.id] = true
            cands[#cands + 1] = { npc = xs.id, q = x, d = dist(s, xs), name = QL.PlaceName(xs) }
          end
        end
      end
      table.sort(cands, function(a, b) if a.d ~= b.d then return a.d < b.d end return a.npc < b.npc end)
      -- la estrella es siempre de la elegida (aunque la empiece un objeto): los demás, del 2 en adelante
      for k, c in ipairs(cands) do
        if k + 1 > MAX then break end
        c.idx = k + 1
        byNpc[c.npc] = c.idx
        list[#list + 1] = c
      end
    end
  end
  QM.Scan()
end

-- QL.Refresh llama aquí a menudo: solo se recalcula si cambia la misión elegida, tu bando o tu
-- registro (QUEST_ACCEPTED, QUEST_TURNED_IN...), o la opción
local sig, dirty = nil, true
function QM.Refresh()
  local QL = ns.QuestLoot
  local parts = { tostring(QM.Enabled()), tostring(ns.CurrentInstance and ns.CurrentInstance()) }
  for mid, qid in pairs(QL and QL.focus or {}) do parts[#parts + 1] = mid .. "=" .. qid end
  table.sort(parts)
  local now = table.concat(parts, ",")
  if now == sig and not dirty then return end
  sig, dirty = now, false
  QM.Update()
end

-- marcador de un PNJ o de quien da una misión (nil si no lleva)
function QM.ForNpc(id) return id and byNpc[id] or nil end
function QM.ForQuest(q)
  local s = type(q) == "table" and q.start
  return s and s.kind == "npc" and byNpc[s.id] or nil
end
function QM.List() return list end

-- El marcador de banda de verdad: un addon no puede llamar a SetRaidTarget, pero el juego sí deja
-- que un clic tuyo en un botón de acción lance órdenes del chat. «Mostrar en el mapa» lleva estas:
-- /targetexact <nombre> y /tm [exists] !<n> por cada PNJ (los de al lado primero y el tuyo el
-- último, que se queda seleccionado). /cleartarget antes de cada uno y [exists] evitan marcar a
-- otro si no lo encuentra; "!" no quita el marcador si ya lo lleva. Solo si estás en su zona y
-- cerca, y nunca en combate (el juego no deja seleccionar desde un addon en combate).
local MACRO_MAX, NEAR_ME = 255, 0.05
local function okName(n)
  return type(n) == "string" and n ~= "" and not n:find("^#") and not n:find("[\n\r;%[%]]")
end
local function block(name, idx)
  return "/cleartarget\n/targetexact " .. name .. "\n/tm [exists] !" .. idx .. "\n"
end
local function playerAt()
  if not (C_Map and C_Map.GetBestMapForUnit and C_Map.GetPlayerMapPosition) then return nil end
  local ui = ns.Call(C_Map.GetBestMapForUnit, "player")
  local pos = ui and ns.Call(C_Map.GetPlayerMapPosition, ui, "player")
  if not (pos and pos.GetXY) then return nil end
  local ok, x, y = pcall(pos.GetXY, pos)
  if ok and x and y and (x > 0 or y > 0) then return ui, x, y end
end
-- devuelve el texto de la macro y el marcador del PNJ (o nil si no se puede ahora)
function QM.MarkMacro(place)
  if not (place and place.kind == "npc" and place.id and place.w and place.w[2]) then return nil end
  if not QM.Enabled() or (InCombatLockdown and InCombatLockdown()) then return nil end
  local QL = ns.QuestLoot
  local name = QL and QL.PlaceName(place)
  if not okName(name) then return nil end
  local ui, x, y = playerAt()
  if ui ~= place.w[1] or (x - place.w[2]) ^ 2 + (y - place.w[3]) ^ 2 > NEAR_ME * NEAR_ME then return nil end
  local idx = byNpc[place.id] or 1
  local tail = block(name, idx)
  local text = ""
  for _, c in ipairs(list) do
    local cs = c.q and c.q.start
    if c.npc ~= place.id and cs and cs.w and near(place, cs) and okName(c.name)
        and #text + #tail + #block(c.name, c.idx) <= MACRO_MAX then
      text = text .. block(c.name, c.idx)
    end
  end
  text = text .. tail
  if #text > MACRO_MAX then return nil end
  return text, idx
end

-- Además, sin pulsar nada: SetRaidTarget es una función protegida en Forever y un addon no puede
-- llamarla por su cuenta. Así que este icono es nuestro, igual que el del juego, encima de la placa de nombre
-- del PNJ (solo lo ves tú). Hace falta ver las placas de los PNJ amistosos (Mayús+V, o en
-- Opciones > Nombres del juego); dentro de las instancias el juego no deja tocar sus placas.
local ICON_SIZE = 30
local badges = {}      -- placa de nombre -> marco con el icono
local spare = {}

local function badgeFor(plate)
  local b = badges[plate]
  if b then return b end
  b = table.remove(spare)
  if not b then
    b = CreateFrame("Frame", nil, UIParent)
    b:SetSize(ICON_SIZE, ICON_SIZE)
    b.icon = b:CreateTexture(nil, "OVERLAY")
    b.icon:SetAllPoints()
    b.icon:SetTexture(QM.TEX)
  end
  b:SetParent(plate)
  b:ClearAllPoints()
  b:SetPoint("BOTTOM", plate, "TOP", 0, 2)
  b:SetFrameLevel((plate:GetFrameLevel() or 1) + 10)
  badges[plate] = b
  return b
end

local function drop(plate)
  local b = badges[plate]
  if not b then return end
  b:Hide()
  b:SetParent(UIParent)
  b:ClearAllPoints()
  badges[plate] = nil
  spare[#spare + 1] = b
end

local function plateOf(unit)
  if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
  local plate = Call(C_NamePlate.GetNamePlateForUnit, unit)
  if not plate or (plate.IsForbidden and plate:IsForbidden()) then return nil end
  return plate
end

-- pone (o quita) el icono sobre la placa de una unidad que se ve ahora
local function mark(unit)
  if not unit then return end
  local plate = plateOf(unit)
  if not plate then return end
  local id = not Call(UnitIsPlayer, unit) and npcOf(Call(UnitGUID, unit)) or nil
  local want = QM.Enabled() and id and byNpc[id] or nil
  if not want then drop(plate) return end
  local b = badgeFor(plate)
  b.icon:SetTexCoord(QM.Coords(want))
  b.idx = want
  b:Show()
end
QM._mark = mark

function QM.Scan()
  if C_NamePlate and C_NamePlate.GetNamePlates then
    local seen = {}
    for _, p in ipairs(Call(C_NamePlate.GetNamePlates) or {}) do
      local ok, unit = pcall(function() return p.namePlateUnitToken or (p.UnitFrame and p.UnitFrame.unit) end)
      if ok and type(unit) == "string" and not ns.IsSecret(unit) then seen[p] = true; mark(unit) end
    end
    for plate in pairs(badges) do if not seen[plate] then drop(plate) end end
  end
end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "NAME_PLATE_UNIT_ADDED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_ENTERING_WORLD",
  "QUEST_ACCEPTED", "QUEST_TURNED_IN", "PLAYER_LEVEL_UP" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event, unit)
  if ns.Asleep() then   -- en campo de batalla y arena, nada sobre las barras
    for plate in pairs(badges) do drop(plate) end
    return
  end
  if event == "NAME_PLATE_UNIT_ADDED" then mark(unit)
  elseif event == "NAME_PLATE_UNIT_REMOVED" then
    local plate = plateOf(unit)
    if plate then drop(plate) end
  elseif event == "QUEST_ACCEPTED" or event == "QUEST_TURNED_IN" or event == "PLAYER_LEVEL_UP" then
    dirty = true   -- cambian las que puedes coger
    QM.Refresh()
  else QM.Scan() end
end)

-- para las pruebas
QM._badges = badges
QM._dirty = function() dirty = true end
