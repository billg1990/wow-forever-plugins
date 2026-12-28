-- Dungeon Maps · pestañas de los conjuntos de tier y de la llave de Onyxia
-- "Tier": las piezas de cada tier (0, 0.5, 1, 2 y 3) de la clase elegida (por defecto la tuya), con su
-- icono, su ayuda del juego y de dónde sale cada una; al lado, la cadena de misiones del Tier 0.5 de
-- esa clase, paso a paso. "Onyxia": la cadena del Amuleto Fuego de Dragón de la Alianza y la de la
-- Horda, con la de tu bando primero. Datos en Data/TierSets.lua (tools/find_tier_sets.py, de
-- cMaNGOS y de las tablas del cliente); nombres de objetos y misiones, los del juego.

local _, ns = ...
local T, Call = ns.T, ns.Call

local TS = {}
ns.Tiers = TS

local CLASSES = { "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID" }
local CLASS_TEX = "Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"
local SLOT_GLOBAL = { HEAD = "INVTYPE_HEAD", SHOULDER = "INVTYPE_SHOULDER", CHEST = "INVTYPE_CHEST",
  WRIST = "INVTYPE_WRIST", HANDS = "INVTYPE_HAND", WAIST = "INVTYPE_WAIST", LEGS = "INVTYPE_LEGS",
  FEET = "INVTYPE_FEET", RING = "INVTYPE_FINGER" }
local QUALITY = { [2] = { 0.12, 1, 0 }, [3] = { 0, 0.44, 0.87 }, [4] = { 0.64, 0.21, 0.93 }, [5] = { 1, 0.5, 0 } }
local CREST = { "alliancesymbol", "hordesymbol" }
local FACTION_ICON = { "Interface\\FriendsFrame\\PlusManz-Alliance", "Interface\\FriendsFrame\\PlusManz-Horde" }
local GREEN, GOLD, GREY = { 0.45, 0.85, 0.40 }, { 1, 0.82, 0 }, { 0.55, 0.55, 0.55 }
local AMULET = 16309   -- Drakefire Amulet
local RIGHT_W = 410    -- columna de la cadena del T0.5
-- Tiers aún sin confirmar en Forever: van con candado y «Próximamente» (se ven, atenuados).
-- Comprobado contra las tablas del cliente 1.60.1.71139 (Item, ItemSet, QuestV2, Map, DungeonEncounter):
--   T0, T0.5, T1 y T2: todas sus piezas, conjuntos, misiones y mapas están en el cliente.
--   T3: piezas y conjuntos sí, pero las 72 misiones que cambian las fichas de Naxxramas por las piezas
--   (9034-9118) no están en QuestV2; solo las conoce Wowhead Forever (lista al final de Data/TierSets.lua).
-- src: https://wago.tools/db2/QuestV2/csv?build=1.60.1.71139
TS.SOON = { T3 = true }
local LOCK_FILE = "Interface\\LFGFrame\\UI-LFG-ICON-LOCK"

local UI
local built = {}
local pages = {}

---------------------------------------------------------------------------
-- Nombres (el juego por id; si aún no lo tiene, los de Data/TierSets.lua)
---------------------------------------------------------------------------
local function data() return ns.TierSets or { tiers = {}, sets = {}, t05chain = {}, onyxia = {} } end

local function localized(entry)
  if type(entry) ~= "table" then return nil end
  local loc = entry[2] or {}
  return loc[ns.LOCALE] or (ns.LOCALE == "esMX" and loc.esES) or entry[1]
end

local function npcName(id)
  if not id then return "?" end
  local names = data().names or {}
  if id < 0 then
    return localized((names.go or {})[-id]) or (ns.QuestLoot and ns.QuestLoot.LocalName("go", -id, nil)) or ("#" .. -id)
  end
  return localized((names.npc or {})[id]) or (ns.QuestLoot and ns.QuestLoot.LocalName("npc", id, nil)) or ("#" .. id)
end
TS.NpcName = npcName

local asked = {}
local function questTitle(id)
  local CQ = C_QuestLog
  local t = CQ and (Call(CQ.GetTitleForQuestID, id) or Call(CQ.GetQuestInfo, id))
  if (not t or t == "") and CQ and CQ.RequestLoadQuestByID and not asked[id] then
    asked[id] = true
    Call(CQ.RequestLoadQuestByID, id)
  end
  if t and t ~= "" then return t end
  return localized(((data().names or {}).quest or {})[id]) or ("#" .. id)
end
TS.QuestTitle = questTitle

local function itemInfo(id)
  local GI = (C_Item and C_Item.GetItemInfo) or GetItemInfo
  local name, link, quality = Call(GI, id)
  local icon = Call(C_Item and C_Item.GetItemIconByID, id) or Call(GetItemIcon, id)
  if not name then Call(C_Item and C_Item.RequestLoadItemDataByID, id) end
  return name, link, quality, icon or 134400
