-- Dungeon Maps · ventana de bienvenida
-- Sale una sola vez, la primera vez que entras al juego con el addon (unos segundos después de
-- cargar y nunca en combate). Explica cómo te encuentra, dónde mirar y que los del grupo que
-- también lo tengan se ven entre sí. Se vuelve a abrir con /dmaps bienvenida o desde Acerca de;
-- /dmaps bienvenida reset hace que vuelva a salir sola tras /reload (para probarla).

local _, ns = ...
local T = ns.T

local W = {}
ns.Welcome = W

-- el alto sale del texto (cada idioma ocupa distinto); si no cabe en la pantalla, se encoge
local WIDTH, HEIGHT = 680, 880
local NOTICE_W, NOTICE_H = 480, 360
local LOGO_OUT = 62   -- lo que el logo asoma por encima del borde
-- versión del texto de la casilla de compartir: 2 = jefes, misiones y botín. Quien vio la 1
-- (solo jefes) ve el aviso una vez más y, mientras, solo se comparten jefes
W.NOTICE_VERSION = 3
local LOGO = "Interface\\AddOns\\DungeonMaps\\Media\\Logo"
local frame, notice
local offered, noticeOffered = false, false

local function close()
  if frame then frame:Hide() end
end

local function build()
  local UI = ns.UI
  local f = CreateFrame("Frame", "DungeonMapsWelcome", UIParent)
  frame = f
  f:SetSize(WIDTH, HEIGHT)
  f:SetPoint("CENTER", 0, -20)
  f:SetFrameStrata("DIALOG")
  f:SetFrameLevel(40)
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  f:SetScript("OnHide", function()
    ns.db.welcomed = true
    -- la bienvenida explica lo de compartir: ya cuenta como aviso visto
    ns.db.shareNoticeSeen = true
    ns.db.shareNoticeV = W.NOTICE_VERSION
    ns.Contribute.SetSharing(ns.db.shareBosses)
  end)
  f:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, "DungeonMapsWelcome") end
  UI.dress(f)

  -- el logo (aro de Forever con la brújula y la cinta), a caballo del borde de arriba. El marco
  -- metálico es un marco hijo por encima de la ventana: el logo y la X van en uno más alto aún
  local top = CreateFrame("Frame", nil, f)
  top:SetAllPoints()
  top:SetFrameLevel((f.metal and f.metal:GetFrameLevel() or f:GetFrameLevel()) + 10)
  local icon = top:CreateTexture(nil, "OVERLAY", nil, 3)
  icon:SetTexture(LOGO)
  icon:SetSize(320, 160)
  icon:SetPoint("TOP", 0, 62)

  -- la X del juego, dentro de la barra de título como en las opciones
  local closeBtn
  if UIPanelCloseButton or (C_Texture and C_Texture.GetAtlasInfo) then
    local ok, b = pcall(CreateFrame, "Button", nil, top, "UIPanelCloseButton")
    if ok then closeBtn = b end
  end
  if closeBtn then
    closeBtn:SetSize(24, 24)
    closeBtn:SetPoint("TOPRIGHT", -8, -3)
  else
    closeBtn = CreateFrame("Button", nil, top)
    closeBtn:SetSize(26, 26)
    closeBtn:SetPoint("TOPRIGHT", -14, -14)
    local closeArt = UI.art(closeBtn, "ARTWORK", 96, 160, 32, 32)
    closeArt:SetAllPoints()
    closeBtn:SetScript("OnEnter", function() closeArt:SetVertexColor(1, 0.85, 0.5) end)
    closeBtn:SetScript("OnLeave", function() closeArt:SetVertexColor(1, 1, 1) end)
  end
  closeBtn:SetScript("OnClick", function() UI.click(); close() end)
  W.closeButton = closeBtn

  local title = UI.label(f, 24, UI.AMBER, ns.FONT_TITLE)
  title:SetPoint("TOP", 0, -126)
  title:SetJustifyH("CENTER")
  title:SetText(T("welcome_title"))

  local intro = UI.label(f, 14, UI.INK)
  intro:SetPoint("TOP", title, "BOTTOM", 0, -10)
  intro:SetWidth(WIDTH - 120)
  intro:SetJustifyH("CENTER")
  intro:SetSpacing(3)
  intro:SetText(T("welcome_intro"))

  -- tres apartados con su cabecera, en una columna centrada, bajo la entradilla (que ocupa más o
  -- menos líneas según el idioma)
  local bodyTop = math.ceil(126 + (title:GetStringHeight() or 30) + 10 + (intro:GetStringHeight() or 40) + 22)
  local body = CreateFrame("Frame", nil, f)
  body:SetPoint("TOPLEFT", 60, -bodyTop)
  body:SetPoint("BOTTOMRIGHT", -60, 70)
  local col = UI.column(body, 0, WIDTH - 120)
  col:Header(T("welcome_how_title"))
  col:Text(T("welcome_how"), UI.INK)
  col:Header(T("welcome_see_title"))
  col:Text(T("welcome_see"), UI.INK)
  col:Header(T("welcome_allies_title"))
  col:Text(T("welcome_allies"), UI.INK)
  col:Text(T("welcome_options"))
  -- compartir jefes: opcional, marcado por defecto, y diciendo qué se envía
  col:Header(T("share_title"))
  col:Check(T("share_check"), nil, function() return ns.db.shareBosses ~= false end,
    function(v) ns.Contribute.SetSharing(v) end)
  col:Text(T("share_note"), UI.INK)
  -- la ventana, tan alta como su contenido más los botones de abajo
  local h = math.ceil(bodyTop + col.y + 84)
  f:SetHeight(h)
  if f.FitBackdrop then f.FitBackdrop() end
  W._fit = { top = bodyTop, body = col.y, height = h }

  local ok = UI.button(f, T("welcome_ok"), close, 200)
  ok:SetPoint("BOTTOMRIGHT", f, "BOTTOM", -8, 26)
  local atlas = UI.button(f, T("welcome_atlas"), function()
    close()
    ns.Options.Open("atlas")
  end, 200)
  atlas:SetPoint("BOTTOMLEFT", f, "BOTTOM", 8, 26)
