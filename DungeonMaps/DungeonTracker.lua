-- Dungeon Maps · rastreador de jefes de la mazmorra
-- Dentro de una mazmorra o banda, un marco de bronce de Forever (heavybronze-frame-background, las
-- escuadras de sus esquinas y la cabecera del rastreador de gestas, evergreen-scenario-trackerheader)
-- con los jefes de la instancia en orden: los derrotados con la marca verde de Forever y apagados, el
-- siguiente en dorado y los demás en blanco, cada uno con su retrato redondo a la derecha, y arriba
-- cuántos van ("2/5"). Bajo la cabecera: el nombre de la instancia y su dificultad, y lo que va de
-- la visita: las muertes del grupo, la experiencia de los bichos (la de las misiones entregadas
-- dentro no cuenta) y el oro ganado (lo de vendedores y comercios no cuenta), y el tiempo: arranca
-- con la primera pelea dentro (prepararse en la puerta no cuenta), sigue en la carrera desde el
-- cementerio y se para al caer el último jefe. Cada jefe muerto lleva su tiempo, "(12:34)".
-- Debajo, aparte y sin contar en el total, los raros de la mazmorra: apagados hasta que se ven,
-- plateados y con aviso (chat y sonido) al ver uno vivo, y con la marca al morir.
-- Una visita sigue al volver a entrar (de fantasma, tras un vendedor) salvo que la acabaras antes
-- de salir, llevaras más de una hora fuera, la reiniciaran o un jefe muerto vuelva a pelear. De
-- fantasma camino del cuerpo, el rastreador sigue a la vista fuera.
-- La idea es la del rastreador de mazmorras de KUI Forever (del mismo autor): se lee lo que da el
-- juego en los objetivos de la mazmorra (C_ScenarioInfo / C_Scenario) y, si no da nada, los jefes
-- de Data/Bosses.lua con los que llevas muertos (Bosses.lua). Clic en un jefe: el atlas abierto en
-- su botín. Clic en la cabecera: se pliega (solo la cabecera); arrastrándola se mueve y se recuerda
-- dónde. La X lo cierra hasta la próxima mazmorra; se reabre con /dmaps rastreador o marcando su casilla
-- en Opciones › Mapa M, donde también se quita del todo.

local _, ns = ...
local T = ns.T

local DT = {}
ns.DungeonTracker = DT

local WIDTH, HEAD_H, ROW_H, PAD = 236, 34, 22, 10
local INFO_H = 44                 -- instancia y dificultad, y la fila de muertes, experiencia y oro
local PORTRAIT = 18               -- retrato del jefe (el de KUI, 15 px, un 20 % más grande)
local CORNER = 22
local RUN_GAP = 3600              -- una hora fuera de la instancia: la próxima vez es otra visita
local AMBER = { 1, 0.82, 0 }
local INK = { 0.93, 0.90, 0.84 }
local INK_DONE = { 0.46, 0.82, 0.40 }
local INK_DIM = { 0.62, 0.58, 0.52 }
local BRONZE = { 0.74, 0.56, 0.30 }
local SILVER = { 0.78, 0.86, 1 }
local CHECK_FILE = "Interface\\RaidFrame\\ReadyCheck-Ready"
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local NO_PORTRAIT = "Interface\\Icons\\INV_Misc_QuestionMark"
local SKULL = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:12:12:0:0|t"
local GOLD_COIN = "|TInterface\\MoneyFrame\\UI-GoldIcon:0:0:2:0|t"
local SILVER_COIN = "|TInterface\\MoneyFrame\\UI-SilverIcon:0:0:2:0|t"
local COPPER_COIN = "|TInterface\\MoneyFrame\\UI-CopperIcon:0:0:2:0|t"
local CLOCK = "|TInterface\\Icons\\INV_Misc_PocketWatch_01:12:12:0:0:64:64:6:58:6:58|t"

local frame, dirty, wait, deathWait, clockWait = nil, true, 0, 0, 0
local rows = {}
local xpLast, moneyLast, merchantOpen
local lastDone        -- jefes muertos que se vieron la última vez, en esta sesión y dentro

local function db() return ns.db or {} end
local function enabled() return db().bossTracker ~= false end
local function isOpen() return db().bossTrackerOpen ~= false end

local function call(f, ...)
  if type(f) ~= "function" then return nil end
  local ok, a, b, c, d, e, g, h, i, j, k = pcall(f, ...)
  if not ok then return nil end
  -- los secretos no salen de aquí: en campo de batalla los GUID del grupo lo son, y usarlos de
  -- clave (r.dead[g]) es convertirlos a texto, un error
  local P = ns.Plain
  return P(a), P(b), P(c), P(d), P(e), P(g), P(h), P(i), P(j), P(k)
end

local function now() return call(GetServerTime) or call(time) or 0 end

-- pieza de Forever, volteada en horizontal y/o en vertical
local function art(tex, name, flipH, flipV)
  local p = ns.ForeverArt and ns.ForeverArt[name]
  if not p then return false end
  local l, r, t, b = p[2], p[3], p[4], p[5]
  if flipH then l, r = r, l end
  if flipV then t, b = b, t end
  tex:SetTexture(p[1])
  tex:SetTexCoord(l, r, t, b)
  return true
end

local function textStyle(fs, font, size)
  fs:SetFont(font or ns.FONT_TEXT, size, "")
  fs:SetShadowOffset(1, -1)
  fs:SetShadowColor(0, 0, 0, 1)
end

---------------------------------------------------------------------------
-- Números: miles separados y el oro con sus monedas
---------------------------------------------------------------------------
local function thousands(v)
  v = math.floor(v or 0)
  local s = call(BreakUpLargeNumbers, v)
  if type(s) == "string" then return s end
  s = tostring(v):reverse():gsub("(%d%d%d)", "%1,"):reverse()
  return (s:gsub("^,", ""))
end
DT.Thousands = thousands

-- oro y plata desde una pieza de oro; por debajo, plata y cobre
local function coins(copper)
  copper = math.max(0, math.floor(copper or 0))
  local g, s = math.floor(copper / 10000), math.floor(copper % 10000 / 100)
  if g > 0 then return thousands(g) .. GOLD_COIN .. " " .. s .. SILVER_COIN end
  if s > 0 then return s .. SILVER_COIN .. " " .. copper % 100 .. COPPER_COIN end
  return copper .. COPPER_COIN