end

local function itemText(id, n)
  local name = itemInfo(id)
  name = name or ("#" .. id)
  return (n and n > 1) and (name .. " x" .. n) or name
end

local function instName(map)
  local m = map and ns.Maps and ns.Maps[map]
  return m and ns.MapName(m) or nil
end

local function zoneText(zone, inst)
  if inst and instName(inst) then return instName(inst) end
  if type(zone) == "number" then
    local info = C_Map and Call(C_Map.GetMapInfo, zone)
    return info and info.name or nil
  end
  if type(zone) == "string" then
    local z = ((data().names or {}).zone or {})[zone]
    return (type(z) == "table" and (z[ns.LOCALE] or (ns.LOCALE == "esMX" and z.esES))) or zone
  end
  return nil
end

local function myFaction()
  local f = Call(UnitFactionGroup, "player")
  return (f == "Alliance" and 1) or (f == "Horde" and 2) or 0
end

local function myClass()
  local _, file = Call(UnitClass, "player")
  return file
end

local function className(file)
  local names = LOCALIZED_CLASS_NAMES_MALE
  return (type(names) == "table" and names[file]) or (file and (file:sub(1, 1) .. file:sub(2):lower())) or "?"
end

local function classColor(file)
  local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[file]
  return c and { c.r, c.g, c.b } or UI.AMBER
end

local function classCoords(file)
  return (ns.QuestLoot and ns.QuestLoot.ClassCoords and ns.QuestLoot.ClassCoords(file)) or { 0, 1, 0, 1 }
end

local function status(id)
  return ns.QuestLoot and ns.QuestLoot.Status and ns.QuestLoot.Status(id) or nil
end

local function money(c)
  c = math.abs(c or 0)
  if GetCoinTextureString then
    local ok, s = pcall(GetCoinTextureString, c)
    if ok and s then return s end
  end
  return ("%dg %ds %dc"):format(math.floor(c / 10000), math.floor(c / 100) % 100, c % 100)
end

-- la clase elegida en la pestaña (db.tierClass), o la tuya
local function chosenClass()
  local c = ns.db and ns.db.tierClass
  if c and (data().sets or {})[c] then return c end
  return myClass() or "WARRIOR"
end

---------------------------------------------------------------------------
-- De dónde sale una pieza
---------------------------------------------------------------------------
local function pct(p)
  if not p then return "" end
  if p >= 10 then return (" (%d %%)"):format(math.floor(p + 0.5)) end
  if p >= 1 then return (" (%.0f %%)"):format(p) end
  return (" (%.1f %%)"):format(p)
end

-- una línea por fuente; la primera va en la tarjeta y todas en la ayuda
local function sourceText(s)
  local k = s.kind
  if k == "boss" then
    local where = instName(s.map)
    return npcName(s.npc) .. (where and (" · " .. where) or "") .. pct(s.chance)
  elseif k == "object" then
    local where = instName(s.map)
    return npcName(-(s.go or 0)) .. (where and (" · " .. where) or "") .. pct(s.chance)
  elseif k == "trash" then
    if s.npc and (s.n or 1) <= 1 then
      return npcName(s.npc) .. " · " .. (instName(s.map) or "?") .. pct(s.chance)
    end
    return T("tier_src_trash", instName(s.map) or "?") .. pct(s.chance)
  elseif k == "world" then
    if s.npc and (s.n or 1) <= 1 then return npcName(s.npc) .. pct(s.chance) end
    if s.go then return npcName(-s.go) .. pct(s.chance) end
    return T("tier_src_world") .. pct(s.chance)
  elseif k == "quest" then
    return T("tier_src_quest", questTitle(s.quest), npcName(s.npc))
  elseif k == "token" then
    return T("tier_src_token", itemText(s.item, s.n), npcName(s.npc))
  end
  return "?"
end
TS.SourceText = sourceText

