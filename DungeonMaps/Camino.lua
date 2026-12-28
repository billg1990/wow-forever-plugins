-- Dungeon Maps · la ruta de la mazmorra
-- Una línea de la entrada a cada jefe en el orden de los encuentros (Data/Routes.lua, que calcula
-- tools/make_routes.lua por el suelo de verdad de la build, lejos de las paredes). El tramo hasta
-- el siguiente jefe vivo va resaltado y con flechas; los de jefes ya muertos, apagados; los que
-- quedan después, a media luz. Se dibuja con los jefes (Bosses.Draw), debajo de sus iconos, en el
-- atlas, el mapa del mundo y el minimapa, y respeta el filtro de plantas del lienzo.

local _, ns = ...
local C = {}
ns.Camino = C

local NEXT = { 1, 0.82, 0.28 }      -- dorado: hacia el siguiente jefe
local LATER = { 0.93, 0.86, 0.66 }  -- lo que queda después
local DONE = { 0.6, 0.6, 0.6 }      -- tramos de jefes ya muertos
local PIECE = { mini = 8, world = 20, paper = 20 }   -- px por trocito (para recortar al borde)
local THICK = { mini = 2, world = 3.2, paper = 3.2 }
local ARROW_EVERY = { mini = 40, world = 70, paper = 70 }
local MAX_LINES = 1800

local pools = {}
local cache = {}

-- tramos de una instancia: { { enc, entry, x, y, z, ... }, ... } (de Data/Routes.lua)
function C.Legs(id)
  if not id then return nil end
  local c = cache[id]
  if c == nil then
    local raw = ns.RouteData and ns.RouteData[id]
    c = false
    if raw and #raw > 0 then
      c = {}
      for _, r in ipairs(raw) do
        local pts = {}
        for q = 3, #r do pts[#pts + 1] = r[q] end
        if #pts >= 6 then c[#c + 1] = { enc = r[1], entry = r[2] == 1, pts = pts } end
      end
      if #c == 0 then c = false end
    end
    cache[id] = c
  end
  return c or nil
end

local function enabled()
  local db = ns.db
  return not db or db.route ~= false
end

local function killed(enc) return ns.Bosses and ns.Bosses.IsKilled and ns.Bosses.IsKilled(enc) end

-- el tramo que lleva al siguiente jefe vivo (índice), o nil si ya cayeron todos
function C.NextLeg(id)
  local L = C.Legs(id)
  if not L then return nil end
  for i, leg in ipairs(L) do
    if not killed(leg.enc) then return i end
  end
  return nil
end

-- (para las pruebas) cuántas líneas se ven
function C._Shown(style)
  local p, n = pools[style], 0
  for _, l in ipairs(p and p.lines or {}) do if l:IsShown() then n = n + 1 end end
  return n
end

function C.HideAll(style)
  local p = pools[style]
  if not p then return end
  for _, l in ipairs(p.lines) do l:Hide() end
end

-- lines: marco donde crear las líneas; f: el marco del lienzo (centro = origen de Project);
-- visible(dx, dy, pad): si un punto del lienzo se ve (el minimapa redondo recorta en círculo)
function C.Draw(style, lines, canvas, f, visible, id)
  local p = pools[style]
  if not p then p = { lines = {} }; pools[style] = p end
  local n = 0
  local L = enabled() and C.Legs(id)
  -- tu propia ruta (EditorRuta.lua), si la usas o la estás editando: un solo trazo, todo resaltado
  local mine = ns.EditorRuta and id and ns.EditorRuta.Custom(id)
  local editing = ns.EditorRuta and ns.EditorRuta.Editing(id)
  if mine and (enabled() or editing) then
    L = { { enc = false, pts = mine } }
  end
  if L then
    local nextI = mine and 1 or C.NextLeg(id)
    local piece, thick = PIECE[style] or 20, THICK[style] or 3
    local every = ARROW_EVERY[style] or 70
    local function line(ax, ay, bx, by, col, alpha, th)
      if n >= MAX_LINES then return end
      n = n + 1
      local l = p.lines[n]
      if not l then
        l = lines:CreateLine(nil, "BORDER")
        l:SetColorTexture(1, 1, 1, 1)
        p.lines[n] = l
      end
      if l:GetParent() ~= lines then l:SetParent(lines) end
      l:SetStartPoint("CENTER", f, ax, -ay)
      l:SetEndPoint("CENTER", f, bx, -by)
      l:SetThickness(th)
      l:SetVertexColor(col[1], col[2], col[3], alpha)
      l:Show()
    end
    -- primero los demás tramos y al final el siguiente, para que quede encima
    local order = {}
    for i = 1, #L do if i ~= nextI then order[#order + 1] = i end end
    if nextI then order[#order + 1] = nextI end
    for _, i in ipairs(order) do
      local leg = L[i]
      local isNext = i == nextI
      local dead = leg.enc and killed(leg.enc)
      local col = isNext and NEXT or (dead and DONE or LATER)
      local base = isNext and 0.95 or (dead and 0.35 or 0.6)
      local th = isNext and thick or thick * 0.7
      local pts = leg.pts
      -- editando: cada punto con una crucecita
      if editing then
        for q = 1, #pts - 2, 3 do
          local px, py = canvas:Project(pts[q], pts[q + 1], pts[q + 2])
          if visible(px, py, 0) then
            line(px - 4, py - 4, px + 4, py + 4, NEXT, 1, 2)
            line(px - 4, py + 4, px + 4, py - 4, NEXT, 1, 2)
          end
        end
      end
      local sinceArrow = every * 0.5
      for q = 1, #pts - 5, 3 do
        local z1, z2 = pts[q + 2], pts[q + 5]
        local wgt = canvas:FloorWeight(math.min(z1, z2) - 3, math.max(z1, z2) + 3)
        local x1, y1 = canvas:Project(pts[q], pts[q + 1], z1)
        local x2, y2 = canvas:Project(pts[q + 3], pts[q + 4], z2)
        local len = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
        if wgt > 0 and len > 0.5 then
          local alpha = base * (wgt < 1 and 0.4 or 1)
          local ux, uy = (x2 - x1) / len, (y2 - y1) / len
          local t = 0
          while t < len do
            local t2 = math.min(len, t + piece)
            local ax, ay, bx, by = x1 + ux * t, y1 + uy * t, x1 + ux * t2, y1 + uy * t2
            if visible(ax, ay, 0) and visible(bx, by, 0) then line(ax, ay, bx, by, col, alpha, th) end
            t = t2
          end
          if isNext then
            local pos = every - sinceArrow
            while pos < len do
              local ax, ay = x1 + ux * pos, y1 + uy * pos
              if visible(ax, ay, 0) then
                local sz = style == "mini" and 4 or 6
                local tx, ty = ax + ux * sz * 0.6, ay + uy * sz * 0.6
                for side = -1, 1, 2 do
                  line(tx, ty, tx - ux * sz * 1.4 - uy * sz * side, ty - uy * sz * 1.4 + ux * sz * side, col, alpha, th)
                end
              end
              pos = pos + every
            end
            sinceArrow = len - (pos - every)
          end
        end
      end
    end
  end
  for k = n + 1, #p.lines do p.lines[k]:Hide() end
end