end
DT.Coins = coins

-- 12:34, o 1:02:03 pasada la hora
local function clockText(secs)
  secs = math.max(0, math.floor(secs or 0))
  local h, m, s = math.floor(secs / 3600), math.floor(secs % 3600 / 60), secs % 60
  if h > 0 then return ("%d:%02d:%02d"):format(h, m, s) end
  return ("%d:%02d"):format(m, s)
end
DT.ClockText = clockText

---------------------------------------------------------------------------
-- Datos: los objetivos de jefes del juego y, si no, los de Data/Bosses.lua
---------------------------------------------------------------------------
-- jefes de los objetivos de la mazmorra del juego: { {name, done}, ... } o nil
local function scenarioBosses()
  local CS, CSI = C_Scenario, C_ScenarioInfo
  if not (CS or CSI) then return nil end
  local n
  if CS and CS.GetStepInfo then
    local _, _, count = call(CS.GetStepInfo)
    n = tonumber(count)
  end
  if not n and CSI and CSI.GetScenarioStepInfo then
    local step = call(CSI.GetScenarioStepInfo)
    n = type(step) == "table" and tonumber(step.numCriteria) or nil
  end
  if not n or n <= 0 then return nil end
  local out = {}
  for i = 1, math.min(n, 30) do
    local info
    if CSI and CSI.GetCriteriaInfo then
      local c = call(CSI.GetCriteriaInfo, i)
      if type(c) == "table" then info = c end
    end
    if not info and CS and CS.GetCriteriaInfo then
      local desc, _, completed, _, _, _, _, _, _, _, _, _, weighted = call(CS.GetCriteriaInfo, i)
      if type(desc) == "string" then info = { description = desc, completed = completed, isWeightedProgress = weighted } end
    end
    if info and info.isWeightedProgress ~= true then
      local name = info.description or info.criteriaString
      if type(name) == "string" and name ~= "" then
        out[#out + 1] = { name = name, done = info.completed == true }
      end
    end
  end
  return #out > 0 and out or nil
end

local function norm(s) return (s or ""):lower():gsub("[%s%p]", "") end

local function killedIn(mid, enc)
  if not enc then return false end
  if ns.Bosses.KilledIn then return ns.Bosses.KilledIn(mid, enc) end
  return ns.Bosses.IsKilled(enc)
end

-- la lista que se pinta: { {name, done, mark = jefe de Data/Bosses.lua o nil}, ... }; sin los raros
function DT.Bosses(mid)
  local ours, rare = {}, {}
  for _, m in ipairs(mid and ns.Bosses.List(mid) or {}) do
    if m.kind == "boss" then
      if m.rare then rare[m] = true else ours[#ours + 1] = m end
    end
  end
  table.sort(ours, function(a, b) return (a.order or 999) < (b.order or 999) end)
  local function nameOf(m) return (m.lname and m.lname[ns.LOCALE]) or m.name or "?" end
  local sc = scenarioBosses()
  local out = {}
  if mid == 2981 or mid == 3052 then
    -- Algunos escenarios solo enumeran los objetivos de la fase actual. El
    -- encuentro opcional de Barrow no figura en el logro 62035.
    local done = {}
    for _, b in ipairs(sc or {}) do if b.done then done[norm(b.name)] = true end end
    local lc = (GetLocale and GetLocale()) or "enUS"
    for _, m in ipairs(ours) do
      local alias = ns.Bosses.CriteriaName(m.enc, lc)
      local killed = killedIn(mid, m.enc) or done[norm(nameOf(m))] or done[norm(m.name)]
        or (m.lname and done[norm(m.lname[lc])]) or (alias and done[norm(alias)])
        or done[norm(ns.Bosses.CriteriaName(m.enc, "enUS"))]
      out[#out + 1] = { name = nameOf(m), done = killed or false, mark = m, optional = m.enc == 3488 }
    end
  elseif sc then
    -- los del juego, con su jefe de los datos si el nombre casa (para el botín y el retrato)
    local byName = {}
    for _, m in ipairs(ours) do
      byName[norm(nameOf(m))] = m
      byName[norm(m.name)] = byName[norm(m.name)] or m
    end
    local isRare = {}
    for m in pairs(rare) do isRare[norm(nameOf(m))] = true; isRare[norm(m.name)] = true end
    for _, b in ipairs(sc) do
      if not isRare[norm(b.name)] then
        out[#out + 1] = { name = b.name, done = b.done, mark = byName[norm(b.name)] }
      end
    end
  else
    for _, m in ipairs(ours) do
      out[#out + 1] = { name = nameOf(m), done = killedIn(mid, m.enc), mark = m }
    end
  end
  return out
end

-- clave de un raro en la visita: e<encuentro> para los encuentros raros, c<criatura> para el resto
local function rareKey(m) return m.enc and ("e" .. m.enc) or ("c" .. tostring(m.id or m.name)) end
DT.RareKey = rareKey

-- los raros de la mazmorra, aparte: { {name, done, seen, mark, key, rare = true}, ... }
function DT.Rares(mid, r)
  local out = {}
  if not mid or (ns.db and ns.db.rares == false) then return out end
  local state = r and type(r.rares) == "table" and r.rares or {}
  for _, m in ipairs(ns.Bosses.List(mid)) do
    if m.kind == "rare" or m.rare then
      local key = rareKey(m)
      local done = (m.enc and killedIn(mid, m.enc)) or state[key] == "dead"
      out[#out + 1] = { name = (m.lname and m.lname[ns.LOCALE]) or m.name or "?", done = done and true or false,
        seen = state[key] ~= nil, mark = m, key = key, rare = true }
    end
  end
  return out
end

---------------------------------------------------------------------------
-- La visita: muertes, experiencia y oro desde que entraste (ns.db.bossTrackerRun)
---------------------------------------------------------------------------
-- la experiencia y el oro se leen como cambios de los totales del jugador mientras está dentro
local function readXP()
  local level, xp, max = call(UnitLevel, "player"), call(UnitXP, "player"), call(UnitXPMax, "player")
  if type(level) ~= "number" or type(xp) ~= "number" or type(max) ~= "number" then return nil end
  return { level = level, xp = xp, max = max }
end
local function readMoney()
  local m = call(GetMoney)
  return type(m) == "number" and m or nil
end
local function atLevelCap()
  local level = call(UnitLevel, "player")
  local cap = call(GetMaxPlayerLevel) or MAX_PLAYER_LEVEL
  return type(level) == "number" and type(cap) == "number" and level >= cap
end

-- los del grupo: el jugador y su grupo o banda
local function groupUnits()
  local out = { "player" }
  local n = call(GetNumGroupMembers) or 0
  if call(IsInRaid) then
    for i = 1, math.min(n, 40) do out[#out + 1] = "raid" .. i end
  else
    for i = 1, math.min(math.max(n - 1, 0), 4) do out[#out + 1] = "party" .. i end
  end
  return out
end
local function isDead(u)
  if not call(UnitIsDeadOrGhost, u) then return false end
  return not call(UnitIsFeignDeath, u)
end

-- los muertos de ahora (para no contar los que ya lo estaban al empezar)
local function deadNow()
  local set = {}
  for _, u in ipairs(groupUnits()) do
    local g = call(UnitGUID, u)
    if g and isDead(u) then set[g] = true end
  end
  return set
end

-- la visita de esta instancia. Es otra si cambia la mazmorra o la dificultad (si una de las dos no
-- se sabe, no), si la acabaste antes de salir, si llevabas más de una hora fuera (o sin verla), si
-- un jefe muerto vuelve a pelear dentro (los derrotados se borran: otra copia) o si la acabaste y
-- ahora sus jefes están todos vivos (la reiniciaron)
local function otherDiff(a, b) return (a or 0) > 0 and (b or 0) > 0 and a ~= b end
local function runFor(mid, diff, nDone)
  local r, t = ns.db.bossTrackerRun, now()
  local fresh = type(r) ~= "table" or r.mid ~= mid or otherDiff(r.diff, diff)
    or (r.leftAt and (r.allDone or t - r.leftAt > RUN_GAP))
    or (not r.leftAt and t - (r.seen or 0) > RUN_GAP)
    or (r.allDone and nDone == 0)
    or (lastDone and lastDone > 0 and nDone == 0)
  if fresh then
    r = { v = 2, mid = mid, diff = diff, start = t, xp = 0, questXP = 0, money = 0, deaths = 0, dead = deadNow(),
      kills = {}, rares = {} }
    ns.db.bossTrackerRun = r
    xpLast, moneyLast = readXP(), readMoney()
  else
    if r.leftAt then r.leftAt, r.leftAsGhost = nil, nil end
    if (r.diff or 0) == 0 and diff > 0 then r.diff = diff end
    -- visitas guardadas antes de que el reloj esperase a la primera pelea
    if not r.v then r.v, r.clockStart = 2, r.start end
    r.kills, r.rares = r.kills or {}, r.rares or {}
  end
  r.seen = t
  lastDone = nDone
  return r
end

-- el reloj arranca con la primera pelea (o el primer jefe muerto) de la visita
local function startClock(r)
  if r and not r.clockStart and not r.allDone then r.clockStart = now(); return true end
  return false
end

local function current()
  local r = ns.db and ns.db.bossTrackerRun
  if type(r) ~= "table" then return nil end
  if DT.inside and r.mid == DT.mid then return r end
  if DT.ghostRun and r == DT.ghostRun then return r end
end

function DT.Run() return current() end
-- segundos de la visita: desde la primera pelea hasta ahora, o hasta que cayó el último jefe
function DT.Elapsed(r)
  r = r or current()
  if not (r and r.clockStart) then return 0 end
  return math.max(0, (r.doneAt or now()) - r.clockStart)
end
function DT.MobsXP(r) r = r or current(); return r and math.max(0, (r.xp or 0) - (r.questXP or 0)) or 0 end

local function trackXP()
  local cur, last = readXP(), xpLast
  xpLast = cur
  local r = current()
  if not (cur and last and r) then return false end
  local gained = cur.xp - last.xp
  -- subió de nivel: lo que le quedaba del anterior más lo nuevo
  if cur.level > last.level or gained < 0 then gained = (last.max - last.xp) + cur.xp end
  if gained <= 0 then return false end
  r.xp = (r.xp or 0) + gained
  return true
end

local function trackMoney()
  local cur, last = readMoney(), moneyLast
  moneyLast = cur
  local r = current()
  if not (cur and last and r) or merchantOpen or cur <= last then return false end
  r.money = (r.money or 0) + (cur - last)
  return true
end

-- cuenta cada muerte del grupo una vez (hasta que resucita)
local function trackDeaths()
  local r = current()
  if not r then return false end
  r.dead = type(r.dead) == "table" and r.dead or {}
  local changed = false
  for _, u in ipairs(groupUnits()) do
    local g = call(UnitGUID, u)
    if g then
      if isDead(u) then
        if not r.dead[g] then r.dead[g] = true; r.deaths = (r.deaths or 0) + 1; changed = true end
      elseif r.dead[g] then
        r.dead[g] = nil
      end
    end
  end
  return changed
end
DT.TrackDeaths = trackDeaths

-- un jefe muerto: su tiempo en la visita (seen: visto ya muerto, sin aviso; no se sabe cuándo cayó)
local function onKill(enc, seen)
  local r = current()
  if not (r and enc) then return end
  if not seen then startClock(r) end
  r.kills = r.kills or {}
  if not seen and not r.kills[enc] then r.kills[enc] = now() end
  dirty = true
end
DT.OnKill = onKill

---------------------------------------------------------------------------
-- Raros: el juego dice si una criatura es rara (UnitClassification). Dentro de las mazmorras su
-- nombre suele ser secreto: entonces solo se sabe cuál es si queda un único raro de la mazmorra
-- sin ver (o sin matar, si está muerto).
---------------------------------------------------------------------------
local RARE_CLASS = { rare = true, rareelite = true }

local function announce(name)
  ns.Print(T("rare_found", name))
  if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959, "Master") end
end

function DT.SeeUnit(unit)
  local r = current()
  if not (r and DT.inside and unit) then return false end
  if not RARE_CLASS[call(UnitClassification, unit) or ""] then return false end
  if call(UnitPlayerControlled, unit) then return false end
  local corpse = call(UnitIsDead, unit) and true or false
  local name = call(UnitName, unit)
  local lc = GetLocale and GetLocale() or ""
  local list = DT.Rares(DT.mid, r)
  local hit
  if type(name) == "string" and name ~= "" then
    for _, x in ipairs(list) do
      local m = x.mark
      if m.name == name or (m.lname and m.lname[lc] == name) or m.name:find(name, 1, true) then hit = x break end
    end
  else
    -- sin nombre: vale si solo queda uno posible
    local cands = {}
    for _, x in ipairs(list) do
      if not x.done and (corpse or not x.seen) then cands[#cands + 1] = x end
    end
    if #cands == 1 then hit = cands[1] end
  end
  if not hit then return false end
  r.rares = r.rares or {}
  local was = r.rares[hit.key]
  if corpse then
    if was == "dead" then return false end
    r.rares[hit.key] = "dead"
  else
    if was then return false end
    r.rares[hit.key] = "seen"
    announce(hit.name)
  end
  dirty = true
  return true
end

---------------------------------------------------------------------------
-- Marco
---------------------------------------------------------------------------
local function savePos(f)
  local p, _, rp, x, y = f:GetPoint(1)
  if p then ns.db.bossTrackerPos = { p, rp, x, y } end
end

local function rowTip(self)
  if not (GameTooltip and self.boss) then return end
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  local b, m = self.boss, self.boss.mark
  if b.rare then GameTooltip:SetText(b.name, SILVER[1], SILVER[2], SILVER[3]) else GameTooltip:SetText(b.name, 1, 0.82, 0) end
  if b.rare then GameTooltip:AddLine(T("rare_not_counted"), SILVER[1], SILVER[2], SILVER[3]) end
  if b.done then GameTooltip:AddLine(T("boss_defeated"), 0.6, 0.6, 0.6) end
  if m and m.enc then ns.Bosses.AddTip(m.enc) end
  if self.hasLoot then GameTooltip:AddLine(T("boss_click_loot"), 0.55, 0.85, 0.45, true) end
  GameTooltip:Show()
  if m and ns.BossModel then ns.BossModel.Show(self, m.display, b.rare and "rare" or "boss") end
end

-- retrato redondo con un aro de bronce; sin modelo, la interrogación
local function newPortrait(parent)
  local p = CreateFrame("Frame", nil, parent)
  p:SetSize(PORTRAIT, PORTRAIT)
  p.ring = p:CreateTexture(nil, "ARTWORK", nil, 1)
  p.ring:SetAllPoints()
  p.ring:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 1)
  local rm = p:CreateMaskTexture()
  rm:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  rm:SetAllPoints(p.ring)
  p.ring:AddMaskTexture(rm)
  p.tex = p:CreateTexture(nil, "ARTWORK", nil, 2)
  p.tex:SetPoint("CENTER")
  p.tex:SetSize(PORTRAIT - 2, PORTRAIT - 2)
  local m = p:CreateMaskTexture()
  m:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  m:SetAllPoints(p.tex)
  p.tex:AddMaskTexture(m)
  return p
end

local function setPortrait(p, display, done)
  local shown = false
  if type(display) == "number" and display > 0 and SetPortraitTextureFromCreatureDisplayID then
    shown = pcall(SetPortraitTextureFromCreatureDisplayID, p.tex, display) and true or false
    if shown then p.tex:SetTexCoord(0, 1, 0, 1) end
  end
  if not shown then
    p.tex:SetTexture(NO_PORTRAIT)
    p.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  end
  p.hasPortrait = shown
  p.tex:SetDesaturated((done or not shown) and true or false)
  p.tex:SetAlpha(done and 0.55 or (shown and 1 or 0.7))
  p.ring:SetAlpha(done and 0.6 or 1)
end

local function row(i)
  local r = rows[i]
  if r then return r end
  r = CreateFrame("Button", nil, frame)
  r:SetHeight(ROW_H)
  r.hl = r:CreateTexture(nil, "BACKGROUND")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.80, 0.40, 0.12)
  r.hl:Hide()
  r.num = r:CreateFontString(nil, "OVERLAY")
  textStyle(r.num, ns.FONT_TEXT, 11)
  r.num:SetPoint("LEFT", 2, 0)
  r.num:SetWidth(18)
  r.num:SetJustifyH("RIGHT")
  r.portrait = newPortrait(r)
  r.portrait:SetPoint("RIGHT", -1, 0)
  r.check = r:CreateTexture(nil, "OVERLAY")
  r.check:SetSize(16, 13)
  r.check:SetPoint("RIGHT", r.portrait, "LEFT", -3, 0)
  if not art(r.check, "talents-checkmark-c60") then r.check:SetTexture(CHECK_FILE) end
  r.name = r:CreateFontString(nil, "OVERLAY")
  textStyle(r.name, ns.FONT_TEXT, 12)
  r.name:SetJustifyH("LEFT")
  r.name:SetWordWrap(false)
  r.name:SetPoint("LEFT", r.num, "RIGHT", 6, 0)
  r.name:SetPoint("RIGHT", r.check, "LEFT", -4, 0)
  r:SetScript("OnEnter", function(self) self.hl:Show(); rowTip(self) end)
  r:SetScript("OnLeave", function(self)
    self.hl:Hide()
    if GameTooltip then GameTooltip:Hide() end
    if ns.BossModel then ns.BossModel.Hide(self) end
  end)
  r:SetScript("OnClick", function(self)
    local m = self.boss and self.boss.mark
    local mid = DT.shownMid
    if not (m and self.hasLoot and mid and ns.Atlas) then return end
    ns.Atlas.Show(mid)
    if ns.Atlas.ShowBossLoot then ns.Atlas.ShowBossLoot(m) end
  end)
  rows[i] = r
  return r
end

-- dificultad que merece verse: heroica, mítica o de desafío según el juego (GetDifficultyInfo); la normal
-- de mazmorra y el tamaño fijo de cada banda no dicen nada
local function special(diffID)
  if not (diffID and diffID > 0 and GetDifficultyInfo) then return false end
  local _, _, isHeroic, isChallenge, displayHeroic, displayMythic = call(GetDifficultyInfo, diffID)
  return (isHeroic or isChallenge or displayHeroic or displayMythic) and true or false
end

local function statsTip(self)
  local r = current()
  if not (GameTooltip and r) then return end
  GameTooltip:SetOwner(self, "ANCHOR_LEFT")
  GameTooltip:SetText(T("bt_run"), 1, 0.82, 0)
  local lvl = ns.LevelText(r.mid)
  if lvl then GameTooltip:AddDoubleLine(T("bt_level"), lvl:match("%d.*") or lvl, 0.8, 0.8, 0.8, 1, 1, 1) end
  if r.diffName and r.diffName ~= "" then GameTooltip:AddDoubleLine(T("bt_difficulty"), r.diffName, 0.8, 0.8, 0.8, 1, 1, 1) end
  GameTooltip:AddDoubleLine(T("bt_time"), clockText(DT.Elapsed(r)), 0.8, 0.8, 0.8, 1, 1, 1)
  GameTooltip:AddDoubleLine(T("bt_deaths"), tostring(r.deaths or 0), 0.8, 0.8, 0.8, 1, 1, 1)
  if not atLevelCap() then
    GameTooltip:AddDoubleLine(T("bt_xp"), thousands(DT.MobsXP(r)), 0.8, 0.8, 0.8, 1, 1, 1)
  end
  GameTooltip:AddDoubleLine(T("bt_gold"), coins(r.money), 0.8, 0.8, 0.8, 1, 1, 1)
  GameTooltip:AddLine(T("bt_run_tip"), 0.6, 0.6, 0.6, true)
  GameTooltip:Show()
end

local function build()
  local f = CreateFrame("Frame", "DungeonMapsBossTracker", UIParent)
  frame = f
  f:SetSize(WIDTH, HEAD_H + 40)
  f:SetFrameStrata("MEDIUM")
  f:SetClampedToScreen(true)
  f:SetMovable(true)
  f:EnableMouse(true)
  local pos = db().bossTrackerPos
  if pos and pos[1] then f:SetPoint(pos[1], UIParent, pos[2] or pos[1], pos[3] or 0, pos[4] or 0)
  else f:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -90, -250) end

  -- fondo de bronce de Forever y un borde oscuro fino
  f.bg = f:CreateTexture(nil, "BACKGROUND")
  f.bg:SetPoint("TOPLEFT", 2, -2); f.bg:SetPoint("BOTTOMRIGHT", -2, 2)
  if not ns.SetForeverArtPart(f.bg, "heavybronze-frame-background-c60", 0, 0, 0.23, 0.30) then
    f.bg:SetColorTexture(0.16, 0.11, 0.06, 0.92)
  end
  f.bg:SetAlpha(0.94)
  f.edge = f:CreateTexture(nil, "BACKGROUND", nil, -1)
  f.edge:SetAllPoints()
  f.edge:SetColorTexture(0.05, 0.03, 0.01, 0.9)
  -- escuadras de bronce en las cuatro esquinas
  f.corners = {}
  for i, c in ipairs({ { "TOPLEFT", "tl", false, false }, { "TOPRIGHT", "tl", true, false },
      { "BOTTOMLEFT", "bl", false, false }, { "BOTTOMRIGHT", "bl", true, false } }) do
    local t = f:CreateTexture(nil, "OVERLAY", nil, 2)
    t:SetSize(CORNER, CORNER)
    t:SetPoint(c[1], f, c[1], 0, 0)
    if not art(t, "heavybronze-horz-cornerbracket-" .. c[2] .. "-c60", c[3], c[4]) then t:Hide() end
    f.corners[i] = t
  end

  -- cabecera: la del rastreador de gestas de Forever, con el título, cuántos van y la X
  local h = CreateFrame("Button", nil, f)
  f.head = h
  h:SetPoint("TOPLEFT", 2, -2); h:SetPoint("TOPRIGHT", -2, -2)
  h:SetHeight(HEAD_H)
  h:RegisterForDrag("LeftButton")
  h.art = h:CreateTexture(nil, "ARTWORK")
  h.art:SetAllPoints()
  if not art(h.art, "evergreen-scenario-trackerheader") then h.art:SetColorTexture(0.2, 0.14, 0.07, 0.9) end

  local close
  if UIPanelCloseButton or (C_Texture and C_Texture.GetAtlasInfo) then
    local ok, b = pcall(CreateFrame, "Button", nil, h, "UIPanelCloseButton")
    if ok then close = b end
  end
  if not close then
    close = CreateFrame("Button", nil, h)
    close:SetNormalTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Up")
    close:SetPushedTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Down")
    close:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight", "ADD")
  end
  close:SetSize(20, 20)
  close:SetPoint("RIGHT", h, "RIGHT", -8, 1)
  close:SetFrameLevel(h:GetFrameLevel() + 5)
  close:SetScript("OnClick", function()
    if GameTooltip then GameTooltip:Hide() end
    DT.Close()
  end)
  close:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(CLOSE or "Close", 1, 0.82, 0)
    GameTooltip:AddLine(T("bt_close_tip"), 1, 1, 1, true)
    GameTooltip:Show()
  end)
  close:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  h.close = close

  h.title = h:CreateFontString(nil, "OVERLAY")
  textStyle(h.title, ns.FONT_TITLE, 14)
  h.title:SetPoint("LEFT", 14, 1)
  h.title:SetTextColor(AMBER[1], AMBER[2], AMBER[3])
  h.count = h:CreateFontString(nil, "OVERLAY")
  textStyle(h.count, ns.FONT_TEXT, 12)
  h.count:SetPoint("RIGHT", close, "LEFT", -2, 0)
  h.title:SetPoint("RIGHT", h.count, "LEFT", -6, 0)
  h.title:SetJustifyH("LEFT")
  h.title:SetWordWrap(false)
  h.hl = h:CreateTexture(nil, "HIGHLIGHT")
  h.hl:SetAllPoints(h.art)
  if not art(h.hl, "campaignheader_selectedglow") then h.hl:SetColorTexture(1, 0.85, 0.45, 0.10) end
  h.hl:SetBlendMode("ADD")
  h:SetScript("OnDragStart", function() f:StartMoving() end)
  h:SetScript("OnDragStop", function() f:StopMovingOrSizing(); savePos(f) end)
  h:SetScript("OnClick", function()
    ns.db.bossTrackerOpen = not isOpen()
    if PlaySound then pcall(PlaySound, SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856) end
    DT.Update(true)
  end)
  h:SetScript("OnEnter", function(self)
    if not GameTooltip then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(T("bt_title"), 1, 0.82, 0)
    GameTooltip:AddLine(T(isOpen() and "bt_fold" or "bt_unfold"), 1, 1, 1, true)
    GameTooltip:AddLine(T("bt_drag"), 0.6, 0.6, 0.6, true)
    GameTooltip:Show()
  end)
  h:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

  -- bajo la cabecera: la instancia a la izquierda y su dificultad a la derecha
  f.diff = f:CreateFontString(nil, "OVERLAY")
  textStyle(f.diff, ns.FONT_TEXT, 11)
  f.diff:SetPoint("TOPRIGHT", h, "BOTTOMRIGHT", -PAD, -5)
  f.diff:SetJustifyH("RIGHT")
  f.diff:SetTextColor(AMBER[1], AMBER[2], AMBER[3])
  -- el tiempo de la visita, entre la instancia y la dificultad
  f.clock = f:CreateFontString(nil, "OVERLAY")
  textStyle(f.clock, ns.FONT_TEXT, 11)
  f.clock:SetPoint("RIGHT", f.diff, "LEFT", -8, 0)
  f.clock:SetJustifyH("RIGHT")
  f.sub = f:CreateFontString(nil, "OVERLAY")
  textStyle(f.sub, ns.FONT_TEXT, 11)
  f.sub:SetPoint("TOPLEFT", h, "BOTTOMLEFT", PAD + 2, -5)
  f.sub:SetPoint("RIGHT", f.clock, "LEFT", -6, 0)
  f.sub:SetJustifyH("LEFT")
  f.sub:SetWordWrap(false)
  f.sub:SetTextColor(INK_DIM[1], INK_DIM[2], INK_DIM[3])

  -- muertes, experiencia de los bichos y oro de la visita (ayuda con el detalle al pasar por encima)
  local s = CreateFrame("Frame", nil, f)
  f.stats = s
  s:SetPoint("TOPLEFT", h, "BOTTOMLEFT", PAD, -21)
  s:SetPoint("TOPRIGHT", h, "BOTTOMRIGHT", -PAD, -21)
  s:SetHeight(16)
  s:EnableMouse(true)
  s:SetScript("OnEnter", statsTip)
  s:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
  s.deaths = s:CreateFontString(nil, "OVERLAY")
  textStyle(s.deaths, ns.FONT_TEXT, 11)
  s.deaths:SetPoint("LEFT", 2, 0)
  s.deaths:SetJustifyH("LEFT")
  s.gold = s:CreateFontString(nil, "OVERLAY")
  textStyle(s.gold, ns.FONT_TEXT, 11)
  s.gold:SetPoint("RIGHT", -2, 0)
  s.gold:SetJustifyH("RIGHT")
  s.xp = s:CreateFontString(nil, "OVERLAY")
  textStyle(s.xp, ns.FONT_TEXT, 11)
  s.xp:SetPoint("CENTER", -6, 0)
  -- un filo de bronce que separa la visita de los jefes
  f.line = f:CreateTexture(nil, "ARTWORK")
  f.line:SetHeight(1)
  f.line:SetPoint("TOPLEFT", h, "BOTTOMLEFT", PAD, -INFO_H + 3)
  f.line:SetPoint("TOPRIGHT", h, "BOTTOMRIGHT", -PAD, -INFO_H + 3)
  f.line:SetColorTexture(BRONZE[1], BRONZE[2], BRONZE[3], 0.45)
  -- el título de los raros, aparte de los jefes
  f.rareHead = f:CreateFontString(nil, "OVERLAY")
  textStyle(f.rareHead, ns.FONT_TEXT, 11)
  f.rareHead:SetJustifyH("LEFT")
  f.rareHead:SetTextColor(SILVER[1], SILVER[2], SILVER[3])
  f.rareLine = f:CreateTexture(nil, "ARTWORK")
  f.rareLine:SetHeight(1)
  f.rareLine:SetColorTexture(SILVER[1], SILVER[2], SILVER[3], 0.30)
  f:Hide()
  DT.frame = f
end

local function paintClock(r)
  if not (frame and r) then return end
  frame.clock:SetText(CLOCK .. " " .. clockText(DT.Elapsed(r)))
  -- apagado hasta la primera pelea; verde al acabar
  local c = (r.doneAt and INK_DONE) or (not r.clockStart and INK_DIM) or INK
  frame.clock:SetTextColor(c[1], c[2], c[3])
end

local function paintStats(r)
  local s = frame.stats
  s.deaths:SetText(SKULL .. " " .. (r.deaths or 0))
  local dc = (r.deaths or 0) > 0 and { 1, 0.45, 0.35 } or INK
  s.deaths:SetTextColor(dc[1], dc[2], dc[3])
  if atLevelCap() then
    s.xp:Hide()
  else
    s.xp:SetText("|cffb48cff" .. T("bt_xp_short") .. "|r " .. thousands(DT.MobsXP(r)))
    s.xp:SetTextColor(INK[1], INK[2], INK[3])
    s.xp:Show()
  end
  s.gold:SetText(coins(r.money))
  s.gold:SetTextColor(INK[1], INK[2], INK[3])
end

-- la sala en la que estás (con el nombre del juego, o con una posición segura del localizador)
function DT.Room(mid, map)
  if not (mid and ns.Locator and ns.Locator.Get and ns.ZoneLayer and ns.ZoneLayer.Room) then return nil end
  local x, y, z, _, _, fixed = ns.Locator.Get()
  if not fixed then
    local sub = call(GetSubZoneText)
    return (type(sub) == "string" and sub ~= "") and sub or nil
  end
  return ns.ZoneLayer.Room(mid, map, x, y, z)
end

-- de fantasma camino del cuerpo tras soltarte dentro: la visita sigue a la vista fuera
local function ghostRun()
  local r = ns.db and ns.db.bossTrackerRun
  if type(r) ~= "table" or not r.leftAsGhost or r.allDone or not r.leftAt then return nil end
  if now() - r.leftAt > RUN_GAP or not call(UnitIsGhost, "player") then return nil end
  return r
end

-- pinta una fila de jefe o de raro
local function paintRow(rw, b, y, label, color, r)
  rw.boss = b
  rw.mark = b.mark or false   -- el modelo 3D (BossModel.lua) lo identifica por su marca
  local m = b.mark
  rw.hasLoot = m and ((m.enc and true) or (m.kind == "rare" and ns.QuestLoot and ns.QuestLoot.RareHasLoot
    and ns.QuestLoot.RareHasLoot(DT.shownMid, m.id))) or false
  rw:ClearAllPoints()
  rw:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -y)
  rw:SetPoint("RIGHT", frame, "RIGHT", -PAD, 0)
  rw.num:SetText(label)
  -- el tiempo en la visita de cada jefe muerto
  local split = ""
  local at = b.done and m and m.enc and r and r.kills and r.kills[m.enc]
  if at and r.clockStart and at >= r.clockStart then
    split = "  |cff9a9184(" .. clockText(at - r.clockStart) .. ")|r"
  end
  rw.name:SetText(b.name .. split)
  rw.name:SetTextColor(color[1], color[2], color[3])
  rw.num:SetTextColor(INK_DIM[1], INK_DIM[2], INK_DIM[3])
  rw.name:SetAlpha((b.done or (b.rare and not b.seen)) and 0.75 or 1)
  rw.check:SetShown(b.done)
  setPortrait(rw.portrait, m and m.display, b.done or (b.rare and not b.seen))
  local ring = b.rare and SILVER or BRONZE
  rw.portrait.ring:SetColorTexture(ring[1], ring[2], ring[3], 1)
  rw.portrait:Show()
  rw:EnableMouse(m ~= nil)
  rw:Show()
end

-- se pinta solo si algo cambió (eventos) o cada 2 s; force, ya
function DT.Update(force)
  if not frame then
    if not enabled() then return end
    build()
  end
  local t = GetTime and GetTime() or 0
  if not force and not dirty and t < wait then return end
  dirty, wait = false, t + 2
  local mid, map, kind = ns.CurrentInstance()
  DT.mid = mid
  local inside = kind == "party" or kind == "raid"
  DT.inside = inside and mid ~= nil
  DT.ghostRun = nil
  local saved = ns.db.bossTrackerRun
  if not DT.inside and type(saved) == "table" and not saved.leftAt and mid == nil then
    -- acabas de salir: se apunta cuándo y si ibas de fantasma (te soltaste dentro)
    saved.leftAt = math.min(now(), tonumber(saved.seen) or now())   -- seen: la última vez dentro
    saved.leftAsGhost = (call(UnitIsDeadOrGhost, "player") or call(UnitIsGhost, "player")) and true or nil
    lastDone = nil
  end
  local showMid = DT.inside and mid or nil
  if not DT.inside and enabled() then
    local g = ghostRun()
    if g then DT.ghostRun, showMid, map = g, g.mid, ns.Maps and ns.Maps[g.mid] end
  end
  DT.shownMid = showMid
  local list = (enabled() and showMid) and DT.Bosses(showMid) or {}
  local nDone, required, nextOne = 0, 0, nil
  for i, b in ipairs(list) do
    if not b.optional then
      required = required + 1
      if b.done then nDone = nDone + 1 elseif not nextOne then nextOne = i end
    end
  end
  local r
  if DT.inside then
    local name, _, diffID, diffName = call(GetInstanceInfo)
    r = runFor(mid, tonumber(diffID) or 0, nDone)
    r.name = type(name) == "string" and name or r.name
    r.diffName = type(diffName) == "string" and diffName or r.diffName
    r.diffSpecial = special(tonumber(diffID))
    r.allDone = required > 0 and nDone == required
    if r.allDone then r.doneAt = r.doneAt or now() else r.doneAt = nil end
    if ns.Bosses.TouchKills then ns.Bosses.TouchKills() end
  elseif DT.ghostRun then
    r = DT.ghostRun
  end
  local rares = (enabled() and showMid) and DT.Rares(showMid, r) or {}
  if #list + #rares == 0 or (r and db().bossTrackerClosed == r.start) then frame:Hide() return end
  local h = frame.head
  h.title:SetText(T("bt_title"))
  h.count:SetText(required > 0 and (nDone .. "/" .. required) or "")
  local all = required > 0 and nDone == required
  h.count:SetTextColor(all and INK_DONE[1] or INK[1], all and INK_DONE[2] or INK[2], all and INK_DONE[3] or INK[3])
  frame:Show()
  if not isOpen() then
    for _, row_ in ipairs(rows) do row_:Hide() end
    frame.sub:Hide(); frame.diff:Hide(); frame.clock:Hide(); frame.stats:Hide(); frame.line:Hide()
    frame.rareHead:Hide(); frame.rareLine:Hide()
    frame:SetHeight(HEAD_H + 4)
    for i = 3, 4 do frame.corners[i]:Hide() end
    return
  end
  for i = 3, 4 do frame.corners[i]:SetShown(ns.ForeverArt ~= nil) end
  -- el nombre de la mazmorra y, si se sabe dónde estás, la sala
  local where = (map and ns.MapName and ns.MapName(map)) or ""
  local room = DT.inside and DT.Room(mid, map) or nil
  if room and room ~= "" and room ~= where then
    where = (where ~= "" and (where .. "  ·  ") or "") .. "|cfff2d9a0" .. room .. "|r"
  end
  frame.sub:SetText(where)
  -- arriba a la derecha, el rango de nivel; la dificultad solo si es especial (heroica, mítica...): en
  -- Forever todas las mazmorras son «Normal» y cada banda tiene un solo tamaño
  local lvl = ns.LevelText(showMid)
  frame.diff:SetText((r and r.diffSpecial and r.diffName) or lvl or (r and r.diffName) or "")
  frame.sub:Show(); frame.diff:Show(); frame.stats:Show(); frame.line:Show()
  frame.clock:SetShown(r ~= nil)
  if r then paintStats(r); paintClock(r) end
  local y = HEAD_H + 2 + INFO_H + 2
  for i, b in ipairs(list) do
    local c = (b.done and INK_DONE) or (i == nextOne and AMBER) or INK
    paintRow(row(i), b, y, b.optional and "+" or (i .. "."), c, r)
    y = y + ROW_H
  end
  -- los raros, aparte y sin contar en el total
  if #rares > 0 then
    y = y + 4
    frame.rareLine:ClearAllPoints()
    frame.rareLine:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, -y)
    frame.rareLine:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, -y)
    frame.rareLine:Show()
    frame.rareHead:ClearAllPoints()
    frame.rareHead:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD + 4, -(y + 4))
    frame.rareHead:SetText(T("bt_rares"))
    frame.rareHead:Show()
    y = y + 20
    for k, b in ipairs(rares) do
      local c = (b.done and INK_DONE) or (b.seen and SILVER) or INK_DIM
      paintRow(row(#list + k), b, y, "", c, r)
      y = y + ROW_H
    end
  else
    frame.rareHead:Hide(); frame.rareLine:Hide()
  end
  for i = #list + #rares + 1, #rows do rows[i]:Hide() end
  frame:SetHeight(y + PAD)
end

-- la X: cerrado hasta la próxima visita
function DT.Close()
  local r = current()
  ns.db.bossTrackerClosed = r and r.start or true
  DT.Update(true)
end

-- reabrirlo (la casilla de Opciones o /dmaps rastreador): lo enciende, lo despliega y quita el cierre
function DT.Open()
  ns.db.bossTracker = true
  ns.db.bossTrackerClosed = nil
  ns.db.bossTrackerOpen = true
  dirty = true
  DT.Update(true)
  return DT.IsShown()
end

-- /dmaps rastreador: lo cierra si se ve y lo abre si no; fuera de una instancia, lo dice
function DT.Toggle()
  if DT.IsShown() then DT.Close() return false end
  local shown = DT.Open()
  if not shown then ns.Print(T("bt_outside")) end
  return shown
end

function DT.Refresh() dirty = true end
function DT.IsShown() return frame and frame:IsShown() or false end

local ev = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "SCENARIO_UPDATE", "SCENARIO_CRITERIA_UPDATE",
  "SCENARIO_COMPLETED", "ENCOUNTER_END", "BOSS_KILL", "UPDATE_INSTANCE_INFO", "PLAYER_XP_UPDATE", "PLAYER_MONEY",
  "MERCHANT_SHOW", "MERCHANT_CLOSED", "TRADE_SHOW", "TRADE_CLOSED", "QUEST_TURNED_IN", "PLAYER_DEAD", "PLAYER_UNGHOST",
  "PLAYER_ALIVE", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "PLAYER_REGEN_DISABLED", "PLAYER_TARGET_CHANGED",
  "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED" }) do
  pcall(ev.RegisterEvent, ev, e)
