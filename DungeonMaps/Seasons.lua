-- Dungeon Maps · fiestas y fases: si una misión se puede hacer hoy
-- Fiestas: el calendario del juego (C_Calendar, cuando ha cargado) y, si no dice nada, el de la build
-- (Data/Holidays.lua, de Holidays.db2). Fases de Forever: la lista a mano (Data/Phases.lua) y lo que se
-- aprende en el juego (QuestLearn: alguien la vio ofrecida), que manda sobre la lista. Todas las horas,
-- en minutos desde 1970 en hora del reino. Darkmoon.lua usa de aquí las fechas y el calendario.

local _, ns = ...

local S = {}
ns.Seasons = S

---------------------------------------------------------------------------
-- Fechas
---------------------------------------------------------------------------
-- días desde el 1 de enero de 1970 (sin husos: todo va en hora del reino)
local function dayNum(y, m, d)
  if m <= 2 then y = y - 1 end
  local era = math.floor(y / 400)
  local yoe = y - era * 400
  local mp = (m + 9) % 12
  local doy = math.floor((153 * mp + 2) / 5) + d - 1
  local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
  return era * 146097 + doe - 719468
end
function S.Stamp(y, m, d, h, mi)
  return (dayNum(y, m, d) * 24 + (h or 0)) * 60 + (mi or 0)
end
-- y al revés, para escribir la fecha
function S.Civil(minutes)
  local z = math.floor(minutes / 1440) + 719468
  local era = math.floor(z / 146097)
  local doe = z - era * 146097
  local yoe = math.floor((doe - math.floor(doe / 1460) + math.floor(doe / 36524) - math.floor(doe / 146096)) / 365)
  local doy = doe - (365 * yoe + math.floor(yoe / 4) - math.floor(yoe / 100))
  local mp = math.floor((5 * doy + 2) / 153)
  local d = doy - math.floor((153 * mp + 2) / 5) + 1
  local m = mp < 10 and mp + 3 or mp - 9
  return yoe + era * 400 + (m <= 2 and 1 or 0), m, d
end
local stamp, civil = S.Stamp, S.Civil

-- ahora, en hora del reino (S._now para las pruebas)
function S.Now()
  if S._now then return S._now end
  local t = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime
    and select(2, pcall(C_DateAndTime.GetCurrentCalendarTime))
  if type(t) == "table" and t.year and t.month and t.monthDay then
    return stamp(t.year, t.month, t.monthDay, t.hour, t.minute)
  end
  if type(date) == "function" then
    local d = date("*t")
    if type(d) == "table" then return stamp(d.year, d.month, d.day, d.hour, d.min) end
  end
  return nil
end

---------------------------------------------------------------------------
-- Calendario del juego
---------------------------------------------------------------------------
local opened = false
function S.OpenCalendar()
  if opened or not (C_Calendar and C_Calendar.OpenCalendar) then return end
  opened = true
  pcall(C_Calendar.OpenCalendar)
end

-- dentro de las instancias el calendario devuelve valores secretos: compararlos o sumarlos da error,
-- así que solo se usa lo legible (ns.Plain) y lo demás cuenta como «sin dato»
local function P(v) return ns.Plain(v) end

local function timeOf(t, endOfDay)
  if type(t) ~= "table" then return nil end
  local y, m, d = P(t.year), P(t.month), P(t.monthDay)
  if not (y and m and d) then return nil end
  return stamp(y, m, d, P(t.hour) or (endOfDay and 24 or 0), P(t.minute))
end

