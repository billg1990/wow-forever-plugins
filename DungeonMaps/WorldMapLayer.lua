-- Dungeon Maps · mapa de la instancia dentro del mapa del mundo (tecla M)
-- Al abrir el mapa del mundo dentro de una instancia con datos, cubre la zona del mapa con
-- la planta de la instancia y la flecha del jugador. Una fila de iconos en la esquina
-- superior derecha del mapa cambia entre la planta, el mapa del mundo y el atlas, y abre las opciones.
--
-- Convivencia con otros addons de mapa:
--  · OpenMap y DungeonJournal pintan su propio mapa sobre el del juego en el estrato del mapa,
--    en niveles muy altos (hasta ~9600), y DungeonJournal busca entre los hijos del mapa para
--    ponerse encima. Esta capa NO es hija del mapa (cuelga de UIParent y se ancla a su zona) y
--    va un estrato por encima del mapa: ningún nivel de esos mapas la tapa y nadie la ve en
--    sus búsquedas, así que no hay carrera por subir.
--  · Dentro de ese estrato usa los niveles más bajos posibles (1-8): los botones y barras que
--    otros addons ponen en ese estrato (RareScanner…) quedan por encima.
--  · Nuestros botones van dentro del mapa, en la esquina superior derecha.
local _, ns = ...
local Call, T = ns.Call, ns.T

local W = {}
ns.WorldMapLayer = W

local overlay, canvas, arrow, nameText, statusText, topLayer
local rail, btnInstance, btnWorld, btnFloors, btnBosses, btnAtlas, btnOptions
local hooked = false
local follow = true
local dragging
local userHidden = false   -- el jugador eligió ver el mapa del mundo en esta instancia
local tempWorld = false    -- el mapa del mundo se puso solo (una marca de misión): hasta cerrar el mapa
local fittedFor
local bossList, listWait = nil, 0

local STRATA = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG" }
local RANK = {}
for i, s in ipairs(STRATA) do RANK[s] = i end

local function container()
  return WorldMapFrame and (WorldMapFrame.ScrollContainer or WorldMapFrame)
end

local function wanted()
  if not (ns.db and ns.db.worldMap ~= false) then return false end
  local id, map = ns.CurrentInstance()
  return id and map and true or false
end

-- Iconos cuadrados propios de Dungeon Maps, diseñados con PhotoCraft (tools/make_icons.py):
-- Media/Icons.tga es una hoja de 256x256 en celdas de 64 px con las placas (normal, encima,
-- activa, desactivada) en la fila 0 y los glifos blancos en las filas 1 y 2. Cada botón es una
-- placa con un glifo teñido encima; el texto (traducido) va en el tooltip.
local ICONS = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"
local ICON_SIZE, ICON_GAP, GROUP_GAP = 30, 4, 10
local PLATE = { normal = 0, hover = 1, active = 2, disabled = 3 }
local GLYPH = { instance = { 0, 1 }, world = { 1, 1 }, floors = { 2, 1 }, atlas = { 3, 1 }, options = { 0, 2 }, bosses = { 2, 2 } }

local function setCell(t, col, row)
  t:SetTexCoord(col * 0.25, (col + 1) * 0.25, row * 0.25, (row + 1) * 0.25)
end

