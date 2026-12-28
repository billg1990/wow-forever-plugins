-- Dungeon Maps: modelo 3D ampliado del boss o raro al pasar el ratón por su círculo o su casilla.
-- Un marco junto al tooltip con el modelo de la criatura girando despacio: canto de bronce para
-- los bosses, plateado con el emblema de raro (las alas de Icons.tga) para los raros.
local _, ns = ...
local M = {}
ns.BossModel = M

local ICONS = "Interface\\AddOns\\DungeonMaps\\Media\\Icons"
local SIZE = 190                       -- lado del marco, en píxeles de interfaz
local SPIN = 0.5                       -- giro, en radianes por segundo
local EDGE = {
  boss = { 0.80, 0.60, 0.30 },         -- bronce, como el aro del mapa
  rare = { 0.78, 0.84, 0.95 },         -- plata, como el borde de raro
}
-- celda del aro en Icons.tga (col, fila), hueco para el retrato y su desplazamiento (en lados)
local EMBLEM = { boss = { 1, 3, hole = 42 / 64, dy = 0 }, rare = { 2, 3, hole = 31 / 64, dy = 1 / 64 } }
local EMBLEM_SIZE = 46
local MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"

local frame, model, owner, shownMark

-- qué criatura es (la lista se rehace con tablas nuevas al aprender un sitio o un retrato)
local function keyOf(m)
  return m and ((m.kind or "") .. ":" .. tostring(m.enc or m.id or m.name)) or nil
end

local function cell(tex, col, row)
  tex:SetTexCoord(col / 4, (col + 1) / 4, row / 4, (row + 1) / 4)
end

local function build()
  frame = CreateFrame("Frame", "DungeonMapsBossModel", UIParent)
  frame:SetSize(SIZE, SIZE)
  frame:SetFrameStrata("TOOLTIP")
  frame:SetClampedToScreen(true)
  frame:Hide()
  frame.edge = frame:CreateTexture(nil, "BACKGROUND")
  frame.edge:SetAllPoints()
  frame.inner = frame:CreateTexture(nil, "BORDER")
  frame.inner:SetPoint("TOPLEFT", 2, -2)
  frame.inner:SetPoint("BOTTOMRIGHT", -2, 2)
  frame.inner:SetColorTexture(0.03, 0.025, 0.02, 0.94)
  -- luz tenue de abajo arriba, para que el modelo no flote en negro
  frame.glow = frame:CreateTexture(nil, "BORDER", nil, 1)
  frame.glow:SetPoint("BOTTOMLEFT", 2, 2)
  frame.glow:SetPoint("BOTTOMRIGHT", -2, 2)
  frame.glow:SetHeight(SIZE * 0.45)
  frame.glow:SetColorTexture(1, 1, 1, 1)
  if frame.glow.SetGradient and CreateColor then
    frame.glow:SetGradient("VERTICAL", CreateColor(0.35, 0.27, 0.14, 0.35), CreateColor(0.35, 0.27, 0.14, 0))
  else
    frame.glow:SetAlpha(0.08)
  end
  -- emblema del tipo (aro de bronce o borde de raro con alas) arriba, sobre el canto, con el
  -- retrato de la criatura dentro (en círculo), como su marca en el mapa
  frame.emblem = frame:CreateTexture(nil, "OVERLAY", nil, 2)
  frame.emblem:SetSize(EMBLEM_SIZE, EMBLEM_SIZE)
  frame.emblem:SetPoint("CENTER", frame, "TOP", 0, -1)
  frame.emblem:SetTexture(ICONS)
  frame.portrait = frame:CreateTexture(nil, "OVERLAY", nil, 1)
  if frame.CreateMaskTexture then
    local mask = frame:CreateMaskTexture()
    mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(frame.portrait)
    frame.portrait:AddMaskTexture(mask)
  end

  local ok, m = pcall(CreateFrame, "PlayerModel", nil, frame)
  if ok and m then
    model = m
    frame.model = m
    model:SetPoint("TOPLEFT", 4, -22)
    model:SetPoint("BOTTOMRIGHT", -4, 4)
    model.facing = 0
    frame:SetScript("OnUpdate", function(_, elapsed)
      -- si el círculo desaparece con el ratón encima (el mapa se redibuja), no llega OnLeave
      -- ni si el mapa reutiliza ese círculo para otra criatura
      if owner and (not owner:IsVisible() or keyOf(owner.mark) ~= shownMark
          or (owner.IsMouseOver and not owner:IsMouseOver())) then
        return M.Hide()
      end
      model.facing = (model.facing + elapsed * SPIN) % (2 * math.pi)
      if model.SetFacing then model:SetFacing(model.facing) end
    end)
  end
