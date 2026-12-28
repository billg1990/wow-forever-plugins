-- Dungeon Maps · ventana flotante para seguir las misiones de una mazmorra
-- Fuera de la ventana del addon, se mueve arrastrando la cabecera y recuerda su sitio. Lista las
-- misiones de la mazmorra que son para ti: primero las que llevas (con sus objetivos del registro),
-- luego las que puedes coger y las que aún no (con el candado y la previa que falta). Las cadenas
-- van juntas: una cabecera con su primera misión y cuántas van hechas, y debajo sus pasos
-- numerados, sangrados y unidos por una línea; el paso que toca, resaltado. Las hechas se
-- pliegan en una línea al pie que las muestra u oculta. Si no caben, la lista se desplaza (rueda
-- y barra de ámbar). Clic en una misión: el atlas abierto en ella;
-- clic derecho: "Guiarme". Se abre con el botón "Seguir" del panel de misiones y de la lista del libro.

local _, ns = ...
local T = ns.T

local QF = {}
ns.QuestFloat = QF

local W, PAD, HEAD_H = 280, 14, 30
local ROW, OBJ = 20, 15
local MAX_H = 520          -- alto máximo de la ventana; más misiones, con la barra de desplazamiento
local INK_SOFT = { 0.86, 0.83, 0.76 }
local INK_DONE = { 0.35, 0.95, 0.35 }
local INK_LOCK = { 1, 0.42, 0.3 }
local STEP_X = 16          -- sangría de los pasos de una cadena
local SEC_H = 18           -- rótulo de cada sección
-- la llevas (dorado) o está lista para entregar (verde): barra a la izquierda y velo, como en el panel
local STATE_COLOR = { log = { 1, 0.74, 0.12 }, ready = { 0.36, 0.92, 0.30 } }
-- secciones, en este orden: en tu registro, por coger, aún no, hechas
local SECTIONS = {
  { key = "qf_sec_log", color = { 1, 0.78, 0.25 } },
  { key = "qf_sec_avail", color = { 0.92, 0.88, 0.78 } },
  { key = "qf_sec_locked", color = { 0.95, 0.50, 0.40 } },
  { key = "qf_sec_done", color = { 0.55, 0.55, 0.55 } },
}
-- luz de cada paso en la línea de la cadena: hecho, el que toca y los que vienen
local NODE_TEX = {
  done = "Interface\\RaidFrame\\ReadyCheck-Ready",
  cur = "Interface\\COMMON\\Indicator-Yellow",
  next = "Interface\\COMMON\\Indicator-Gray",
}

local frame, dirty, wait = nil, true, 0
local paint   -- (más abajo)

local function store()
  ns.db = ns.db or {}
  ns.db.questFloat = ns.db.questFloat or {}
  return ns.db.questFloat
end
local function QL() return ns.QuestLoot end

local function tip(owner, title, lines)
  if not GameTooltip then return end
  GameTooltip:SetOwner(owner, "ANCHOR_LEFT")
  GameTooltip:SetText(title, 1, 0.82, 0)
  for _, l in ipairs(lines or {}) do GameTooltip:AddLine(l, 0.85, 0.82, 0.75, true) end
  GameTooltip:Show()
end
local function hideTip() if GameTooltip then GameTooltip:Hide() end end

local function savePos(f)
  local point, _, rel, x, y = f:GetPoint()
  if type(point) == "string" and type(x) == "number" and type(y) == "number" then
    local s = store()
    s.pos = { point, rel or point, math.floor(x + 0.5), math.floor(y + 0.5) }
  end
end

local function placeFrame(f)
  f:ClearAllPoints()
  local p = store().pos
  if type(p) == "table" and type(p[1]) == "string" and type(p[3]) == "number" then
    f:SetPoint(p[1], UIParent, p[2] or p[1], p[3], p[4] or 0)
  else
    f:SetPoint("LEFT", UIParent, "LEFT", 60, 80)
  end
end