local function iconButton(parent, glyph, onClick, tip)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(ICON_SIZE, ICON_SIZE)
  local plate = b:CreateTexture(nil, "BACKGROUND")
  plate:SetAllPoints()
  plate:SetTexture(ICONS)
  local icon = b:CreateTexture(nil, "ARTWORK")
  icon:SetSize(ICON_SIZE, ICON_SIZE)
  icon:SetTexture(ICONS)
  setCell(icon, GLYPH[glyph][1], GLYPH[glyph][2])

  local hover, down = false, false
  local function paint()
    local state
    if not b:IsEnabled() then state = "disabled"
    elseif b.active then state = "active"
    elseif hover then state = "hover"
    else state = "normal" end
    setCell(plate, PLATE[state], 0)
    if state == "disabled" then icon:SetVertexColor(0.42, 0.42, 0.42, 0.8)
    elseif state == "active" then icon:SetVertexColor(1, 0.78, 0.30, 1)
    elseif hover then icon:SetVertexColor(1, 1, 1, 1)
    else icon:SetVertexColor(0.88, 0.86, 0.82, 1) end
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", b, "CENTER", down and 1 or 0, down and -1 or 0)
  end
  b.Paint = paint
  function b:SetActive(on) self.active = on and true or false; paint() end
  b:SetScript("OnEnter", function(self)
    hover = true; paint()
    if GameTooltip then
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
      GameTooltip:SetText(tip(), 1, 1, 1)
      GameTooltip:Show()
    end
  end)
  b:SetScript("OnLeave", function()
    hover = false; down = false; paint()
    if GameTooltip then GameTooltip:Hide() end
  end)
  b:SetScript("OnMouseDown", function() down = true; paint() end)
  b:SetScript("OnMouseUp", function() down = false; paint() end)
  b:SetScript("OnEnable", paint)
  b:SetScript("OnDisable", paint)
  b:SetScript("OnClick", function(self, ...)
    onClick(self, ...)
    if hover and GameTooltip and GameTooltip:IsOwned(self) then GameTooltip:SetText(tip(), 1, 1, 1) end
  end)
  paint()
  return b
end

local function fit(map, live)
  local b = map.focus or map.bounds   -- la parte propia de la instancia, sin el exterior
  local w, h = overlay:GetWidth(), overlay:GetHeight()
  if not w or w <= 0 or not h or h <= 0 then return false end
  canvas.ox, canvas.oy = (b[1] + b[3]) / 2, (b[2] + b[4]) / 2
  canvas.scale = math.min(w / math.max(10, b[3] - b[1]), h / math.max(10, b[4] - b[2])) * 0.92
  -- con el localizador activo, un acercamiento cómodo para moverse (unas 250 yardas de alto)
  if live then canvas.scale = math.max(canvas.scale, h / 250) end
  return true
end

-- Fila de iconos: el mapa que se ve queda resaltado, y "solo mi planta" cuando está puesto
local function updateButtons()
  if not rail then return end
  local onInstance = not userHidden
  btnInstance:SetActive(onInstance)
  btnWorld:SetActive(not onInstance)
  btnFloors:SetEnabled(onInstance)
  btnFloors:SetActive(ns.db.floors ~= "all")
  btnBosses:SetEnabled(onInstance)
  btnBosses:SetActive(ns.db.bosses ~= false)
end