-- las fiestas de ids (conjunto) que trae el calendario (este mes, el anterior y los dos siguientes):
-- { {id, start, stop}, ... } con los días seguidos de una misma fiesta juntos, o nil
function S.CalendarRanges(ids)
  local C = C_Calendar
  if not (C and C.GetNumDayEvents and C.GetDayEvent and C.GetMonthInfo) then return nil end
  local found = {}
  for offset = -1, 2 do
    local okInfo, info = pcall(C.GetMonthInfo, offset)
    local year, month, numDays
    if okInfo and type(info) == "table" then year, month, numDays = P(info.year), P(info.month), P(info.numDays) end
    if year and month and tonumber(numDays) then
      for day = 1, tonumber(numDays) do
        local okN, n = pcall(C.GetNumDayEvents, offset, day)
        for i = 1, (okN and tonumber(P(n)) or 0) do
          local okE, e = pcall(C.GetDayEvent, offset, day, i)
          local id = okE and type(e) == "table" and P(e.eventID)
          if id and ids[id] then
            local s = timeOf(e.startTime) or stamp(year, month, day, 0)
            local f = timeOf(e.endTime, true) or stamp(year, month, day, 24)
            local last
            for k = #found, 1, -1 do if found[k].id == id then last = found[k] break end end
            if last and s <= last.stop + 1440 then
              if f > last.stop then last.stop = f end
              if s < last.start then last.start = s end
            else
              found[#found + 1] = { id = id, start = s, stop = f }
            end
          end
        end
      end
    end
  end
  return #found > 0 and found or nil
end

---------------------------------------------------------------------------
-- Fiestas
---------------------------------------------------------------------------
-- los tramos de la fiesta según la build; las de cada año, el anterior, este y el siguiente
local function buildRanges(id, t)
  local H = ns.Holidays and ns.Holidays[id]
  if type(H) ~= "table" or type(H.starts) ~= "table" then return nil end
  local len = (H.hours or 0) * 60
  local list = {}
  for _, s in ipairs(H.starts) do
    if s[1] == nil then
      local y = civil(t)
      for yy = y - 1, y + 1 do
        local a = stamp(yy, s[2], s[3], s[4], s[5])
        list[#list + 1] = { start = a, stop = a + len }
      end
    else
      local a = stamp(s[1], s[2], s[3], s[4], s[5])
      list[#list + 1] = { start = a, stop = a + len }
    end
  end
  return list
end

local function resolve(list, t, out)
  for _, e in ipairs(list) do
    if not out.active and e.start <= t and t < e.stop then out.active, out.ends = true, e.stop end
    if e.start > t and (not out.returns or e.start < out.returns) then out.returns = e.start end
  end
end

local cache, cacheAt = {}, nil
local refreshing = false

-- { active, ends = fin si está activa, returns = la próxima vez que empieza } o nil si no existe
function S.Holiday(id)
  if not (ns.Holidays and ns.Holidays[id]) then return nil end
  local gt = GetTime and GetTime() or 0
  if not cacheAt or gt - cacheAt > 60 or gt < cacheAt then
    cacheAt = gt
    cache = { prev = cache }
  end
  local hit = cache[id]
  if hit then return hit end
  local t = S.Now()
  local out = { active = false }
  if t then
    S.OpenCalendar()
    local cal = S.CalendarRanges({ [id] = true })
    if cal then resolve(cal, t, out) end
    if not (out.active or out.returns) then resolve(buildRanges(id, t) or {}, t, out) end
  end
  cache[id] = out
  -- ha empezado o acabado: las secciones de misiones se vuelven a montar
  local before = cache.prev and cache.prev[id]
  if before and before.active ~= out.active and not refreshing and ns.QuestLoot and ns.QuestLoot.Refresh then
    refreshing = true
    pcall(ns.QuestLoot.Refresh)
    refreshing = false
  end
  return out
end

-- nombre de la fiesta en el idioma del cliente
function S.HolidayName(id)
  local H = ns.Holidays and ns.Holidays[id]
  if not H then return nil end
  return (H.lname and H.lname[ns.LOCALE]) or H.name
end

---------------------------------------------------------------------------
-- Fases de Forever
---------------------------------------------------------------------------
local phaseIndex, indexed
local function phaseOf(qid)
  local P = ns.Phases
  if type(P) ~= "table" then return nil end
  if indexed ~= P or not phaseIndex then
    phaseIndex, indexed = {}, P
    for key, ph in pairs(P) do
      for _, id in ipairs(type(ph) == "table" and ph.quests or {}) do phaseIndex[id] = key end
    end
  end
  local key = phaseIndex[qid]
  return key, key and P[key]
end

-- ¿alguien la ha visto ofrecida? (este personaje, o dos jugadores con Dungeon Maps)
local function seenOpen(qid)
  if ns.db and type(ns.db.qlOpen) == "table" and ns.db.qlOpen[qid] then return true end
  local QN = ns.QuestLearn
  if QN and type(QN.OpenShared) == "function" then return QN.OpenShared(qid) and true or false end
  return false
end

---------------------------------------------------------------------------
-- Misiones
---------------------------------------------------------------------------
-- nil si no es de fiesta ni de fase; si lo es, { kind = "holiday"|"phase", id, active, ends, returns,
-- unconfirmed (fase que nadie ha confirmado) }
function S.State(q)
  if type(q) ~= "table" then return nil end
  if q.ev then
    local h = S.Holiday(q.ev)
    if h then return { kind = "holiday", id = q.ev, active = h.active, ends = h.ends, returns = h.returns } end
  end
  local key, ph = phaseOf(q[1])
  if ph then
    local active = seenOpen(q[1]) or ph.state == "open"
    return { kind = "phase", id = key, name = ph.name, active = active and true or false,
      unconfirmed = (ph.state == "unknown" and not active) or nil }
  end
  return nil
end

function S.Invalidate()
  cacheAt = nil
  phaseIndex = nil
end