-- una fila de misión (botón) o de objetivo (texto)
local function questRow(f, i)
  local r = f.qrows[i]
  if r then return r end
  r = CreateFrame("Button", nil, f.body)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r:SetHeight(ROW)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(17, 17)
  r.icon:SetPoint("LEFT", 0, 0)
  r.lock = r:CreateTexture(nil, "OVERLAY")
  r.lock:SetSize(10, 12)
  r.lock:SetPoint("BOTTOMRIGHT", r.icon, "BOTTOMRIGHT", 3, -1)
  if not ns.SetForeverArt(r.lock, "groupfinder-icon-lock") then r.lock:SetTexture("Interface\\LFGFrame\\UI-LFG-ICON-LOCK") end
  r.fs = r:CreateFontString(nil, "ARTWORK")
  r.fs:SetFont(ns.FONT_TEXT, 12, "")
  r.fs:SetShadowOffset(1, -1)
  r.fs:SetShadowColor(0, 0, 0, 1)
  r.fs:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
  r.fs:SetJustifyH("LEFT")
  r.fs:SetWordWrap(false)
  -- estado: barra a la izquierda y velo que se difumina hacia la derecha
  r.stateTint = r:CreateTexture(nil, "BACKGROUND", nil, 1)
  r.stateTint:SetPoint("TOPLEFT", -4, 0); r.stateTint:SetPoint("BOTTOMLEFT", -4, 0)
  r.stateTint:SetWidth(170)
  r.stateTint:SetColorTexture(1, 1, 1, 1)
  r.stateTint:Hide()
  r.stateBar = r:CreateTexture(nil, "BORDER")
  r.stateBar:SetPoint("TOPLEFT", -4, 0); r.stateBar:SetPoint("BOTTOMLEFT", -4, 0)
  r.stateBar:SetWidth(3)
  r.stateBar:Hide()
  -- cabecera de cadena: banda dorada con su filo a la izquierda y la cuenta a la derecha
  r.bar = r:CreateTexture(nil, "BACKGROUND")
  r.bar:SetAllPoints()
  r.bar:SetColorTexture(0.80, 0.58, 0.36, 0.10)
  r.edge = r:CreateTexture(nil, "BORDER")
  r.edge:SetPoint("TOPLEFT"); r.edge:SetPoint("BOTTOMLEFT")
  r.edge:SetWidth(2)
  r.edge:SetColorTexture(0.80, 0.58, 0.36, 0.75)
  r.count = r:CreateFontString(nil, "ARTWORK")
  r.count:SetFont(ns.FONT_TEXT, 11, "")
  r.count:SetShadowOffset(1, -1)
  r.count:SetShadowColor(0, 0, 0, 1)
  r.count:SetPoint("RIGHT", -4, 0)
  r.count:SetTextColor(0.78, 0.72, 0.62)
  r:SetScript("OnEnter", function(self)
    if self.tip then self.tip(self) end
    if GameTooltip and GameTooltip.AddLine then
      GameTooltip:AddLine(T("qf_row_tip"), 0.55, 0.55, 0.55, true)
      GameTooltip:Show()
    end
  end)
  r:SetScript("OnLeave", hideTip)
  r:SetScript("OnClick", function(self, button)
    if ns.UI and ns.UI.click then ns.UI.click() end
    local mid, q = f.mid, self.q
    if type(q) ~= "table" then return end
    if button == "RightButton" then
      if ns.Atlas and ns.Atlas.OpenQuest then ns.Atlas.OpenQuest(mid, q[1]) end
    else
      QF.ShowAndGuide(mid, q)
    end
  end)
  f.qrows[i] = r
  return r
end

local function lineRow(f, i)
  local l = f.lines[i]
  if l then return l end
  l = f.body:CreateFontString(nil, "ARTWORK")
  l:SetFont(ns.FONT_TEXT, 11, "")
  l:SetShadowOffset(1, -1)
  l:SetShadowColor(0, 0, 0, 1)
  l:SetJustifyH("LEFT")
  l:SetWordWrap(false)
  f.lines[i] = l
  return l
end

-- rótulo de sección: texto pequeño y una raya fina hasta el borde
local function secRow(f, i)
  local s = f.secs[i]
  if s then return s end
  s = {}
  s.fs = f.body:CreateFontString(nil, "ARTWORK")
  s.fs:SetFont(ns.FONT_TEXT, 10, "")
  s.fs:SetShadowOffset(1, -1)
  s.fs:SetShadowColor(0, 0, 0, 1)
  s.fs:SetJustifyH("LEFT")
  s.fs:SetWordWrap(false)
  s.line = f.body:CreateTexture(nil, "BORDER")
  s.line:SetHeight(1)
  s.line:SetPoint("LEFT", s.fs, "RIGHT", 6, 0)
  s.line:SetPoint("RIGHT", f.body, "RIGHT", -2, 0)
  f.secs[i] = s
  return s
end

local function nodeTex(f, i)
  local t = f.nodes[i]
  if t then return t end
  t = f.body:CreateTexture(nil, "ARTWORK")
  t:SetSize(11, 11)
  f.nodes[i] = t
  return t
end

-- línea vertical que une los pasos de una cadena
local function guideLine(f, i)
  local t = f.guides[i]
  if t then return t end
  t = f.body:CreateTexture(nil, "BORDER")
  t:SetWidth(1)
  t:SetColorTexture(1, 0.78, 0.35, 0.35)
  f.guides[i] = t
  return t
end

