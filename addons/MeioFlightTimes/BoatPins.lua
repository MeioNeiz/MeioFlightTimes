-- Boats and zeppelins where they are now, on the world map and the minimap. A timed route's
-- cycle (Boats.lua) and its recorded track (BoatPaths.lua) give the position; a route not
-- timed yet has no pin. World map: our own data provider and pin template, nothing of
-- WorldMapFrame's is written. Minimap: frames of our own on Minimap, placed by world yards
-- around the player (as MeioQuests' minimap pins, after HereBeDragons-Pins by Nevcairiel, BSD).
local _, ns = ...
local BOATS, PATHS = ns.BOATS or {}, ns.BOAT_PATHS or {}
local TEMPLATE = "MeioFlightTimesBoatPinTemplate"
-- the client's top-down minimap vehicles, nose up: it has no boat, so boats get the airship hull
local ICON = { Boat = 237611, Zeppelin = 237612 }
-- Interface\CharacterFrame\TempPortraitAlphaMask: a soft white circle
local DISC = 130924
local SIZE_ZONE, SIZE_CONTINENT, SIZE_MINIMAP = 40, 30, 26
local MAP_STEP = 0.05
-- a vessel this far past the minimap's edge at a near pass may sail onto it before the next
local NEAR_EXTRA = 200
local PREFIX = "|cffb090ffMeioFlightTimes:|r "
local GREEN, MUTED = "|cff80ff80", "|cff999999"
-- yards across the minimap's radius by zoom, for clients without C_Minimap.GetViewRadius
local RADIUS = {
    indoor = { [0] = 150, 120, 90, 60, 40, 25 },
    outdoor = { [0] = 233 + 1 / 3, 200, 166 + 2 / 3, 133 + 1 / 6, 100, 66 + 2 / 3 },
}
-- round quadrants per GetMinimapShape(): { upper-left, lower-left, upper-right, lower-right }
local SHAPES = {
    ["SQUARE"] = { false, false, false, false },
    ["CORNER-TOPLEFT"] = { true, false, false, false },
    ["CORNER-TOPRIGHT"] = { false, false, true, false },
    ["CORNER-BOTTOMLEFT"] = { false, true, false, false },
    ["CORNER-BOTTOMRIGHT"] = { false, false, false, true },
    ["SIDE-LEFT"] = { true, true, false, false },
    ["SIDE-RIGHT"] = { false, false, true, true },
    ["SIDE-TOP"] = { true, false, true, false },
    ["SIDE-BOTTOM"] = { false, true, false, true },
    ["TRICORNER-TOPLEFT"] = { true, true, true, false },
    ["TRICORNER-TOPRIGHT"] = { true, false, true, true },
    ["TRICORNER-BOTTOMLEFT"] = { true, true, false, true },
    ["TRICORNER-BOTTOMRIGHT"] = { false, true, true, true },
}

local secret = issecretvalue or function(_) return false end

local function Say(msg) DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg) end

-- off by default until seen in game
local function MapOn() return ns.db and ns.db.boatMap == true end
local function MinimapOn() return ns.db and ns.db.boatMinimap == true end