-- Un estrato por encima del mapa (como mucho FULLSCREEN_DIALOG: los tooltips siempre encima)
-- y los niveles más bajos dentro de él. Se aplica al abrir el mapa y un momento después
-- (algunos addons cambian el estrato del mapa al abrirlo), nunca en bucle.
local function raise()
  if not overlay or not WorldMapFrame then return end
  local rank = RANK[WorldMapFrame:GetFrameStrata()] or RANK.HIGH
  local strata = STRATA[math.min(rank + 1, #STRATA)]
  for _, f in ipairs({ overlay, rail, ns.QuestTracker.frame }) do
    if f:GetFrameStrata() ~= strata then f:SetFrameStrata(strata) end
  end
  -- niveles explícitos: al cambiar el del padre, el juego iguala el de los hijos
  overlay:SetFrameLevel(1)
  canvas.frame:SetFrameLevel(2)
  topLayer:SetFrameLevel(4)
  arrow.holder:SetFrameLevel(5)
  arrow.root:SetFrameLevel(6)
  if ns.QuestTracker.frame then ns.QuestTracker.frame:SetFrameLevel(7) end
  rail:SetFrameLevel(8)
  for _, btn in ipairs(rail.buttons) do btn:SetFrameLevel(9) end
  -- los controles que otros addons ponen sobre el mapa (RareScanner: su buscador y su filtro, con
  -- WorldMapFrame:AddOverlayFrame) suben con la capa para no quedar tapados; los del juego, que se
  -- añadieron sin mancha (issecurevariable), no se tocan
  local extra = WorldMapFrame.overlayFrames
  if type(extra) == "table" and issecurevariable and ns.Open(extra) then
    for i, f in ipairs(extra) do
      if type(f) == "table" and f.SetFrameStrata and not issecurevariable(extra, i) then
        if f:GetFrameStrata() ~= strata then f:SetFrameStrata(strata) end
        if f:GetFrameLevel() < 12 then f:SetFrameLevel(12) end
      end
    end
  end
end

local function build()
  local c = container()
  overlay = CreateFrame("Frame", "DungeonMapsWorldMap", UIParent)
  overlay:SetAllPoints(c)
  overlay:SetClipsChildren(true)
  overlay:EnableMouse(true)
  overlay:EnableMouseWheel(true)

  -- fondo oscuro: tapa el mapa que el juego muestre debajo
  local bg = overlay:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetAllPoints()
  bg:SetColorTexture(0.06, 0.055, 0.05, 1)

  canvas = ns.Canvas.New(overlay, "world")
  bossList = ns.BossList.Attach(overlay, "world")
  ns.QuestTracker.Attach(overlay)   -- pergamino de misiones, pegado por fuera a la derecha del mapa
  canvas.frame:SetAllPoints(overlay)

  local top = CreateFrame("Frame", nil, overlay)
  top:SetAllPoints(overlay)
  top:SetFrameLevel(overlay:GetFrameLevel() + 20)
  topLayer = top
  local holder = CreateFrame("Frame", nil, top)
  holder:SetSize(1, 1)
  arrow = ns.NewPlayerArrow(holder, "map", 30)
  arrow.holder = holder

  nameText = top:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  nameText:SetPoint("TOPLEFT", overlay, "TOPLEFT", 12, -10)
  -- estado del localizador (precisión, o por qué todavía no hay flecha)
  statusText = top:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  statusText:SetPoint("TOPLEFT", nameText, "BOTTOMLEFT", 0, -3)

  -- iconos dentro del mapa, en fila en la esquina superior derecha; visibles también cuando
  -- se ve el mapa del mundo, para volver
  rail = CreateFrame("Frame", "DungeonMapsMapButtons", UIParent)
  rail:SetPoint("TOPRIGHT", c, "TOPRIGHT", -8, -8)
  rail:SetHeight(ICON_SIZE)
  rail.buttons = {}
  local width = 0
  local function add(glyph, onClick, tip, gap)
    local b = iconButton(rail, glyph, onClick, tip)
    local prev = rail.buttons[#rail.buttons]
    if prev then
      b:SetPoint("LEFT", prev, "RIGHT", gap or ICON_GAP, 0)
      width = width + (gap or ICON_GAP)
    else
      b:SetPoint("LEFT", rail, "LEFT", 0, 0)
    end
    width = width + ICON_SIZE
    rail.buttons[#rail.buttons + 1] = b
    return b
  end
  btnInstance = add("instance", function() userHidden = false; tempWorld = false; W.Update() end,
    function() return T("show_instance_map") end)
  btnWorld = add("world", function() userHidden = true; tempWorld = false; W.Update() end,
    function() return T("show_world_map") end)
  btnFloors = add("floors", function()
    ns.db.floors = (ns.db.floors == "all") and "mine" or "all"
    updateButtons()
  end, function() return ns.db.floors == "all" and T("all_floors") or T("my_floor") end, GROUP_GAP)
  btnBosses = add("bosses", function()
    ns.Bosses.Toggle()
    updateButtons()
    if ns.Atlas.IsShown() then ns.Atlas.Redraw() end
  end, function() return ns.db.bosses ~= false and T("bosses_shown") or T("bosses_hidden") end)
  btnAtlas = add("atlas", function()
    local id = ns.CurrentInstance()
    if id then ns.Atlas.Show(id) else ns.Atlas.Toggle() end
  end, function() return T("atlas_title") end, GROUP_GAP)
  btnOptions = add("options", function() ns.Options.Open() end, function() return T("options") end)
  rail:SetWidth(width)
  rail:Hide()
  raise()

  overlay:SetScript("OnMouseWheel", function(self, delta)
    local cx, cy = GetCursorPosition()
    local s = self:GetEffectiveScale()
    local mx, my = self:GetCenter()
    local dx, dy = cx / s - mx, my - cy / s
    local wx, wy = canvas:Unproject(dx, dy)
    canvas.scale = math.max(0.15, math.min(12, canvas.scale * (delta > 0 and 1.2 or 1 / 1.2)))
    if not follow then
      canvas.ox, canvas.oy = wx - dx / canvas.scale, wy - dy / canvas.scale
    end
  end)
  overlay:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
      local cx, cy = GetCursorPosition()
      dragging = { cx, cy, canvas.ox, canvas.oy, false }
    elseif button == "RightButton" then
      follow = true
      fittedFor = nil
    end
  end)
  overlay:SetScript("OnMouseUp", function() dragging = nil end)
  overlay:SetScript("OnUpdate", function() W.OnUpdate() end)
  overlay:Hide()
  updateButtons()
end

function W.OnUpdate()
  local id, map = ns.CurrentInstance()
  if not map then return end
  local x, y, z, heading, sigma, fixed = ns.Locator.Get()

  if fittedFor ~= id then
    canvas:SetMap(map)
    nameText:SetText(ns.MapName(map))
    -- el encuadre necesita el tamaño ya calculado; si aún no lo hay, se reintenta
    if fit(map, fixed) then fittedFor = id else return end
  end

  if dragging then
    local cx, cy = GetCursorPosition()
    local s = overlay:GetEffectiveScale()
    if not dragging[5] and (cx - dragging[1]) ^ 2 + (cy - dragging[2]) ^ 2 > 16 then dragging[5] = true end
    if dragging[5] then
      follow = false
      canvas.ox = dragging[3] - (cx - dragging[1]) / s / canvas.scale
      canvas.oy = dragging[4] + (cy - dragging[2]) / s / canvas.scale
    end
  end

  if fixed and follow then canvas.ox, canvas.oy = x, y end
  canvas.zFilter = (ns.db.floors ~= "all") and ns.Locator.Floor(z, fixed) or nil
  canvas:Layout()
  if fixed then ns.ZoneLayer.Draw("world", canvas, x, y, z) else ns.ZoneLayer.Draw("world", canvas) end
  ns.Bosses.Draw("world", overlay, canvas, 3)
  ns.QuestLoot.Draw("world", overlay, canvas, 4, nil, id)
  -- lista de jefes: no hace falta rehacerla en cada fotograma
  local t = GetTime and GetTime() or 0
  if t >= listWait then
    listWait = t + 0.5
    ns.QuestTracker.Update(id)
    ns.BossList.Update(bossList, id, function(bx, by)
      canvas.ox, canvas.oy = bx, by
      follow = false
    end)
  end
  ns.Allies.Draw("world", overlay, canvas)

  statusText:SetText(ns.Locator.IsRunning() and ns.Locator.Status() or T("locator_off"))
  -- con el motor propio la flecha sale también cuando aún no está seguro, más tenue
  local guess = x and not fixed and ns.Locator.UsingMotor and ns.Locator.UsingMotor()
  if fixed or guess then
    local dx, dy = canvas:Project(x, y)
    arrow.holder:ClearAllPoints()
    arrow.holder:SetPoint("CENTER", overlay, "CENTER", dx, -dy)
    arrow:SetRotation(heading or 0)
    arrow.holder:SetAlpha(fixed and 1 or 0.45)
    arrow.holder:Show()
  else
    arrow.holder:Hide()
  end
end

-- Muestra u oculta la capa según el estado del mapa del mundo y de la instancia
function W.Update()
  if not WorldMapFrame then return end
  if not overlay then build() end
  local show = WorldMapFrame:IsShown() and wanted()
  overlay:SetShown(show and not userHidden)
  rail:SetShown(show)
  updateButtons()
  if show then
    raise()
    -- otra vez un momento después: algún addon cambia el estrato del mapa al abrirlo
    C_Timer.After(0.3, raise)
    C_Timer.After(1.2, raise)
  end
  if overlay:IsShown() then
    follow = true
    W.OnUpdate()
  end
end

function W.Hook()
  if hooked or not WorldMapFrame then return end
  hooked = true
  WorldMapFrame:HookScript("OnShow", W.Update)
  WorldMapFrame:HookScript("OnHide", function()
    -- si el mapa del juego lo puso una marca de misión, al volver a abrirlo sale otra vez el plano
    if tempWorld then userHidden = false; tempWorld = false end
    if overlay then overlay:Hide() end
    if rail then rail:Hide() end
  end)
end

-- Al cambiar de instancia se vuelve a mostrar la planta y a encuadrar
function W.OnInstanceChanged()
  userHidden = false
  tempWorld = false
  fittedFor = nil
  W.Hook()
  if WorldMapFrame and WorldMapFrame:IsShown() then W.Update() end
end

function W.RefreshLabels() updateButtons() end

-- ¿La planta tapa el mapa del juego? (el localizador no mide con los pines del juego a la vista)
function W._Canvas() return canvas end
function W.Covering() return overlay and overlay:IsShown() or false end

-- aparta el plano de la mazmorra para ver el mapa del juego (como el botón "mundo"); con temp
-- (una marca de misión) solo hasta que se cierre el mapa
function W.ShowWorld(temp)
  if temp then tempWorld = not userHidden or tempWorld else tempWorld = false end
  userHidden = true
  W.Update()
end

-- Diagnóstico de capas (/dmaps capas): nuestro estado y los marcos bajo el cursor
function W.Diagnose()
  local P = ns.Print
  if not WorldMapFrame then P("WorldMapFrame: nil") return end
  P("WorldMapFrame: shown=%s strata=%s level=%s", tostring((WorldMapFrame:IsShown())),
    tostring((WorldMapFrame:GetFrameStrata())), tostring((WorldMapFrame:GetFrameLevel())))
  P("wanted=%s userHidden=%s worldMap=%s", tostring(wanted()), tostring(userHidden), tostring(ns.db and ns.db.worldMap))
  if overlay then
    local _, _, w, h = overlay:GetRect()
    P("overlay: shown=%s visible=%s strata=%s level=%s size=%sx%s alpha=%s", tostring((overlay:IsShown())),
      tostring((overlay:IsVisible())), tostring((overlay:GetFrameStrata())), tostring((overlay:GetFrameLevel())),
      tostring(w and math.floor(w)), tostring(h and math.floor(h)), tostring((overlay:GetEffectiveAlpha())))
  else
    P("overlay: nil")
  end
  local foci = (GetMouseFoci and GetMouseFoci()) or { GetMouseFocus and GetMouseFocus() }
  for i, f in ipairs(foci or {}) do
    if i > 6 then break end
    local okN, name = pcall(function() return f.GetDebugName and f:GetDebugName() or f:GetName() end)
    P("bajo el cursor %d: %s strata=%s level=%s", i, tostring(okN and name or "?"),
      tostring(f.GetFrameStrata and f:GetFrameStrata()), tostring(f.GetFrameLevel and f:GetFrameLevel()))
  end
end

-- Interruptor en el menú de OpenMap (su API pública), si está instalado
local openMapDone = false
function W.RegisterOpenMap()
  if openMapDone or type(OpenMapAPI) ~= "table" or type(OpenMapAPI.RegisterMenuToggle) ~= "function" then return end
  openMapDone = true
  pcall(OpenMapAPI.RegisterMenuToggle, "DungeonMaps", {
    id = "instanceMap",
    label = ns.NAME .. ": " .. T("show_instance_map"),
    icon = "Interface\\Icons\\INV_Misc_Map_01",
    get = function() return ns.db and ns.db.worldMap ~= false end,
    set = function(v)
      if not ns.db then return end
      ns.db.worldMap = v and true or false
      W.Update()
    end,
  })
end