-- lo que enseña la ventana, por grupos: { quests = {...}, chain = true?, cur = paso que toca }.
-- Primero lo que llevas, luego lo que puedes coger, luego lo bloqueado y al final lo ya hecho;
-- una cadena va donde va el paso que le toca.
local function units(mid)
  local L = QL()
  local list = L.MenuQuests(mid)
  local rootOf, stepOf = L.ChainsOf(mid)
  local groups, order, pos = {}, {}, {}
  for i, q in ipairs(list) do
    local r = rootOf(q[1])
    pos[q] = i
    if not groups[r] then groups[r] = {}; order[#order + 1] = r end
    table.insert(groups[r], q)
  end
  local buckets = { {}, {}, {}, {} }
  local nDone = 0
  for _, r in ipairs(order) do
    local g = groups[r]
    table.sort(g, function(a, b)
      local sa, sb = stepOf(a[1]), stepOf(b[1])
      if sa ~= sb then return sa < sb end
      if (a[2] or 0) ~= (b[2] or 0) then return (a[2] or 0) < (b[2] or 0) end
      return pos[a] < pos[b]
    end)
    local cur, inLog, done = nil, false, 0
    for _, q in ipairs(g) do
      local st = L.Status(q[1])
      if st == "done" then done = done + 1 elseif not cur then cur = q end
      if st == "log" or st == "ready" then inLog = true end
    end
    nDone = nDone + done
    local u = { quests = g, chain = #g >= 2, cur = cur, done = done }
    local b = (not cur and 4) or (inLog and 1) or (#L.Blockers(cur) > 0 and 3) or 2
    table.insert(buckets[b], u)
  end
  return buckets, nDone, #list
end
QF._units = units

---------------------------------------------------------------------------
-- Modo Ruta: las paradas de la ruta (Route.lua) en orden, la que toca resaltada
---------------------------------------------------------------------------
local ROUTE_ROW = ROW + OBJ
local CUR_COLOR = { 1, 0.78, 0.25 }
local ICON_WORK = "Interface\\GossipFrame\\IncompleteQuestIcon"
local PORTAL = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"

local function routeHere(mid)
  local R = ns.Route
  local st = R and R.Active()
  return st ~= nil and st.mid == mid
end

local function zoneName(ui)
  local info = C_Map and C_Map.GetMapInfo and ns.Call(C_Map.GetMapInfo, ui)
  return type(info) == "table" and info.name or nil
end

-- debajo de cada parada: la zona y, si es en tu continente, a cuántas yardas
local function whereText(stop)
  local R = ns.Route
  if not stop.w then return T("rt_noplace"), INK_LOCK end
  local text = zoneName(stop.w[1]) or "?"
  local me = R.PlayerSpot()
  local ca, xa, ya = R.World(stop.w)
  -- no "me and R.World(me)": "and" keeps only the first value (the continent)
  local cb, xb, yb
  if me then cb, xb, yb = R.World(me) end
  if ca and cb and ca == cb and xb and yb then
    text = ("%s · %d yd"):format(text, math.floor(math.sqrt((xa - xb) ^ 2 + (ya - yb) ^ 2) + 0.5))
  end
  return text, INK_SOFT
end

-- guiar a una parada: el punto de ruta del juego (y TomTom) con una línea en el chat
local function guideTo(stop, mid)
  local R = ns.Route
  local text = R.StopText(stop, mid)
  if stop.w and QL().Waypoint then QL().Waypoint(stop.w, text) else ns.Print("%s (%s)", text, T("rt_noplace")) end
end

local function routeRow(f, i)
  local r = f.rrows[i]
  if r then return r end
  r = CreateFrame("Button", nil, f.body)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r:SetHeight(ROUTE_ROW)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.85, 0.45, 0.10)
  r.icon = r:CreateTexture(nil, "ARTWORK")
  r.icon:SetSize(17, 17)
  r.icon:SetPoint("TOPLEFT", 0, -1)
  r.fs = r:CreateFontString(nil, "ARTWORK")
  r.fs:SetFont(ns.FONT_TEXT, 12, "")
  r.fs:SetShadowOffset(1, -1)
  r.fs:SetShadowColor(0, 0, 0, 1)
  r.fs:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 6, -2)
  r.fs:SetPoint("RIGHT", -2, 0)
  r.fs:SetJustifyH("LEFT")
  r.fs:SetWordWrap(false)
  r.sub = r:CreateFontString(nil, "ARTWORK")
  r.sub:SetFont(ns.FONT_TEXT, 10, "")
  r.sub:SetShadowOffset(1, -1)
  r.sub:SetShadowColor(0, 0, 0, 1)
  r.sub:SetPoint("TOPLEFT", r.fs, "BOTTOMLEFT", 0, -2)
  r.sub:SetPoint("RIGHT", -2, 0)
  r.sub:SetJustifyH("LEFT")
  r.sub:SetWordWrap(false)
  -- la que toca: barra dorada a la izquierda y velo
  r.stateTint = r:CreateTexture(nil, "BACKGROUND", nil, 1)
  r.stateTint:SetPoint("TOPLEFT", -4, 0); r.stateTint:SetPoint("BOTTOMLEFT", -4, 0)
  r.stateTint:SetWidth(170)
  if CreateColor and r.stateTint.SetGradient then
    r.stateTint:SetColorTexture(1, 1, 1, 1)
    r.stateTint:SetGradient("HORIZONTAL", CreateColor(CUR_COLOR[1], CUR_COLOR[2], CUR_COLOR[3], 0.28),
      CreateColor(CUR_COLOR[1], CUR_COLOR[2], CUR_COLOR[3], 0))
  else
    r.stateTint:SetColorTexture(CUR_COLOR[1], CUR_COLOR[2], CUR_COLOR[3], 0.12)
  end
  r.stateBar = r:CreateTexture(nil, "BORDER")
  r.stateBar:SetPoint("TOPLEFT", -4, 0); r.stateBar:SetPoint("BOTTOMLEFT", -4, 0)
  r.stateBar:SetWidth(3)
  r.stateBar:SetColorTexture(CUR_COLOR[1], CUR_COLOR[2], CUR_COLOR[3], 1)
  r:SetScript("OnEnter", function(self)
    local stop = self.stop
    if not (stop and GameTooltip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(ns.Route.StopText(stop, f.mid), 1, 0.82, 0)
    if stop.kind == "work" and stop.q then
      for _, o in ipairs(QL().LogObjectives(stop.q[1]) or {}) do
        GameTooltip:AddLine("·  " .. o.text, 0.85, 0.82, 0.75, true)
      end
    end
    if not self.done then GameTooltip:AddLine(T("rt_skip") .. " (" .. (RIGHT_BUTTON_STRING or "clic derecho") .. ")", 0.55, 0.55, 0.55, true) end
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", hideTip)
  r:SetScript("OnClick", function(self, button)
    if ns.UI and ns.UI.click then ns.UI.click() end
    local stop = self.stop
    if not stop then return end
    if button == "RightButton" then
      if not self.done then ns.Route.Skip(stop.key) end
      paint()
    else
      guideTo(stop, f.mid)
    end
  end)
  f.rrows[i] = r
  return r
end

local function hideRoute(f)
  for _, r in ipairs(f.rrows) do r:Hide() end
  if f.endBtn then f.endBtn:Hide() end
  f.foot:SetPoint("BOTTOMRIGHT", -PAD - 2, PAD - 1)
end

-- pinta la ruta; false si no toca (sin ruta de esta mazmorra, en Lista o dentro de la mazmorra)
local function paintRoute(f)
  local R = ns.Route
  if not (R and store().mode == "route" and routeHere(f.mid) and not R.Paused()) then
    hideRoute(f)
    return false
  end
  -- lo de la lista, fuera
  for _, r in ipairs(f.qrows) do r:Hide() end
  for _, l in ipairs(f.lines) do l:Hide() end
  for _, g in ipairs(f.guides) do g:Hide() end
  for _, s in ipairs(f.secs) do s.fs:Hide(); s.line:Hide() end
  for _, n in ipairs(f.nodes) do n:Hide() end
  local L = QL()
  local st = R.Active()
  local map = ns.Maps and ns.Maps[f.mid]
  f.title:SetText(map and ns.MapName(map) or ("#" .. f.mid))
  local stops = R.Stops()
  local done, total = R.DoneCount()
  local secs = R.Total(R.PlayerSpot(), stops)
  f.count:SetText(("%d/%d · %s"):format(done, total, T("rt_eta", math.max(1, math.ceil(secs / 60)))))
  local showDone = store().showDone
  local list = {}
  for i, s in ipairs(stops) do list[#list + 1] = { stop = s, n = done + i } end
  if showDone then
    local n = 0
    for _, k in ipairs(st.order) do
      if st.done[k] or st.skipped[k] then
        n = n + 1
        local id = tonumber(k:match(":(%d+)$") or "")
        list[#list + 1] = { stop = { key = k, kind = k:match("^(%a+)"), q = id and { id } or nil }, n = n, done = true }
      end
    end
  end
  local y = 0
  for i, it in ipairs(list) do
    local r = routeRow(f, i)
    local stop = it.stop
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", f.body, "TOPLEFT", 4, -y)
    r:SetPoint("RIGHT", f.body, "RIGHT", 0, 0)
    r.stop, r.done, r.cur = stop, it.done and true or false, (i == 1 and not it.done) and true or false
    r.icon:SetDesaturated(it.done and true or false)
    r.icon:SetTexCoord(0, 1, 0, 1)
    if stop.kind == "door" then
      r.icon:SetTexture(PORTAL); r.icon:SetTexCoord(0.25, 0.5, 0.5, 0.75)
    elseif stop.kind == "work" then
      r.icon:SetTexture(ICON_WORK)
    elseif stop.q then
      L.QuestIcon(r.icon, stop.q[1])
    else
      r.icon:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    end
    r.fs:SetText(it.n .. ". " .. R.StopText(stop, f.mid))
    local c = it.done and L.DONE_INK or (r.cur and CUR_COLOR) or INK_SOFT
    r.fs:SetTextColor(c[1], c[2], c[3])
    if it.done then
      r.sub:SetText("")
    else
      local wt, wc = whereText(stop)
      r.sub:SetText(wt)
      r.sub:SetTextColor(wc[1], wc[2], wc[3])
    end
    r.stateBar:SetShown(r.cur)
    r.stateTint:SetShown(r.cur)
    r:Show()
    y = y + ROUTE_ROW + 3
  end
  for i = #list + 1, #f.rrows do f.rrows[i]:Hide() end
  f.empty:SetShown(#list == 0)
  if #list == 0 then f.empty:SetText(T("rt_all")); y = 18 end
  -- al pie: hechas (clic: verlas), la nota de nivel y de la entrada, y Terminar
  local notes = {}
  if done > 0 then notes[#notes + 1] = T("rt_done", done) end
  local low = R.Low()
  if low and low.n > 0 then notes[#notes + 1] = T("rt_low", low.n, low.level) end
  if st.mode == "prep" and not R.HasDoor() then notes[#notes + 1] = T("rt_nodoor") end
  f.foot:SetText(table.concat(notes, "  ·  "))
  f.footBtn:SetShown(done > 0)
  f.endBtn:SetLabel(T("rt_end"))
  f.endBtn:Show()
  f.foot:SetPoint("BOTTOMRIGHT", f.endBtn, "BOTTOMLEFT", -6, 0)
  local footH = 24
  local view = math.min(y, MAX_H - HEAD_H - PAD * 2 - footH)
  f.scroll.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD - 8, PAD + footH)
  f:SetSize(W, HEAD_H + PAD + view + footH + PAD)
  f.scroll.SetContentHeight(y)
  f.contentH, f.viewH = y, view
  return true
end

-- el botón Lista / Ruta de la cabecera: sale si hay ruta de esta mazmorra o, sin ruta, se puede hacer una
local function paintModeButton(f)
  local R = ns.Route
  local b = f.modeBtn
  -- con la ruta de otra mazmorra en curso no se ofrece (se perdería sin avisar): el botón Ruta
  -- del atlas sí la cambia
  local can = R and (routeHere(f.mid) or not R.Active())
  if not can then
    b:Hide(); b:SetWidth(1)
    return
  end
  local route = store().mode == "route" and routeHere(f.mid)
  b.fs:SetText(T(route and "rt_mode_list" or "rt_mode_route"))
  b:SetWidth(math.max(24, (b.fs:GetStringWidth() or 30) + 10))
  b:Show()
end

function paint()
  local f = frame
  dirty = false
  if not (f and f:IsShown() and f.mid) then return end
  paintModeButton(f)
  if paintRoute(f) then return end
  local L = QL()
  local mid = f.mid
  local map = ns.Maps and ns.Maps[mid]
  f.title:SetText(map and ns.MapName and ns.MapName(map) or ("#" .. mid))
  local buckets, nDone, total = units(mid)
  f.count:SetText(total > 0 and (nDone .. "/" .. total) or "")
  local showDone = store().showDone

  local y, nq, nl, ng, ns2, nn = 0, 0, 0, 0, 0, 0
  local function line(text, color, indent)
    nl = nl + 1
    local l = lineRow(f, nl)
    l:ClearAllPoints()
    l:SetPoint("TOPLEFT", f.body, "TOPLEFT", indent, -y)
    l:SetPoint("RIGHT", f.body, "RIGHT", -2, 0)
    l:SetText(text)
    l:SetTextColor(color[1], color[2], color[3])
    l:Show()
    y = y + OBJ
  end
  local function row(x)
    nq = nq + 1
    local r = questRow(f, nq)
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", f.body, "TOPLEFT", x, -y)
    r.indent = x
    r:SetPoint("RIGHT", f.body, "RIGHT", 0, 0)
    r.bar:Hide(); r.edge:Hide(); r.stateBar:Hide(); r.stateTint:Hide()
    r.icon:SetDesaturated(false)
    r.count:SetText("")
    r.fs:ClearAllPoints()
    r.fs:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
    r.fs:SetPoint("RIGHT", -2, 0)
    r:Show()
    return r
  end
  -- una misión: su fila y, si la llevas, sus objetivos; n = su paso en la cadena
  local function quest(q, x, n, inChain, isCur)
    local st = L.Status(q[1])
    local objs = (st == "log" or st == "ready") and L.LogObjectives(q[1]) or {}
    local blk = (not st) and L.Blockers(q) or {}
    -- un paso que espera al anterior de su cadena ya se entiende por el orden: sin "Antes: …"
    local why = #blk > 0 and (not inChain or isCur)
    local r = row(x)
    L.QuestIcon(r.icon, q[1])
    local cr, cg, cb = L.LevelColor((q[2] or 0) > 0 and q[2] or nil)
    if st == "done" then cr, cg, cb = L.DONE_INK[1], L.DONE_INK[2], L.DONE_INK[3] end
    cr, cg, cb = L.Tint(q, cr, cg, cb)
    local locked = #blk > 0
    r.icon:SetAlpha(locked and 0.6 or 1)
    if locked then r.icon:SetDesaturated(true); cr, cg, cb = cr * 0.7, cg * 0.7, cb * 0.7 end
    r.lock:SetShown(locked)
    local lvl = (q[2] or 0) > 0 and ("[" .. q[2] .. "] ") or ""
    -- misión de Forever: el logo de Forever delante, como en el panel
    r.fs:SetText((L.IsForever(q) and L.ForeverMark(13) or "") .. (n and (n .. ". ") or "") .. lvl .. L.Title(q))
    r.fs:SetTextColor(cr, cg, cb)
    -- la llevas o está lista: su color de estado (el paso que toca de una cadena lo dice su luz)
    local sc = STATE_COLOR[st or ""]
    if sc then
      r.stateBar:SetColorTexture(sc[1], sc[2], sc[3], 1)
      if CreateColor and r.stateTint.SetGradient then
        r.stateTint:SetGradient("HORIZONTAL", CreateColor(sc[1], sc[2], sc[3], 0.28), CreateColor(sc[1], sc[2], sc[3], 0))
      else
        r.stateTint:SetColorTexture(sc[1], sc[2], sc[3], 0.12)
      end
      r.stateBar:Show(); r.stateTint:Show()
    end
    r.state = st
    r.q, r.tip, r.head = q, L.QuestTip(q), nil
    y = y + ROW
    local ox = x + 23
    for _, o in ipairs(objs) do
      line((o.finished and "|TInterface\\RaidFrame\\ReadyCheck-Ready:11|t " or "·  ") .. o.text,
        o.finished and INK_DONE or INK_SOFT, ox)
    end
    if st == "ready" then line(T("ql_ready"), INK_DONE, ox) end
    if why then line(T("ql_locked_sub", L.Title(blk[1])) .. (#blk > 1 and (" (+" .. (#blk - 1) .. ")") or ""), INK_LOCK, ox) end
  end
  local function section(b)
    ns2 = ns2 + 1
    local sec = secRow(f, ns2)
    local c = SECTIONS[b].color
    sec.fs:ClearAllPoints()
    sec.fs:SetPoint("TOPLEFT", f.body, "TOPLEFT", 0, -(y + 3))
    sec.fs:SetText(T(SECTIONS[b].key))
    sec.fs:SetTextColor(c[1], c[2], c[3])
    sec.line:SetColorTexture(c[1], c[2], c[3], 0.35)
    sec.fs:Show(); sec.line:Show()
    sec.bucket = b
    y = y + SEC_H
  end
  local function node(kind, rowY)
    nn = nn + 1
    local t = nodeTex(f, nn)
    t:SetTexture(NODE_TEX[kind])
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", f.body, "TOPLEFT", 1, -(rowY + (ROW - 11) / 2))
    t.kind = kind
    t:Show()
  end
  for b, list in ipairs(buckets) do
    if b < 4 or showDone then
      local headed = false
      for _, u in ipairs(list) do
        -- los pasos hechos de una cadena a medias solo con "Ver hechas"
        local steps = {}
        for _, q in ipairs(u.quests) do
          if showDone or L.Status(q[1]) ~= "done" then steps[#steps + 1] = q end
        end
        if not headed then section(b); headed = true end
        do
          if u.chain then
            local cur = u.cur or u.quests[#u.quests]
            local r = row(0)
            r.bar:Show(); r.edge:Show()
            L.QuestIcon(r.icon, cur[1])
            r.icon:SetAlpha(1)
            r.lock:Hide()
            r.fs:ClearAllPoints()
            r.fs:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
            r.fs:SetPoint("RIGHT", r.count, "LEFT", -6, 0)
            r.fs:SetText((L.IsForever(cur) and L.ForeverMark(13) or "") .. L.Title(u.quests[1]))
            if u.cur then r.fs:SetTextColor(1, 0.82, 0) else r.fs:SetTextColor(L.DONE_INK[1], L.DONE_INK[2], L.DONE_INK[3]) end
            r.count:SetText(u.done .. "/" .. #u.quests)
            local g, title = u.quests, L.Title(u.quests[1])
            r.q, r.head = cur, true
            r.tip = function(self)
              if not GameTooltip then return end
              GameTooltip:SetOwner(self, "ANCHOR_LEFT")
              GameTooltip:SetText(title, 1, 0.82, 0)
              GameTooltip:AddLine(T("ql_chain_sub", u.done, #g), 0.85, 0.82, 0.75)
              for i, q in ipairs(g) do
                local st = L.Status(q[1])
                local c = (st == "done" and { 0.55, 0.55, 0.55 }) or (q == u.cur and { 1, 0.82, 0 }) or { 0.8, 0.8, 0.8 }
                GameTooltip:AddLine(i .. ". " .. L.Title(q), c[1], c[2], c[3])
              end
            end
            y = y + ROW + 1
            local top = y
            for _, q in ipairs(steps) do
              local n
              for i, x in ipairs(g) do if x == q then n = i end end
              local rowY = y
              quest(q, STEP_X, n, true, q == u.cur)
              node((L.Status(q[1]) == "done" and "done") or (q == u.cur and "cur") or "next", rowY)
              y = y + 2
            end
            -- la línea que une los pasos, del pie de la cabecera al último
            ng = ng + 1
            local gl = guideLine(f, ng)
            gl:ClearAllPoints()
            gl:SetPoint("TOPLEFT", f.body, "TOPLEFT", 6, -top)
            gl:SetHeight(math.max(1, y - top - 6))
            gl:Show()
            y = y + 4
          else
            quest(u.quests[1], 0)
            y = y + 3
          end
        end
      end
    end
  end
  for i = nq + 1, #f.qrows do f.qrows[i]:Hide() end
  for i = nl + 1, #f.lines do f.lines[i]:Hide() end
  for i = ng + 1, #f.guides do f.guides[i]:Hide() end
  for i = ns2 + 1, #f.secs do f.secs[i].fs:Hide(); f.secs[i].line:Hide() end
  for i = nn + 1, #f.nodes do f.nodes[i]:Hide() end
  f.empty:SetShown(nq == 0)
  if nq == 0 then
    f.empty:SetText(nDone > 0 and T("qf_all_done") or T("qf_none"))
    y = 18
  end
  -- al pie: las hechas (clic: mostrarlas u ocultarlas)
  f.foot:SetText(nDone > 0 and T(showDone and "qf_hide_done" or "qf_show_done", nDone) or "")
  f.footBtn:SetShown(nDone > 0)
  local footH = nDone > 0 and 18 or 0
  -- la ventana crece con la lista hasta MAX_H; lo que no cabe, con la barra de desplazamiento
  local view = math.min(y, MAX_H - HEAD_H - PAD * 2 - footH)
  f.scroll.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD - 8, PAD + footH)
  f:SetSize(W, HEAD_H + PAD + view + footH + PAD)
  f.scroll.SetContentHeight(y)
  f.contentH, f.viewH = y, view
end

local function build()
  local f = CreateFrame("Frame", "DungeonMapsQuestFloat", UIParent)
  f:SetSize(W, 120)
  f:SetFrameStrata("MEDIUM")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePos(self) end)
  f:Hide()
  if QL().DropBack then QL().DropBack(f) end
  -- cabecera: la del seguimiento de escenarios de Forever, con el nombre y la cuenta
  f.head = f:CreateTexture(nil, "ARTWORK")
  f.head:SetPoint("TOPLEFT", 6, -6); f.head:SetPoint("TOPRIGHT", -6, -6)
  f.head:SetHeight(HEAD_H)
  if not ns.SetForeverArt(f.head, "evergreen-scenario-trackerheader") then f.head:SetColorTexture(0.13, 0.11, 0.09, 0.92) end
  f.icon = f:CreateTexture(nil, "OVERLAY")
  f.icon:SetSize(18, 18)
  f.icon:SetPoint("LEFT", f.head, "LEFT", 10, 0)
  if not ns.SetForeverArt(f.icon, "questlog-tab-icon-quest") then f.icon:SetTexture("Interface\\GossipFrame\\AvailableQuestIcon") end
  f.title = f:CreateFontString(nil, "OVERLAY")
  f.title:SetFont(ns.FONT_TITLE or ns.FONT_TEXT, 14, "")
  f.title:SetShadowOffset(1, -1)
  f.title:SetShadowColor(0, 0, 0, 1)
  f.title:SetTextColor(1, 0.82, 0)
  f.title:SetJustifyH("LEFT")
  f.title:SetWordWrap(false)
  f.title:SetPoint("LEFT", f.icon, "RIGHT", 6, 0)
  f.count = f:CreateFontString(nil, "OVERLAY")
  f.count:SetFont(ns.FONT_TEXT, 11, "")
  f.count:SetTextColor(0.75, 0.70, 0.62)
  -- X para dejar de seguir
  local ok, x = false, nil
  if UIPanelCloseButton or (C_Texture and C_Texture.GetAtlasInfo) then
    ok, x = pcall(CreateFrame, "Button", nil, f, "UIPanelCloseButton")
  end
  if not ok or not x then
    x = CreateFrame("Button", nil, f)
    x:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    x:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    x:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
  end
  x:SetSize(22, 22)
  x:SetPoint("RIGHT", f.head, "RIGHT", -4, 0)
  x:SetScript("OnClick", function() QF.Hide() end)
  x:SetScript("OnEnter", function(self) tip(self, T("qf_close"), {}) end)
  x:SetScript("OnLeave", hideTip)
  f.close = x
  f.count:SetPoint("RIGHT", x, "LEFT", -4, 0)
  -- Lista / Ruta: lo que no es el modo de ahora
  f.modeBtn = CreateFrame("Button", nil, f)
  f.modeBtn:SetHeight(18)
  f.modeBtn:SetPoint("RIGHT", f.count, "LEFT", -6, 0)
  f.modeBtn.fs = f.modeBtn:CreateFontString(nil, "OVERLAY")
  f.modeBtn.fs:SetFont(ns.FONT_TEXT, 11, "")
  f.modeBtn.fs:SetShadowOffset(1, -1)
  f.modeBtn.fs:SetShadowColor(0, 0, 0, 1)
  f.modeBtn.fs:SetTextColor(1, 0.82, 0.45)
  f.modeBtn.fs:SetPoint("CENTER")
  f.modeBtn.hl = f.modeBtn:CreateTexture(nil, "HIGHLIGHT")
  f.modeBtn.hl:SetAllPoints()
  f.modeBtn.hl:SetColorTexture(1, 0.85, 0.45, 0.14)
  f.modeBtn:SetScript("OnClick", function()
    if ns.UI and ns.UI.click then ns.UI.click() end
    local s = store()
    if s.mode == "route" and routeHere(f.mid) then
      s.mode = "list"
    else
      local R = ns.Route
      if routeHere(f.mid) or (R and R.Start(f.mid)) then s.mode = "route" end
    end
    paint()
  end)
  f.modeBtn:SetScript("OnEnter", function(self) tip(self, T("rt_button"), { T("rt_tip") }) end)
  f.modeBtn:SetScript("OnLeave", hideTip)
  f.modeBtn:Hide()
  f.title:SetPoint("RIGHT", f.modeBtn, "LEFT", -6, 0)
  -- la cabecera también arrastra la ventana (y su ayuda lo cuenta)
  f.grip = CreateFrame("Frame", nil, f)
  f.grip:SetPoint("TOPLEFT", f.head, "TOPLEFT"); f.grip:SetPoint("BOTTOMRIGHT", x, "BOTTOMLEFT")
  f.grip:EnableMouse(true)
  f.grip:RegisterForDrag("LeftButton")
  f.grip:SetScript("OnDragStart", function() f:StartMoving() end)
  f.grip:SetScript("OnDragStop", function() f:StopMovingOrSizing(); savePos(f) end)
  f.grip:SetScript("OnEnter", function(self) tip(self, T("qf_title"), { T("qf_drag_tip") }) end)
  f.grip:SetScript("OnLeave", hideTip)

  -- la lista va en un panel con desplazamiento (el mismo del atlas: rueda y barra de ámbar)
  f.scroll = ns.Atlas.ScrollPanel(f)
  f.scroll.frame:SetPoint("TOPLEFT", f, "TOPLEFT", PAD, -(HEAD_H + PAD - 4))
  f.scroll.frame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -PAD - 8, PAD)
  f.body = f.scroll.child
  f.body:SetWidth(W - PAD * 2 - 8)
  f.qrows, f.lines, f.guides, f.secs, f.nodes, f.rrows = {}, {}, {}, {}, {}, {}
  f.empty = f.body:CreateFontString(nil, "ARTWORK")
  f.empty:SetFont(ns.FONT_TEXT, 12, "")
  f.empty:SetTextColor(INK_SOFT[1], INK_SOFT[2], INK_SOFT[3])
  f.empty:SetPoint("TOPLEFT", 2, 0)
  f.empty:SetPoint("RIGHT", -2, 0)
  f.empty:SetJustifyH("LEFT")
  f.foot = f:CreateFontString(nil, "ARTWORK")
  f.foot:SetFont(ns.FONT_TEXT, 11, "")
  f.foot:SetTextColor(0.65, 0.60, 0.52)
  f.foot:SetPoint("BOTTOMLEFT", PAD + 2, PAD - 1)
  f.foot:SetPoint("BOTTOMRIGHT", -PAD - 2, PAD - 1)
  f.foot:SetJustifyH("LEFT")
  f.footBtn = CreateFrame("Button", nil, f)
  f.footBtn:SetPoint("TOPLEFT", f.foot, "TOPLEFT", -2, 3); f.footBtn:SetPoint("BOTTOMRIGHT", f.foot, "BOTTOMRIGHT", 2, -3)
  f.footBtn:SetScript("OnClick", function()
    if ns.UI and ns.UI.click then ns.UI.click() end
    local s = store()
    s.showDone = not s.showDone
    paint()
  end)
  f.footBtn:SetScript("OnEnter", function() f.foot:SetTextColor(1, 0.85, 0.55) end)
  -- Terminar ruta (solo en modo Ruta)
  f.endBtn = QL().RedButton(f, 18)
  f.endBtn:SetPoint("BOTTOMRIGHT", -PAD, PAD - 4)
  f.endBtn:SetScript("OnClick", function()
    if ns.UI and ns.UI.click then ns.UI.click() end
    if ns.Route then ns.Route.Stop() end
    store().mode = "list"
    paint()
  end)
  f.endBtn:Hide()
  f.footBtn:SetScript("OnLeave", function() f.foot:SetTextColor(0.65, 0.60, 0.52) end)

  f:SetScript("OnUpdate", function(_, elapsed)
    wait = wait - (elapsed or 0)
    if dirty and wait <= 0 and not ns.Asleep() then wait = 0.25; paint() end
  end)
  placeFrame(f)
  return f
end

-- clic en una misión: en el mapa y, a la vez, la flecha de TomTom hasta allí. Fuera de la
-- mazmorra, el mapa del juego en su zona con la marca de la misión; dentro, el plano de la mazmorra
-- centrado en la marca (TomTom no funciona dentro de las instancias). Sin sitio conocido (o ya
-- hecha), su ficha en el atlas.
function QF.ShowAndGuide(mid, q)
  local L = QL()
  local t = L.GuideTarget(q, mid)
  local A = ns.Atlas
  if not t then
    if A and A.OpenQuest then A.OpenQuest(mid, q[1]) end
    return "page"
  end
  if t.inside then
    L.Guide(q, mid, function(pt) if A and A.ShowOnMap then A.ShowOnMap(mid, q[1], pt) end end)
    return "inside"
  end
  -- TomTom (o, sin él, el punto de ruta del juego) y el mapa del juego con la marca
  L.Guide(q, mid)
  if ns.QuestPin and ns.QuestPin.Show(q, nil, nil, true) then
    if ns.Options and ns.Options.IsShown() then ns.Options.Close() end
  end
  return "world"
end

-- seguir las misiones de una mazmorra (abre la ventana)
function QF.Show(mid)
  if not mid then return end
  frame = frame or build()
  frame.mid = mid
  store().mid = mid
  frame:Show()
  dirty = true
  paint()
  return frame
end

-- abrir en modo Ruta (y empezar la ruta de esta mazmorra si no es la que va)
function QF.ShowRoute(mid)
  if not mid then return end
  local R = ns.Route
  local ok = R and (routeHere(mid) or R.Start(mid))
  QF.Show(mid)
  store().mode = ok and "route" or "list"
  paint()
  return frame
end

function QF.Mode() return store().mode or "list" end
function QF.SetMode(mode)
  store().mode = mode
  if frame then paint() end
end

function QF.Hide()
  if frame then frame:Hide() end
  store().mid = nil
  hideTip()
  if ns.QuestLoot and ns.QuestLoot.Refresh then ns.QuestLoot.Refresh() end
end

-- botón "Seguir": abre la ventana con esta mazmorra, o la cierra si ya la seguía
function QF.Toggle(mid)
  if QF.Tracking(mid) then QF.Hide() return false end
  QF.Show(mid)
  if ns.QuestLoot and ns.QuestLoot.Refresh then ns.QuestLoot.Refresh() end
  return true
end

function QF.Tracking(mid)
  return frame ~= nil and frame:IsShown() and frame.mid == mid and mid ~= nil
end

function QF.Refresh() dirty = true end
ns.On("ROUTE_CHANGED", function() dirty = true end)
function QF.Frame() return frame end
QF._paint = paint

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "QUEST_ACCEPTED",
  "PLAYER_LEVEL_UP", "QUEST_DATA_LOAD_RESULT" }) do
  pcall(ev.RegisterEvent, ev, e)
end
ev:SetScript("OnEvent", function(_, event)
  -- al entrar, vuelve a abrirse la que seguías
  if event == "PLAYER_ENTERING_WORLD" and not frame then
    local mid = ns.db and ns.db.questFloat and ns.db.questFloat.mid
    if mid and ns.Maps and ns.Maps[mid] then QF.Show(mid) end
  end
  dirty = true
end)