-- where vessel id is now: continent, world X, Y (UnitPosition's order), heading; nil while
-- the route isn't timed or the vessel is behind a loading screen
local at = {}
local function Position(id)
    local path, c = PATHS[id], ns.BoatCycle(id)
    if not (path and c) then return end
    local k = at[id] or 2
    if path[k - 1][1] > c then k = 2 end
    while path[k] and path[k][1] <= c do k = k + 1 end
    local b = path[k]
    -- a round trip a little longer than the recorded track: waiting at the first dock
    if not b then
        local p = path[#path]
        return p[2], p[3], p[4], p[5]
    end
    at[id] = k
    if b[6] then return end
    local a = path[k - 1]
    local f = (c - a[1]) / (b[1] - a[1])
    return b[2], a[3] + (b[3] - a[3]) * f, a[4] + (b[4] - a[4]) * f, b[5]
end
ns.BoatPosition = Position

-- the icon on a dark disc: a grey silhouette alone is lost on the parchment and the terrain
local function Paint(f, id)
    if not f.Disc then
        f.Disc = f:CreateTexture(nil, "BACKGROUND")
        f.Disc:SetAllPoints()
        f.Disc:SetTexture(DISC)
        f.Disc:SetVertexColor(0, 0, 0, 0.65)
    end
    f.Icon:SetTexture(ICON[BOATS[id][1]] or ICON.Boat)
    -- the silhouette fills about half its texture; the disc still rings it
    f.Icon:ClearAllPoints()
    f.Icon:SetPoint("CENTER")
    f.Icon:SetSize(f:GetWidth() * 1.25, f:GetHeight() * 1.25)
end

-- "Boat to Theramore", "arrives in 1:23"; or in port, leaving for the next dock
local function Where(id)
    local r = BOATS[id]
    local kind = r[1] == "Zeppelin" and "Zeppelin" or "Boat"
    local soonest, si
    for i, d in ipairs(r[4]) do
        local docked, leaves, arrives = ns.DockState(id, i)
        if docked == nil then return end
        if docked then
            local to = r[4][i % #r[4] + 1][1]
            return kind .. " in port at " .. d[1], GREEN .. "leaves for " .. to .. " in "
                .. ns.Clock(leaves) .. "|r"
        end
        if not soonest or arrives < soonest then soonest, si = arrives, i end
    end
    return kind .. " to " .. r[4][si][1], "arrives in " .. ns.Clock(soonest)
end

local function Tooltip(owner, anchor, id)
    local head, line = Where(id)
    if not head then return end
    GameTooltip:SetOwner(owner, anchor)
    GameTooltip:AddLine(head, 1, 1, 1)
    GameTooltip:AddLine(line, 1, 1, 1)
    local names = {}
    for _, d in ipairs(BOATS[id][4]) do names[#names + 1] = d[1] end
    GameTooltip:AddLine(MUTED .. table.concat(names, " - ") .. "|r")
    GameTooltip:Show()
end

-- the routes with a pin: the player's faction and neutral, with a track
local function Routes()
    local out = {}
    for id in pairs(PATHS) do
        if BOATS[id] and ns.BoatMine(id) then out[#out + 1] = id end
    end
    table.sort(out)
    return out
end

--------------------------------------------------
-- World map
--------------------------------------------------
local provider, map

local function PlaceMapPin(pin)
    local cont, x, y, heading = Position(pin.id)
    local pos
    if cont then
        local ok, _, p = pcall(C_Map.GetMapPosFromWorldPos, cont --[[@as number]],
            CreateVector2D(x --[[@as number]], y --[[@as number]]),
            pin:GetMap():GetMapID())
        pos = ok and p
    end
    if not (pos and pos.x and pos.x >= 0 and pos.x <= 1 and pos.y >= 0 and pos.y <= 1) then
        pin:Hide()
        return
    end
    pin:SetPosition(pos.x, pos.y)
    pin.Icon:SetRotation(heading)
    pin:Show()
end

local Pin = {}

function Pin:OnLoad()
    self:SetScalingLimits(1, 1.0, 1.2)
end

function Pin:OnAcquired(id)
    self.id = id
    self:UseFrameLevelType("PIN_FRAME_LEVEL_VEHICLE_BELOW_GROUP_MEMBER")
    local info = C_Map.GetMapInfo(self:GetMap():GetMapID())
    local size = info and info.mapType == Enum.UIMapType.Zone and SIZE_ZONE or SIZE_CONTINENT
    self:SetSize(size, size)
    Paint(self, id)
    PlaceMapPin(self)
end

function Pin:OnReleased() self.id = nil end

-- the map sets right-click passthrough on every pin, protected in a fight; ours take no clicks
function Pin:SetPassThroughButtons() end

function Pin:OnMouseEnter() Tooltip(self, "ANCHOR_RIGHT", self.id) end
function Pin:OnMouseLeave() GameTooltip_Hide() end

local mapDriver = CreateFrame("Frame")
local mapWait = 0
local function MapUpdate(_, elapsed)
    mapWait = mapWait - elapsed
    if mapWait > 0 then return end
    mapWait = MAP_STEP
    for pin in map:EnumeratePinsByTemplate(TEMPLATE) do
        if pin.id then PlaceMapPin(pin) end
    end
end

local function SetupMap()
    if provider or not (WorldMapFrame and MapCanvasDataProviderMixin and MapCanvasPinMixin) then
        return
    end
    map = WorldMapFrame
    MeioFlightTimesBoatPinMixin = CreateFromMixins(MapCanvasPinMixin, Pin)
    provider = CreateFromMixins(MapCanvasDataProviderMixin)
    function provider:RemoveAllData()
        self:GetMap():RemoveAllPinsByTemplate(TEMPLATE)
    end
    function provider:RefreshAllData()
        self:RemoveAllData()
        if not MapOn() then return end
        for _, id in ipairs(Routes()) do self:GetMap():AcquirePin(TEMPLATE, id) end
    end
    map:AddDataProvider(provider)
    map:HookScript("OnShow", function() mapDriver:SetScript("OnUpdate", MapUpdate) end)
    map:HookScript("OnHide", function() mapDriver:SetScript("OnUpdate", nil) end)
    if map:IsShown() then mapDriver:SetScript("OnUpdate", MapUpdate) end
end

--------------------------------------------------
-- Minimap
--------------------------------------------------
local frames = {}
local near = {}
local miniDriver = CreateFrame("Frame")

local function MiniFrame(id)
    local f = frames[id]
    if f then return f end
    f = CreateFrame("Frame", nil, Minimap)
    f:SetSize(SIZE_MINIMAP, SIZE_MINIMAP)
    f:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    f.Icon = f:CreateTexture(nil, "ARTWORK")
    f.Icon:SetAllPoints()
    Paint(f, id)
    f.id = id
    -- hover only: clicks fall through to the minimap's ping
    if f.EnableMouseMotion then f:EnableMouseMotion(true) else f:EnableMouse(true) end
    f:SetScript("OnEnter", function(self) Tooltip(self, "ANCHOR_LEFT", self.id) end)
    f:SetScript("OnLeave", GameTooltip_Hide)
    f:Hide()
    frames[id] = f
    return f
end

local function HideMini()
    for _, f in pairs(frames) do f:Hide() end
end

local function Radius()
    if C_Minimap and C_Minimap.GetViewRadius then return C_Minimap.GetViewRadius() end
    local zoom = Minimap.GetZoom and Minimap:GetZoom() or 0
    local inside = IsIndoors and IsIndoors() and "indoor" or "outdoor"
    return RADIUS[inside][zoom] or RADIUS.outdoor[0]
end

local function Facing()
    if GetCVar("rotateMinimap") ~= "1" then return 0 end
    local facing = GetPlayerFacing and GetPlayerFacing()
    if facing and secret(facing) then return nil end
    return facing
end

-- player in the minimap's maths: a west, b north (UnitPosition's second and first values)
local function Player()
    local y, x, _, cont = UnitPosition("player")
    if x and y and not secret(x) then return x, y, cont end
end

local function PlaceMini()
    local px, py, cont = Player()
    local facing = Facing()
    if not (px and facing) then
        HideMini()
        return
    end
    local radius = Radius()
    local w, h = Minimap:GetWidth() / 2, Minimap:GetHeight() / 2
    local shape = GetMinimapShape and SHAPES[GetMinimapShape() or "ROUND"]
    local sin, cos = math.sin(facing), math.cos(facing)
    local shown = {}
    for _, id in ipairs(near) do
        local vc, X, Y, heading = Position(id)
        if vc == cont then
            local dx, dy = px - Y, py - X
            if facing ~= 0 then dx, dy = dx * cos - dy * sin, dx * sin + dy * cos end
            local fx, fy = dx / radius, dy / radius
            local round = true
            if shape and dx ~= 0 and dy ~= 0 then
                local q = dx < 0 and 1 or 3
                round = shape[dy < 0 and q or q + 1]
            end
            local dist = round and (fx * fx + fy * fy) or math.max(fx * fx, fy * fy)
            -- 0.9: keep the icon off the minimap's border
            if dist <= 0.81 then
                local f = MiniFrame(id)
                f:ClearAllPoints()
                f:SetPoint("CENTER", Minimap, "CENTER", fx * w, -fy * h)
                f.Icon:SetRotation(heading - facing)
                f:Show()
                shown[id] = true
            end
        end
    end
    for id, f in pairs(frames) do
        if not shown[id] then f:Hide() end
    end
end
ns.PlaceBoatsMini = PlaceMini

-- which vessels are near enough to be placed every frame; drives the per-frame update
local function NearPass()
    near = {}
    local px, py, cont = Player()
    if MinimapOn() and px and Minimap:IsVisible() then
        local reach = Radius() + NEAR_EXTRA
        for _, id in ipairs(Routes()) do
            local vc, X, Y = Position(id)
            if vc == cont and math.abs(px - Y) + math.abs(py - X) < reach * 1.5 then
                near[#near + 1] = id
            end
        end
    end
    miniDriver:SetScript("OnUpdate", #near > 0 and PlaceMini or nil)
    PlaceMini()
end
ns.BoatsNearPass = NearPass

--------------------------------------------------
-- Toggles: /meioflighttimes boats map|minimap on|off
--------------------------------------------------
local function OnOff(on) return on and GREEN .. "on|r" or "|cffff8080off|r" end

function ns.BoatPinsSlash(which, arg)
    if arg ~= "on" and arg ~= "off" then
        Say("boats " .. which .. ": on or off")
        return
    end
    local on = arg == "on"
    ns.SetBoatPins(which, on)
    Say("boats and zeppelins on the " .. (which == "map" and "world map " or "minimap ")
        .. OnOff(on))
end

function ns.SetBoatPins(which, on)
    if which == "map" then
        ns.db.boatMap = on or nil
        if provider and map:IsShown() then provider:RefreshAllData() end
    else
        ns.db.boatMinimap = on or nil
        NearPass()
    end
end
ns.BoatMapOn, ns.BoatMinimapOn = MapOn, MinimapOn

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
    local ok, err = pcall(SetupMap)
    if not ok then geterrorhandler()(err) end
    if Minimap then
        C_Timer.NewTicker(1, NearPass)
        NearPass()
    end
end)