end

-- encoge una ventana (con lo que asome por arriba) si no cabe en la pantalla
local function fitScreen(f, extra)
  local sh = UIParent and UIParent.GetHeight and UIParent:GetHeight()
  local h = (f:GetHeight() or 0) + (extra or 0)
  if type(sh) == "number" and sh > 0 and h > 0 then
    f:SetScale(math.min(1, sh * 0.94 / h))
  end
end

function W.Show()
  if not frame then build() end
  fitScreen(frame, LOGO_OUT)
  frame:Show()
end

-- Para probarla: olvida que ya la viste; con /reload vuelve a salir sola como la primera vez
function W.Reset()
  ns.db.welcomed = nil
  offered = false
end

-- solo para las pruebas: permite ofrecer otra vez el aviso en la misma sesión
function W.ResetNotice() noticeOffered = false end

function W.IsShown() return frame and frame:IsShown() or false end

-- Aviso único de compartir jefes, para quien ya vio la bienvenida antes de que existiera
local function buildNotice()
  local UI = ns.UI
  local f = CreateFrame("Frame", "DungeonMapsShareNotice", UIParent)
  notice = f
  f:SetSize(NOTICE_W, NOTICE_H)
  f:SetPoint("CENTER", 0, 40)
  f:SetFrameStrata("DIALOG")
  f:SetFrameLevel(40)
  f:SetToplevel(true)
  f:SetClampedToScreen(true)
  f:EnableMouse(true)
  f:SetMovable(true)
  f:RegisterForDrag("LeftButton")
  f:SetScript("OnDragStart", function(self) self:StartMoving() end)
  f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
  f:SetScript("OnHide", function()
    ns.db.shareNoticeSeen = true
    ns.db.shareNoticeV = W.NOTICE_VERSION
    ns.Contribute.SetSharing(ns.db.shareBosses)
  end)
  f:Hide()
  if UISpecialFrames then table.insert(UISpecialFrames, "DungeonMapsShareNotice") end
  UI.dress(f)
  local body = CreateFrame("Frame", nil, f)
  body:SetPoint("TOPLEFT", 30, -24)
  body:SetPoint("BOTTOMRIGHT", -30, 64)
  local col = UI.column(body, 0, NOTICE_W - 60)
  col:Header(T("share_title"))
  col:Check(T("share_check"), nil, function() return ns.db.shareBosses ~= false end,
    function(v) ns.Contribute.SetSharing(v) end)
  col:Text(T("share_note"), UI.INK)
  local h = math.ceil(24 + col.y + 70)
  f:SetHeight(h)
  if f.FitBackdrop then f.FitBackdrop() end
  W._noticeFit = { body = col.y, height = h }
  local ok = UI.button(f, T("welcome_ok"), function() f:Hide() end, 200)
  ok:SetPoint("BOTTOM", f, "BOTTOM", 0, 22)
  fitScreen(f)
end

local function noticeSeen()
  return ns.db.shareNoticeSeen and (tonumber(ns.db.shareNoticeV) or 1) >= W.NOTICE_VERSION
end

function W.OfferShareNotice()
  if noticeOffered or not ns.db or not ns.db.welcomed or noticeSeen() then return end
  noticeOffered = true
  C_Timer.After(6, function()
    if InCombatLockdown and InCombatLockdown() then
      noticeOffered = false   -- se volverá a intentar en la próxima entrada al mundo
      return
    end
    if noticeSeen() then return end
    if not notice then buildNotice() end
    notice:Show()
  end)
end

-- La primera vez: unos segundos después de entrar al mundo y fuera de combate
function W.Offer()
  if offered or not ns.db or ns.db.welcomed then return end
  offered = true
  C_Timer.After(4, function()
    if InCombatLockdown and InCombatLockdown() then
      offered = false   -- se volverá a intentar en la próxima entrada al mundo
      return
    end
    W.Show()
  end)
end