end

local function place(anchor)
  frame:ClearAllPoints()
  local tip = GameTooltip
  if tip and tip:IsShown() and tip:GetOwner() == anchor then
    -- debajo del tooltip; si no cabe abajo, encima
    local bottom = tip:GetBottom()
    local scale = tip:GetEffectiveScale() / frame:GetEffectiveScale()
    -- con el tooltip a la izquierda de lo señalado (el rastreador de jefes), el modelo se alinea por
    -- la derecha del tooltip para no tapar lo señalado
    local tr, al = tip:GetRight(), anchor.GetLeft and anchor:GetLeft()
    local side = (tr and al and tr * tip:GetEffectiveScale() <= al * anchor:GetEffectiveScale() + 2) and "RIGHT" or "LEFT"
    if bottom and bottom * scale < SIZE + 8 then
      frame:SetPoint("BOTTOM" .. side, tip, "TOP" .. side, 0, 4)
    else
      frame:SetPoint("TOP" .. side, tip, "BOTTOM" .. side, 0, -4)
    end
  else
    frame:SetPoint("LEFT", anchor, "RIGHT", 8, 0)
  end
end

-- muestra el modelo de la criatura junto al tooltip de `anchor`; kind = "boss" o "rare"
function M.Show(anchor, display, kind)
  if ns.db and ns.db.bossModel == false then return M.Hide() end
  if not (display and display > 0) then return M.Hide() end
  if not frame then build() end
  if not model then return end
  kind = EDGE[kind] and kind or "boss"
  local e = EDGE[kind]
  frame.edge:SetColorTexture(e[1], e[2], e[3], 1)
  local em = EMBLEM[kind]
  cell(frame.emblem, em[1], em[2])
  local hole = EMBLEM_SIZE * em.hole
  frame.portrait:ClearAllPoints()
  frame.portrait:SetPoint("CENTER", frame.emblem, "CENTER", 0, -EMBLEM_SIZE * em.dy)
  frame.portrait:SetSize(hole, hole)
  local face = SetPortraitTextureFromCreatureDisplayID
    and pcall(SetPortraitTextureFromCreatureDisplayID, frame.portrait, display)
  frame.portrait:SetShown(face and true or false)
  owner, shownMark = anchor, keyOf(anchor.mark)
  if model.ClearModel then model:ClearModel() end
  local shown = pcall(model.SetDisplayInfo, model, display)
  if not shown then return M.Hide() end
  if model.SetPortraitZoom then model:SetPortraitZoom(0) end
  if model.SetCamDistanceScale then model:SetCamDistanceScale(1.15) end
  if model.SetPosition then model:SetPosition(0, 0, 0) end
  model.facing = 0.5                  -- un poco de lado, que se vea el volumen
  if model.SetFacing then model:SetFacing(model.facing) end
  place(anchor)
  frame:Show()
end

-- se esconde si lo abrió `anchor` (o siempre, sin argumento)
function M.Hide(anchor)
  if not frame or (anchor and anchor ~= owner) then return end
  frame:Hide()
  owner, shownMark = nil, nil
  if model and model.ClearModel then model:ClearModel() end
end

function M.IsShown() return frame ~= nil and frame:IsShown() end