end
-- los avisos de Bosses.lua: un jefe muerto (su tiempo) y "<mazmorra> se ha reiniciado" (la visita
-- de fuera se acaba: quien no lo recibe empieza otra cuando un jefe muerto vuelve a pelear)
ns.Bosses.onKill = function(enc, seen) onKill(enc, seen) end
ns.Bosses.onReset = function(name)
  local r = ns.db and ns.db.bossTrackerRun
  if DT.inside or type(r) ~= "table" or r.allDone then return end
  if not r.name or r.name == name then ns.db.bossTrackerRun = nil; lastDone = nil; dirty = true end
end
ev:SetScript("OnEvent", function(_, e, a1, a2)
  if not ns.db then return end
  if ns.Asleep() then dirty = true return end   -- campo de batalla o arena: no cuenta nada
  if e == "PLAYER_TARGET_CHANGED" or e == "UPDATE_MOUSEOVER_UNIT" or e == "NAME_PLATE_UNIT_ADDED" then
    if DT.inside then
      local unit = (e == "PLAYER_TARGET_CHANGED" and "target") or (e == "UPDATE_MOUSEOVER_UNIT" and "mouseover")
        or ns.Plain(a1)
      if type(unit) == "string" then DT.SeeUnit(unit) end
    end
    return
  elseif e == "PLAYER_REGEN_DISABLED" then
    -- la primera pelea dentro pone en marcha el reloj
    if DT.inside and startClock(current()) then dirty = true end
    return
  elseif e == "PLAYER_XP_UPDATE" then
    if trackXP() then dirty = true end
    return
  elseif e == "PLAYER_MONEY" then
    if trackMoney() then dirty = true end
    return
  elseif e == "MERCHANT_SHOW" or e == "TRADE_SHOW" then
    -- lo que cambia de manos en un vendedor o un comercio no es oro ganado
    merchantOpen = true; moneyLast = readMoney(); return
  elseif e == "MERCHANT_CLOSED" or e == "TRADE_CLOSED" then
    merchantOpen = false; moneyLast = readMoney(); return
  elseif e == "QUEST_TURNED_IN" then
    -- la experiencia de las misiones entregadas dentro no es de bichos
    local r = current()
    if r and tonumber(a2) then r.questXP = (r.questXP or 0) + tonumber(a2); dirty = true end
    return
  elseif e == "PLAYER_DEAD" then
    if trackDeaths() then dirty = true end
    return
  end
  dirty = true
  if e == "PLAYER_ENTERING_WORLD" then xpLast, moneyLast, lastDone = readXP(), readMoney(), nil end
  -- los objetivos del juego llegan un poco después del evento
  if C_Timer and C_Timer.After then
    C_Timer.After(0.3, function() dirty = true end)
    C_Timer.After(1, function() dirty = true end)
  end
end)
ev:SetScript("OnUpdate", function()
  if not ns.db then return end
  -- las muertes del grupo, cada segundo mientras estás dentro
  local t = GetTime and GetTime() or 0
  if DT.inside and t >= deathWait then
    deathWait = t + 1
    if trackDeaths() then dirty = true end
  end
  -- el reloj, cada segundo
  if (DT.inside or DT.ghostRun) and t >= clockWait and frame and frame:IsShown() and isOpen() then
    clockWait = t + 1
    paintClock(current())
  end
  DT.Update(false)
end)