-- las fuentes que valen para tu bando (las de misión llevan side)
local function sourcesFor(piece)
  local me, out = myFaction(), {}
  for _, s in ipairs(piece.from or {}) do
    if not (s.side and s.side ~= 0 and me ~= 0 and s.side ~= me) then out[#out + 1] = s end
  end
  if #out == 0 then out = piece.from or {} end
  return out
end

local function pieceTooltip(owner, piece)
  if not GameTooltip then return end
  GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
  local ok = GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, piece.id)
  if not ok then
    local name = itemInfo(piece.id)
    GameTooltip:SetText(name or ("#" .. piece.id), 1, 1, 1)
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(T("tier_drops_from"), UI.AMBER[1], UI.AMBER[2], UI.AMBER[3])
  for _, s in ipairs(sourcesFor(piece)) do
    GameTooltip:AddLine(sourceText(s), 1, 1, 1, true)
    if s.kind == "token" then
      for _, nd in ipairs(s.needs or {}) do
        GameTooltip:AddLine("   + " .. itemText(nd.item, nd.n), 0.8, 0.8, 0.8, true)
      end
      local drops = {}
      for _, d in ipairs(s.drops or {}) do drops[#drops + 1] = npcName(d[1]) .. pct(d[2]) end
      if #drops > 0 then GameTooltip:AddLine(T("tier_token_drops", table.concat(drops, ", ")), 0.75, 0.75, 0.75, true) end
    end
  end
  local map
  for _, s in ipairs(piece.from or {}) do if s.map and ns.Maps and ns.Maps[s.map] then map = s.map break end end
  if map then GameTooltip:AddLine(T("tier_click_atlas", instName(map)), 0.55, 0.85, 0.45, true) end
  GameTooltip:AddLine(T("tier_shift_link"), 0.55, 0.55, 0.55, true)
  GameTooltip:Show()
end

---------------------------------------------------------------------------
-- Piezas
---------------------------------------------------------------------------
local PIECE_H = 50

local function pieceRow(p, i)
  local r = p.rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, p.left)
  r:SetHeight(PIECE_H - 4)
  r:RegisterForClicks("LeftButtonUp")
  r.bg = r:CreateTexture(nil, "BACKGROUND")
  r.bg:SetAllPoints()
  r.bg:SetColorTexture(0.05, 0.04, 0.035, 0.55)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.85, 0.45, 0.08)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(38, 38)
  r.icon:SetPoint("LEFT", 4, 0)
  r.border = r:CreateTexture(nil, "BORDER")   -- filo del color de la calidad, tras el icono
  r.border:SetPoint("TOPLEFT", r.icon, -1, 1); r.border:SetPoint("BOTTOMRIGHT", r.icon, 1, -1)
  r.border:SetColorTexture(1, 1, 1, 0)
  r.slot = UI.label(r, 11, UI.INK_SOFT)
  r.slot:SetPoint("TOPRIGHT", -8, -6)
  r.slot:SetJustifyH("RIGHT")
  r.name = UI.label(r, 14, UI.INK)
  r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 10, -1)
  r.name:SetPoint("TOPRIGHT", r.slot, "TOPLEFT", -8, 1)
  r.name:SetWordWrap(false)
  r.src = UI.label(r, 11, UI.INK_SOFT)
  r.src:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 10, 1)
  r.src:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -8, 5)
  r.src:SetWordWrap(false)
  r:SetScript("OnEnter", function(self) if self.piece then pieceTooltip(self, self.piece) end end)
  r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  r:SetScript("OnClick", function(self)
    local piece = self.piece
    if not piece then return end
    if IsShiftKeyDown and IsShiftKeyDown() then
      local _, link = itemInfo(piece.id)
      if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
      return
    end
    for _, s in ipairs(piece.from or {}) do
      if s.map and ns.Maps and ns.Maps[s.map] and ns.Atlas and ns.Atlas.Show then
        UI.click(); ns.Atlas.Show(s.map) return
      end
    end
  end)
  p.rows[i] = r
  return r
end

