-- Dungeon Maps · Odómetro del minimapa
--
-- Un ping del minimapa se queda clavado en el suelo donde se hizo, y Minimap:GetPingPosition()
-- dice dónde queda ahora respecto a ti (en puntos del minimapa, con el norte arriba). Lo que se
-- mueve el ping en el minimapa es justo lo que te mueves tú, en distancia y en dirección: con eso
-- el motor sabe el dibujo de tu camino y lo encaja en las paredes del mapa.
--
-- El addon no puede hacer pings (Minimap:PingLocation solo vale para el código de Blizzard): usa
-- el último que haya, tuyo (un clic en el minimapa) o de tu grupo. Solo cuenta si al andar el
-- ping se mueve a la par que tu velocidad; si deja de moverse (se apagó), espera a otro. Con el
-- minimapa girando no vale (gira contigo y no se sabe hacia dónde miras).

local _, ns = ...
local O = {}
ns.Odometro = O

local Call = ns.Call
local CHECK_YD = 12        -- yd andadas (por la velocidad) para dar un ping por bueno
local RATIO_TOL = 0.35     -- el ping se mueve como la velocidad dice, con este margen
local STALE = 0.15         -- si se mueve menos que esto de lo que andas, el ping ya no vale

local lastX, lastY         -- última lectura del ping
local walked, moved = 0, 0 -- para validar: yd según la velocidad y puntos del minimapa
local k                    -- yd por punto del minimapa (se aprende con la velocidad)
local state = "off"        -- off / wait (sin ping que valga) / checking / on
local jump = false         -- hay un ping nuevo: cambia el punto de referencia

local function rotating()
  local v = C_CVar and C_CVar.GetCVar and Call(C_CVar.GetCVar, "rotateMinimap")
  return v == "1"
end

-- yd por punto del minimapa según el radio de vista (si el juego lo da)
local function scaleGuess()
  local r = C_Minimap and C_Minimap.GetViewRadius and Call(C_Minimap.GetViewRadius)
  local w = Minimap and Minimap.GetWidth and Call(Minimap.GetWidth, Minimap)
  if type(r) == "number" and type(w) == "number" and r > 0 and w > 0 then return r / (w / 2) end
  return nil
end

local function read()
  if not (Minimap and Minimap.GetPingPosition) then return nil end
  local x, y = Call(Minimap.GetPingPosition, Minimap)
  if type(x) ~= "number" or type(y) ~= "number" then return nil end
  return x, y
end

local function restart()
  walked, moved = 0, 0
  state = "checking"
end

-- lo que te has movido desde la última vez, en yd del mapa del motor (x este, y sur), o nil
function O.Step(speed, dt)
  if state == "off" or rotating() then return nil end
  local x, y = read()
  if not x then return nil end
  if jump or not lastX then
    jump = false
    lastX, lastY = x, y
    restart()
    return nil
  end
  local ddx, ddy = x - lastX, y - lastY
  lastX, lastY = x, y
  if state == "wait" then return nil end
  local d = math.sqrt(ddx * ddx + ddy * ddy)
  -- validar y ajustar la escala con la velocidad (cuando el juego la da)
  if type(speed) == "number" and dt and dt > 0 then
    local w = speed * dt
    walked, moved = walked + w, moved + d
    if walked >= CHECK_YD then
      local kk = moved > 0 and walked / moved or math.huge
      local g = k or scaleGuess()
      if moved <= 0 or (g and moved * g < walked * STALE) then
        state = "wait"                   -- el ping ya no se mueve contigo: hace falta otro
        return nil
      end
      if g and math.abs(kk / g - 1) > RATIO_TOL then
        state = "wait"                   -- se mueve, pero no como tú
        return nil
      end
      k = k and (0.7 * k + 0.3 * kk) or kk
      state = "on"
      walked, moved = 0, 0
    end
  end
  if state ~= "on" or not k then return nil end
  -- el ping se queda atrás: tú te mueves al revés que él (norte arriba en el minimapa)
  return -ddx * k, ddy * k
end

function O.Start()
  if ns.db and ns.db.odoPing == false then state = "off"; return end
  lastX, lastY, jump = nil, nil, false
  state = "wait"
  if read() then jump = true end         -- un ping que ya estaba: se prueba
end

function O.State() return state, k end

local ev = CreateFrame("Frame")
pcall(ev.RegisterEvent, ev, "MINIMAP_PING")
ev:SetScript("OnEvent", function()
  -- un ping nuevo (tuyo o del grupo): la próxima lectura es la nueva referencia
  if state ~= "off" then jump = true end
end)

if ns.Motor and ns.Motor.SetOdometer then ns.Motor.SetOdometer(O.Step) end
