-- Dungeon Maps · capa del minimapa
-- Dentro de una instancia con datos, dibuja tu planta bajo tu posición en el propio
-- minimapa (misma escala que el juego) con la flecha del jugador del juego.

local _, ns = ...
local Call = ns.Call

local M = {}
ns.MinimapLayer = M

local holder, canvas, needle, mask, info
local active = false

local function minimapIsSquare()
  local shape = Call(GetMinimapShape)
  if shape then return shape == "SQUARE" end
  return false
end

local function build()
  holder = CreateFrame("Frame", "DungeonMapsMinimapLayer", Minimap)
  holder:SetAllPoints(Minimap)
  holder:SetFrameLevel(Minimap:GetFrameLevel() + 2)
  holder:EnableMouse(false)
  canvas = ns.Canvas.New(holder, "mini")
  canvas.frame:SetAllPoints(holder)

  mask = holder:CreateMaskTexture()
  mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
  mask:SetAllPoints(holder)

  -- fondo opaco con la forma del minimapa: tapa el mapa interior que el juego pinta debajo, que
  -- si no se ve a la vez que la planta (dos mapas, uno encima del otro)
  holder.backdrop = holder:CreateTexture(nil, "BACKGROUND", nil, -8)
  holder.backdrop:SetAllPoints(holder)
  holder.backdrop:SetColorTexture(0.06, 0.055, 0.05, 1)
  holder.backdrop:Hide()

  -- flecha del jugador: la misma del minimapa del juego, muy por encima de los adornos que
  -- otros addons ponen sobre el minimapa (bordes, botones…)
  local top = CreateFrame("Frame", "DungeonMapsMinimapArrow", holder)
  top:SetAllPoints(holder)
  top:SetFrameLevel(math.min(9000, Minimap:GetFrameLevel() + 60))
  needle = ns.NewPlayerArrow(top, "minimap", 32)
  needle.frame = top

  info = holder:CreateFontString(nil, "OVERLAY")
  info:SetFont(ns.FONT_TEXT, 9, "OUTLINE")
  info:SetPoint("BOTTOM", holder, "BOTTOM", 0, 6)
  info:SetTextColor(1, 0.92, 0.75)
  holder:Hide()
end

local bare = false   -- ya está todo escondido (motor propio): no se repite en cada fotograma
local function onUpdate()
  local x, y, z, heading, sigma, fixed = ns.Locator.Get()
  local rotating = Call(GetCVar, "rotateMinimap") == "1"
  local radius = Call(C_Minimap and C_Minimap.GetViewRadius)
  if type(radius) ~= "number" or not (radius > 0) then radius = 150 end
  if ns.Locator.UsingMotor and ns.Locator.UsingMotor() then
    -- El mapa y la flecha nativos ya están centrados. Proyectar solo el
    -- grupo, sin taparlos ni volver a dibujar las teselas.
    if not bare then
      bare = true
      needle.frame:Hide()
      holder.backdrop:Hide()
      canvas.frame:Hide()
      ns.Bosses.HideAll("mini")
      ns.QuestLoot.HideAll("mini")
      ns.ZoneLayer.HideAll("mini")
    end
    info:SetText(ns.db.miniLabel and ns.Locator.Status() or "")
    local facing = rotating and Call(GetPlayerFacing)
    if not fixed or (rotating and not (facing or heading)) then
      ns.Allies.HideAll("mini")
      return
    end
    canvas.ox, canvas.oy, canvas.scale = x, y, holder:GetWidth() / (2 * radius)
    canvas.rot = rotating and (facing or heading) or 0
    canvas.rc, canvas.rs = math.cos(canvas.rot), math.sin(canvas.rot)
    canvas.zFilter = ns.db.floors ~= "all" and z or nil
    ns.Allies.Draw("mini", holder, canvas, not minimapIsSquare() and mask or nil)
    return
  end
  bare = false
  -- el minimapa siempre está centrado en ti: la flecha va en el centro aunque la posición
  -- todavía se esté calculando; solo la planta espera a tener posición
  local lvl = math.min(9000, Minimap:GetFrameLevel() + 60)
  needle.frame:SetFrameLevel(lvl)
  needle.root:SetFrameLevel(lvl + 1)
  needle.frame:Show()
  if not fixed then
    holder.backdrop:Hide()
    canvas.frame:Hide()
    ns.Allies.HideAll("mini")
    ns.Bosses.HideAll("mini")
    ns.QuestLoot.HideAll("mini")
    ns.ZoneLayer.HideAll("mini")
    local facing = Call(GetPlayerFacing)
    needle:SetRotation(rotating and 0 or (facing or heading or 0))
    info:SetText(ns.db.miniLabel and ns.Locator.Status() or "")
    return
  end
  canvas.frame:Show()
  holder.backdrop:Show()

  local w = holder:GetWidth()
  canvas.scale = (w / 2) / radius
  canvas.ox, canvas.oy = x, y
  canvas.zFilter = (ns.db.floors ~= "all") and z or nil
  canvas.alpha = ns.db.miniAlpha or 0.9
  canvas.rot = (rotating and heading) or 0
  canvas:Layout()
  ns.ZoneLayer.Draw("mini", canvas, x, y, z, not minimapIsSquare())
  ns.Bosses.Draw("mini", holder, canvas, holder:GetFrameLevel() + 3, not minimapIsSquare())
  ns.QuestLoot.Draw("mini", holder, canvas, holder:GetFrameLevel() + 4, not minimapIsSquare())
  ns.Allies.Draw("mini", holder, canvas, (not minimapIsSquare()) and mask or nil)

  -- flecha: apunta al rumbo; con el minimapa giratorio, siempre hacia arriba
  needle:SetRotation(rotating and 0 or (heading or 0) - canvas.rot)
  info:SetText(ns.db.miniLabel and ns.Locator.Status() or "")
end

function M.Refresh()
  if not holder then build() end
  local id, map = ns.CurrentInstance()
  local want = ns.db.minimap ~= false and map and ns.Locator.IsRunning()
  if want then
    canvas:SetMap(map)
    canvas:SetMask((not minimapIsSquare()) and mask or nil)
    local round = not minimapIsSquare()
    if holder.backdrop.masked ~= round and holder.backdrop.AddMaskTexture then
      pcall(round and holder.backdrop.AddMaskTexture or holder.backdrop.RemoveMaskTexture, holder.backdrop, mask)
      holder.backdrop.masked = round
    end
    holder:Show()
    bare = false
    holder:SetScript("OnUpdate", onUpdate)
    active = true
  else
    holder:Hide()
    ns.Allies.HideAll("mini")
    ns.Bosses.HideAll("mini")
    ns.QuestLoot.HideAll("mini")
    holder:SetScript("OnUpdate", nil)
    active = false
  end
end

function M.IsActive() return active end

-- lienzo del minimapa (para las pruebas)
function M.Canvas() return canvas end