local function paintPieces(p)
  local cls = chosenClass()
  local tier = p.tier or "T0"
  local set = ((data().sets or {})[cls] or {})[tier]
  local items = set and set.items or {}
  p.setTitle:SetText(T("tier_" .. tier) .. "  ·  " .. className(cls))
  p.setTitle:SetTextColor(unpack(classColor(cls)))
  local soon = TS.SOON[tier]
  if soon then
    p.setSub:SetText(T("tier_soon_sub"))
    p.setSub:SetTextColor(1, 0.55, 0.25)
  else
    p.setSub:SetText(T("tier_" .. tier .. "_sub"))
    p.setSub:SetTextColor(unpack(UI.INK_SOFT))
  end
  p.setLock:SetShown(soon or false)
  for i, piece in ipairs(items) do
    local r = pieceRow(p, i)
    r.piece = piece
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", p.left, "TOPLEFT", 0, -(i - 1) * PIECE_H)
    r:SetPoint("TOPRIGHT", p.left, "TOPRIGHT", 0, -(i - 1) * PIECE_H)
    local name, _, quality, icon = itemInfo(piece.id)
    r.icon:SetTexture(icon)
    r.name:SetText(name or ("#" .. piece.id))
    local q = QUALITY[quality or 0]
    r.name:SetTextColor(unpack(q or UI.INK))
    r.border:SetColorTexture(q and q[1] or 0, q and q[2] or 0, q and q[3] or 0, q and 0.9 or 0)
    r.slot:SetText(_G[SLOT_GLOBAL[piece.slot] or ""] or piece.slot or "")
    local src = sourcesFor(piece)
    local first = src[1] and sourceText(src[1]) or ""
    if #src > 1 then first = first .. "  (+" .. (#src - 1) .. ")" end
    r.src:SetText(first)
    -- sin confirmar: se ve, pero apagada
    r.icon:SetDesaturated(soon or false)
    r:SetAlpha(soon and 0.55 or 1)
    r:Show()
  end
  for i = #items + 1, #p.rows do p.rows[i]:Hide() end
  p.empty:SetShown(#items == 0)
end

---------------------------------------------------------------------------
-- Pasos de misión (cadena del T0.5 y llave de Onyxia)
---------------------------------------------------------------------------
-- texto de un paso: quién la da y dónde, qué pide y qué da
local function stepLines(st)
  local who
  if st.startItem then who = T("t05_from_item", itemText(st.startItem))
  elseif st.go then who = npcName(-st.go)
  else who = npcName(st.npc) end
  local where = zoneText(st.zone, st.inst)
  local lines = { who .. (where and ("  ·  " .. where) or "") }
  if st.turnin then
    local tw = st.tw and zoneText(st.tw[1]) or (st.tinst and instName(st.tinst))
    lines[#lines + 1] = T("t05_turnin", npcName(st.turnin)) .. (tw and ("  ·  " .. tw) or "")
  end
  local needs = {}
  for _, nd in ipairs(st.needs or {}) do
    if nd.item ~= st.gives then needs[#needs + 1] = itemText(nd.item, nd.n) end
  end
  if #needs > 0 then lines[#lines + 1] = T("t05_needs", table.concat(needs, ", ")) end
  local kill = {}
  for _, k in ipairs(st.kill or {}) do
    kill[#kill + 1] = npcName(k.npc) .. ((k.n or 1) > 1 and (" x" .. k.n) or "")
  end
  if #kill > 0 then lines[#lines + 1] = T("t05_kill", table.concat(kill, ", ")) end
  if st.money and st.money < 0 then lines[#lines + 1] = T("t05_cost", money(st.money)) end
  return lines
end

local STEP_W = 300   -- ancho del texto de un paso (se ajusta al de su columna)

local function stepRow(list, pool, i)
  local r = pool[i]
  if r then return r end
  r = CreateFrame("Button", nil, list.child)
  r.bg = r:CreateTexture(nil, "BACKGROUND")
  r.bg:SetAllPoints()
  r.bg:SetColorTexture(0.05, 0.04, 0.035, 0.55)
  r.fv = r:CreateTexture(nil, "BACKGROUND", nil, 1)    -- paso de clase: un velo de su color abajo
  r.fv:SetPoint("BOTTOMLEFT"); r.fv:SetPoint("BOTTOMRIGHT")
  r.fv:SetHeight(18)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.85, 0.45, 0.08)
  r.num = UI.label(r, 15, UI.AMBER, ns.FONT_TITLE)
  r.num:SetPoint("TOPLEFT", 8, -7)
  r.num:SetWidth(26)
  r.num:SetJustifyH("CENTER")
  r.check = r:CreateTexture(nil, "OVERLAY")
  r.check:SetSize(16, 16)
  r.check:SetPoint("TOPLEFT", 12, -26)
  r.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
  r.title = UI.label(r, 13, UI.INK)
  r.title:SetPoint("TOPLEFT", 40, -7)
  r.body = UI.label(r, 11, UI.INK_SOFT)
  r.body:SetPoint("TOPLEFT", r.title, "BOTTOMLEFT", 0, -3)
  r.body:SetSpacing(2)
  r.icons = {}
  r:SetScript("OnEnter", function(self) if self.tip then self.tip(self) end end)
  r:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  r:SetScript("OnClick", function(self)
    local st = self.step
    if st and st.w and ns.QuestLoot and ns.QuestLoot.Waypoint then
      UI.click()
      ns.QuestLoot.Waypoint(st.w, npcName(st.npc))
    elseif st and st.inst and ns.Atlas and ns.Atlas.Show and ns.Maps and ns.Maps[st.inst] then
      UI.click()
      ns.Atlas.Show(st.inst)
    end
  end)
  pool[i] = r
  return r
end

local function rewardIcon(r, k)
  local b = r.icons[k]
  if b then return b end
  b = CreateFrame("Button", nil, r)
  b:SetSize(22, 22)
  b.tex = b:CreateTexture(nil, "ARTWORK")
  b.tex:SetAllPoints()
  b:SetScript("OnEnter", function(self)
    if not (GameTooltip and self.item) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, self.item)) then
      GameTooltip:SetText(itemText(self.item), 1, 1, 1)
    end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  r.icons[k] = b
  return b
end

-- pinta una lista de pasos { {step=, n=, class=?}, ... } en un panel con desplazamiento
local function paintSteps(list, pool, steps, width)
  local y = 0
  local textW = math.max(120, (width or STEP_W) - 40 - 8)
  for i, e in ipairs(steps) do
    local st = e.step
    local r = stepRow(list, pool, i)
    r.step = st
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", list.child, "TOPLEFT", 0, -y)
    r:SetWidth(width or STEP_W)
    local s = status(st.quest)
    r.num:SetText(e.n)
    r.check:SetShown(s == "done")
    local title = questTitle(st.quest)
    r.title:SetWidth(textW)
    r.title:SetText(title)
    r.title:SetTextColor(unpack((s == "done" and GREY) or ((s == "log" or s == "ready") and GOLD) or UI.INK))
    local lines = stepLines(st)
    if s == "log" then table.insert(lines, 1, "|cffffd100" .. T("ql_inlog") .. "|r")
    elseif s == "ready" then table.insert(lines, 1, "|cff73d966" .. T("ql_ready") .. "|r") end
    if st.alt and #st.alt > 0 then
      local alts = {}
      for _, a in ipairs(st.alt) do alts[#alts + 1] = questTitle(a.quest) end
      lines[#lines + 1] = T("t05_or", table.concat(alts, " / "))
    end
    r.body:SetWidth(textW)
    r.body:SetText(table.concat(lines, "\n"))
    -- premios: iconos debajo del texto
    local rew = {}
    for _, id in ipairs(st.rew or {}) do rew[#rew + 1] = id end
    for _, id in ipairs(st.choice or {}) do rew[#rew + 1] = id end
    local th = (r.title:GetStringHeight() or 16) + 3 + (r.body:GetStringHeight() or 14)
    for k, id in ipairs(rew) do
      local b = rewardIcon(r, k)
      b.item = id
      local _, _, _, icon = itemInfo(id)
      b.tex:SetTexture(icon)
      b:ClearAllPoints()
      b:SetPoint("TOPLEFT", r, "TOPLEFT", 40 + (k - 1) * 26, -(7 + th + 5))
      b:Show()
    end
    for k = #rew + 1, #r.icons do r.icons[k]:Hide() end
    local h = math.ceil(7 + th + (#rew > 0 and 32 or 0) + 9)
    r:SetHeight(h)
    if e.class then
      local c = classColor(e.class)
      r.fv:SetColorTexture(1, 1, 1, 1)
      if CreateColor and r.fv.SetGradient then
        r.fv:SetGradient("VERTICAL", CreateColor(c[1], c[2], c[3], 0.28), CreateColor(c[1], c[2], c[3], 0))
      end
      r.fv:Show()
    else
      r.fv:Hide()
    end
    r.tip = function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(title, 1, 0.82, 0)
      if e.class then GameTooltip:AddLine(T("t05_class_step", className(e.class)), 0.8, 0.8, 0.8) end
      if st.lvl then GameTooltip:AddLine(T("t05_level", st.lvl), 0.8, 0.8, 0.8) end
      if st.w then GameTooltip:AddLine(T("t05_click_waypoint", npcName(st.npc)), 0.55, 0.85, 0.45, true)
      elseif st.inst and ns.Maps and ns.Maps[st.inst] then
        GameTooltip:AddLine(T("tier_click_atlas", instName(st.inst)), 0.55, 0.85, 0.45, true)
      end
      GameTooltip:Show()
    end
    r:Show()
    y = y + h + 4
  end
  for i = #steps + 1, #pool do pool[i]:Hide() end
  list.SetContentHeight(y)
  return y
end
TS._paintSteps = paintSteps

-- la cadena del T0.5 de una clase: los pasos comunes de tu bando, con los de la clase en su sitio
-- (cada uno tras el común que pide, prev, o antes del que abre, next)
function TS.Chain(cls, side)
  local C = data().t05chain or {}
  local me = side or myFaction()
  local function mine(st) return not (st.side and st.side ~= 0 and me ~= 0 and st.side ~= me) end
  local out, after, before = {}, {}, {}
  local function ids(st)
    local t = { [st.quest] = true }
    for _, a in ipairs(st.alt or {}) do t[a.quest] = true end
    return t
  end
  for _, st in ipairs(C[cls] or {}) do
    if mine(st) then
      if st.prev and st.prev > 0 then
        after[st.prev] = after[st.prev] or {}
        table.insert(after[st.prev], st)
      elseif st.next then
        before[st.next] = before[st.next] or {}
        table.insert(before[st.next], st)
      else
        out[#out + 1] = { step = st, class = cls }
      end
    end
  end
  local placed = {}
  for _, st in ipairs(C.common or {}) do
    if mine(st) then
      for q in pairs(ids(st)) do
        for _, x in ipairs(before[q] or {}) do
          if not placed[x] then placed[x] = true; out[#out + 1] = { step = x, class = cls } end
        end
      end
      out[#out + 1] = { step = st }
      for q in pairs(ids(st)) do
        for _, x in ipairs(after[q] or {}) do
          if not placed[x] then placed[x] = true; out[#out + 1] = { step = x, class = cls } end
        end
      end
    end
  end
  -- los de clase que no encajan en ningún común (otro bando), al final
  for _, st in ipairs(C[cls] or {}) do
    if mine(st) and not placed[st] and ((st.prev and st.prev > 0) or st.next) then
      out[#out + 1] = { step = st, class = cls }
    end
  end
  for n, e in ipairs(out) do e.n = n end
  return out
end

---------------------------------------------------------------------------
-- Pestaña "Tier"
---------------------------------------------------------------------------
local function chip(parent, text, onClick)
  local b = CreateFrame("Button", nil, parent)
  b:SetHeight(26)
  b.art = b:CreateTexture(nil, "BACKGROUND")
  b.art:SetAllPoints()
  local fs = UI.label(b, 12, UI.INK_SOFT)
  fs:SetPoint("CENTER", 0, 1)
  fs:SetText(text)
  b:SetWidth((fs:GetStringWidth() or 40) + 26)
  b.fs = fs
  function b.Paint(on)
    local art = on and "common-button-tertiary-selected-small-c60" or (b.hover and "common-button-tertiary-hover-small-c60")
      or "common-button-tertiary-normal-small-c60"
    if not ns.SetForeverArt(b.art, art) then b.art:SetColorTexture(0.2, 0.15, 0.1, on and 0.9 or 0.5) end
    fs:SetTextColor(unpack(on and { 1, 1, 1 } or (b.hover and UI.AMBER) or GOLD))
  end
  b:SetScript("OnEnter", function() b.hover = true; b.Paint(b.on) end)
  b:SetScript("OnLeave", function() b.hover = false; b.Paint(b.on) end)
  b:SetScript("OnClick", function() UI.click(); onClick() end)
  return b
end

local function buildTiers(page)
  local p = { rows = {}, steps = {}, tier = (ns.db and ns.db.tierTab) or "T0" }
  pages.tiers = p
  p.page = page
  -- fila de arriba: las nueve clases (la elegida, con su aro) y los tiers
  local classBar = CreateFrame("Frame", nil, page)
  classBar:SetPoint("TOPLEFT", 0, 0)
  classBar:SetSize(9 * 34, 32)
  p.classBtns = {}
  for i, cls in ipairs(CLASSES) do
    local b = CreateFrame("Button", nil, classBar)
    b:SetSize(30, 30)
    b:SetPoint("LEFT", (i - 1) * 34, 0)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2); b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexture(CLASS_TEX)
    b.icon:SetTexCoord(unpack(classCoords(cls)))
    b.ring = b:CreateTexture(nil, "OVERLAY")
    b.ring:SetPoint("TOPLEFT", -6, 6); b.ring:SetPoint("BOTTOMRIGHT", 6, -6)
    if not ns.SetForeverArt(b.ring, "talents-main-ring-c60") then b.ring:SetColorTexture(1, 0.82, 0, 0.35) end
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints(b.icon)
    b.hl:SetColorTexture(1, 1, 1, 0.15)
    b.cls = cls
    b:SetScript("OnClick", function()
      UI.click()
      ns.db.tierClass = (cls ~= myClass()) and cls or nil
      TS.Refresh()
    end)
    b:SetScript("OnEnter", function(self)
      if not GameTooltip then return end
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      local c = classColor(cls)
      GameTooltip:SetText(className(cls) .. (cls == myClass() and ("  " .. T("tier_your_class")) or ""), c[1], c[2], c[3])
      GameTooltip:AddLine(T("tier_class_tip"), 1, 1, 1, true)
      GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    p.classBtns[i] = b
  end
  p.chips = {}
  local prev
  for _, tier in ipairs(data().tiers or {}) do
    local c = chip(page, T("tier_" .. tier), function()
      p.tier = tier
      ns.db.tierTab = tier
      TS.Refresh()
    end)
    c.tier = tier
    if TS.SOON[tier] then
      -- candado a la derecha del nombre, y en la ayuda «Próximamente»
      c.lock = c:CreateTexture(nil, "OVERLAY")
      c.lock:SetSize(12, 14)
      c.lock:SetPoint("LEFT", c.fs, "RIGHT", 3, 0)
      if not ns.SetForeverArt(c.lock, "groupfinder-icon-lock") then c.lock:SetTexture(LOCK_FILE) end
      c.fs:SetPoint("CENTER", -7, 1)
      c:SetWidth(c:GetWidth() + 16)
      c.soon = true
      c:HookScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:SetText(T("tier_" .. tier) .. " · " .. T("tier_soon"), 1, 0.55, 0.25)
        GameTooltip:AddLine(T("tier_soon_tip"), 1, 1, 1, true)
        GameTooltip:Show()
      end)
      c:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    if prev then c:SetPoint("LEFT", prev, "RIGHT", 4, 0) else c:SetPoint("LEFT", classBar, "RIGHT", 18, 0) end
    prev = c
    p.chips[#p.chips + 1] = c
  end

  -- izquierda: el conjunto elegido
  p.setTitle = UI.label(page, 20, UI.AMBER, ns.FONT_TITLE)
  p.setTitle:SetPoint("TOPLEFT", 0, -44)
  p.setSub = UI.label(page, 11, UI.INK_SOFT)
  p.setSub:SetPoint("TOPLEFT", p.setTitle, "BOTTOMLEFT", 0, -3)
  p.setLock = page:CreateTexture(nil, "OVERLAY")
  p.setLock:SetSize(16, 19)
  p.setLock:SetPoint("LEFT", p.setTitle, "RIGHT", 6, 0)
  if not ns.SetForeverArt(p.setLock, "groupfinder-icon-lock") then p.setLock:SetTexture(LOCK_FILE) end
  p.setLock:Hide()
  p.left = CreateFrame("Frame", nil, page)
  p.left:SetPoint("TOPLEFT", 0, -92)
  p.left:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(RIGHT_W + 24), 0)
  p.empty = UI.label(p.left, 12, UI.INK_SOFT)
  p.empty:SetPoint("TOP", 0, -20)
  p.empty:SetText(T("tier_none"))
  p.empty:Hide()

  -- derecha: la cadena del T0.5 de la clase
  local sep = page:CreateTexture(nil, "ARTWORK")
  sep:SetColorTexture(0.54, 0.42, 0.18, 0.45)
  sep:SetWidth(1)
  sep:SetPoint("TOPRIGHT", page, "TOPRIGHT", -(RIGHT_W + 12), -44)
  sep:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", -(RIGHT_W + 12), 0)
  p.chainTitle = UI.label(page, 18, UI.AMBER, ns.FONT_TITLE)
  p.chainTitle:SetPoint("TOPRIGHT", page, "TOPRIGHT", -10, -44)
  p.chainTitle:SetWidth(RIGHT_W - 10)
  p.chainTitle:SetText(T("t05_title"))
  p.chainSub = UI.label(page, 11, UI.INK_SOFT)
  p.chainSub:SetPoint("TOPLEFT", p.chainTitle, "BOTTOMLEFT", 0, -3)
  p.chainSub:SetWidth(RIGHT_W - 10)
  p.chainSub:SetText(T("t05_intro"))
  local area = CreateFrame("Frame", nil, page)
  area:SetPoint("TOPRIGHT", page, "TOPRIGHT", -10, -92)
  area:SetPoint("BOTTOMLEFT", page, "BOTTOMRIGHT", -RIGHT_W, 0)
  p.list = ns.Atlas.ScrollPanel(page)
  p.list.frame:SetAllPoints(area)
  page:HookScript("OnShow", function() TS.Refresh() end)
end

---------------------------------------------------------------------------
-- Pestaña "Onyxia"
---------------------------------------------------------------------------
local function buildOnyxia(page)
  local p = { cols = {} }
  pages.onyxia = p
  p.page = page
  -- el amuleto, con su ayuda, y lo que es
  local amulet = CreateFrame("Button", nil, page)
  amulet:SetSize(40, 40)
  amulet:SetPoint("TOPLEFT", 0, -2)
  amulet.tex = amulet:CreateTexture(nil, "ARTWORK")
  amulet.tex:SetAllPoints()
  amulet:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if not (GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, AMULET)) then
      GameTooltip:SetText(itemText(AMULET), 1, 1, 1)
    end
    GameTooltip:Show()
  end)
  amulet:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  p.amulet = amulet
  p.title = UI.label(page, 20, UI.AMBER, ns.FONT_TITLE)
  p.title:SetPoint("TOPLEFT", amulet, "TOPRIGHT", 12, 0)
  p.title:SetText(T("ony_title"))
  p.intro = UI.label(page, 12, UI.INK)
  p.intro:SetPoint("TOPLEFT", p.title, "BOTTOMLEFT", 0, -4)
  p.intro:SetSpacing(2)
  p.intro:SetText(T("ony_intro"))
  for side = 1, 2 do
    local col = { pool = {} }
    col.head = CreateFrame("Frame", nil, page)
    col.head:SetHeight(30)
    col.crest = col.head:CreateTexture(nil, "ARTWORK")
    col.crest:SetSize(26, 26)
    col.crest:SetPoint("LEFT", 0, 0)
    if not ns.SetForeverArt(col.crest, CREST[side]) then col.crest:SetTexture(FACTION_ICON[side]) end
    col.name = UI.label(col.head, 17, UI.AMBER, ns.FONT_TITLE)
    col.name:SetPoint("LEFT", col.crest, "RIGHT", 8, 0)
    col.count = UI.label(col.head, 11, UI.INK_SOFT)
    col.count:SetPoint("RIGHT", -10, 0)
    col.area = CreateFrame("Frame", nil, page)
    col.list = ns.Atlas.ScrollPanel(page)
    col.list.frame:SetAllPoints(col.area)
    p.cols[side] = col
  end
  page:HookScript("OnShow", function() TS.Refresh() end)
end

---------------------------------------------------------------------------
-- Pintar
---------------------------------------------------------------------------
local function pageWidth(page)
  local w = page and page:GetWidth() or 0
  return (w and w > 100) and w or 960
end

local function refreshTiers()
  local p = pages.tiers
  if not p then return end
  local cls = chosenClass()
  for _, b in ipairs(p.classBtns) do
    local on = b.cls == cls
    b.ring:SetShown(on)
    b.icon:SetDesaturated(not on)
    b.icon:SetVertexColor(on and 1 or 0.75, on and 1 or 0.75, on and 1 or 0.75)
  end
  p.tier = (ns.db and ns.db.tierTab) or "T0"
  local have = {}
  for _, t in ipairs(data().tiers or {}) do have[t] = true end
  if not have[p.tier] then p.tier = (data().tiers or {})[1] or "T0" end
  for _, c in ipairs(p.chips) do c.on = c.tier == p.tier; c.Paint(c.on) end
  paintPieces(p)
  local steps = TS.Chain(cls)
  p.chainTitle:SetText(T("t05_title") .. "  ·  " .. className(cls))
  paintSteps(p.list, p.steps, steps, RIGHT_W - 18)
end

local function refreshOnyxia()
  local p = pages.onyxia
  if not p then return end
  local _, _, _, icon = itemInfo(AMULET)
  p.amulet.tex:SetTexture(icon)
  local me = myFaction()
  local order = (me == 2) and { 2, 1 } or { 1, 2 }
  local w = pageWidth(p.page)
  local colW = math.floor((w - 24) / 2)
  p.intro:SetWidth(math.max(200, w - 62))
  local top = 54 + math.ceil(p.intro:GetStringHeight() or 16)
  for k, side in ipairs(order) do
    local col = p.cols[side]
    local x = (k - 1) * (colW + 24)
    col.head:ClearAllPoints()
    col.head:SetPoint("TOPLEFT", p.page, "TOPLEFT", x, -top)
    col.head:SetWidth(colW)
    col.name:SetText(T(side == 1 and "ony_alliance" or "ony_horde") .. ((side == me) and ("  " .. T("ony_yours")) or ""))
    col.area:ClearAllPoints()
    col.area:SetPoint("TOPLEFT", p.page, "TOPLEFT", x, -(top + 36))
    col.area:SetPoint("BOTTOMLEFT", p.page, "BOTTOMLEFT", x, 0)
    col.area:SetWidth(colW - 10)
    local steps, done = {}, 0
    for n, st in ipairs((data().onyxia or {})[side] or {}) do
      steps[#steps + 1] = { step = st, n = n }
      if status(st.quest) == "done" then done = done + 1 end
    end
    col.count:SetText(done .. "/" .. #steps)
    paintSteps(col.list, col.pool, steps, colW - 18)
  end
end

function TS.Refresh()
  if not UI then return end
  if pages.tiers and pages.tiers.page:IsShown() then refreshTiers() end
  if pages.onyxia and pages.onyxia.page:IsShown() then refreshOnyxia() end
end

-- se construyen dentro de su pestaña de la ventana (Options.lua)
TS.Builders = {
  tiers = function(page)
    UI = ns.UI
    if built.tiers then return end
    built.tiers = true
    buildTiers(page)
  end,
  onyxia = function(page)
    UI = ns.UI
    if built.onyxia then return end
    built.onyxia = true
    buildOnyxia(page)
  end,
}

-- para las pruebas
function TS._page(id) return pages[id] end
TS.ChosenClass = chosenClass

-- los nombres de objetos y misiones llegan del servidor poco a poco: se repinta (con freno)
local ev = CreateFrame("Frame")
local pending = false
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
ev:RegisterEvent("QUEST_DATA_LOAD_RESULT")
ev:RegisterEvent("QUEST_TURNED_IN")
ev:RegisterEvent("QUEST_ACCEPTED")
ev:SetScript("OnEvent", function()
  if ns.Asleep() then return end   -- campo de batalla o arena
  if pending or not (C_Timer and C_Timer.After) then return end
  pending = true
  C_Timer.After(0.3, function()
    pending = false
    TS.Refresh()
  end)
end)
