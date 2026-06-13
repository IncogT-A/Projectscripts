-- ============================================================
-- PHANTOM DUELS V6 - Full Rewrite
-- Redesigned UI + Anti Aimbot Dodge System integrated
-- ============================================================

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UIS            = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local HttpService    = game:GetService("HttpService")
local Lighting       = game:GetService("Lighting")
local LP             = Players.LocalPlayer

local _isfile    = isfile    or (syn and syn.isfile)    or function() return false end
local _readfile  = readfile   or (syn and syn.readfile)   or function() return nil  end
local _writefile = writefile  or (syn and syn.writefile)  or function() end
local getconnections = getconnections or get_signal_cons or getconnects or (syn and syn.get_signal_cons)

-- ============================================================
-- STATE
-- ============================================================
local State = {
    normalSpeed        = 59,
    carrySpeed         = 30,
    laggerSpeed        = 60,
    lagCarrySpeed      = 45,
    aimbotSpeed        = 56.5,
    speedToggled       = false,
    laggerEnabled      = false,
    laggerMode         = 0,
    infJumpEnabled     = false,
    infJumpMode        = "manual",
    antiRagdollEnabled = false,
    uiLocked           = false,
    isStealing         = false,
    stealStartTime     = nil,
    lastStealTick      = 0,
    autoLeftEnabled    = false,
    autoRightEnabled   = false,
    autoLeftPhase      = 1,
    autoRightPhase     = 1,
    medusaLastUsed     = 0,
    medusaDebounce     = false,
    medusaCounterEnabled = false,
    batAimbotToggled   = false,
    hittingCooldown    = false,
    batCounterEnabled  = false,
    batCounterDebounce = false,
    dropEnabled        = false,
    lastMoveDir        = Vector3.new(0,0,0),
    unwalkEnabled      = false,
    _prevCarry         = 30,
    _prevSpeed         = false,
    _laggerOriginalCarry = 30,
    autoStealEnabled   = false,
    activeConfigName   = nil,
    autoMoveSpeedMode  = "autoswitch",
    -- Dodge
    dodgeEnabled       = false,
    dodgeRadius        = 18,
    dodgeSpeedThreshold= 28,
    dodgeForce         = 72,
    dodgeCooldownTime  = 0.6,
    dodgeCooldown      = false,
    dodgeLastDir       = nil,
}

local Keys = {
    speed     = Enum.KeyCode.Q,
    lagger    = Enum.KeyCode.R,
    autoLeft  = Enum.KeyCode.Z,
    autoRight = Enum.KeyCode.C,
    drop      = Enum.KeyCode.H,
    tpDown    = Enum.KeyCode.V,
    aimbot    = Enum.KeyCode.E,
    autoSteal = Enum.KeyCode.N,
}

local Steal = {
    AutoStealEnabled  = false,
    StealRadius       = 63,
    Data              = {},
    plotCache         = {},
    plotCacheTime     = {},
    cachedPrompts     = {},
    promptCacheTime   = 0,
}

local SavedPositions = {}
local Configs = {}
local CONFIG_SAVE_FILE  = "phantomduelsConfigs.json"
local LAST_CONFIG_FILE  = "phantomduelsLastConfig.json"
local CONFIG_FILE       = "phantomduelsConfig.json"

local POS = {
    L1 = Vector3.new(-476.48,-6.28,92.73),
    L2 = Vector3.new(-483.12,-4.95,94.80),
    R1 = Vector3.new(-476.16,-6.52,25.62),
    R2 = Vector3.new(-483.04,-5.09,23.14),
}

local Conns = {
    autoSteal=nil, antiRag=nil, autoLeft=nil, autoRight=nil,
    aimbot=nil, anchor={}, progress=nil, batCounter=nil,
    unwalk=nil, infJumpHold=nil, infJumpFall=nil, dodge=nil,
}

local PLOT_CACHE_DURATION   = 2
local PROMPT_CACHE_REFRESH  = 0.15
local STEAL_DURATION        = 1.3
local STEAL_COOLDOWN        = 0.1
local MEDUSA_COOLDOWN       = 25
local DROP_AUTO_OFF_DELAY   = 0.15

local h, hrp
local speedBoxRefs   = {}
local keybindBtnRefs = {}
local toggleRefs     = {}
local pageButtons    = {}
local pages          = {}
local statsRefs      = {}
local setAL, setAR, setAB, setCS, setLG
local reopenBtn
local stealPctLbl, progressFill, radValLbl, progressGui
local resetProgressBar
local configNameBox, configListFrame, rebuildConfigList, performSaveNamedConfig
local laggerModeBtn, lagCarrySpeedBox
local mainOuter
local espBillboards = {}
local espRemConns   = {}

-- ============================================================
-- COLORS - Blue/Purple accent dark theme
-- ============================================================
local C = {
    bg          = Color3.fromRGB(10, 10, 14),
    panel       = Color3.fromRGB(13, 13, 18),
    card        = Color3.fromRGB(20, 20, 28),
    cardHov     = Color3.fromRGB(28, 28, 40),
    border      = Color3.fromRGB(90, 80, 180),
    borderDim   = Color3.fromRGB(40, 38, 60),
    borderGlow  = Color3.fromRGB(130, 100, 255),
    text        = Color3.fromRGB(240, 240, 255),
    textSub     = Color3.fromRGB(160, 155, 200),
    textDim     = Color3.fromRGB(90, 88, 120),
    accent      = Color3.fromRGB(120, 90, 255),
    accentAlt   = Color3.fromRGB(80, 160, 255),
    accentGreen = Color3.fromRGB(70, 200, 130),
    accentRed   = Color3.fromRGB(220, 70, 80),
    accentOrange= Color3.fromRGB(255, 160, 50),
    pillOff     = Color3.fromRGB(28, 26, 42),
    pillOn      = Color3.fromRGB(90, 60, 200),
    dotOff      = Color3.fromRGB(80, 78, 110),
    dotOn       = Color3.fromRGB(220, 210, 255),
    header      = Color3.fromRGB(15, 14, 22),
    chipBg      = Color3.fromRGB(22, 20, 36),
    chipText    = Color3.fromRGB(180, 170, 220),
    navIdle     = Color3.fromRGB(18, 17, 28),
    navActive   = Color3.fromRGB(35, 30, 65),
    statBg      = Color3.fromRGB(16, 15, 26),
    MB_bg       = Color3.fromRGB(8, 7, 14),
    MB_off      = Color3.fromRGB(18, 17, 28),
    MB_on       = Color3.fromRGB(55, 40, 120),
}

-- ============================================================
-- HELPERS
-- ============================================================
local function mkCorner(p, r)
    local c = Instance.new("UICorner", p)
    c.CornerRadius = UDim.new(0, r or 8)
    return c
end

local function mkStroke(p, col, th)
    local s = Instance.new("UIStroke", p)
    s.Color = col or C.borderDim
    s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    return s
end

local function mkGrad(p, c0, c1, rot)
    local g = Instance.new("UIGradient", p)
    g.Color = ColorSequence.new(c0 or C.accent, c1 or C.accentAlt)
    g.Rotation = rot or 90
    return g
end

local function getKeyName(kc)
    if kc == nil or kc == Enum.KeyCode.Unknown then return "--" end
    local n = kc.Name
    if n == "Unknown"      then return "--"   end
    if n == "LeftControl"  then return "CTRL" end
    if n == "RightControl" then return "RCTL" end
    if n == "LeftShift"    then return "SHFT" end
    if n == "Space"        then return "SPC"  end
    return n:sub(1,4):upper()
end

local function makeDraggable(frame, handle)
    local src = handle or frame
    local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
    src.InputBegan:Connect(function(inp)
        if State.uiLocked then return end
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = inp.Position; startPos = frame.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    src.InputChanged:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            dragInput = inp
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if inp == dragInput and dragging and not State.uiLocked then
            local dx = inp.Position.X - dragStart.X
            local dy = inp.Position.Y - dragStart.Y
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset+dx, startPos.Y.Scale, startPos.Y.Offset+dy)
        end
    end)
end

local function bindTapOnly(button, onTap)
    local pressedPos, moved = nil, false
    button.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            pressedPos = inp.Position; moved = false
        end
    end)
    button.InputChanged:Connect(function(inp)
        if not pressedPos then return end
        if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
            if (inp.Position - pressedPos).Magnitude > 8 then moved = true end
        end
    end)
    button.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            local should = pressedPos and not moved
            pressedPos = nil
            if should and onTap then onTap() end
        end
    end)
end

local function serializePos(pos)
    return { xScale=pos.X.Scale, xOffset=pos.X.Offset, yScale=pos.Y.Scale, yOffset=pos.Y.Offset }
end

local function deserializePos(data, fallback)
    if type(data) ~= "table" then return fallback end
    return UDim2.new(
        tonumber(data.xScale)  or fallback.X.Scale,
        tonumber(data.xOffset) or fallback.X.Offset,
        tonumber(data.yScale)  or fallback.Y.Scale,
        tonumber(data.yOffset) or fallback.Y.Offset
    )
end

local function applySavedPosition(frame, key)
    if SavedPositions[key] then
        frame.Position = deserializePos(SavedPositions[key], frame.Position)
    end
end

local function saveFramePosition(key, frame)
    SavedPositions[key] = serializePos(frame.Position)
end

local function watchFramePosition(key, frame)
    local token = 0
    frame:GetPropertyChangedSignal("Position"):Connect(function()
        SavedPositions[key] = serializePos(frame.Position)
        token = token + 1
        local cur = token
        task.delay(0.25, function()
            if token == cur then pcall(function()
                local cfg = { normalSpeed=State.normalSpeed, carrySpeed=State.carrySpeed,
                    laggerSpeed=State.laggerSpeed, lagCarrySpeed=State.lagCarrySpeed,
                    stealRadius=Steal.StealRadius, positions=SavedPositions,
                    speedKey=Keys.speed and Keys.speed.Name or "Unknown",
                    autoLeftKey=Keys.autoLeft and Keys.autoLeft.Name or "Unknown",
                    autoRightKey=Keys.autoRight and Keys.autoRight.Name or "Unknown",
                    dropKey=Keys.drop and Keys.drop.Name or "Unknown",
                    laggerKey=Keys.lagger and Keys.lagger.Name or "Unknown",
                    tpDownKey=Keys.tpDown and Keys.tpDown.Name or "Unknown",
                    aimbotKey=Keys.aimbot and Keys.aimbot.Name or "Unknown",
                    autoStealKey=Keys.autoSteal and Keys.autoSteal.Name or "Unknown",
                }
                local ok, enc = pcall(function() return HttpService:JSONEncode(cfg) end)
                if ok then pcall(function() _writefile(CONFIG_FILE, enc) end) end
            end) end
        end)
    end)
end

-- ============================================================
-- CONFIG SAVE/LOAD
-- ============================================================
local function buildConfigSnapshot()
    return {
        normalSpeed=State.normalSpeed, carrySpeed=State.carrySpeed,
        laggerSpeed=State.laggerSpeed, lagCarrySpeed=State.lagCarrySpeed,
        stealRadius=Steal.StealRadius,
        infJump=State.infJumpEnabled, antiRagdoll=State.antiRagdollEnabled,
        medusaCounter=State.medusaCounterEnabled, batCounter=State.batCounterEnabled,
        autoSteal=Steal.AutoStealEnabled, speedToggled=State.speedToggled,
        laggerEnabled=State.laggerEnabled, laggerMode=State.laggerMode,
        unwalkEnabled=State.unwalkEnabled, batAimbotToggled=State.batAimbotToggled,
        dodgeEnabled=State.dodgeEnabled, dodgeRadius=State.dodgeRadius,
        dodgeForce=State.dodgeForce, dodgeCooldownTime=State.dodgeCooldownTime,
        dodgeSpeedThreshold=State.dodgeSpeedThreshold,
        guiPositions=SavedPositions,
        keys={
            speed=Keys.speed and Keys.speed.Name or "Unknown",
            lagger=Keys.lagger and Keys.lagger.Name or "Unknown",
            autoLeft=Keys.autoLeft and Keys.autoLeft.Name or "Unknown",
            autoRight=Keys.autoRight and Keys.autoRight.Name or "Unknown",
            drop=Keys.drop and Keys.drop.Name or "Unknown",
            tpDown=Keys.tpDown and Keys.tpDown.Name or "Unknown",
            aimbot=Keys.aimbot and Keys.aimbot.Name or "Unknown",
            autoSteal=Keys.autoSteal and Keys.autoSteal.Name or "Unknown",
        },
    }
end

local function saveConfigsFile()
    local ok, enc = pcall(function() return HttpService:JSONEncode(Configs) end)
    if ok then pcall(function() _writefile(CONFIG_SAVE_FILE, enc) end) end
end

local function syncActiveConfigSnapshot()
    if not State.activeConfigName or State.activeConfigName == "" then return end
    for i, cfg in ipairs(Configs) do
        if cfg.name == State.activeConfigName then
            Configs[i].data = buildConfigSnapshot()
            saveConfigsFile()
            if rebuildConfigList then rebuildConfigList() end
            return
        end
    end
end

local function saveConfig()
    local cfg = {
        normalSpeed=State.normalSpeed, carrySpeed=State.carrySpeed,
        laggerSpeed=State.laggerSpeed, lagCarrySpeed=State.lagCarrySpeed,
        stealRadius=Steal.StealRadius, positions=SavedPositions,
        speedKey=Keys.speed and Keys.speed.Name or "Unknown",
        autoLeftKey=Keys.autoLeft and Keys.autoLeft.Name or "Unknown",
        autoRightKey=Keys.autoRight and Keys.autoRight.Name or "Unknown",
        dropKey=Keys.drop and Keys.drop.Name or "Unknown",
        laggerKey=Keys.lagger and Keys.lagger.Name or "Unknown",
        tpDownKey=Keys.tpDown and Keys.tpDown.Name or "Unknown",
        aimbotKey=Keys.aimbot and Keys.aimbot.Name or "Unknown",
        autoStealKey=Keys.autoSteal and Keys.autoSteal.Name or "Unknown",
    }
    local ok, enc = pcall(function() return HttpService:JSONEncode(cfg) end)
    if ok then pcall(function() _writefile(CONFIG_FILE, enc) end) end
end

local function loadConfigsFile()
    local has = false
    pcall(function() has = _isfile(CONFIG_SAVE_FILE) end)
    if not has then return end
    local raw; pcall(function() raw = _readfile(CONFIG_SAVE_FILE) end)
    if not raw then return end
    local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok and dec then Configs = dec end
end

local function saveLastConfigName(name)
    local ok, enc = pcall(function() return HttpService:JSONEncode({lastConfig=name}) end)
    if ok then pcall(function() _writefile(LAST_CONFIG_FILE, enc) end) end
end

local function loadLastConfigName()
    local has = false
    pcall(function() has = _isfile(LAST_CONFIG_FILE) end)
    if not has then return nil end
    local raw; pcall(function() raw = _readfile(LAST_CONFIG_FILE) end)
    if not raw then return nil end
    local ok, dec = pcall(function() return HttpService:JSONDecode(raw) end)
    if ok and dec then return dec.lastConfig end
    return nil
end

local function loadConfig()
    local has = false
    pcall(function() has = _isfile(CONFIG_FILE) end)
    if not has then return end
    local raw; pcall(function() raw = _readfile(CONFIG_FILE) end)
    if not raw then return end
    local cfg; local ok = pcall(function() cfg = HttpService:JSONDecode(raw) end)
    if not ok or not cfg then return end
    if cfg.normalSpeed  then State.normalSpeed  = cfg.normalSpeed  end
    if cfg.carrySpeed   then State.carrySpeed   = cfg.carrySpeed   end
    if cfg.laggerSpeed  then State.laggerSpeed  = cfg.laggerSpeed  end
    if cfg.lagCarrySpeed then State.lagCarrySpeed = cfg.lagCarrySpeed end
    if cfg.stealRadius  then Steal.StealRadius  = cfg.stealRadius  end
    if type(cfg.positions) == "table" then SavedPositions = cfg.positions end
    local function tryKey(field, kt)
        if cfg[field] then
            if cfg[field]=="Unknown" or cfg[field]=="--" then Keys[kt]=Enum.KeyCode.Unknown
            elseif Enum.KeyCode[cfg[field]] then Keys[kt]=Enum.KeyCode[cfg[field]] end
        end
    end
    tryKey("speedKey","speed"); tryKey("autoLeftKey","autoLeft"); tryKey("autoRightKey","autoRight")
    tryKey("dropKey","drop"); tryKey("laggerKey","lagger"); tryKey("tpDownKey","tpDown")
    tryKey("aimbotKey","aimbot"); tryKey("autoStealKey","autoSteal")
end

-- ============================================================
-- DESTROY OLD GUI
-- ============================================================
for _, name in pairs({"phantomDuelsV5_3","phantomDuelsV5_4","phantomDuelsV6","PhantomDuels","MobileSupport"}) do
    pcall(function() local o=game:GetService("CoreGui"):FindFirstChild(name); if o then o:Destroy() end end)
    pcall(function() local o=LP:WaitForChild("PlayerGui"):FindFirstChild(name); if o then o:Destroy() end end)
end

-- ============================================================
-- GUI ROOT
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "phantomDuelsV6"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not gui.Parent then pcall(function() gui.Parent = LP.PlayerGui end) end

local uiScaleObj = Instance.new("UIScale", gui)
uiScaleObj.Scale = 1.0

-- ============================================================
-- UI COMPONENT BUILDERS
-- ============================================================
local function createPage(parent)
    local page = Instance.new("ScrollingFrame", parent)
    page.Size = UDim2.new(1,0,1,0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = C.accent
    page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 6
    local pad = Instance.new("UIPadding", page)
    pad.PaddingLeft   = UDim.new(0,12)
    pad.PaddingRight  = UDim.new(0,12)
    pad.PaddingTop    = UDim.new(0,12)
    pad.PaddingBottom = UDim.new(0,12)
    local ll = Instance.new("UIListLayout", page)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Padding = UDim.new(0,7)
    return page
end

-- Section label
local function makeSectionLabel(parent, text)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1,0,0,18)
    lbl.BackgroundTransparency = 1
    lbl.Text = text:upper()
    lbl.TextColor3 = C.accent
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 9
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = #parent:GetChildren()+1
    lbl.ZIndex = 7
    return lbl
end

-- Toggle row with left accent bar
local function makeToggleRow(parent, label, sublabel, defaultOn, onToggle, keyRef)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1,0,0,54)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0
    row.LayoutOrder = #parent:GetChildren()+1
    row.ZIndex = 7
    mkCorner(row, 8)
    mkStroke(row, C.borderDim, 1)

    -- Left accent bar
    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(0,3,0,30)
    bar.Position = UDim2.new(0,0,0.5,-15)
    bar.BackgroundColor3 = defaultOn and C.accent or C.borderDim
    bar.BorderSizePixel = 0
    bar.ZIndex = 8
    mkCorner(bar, 2)

    local lblX = 16
    if keyRef then
        local chip = Instance.new("TextButton", row)
        chip.Size = UDim2.new(0,36,0,22)
        chip.Position = UDim2.new(0,16,0.5,-11)
        chip.BackgroundColor3 = C.chipBg
        chip.BorderSizePixel = 0
        chip.Text = getKeyName(Keys[keyRef] or Enum.KeyCode.Unknown)
        chip.TextColor3 = C.chipText
        chip.Font = Enum.Font.GothamBold
        chip.TextSize = 9
        chip.ZIndex = 9
        mkCorner(chip, 5)
        mkStroke(chip, C.borderDim, 1)
        keybindBtnRefs[keyRef] = chip
        lblX = 60

        local listening = false
        local lkb, lgp
        local function stopListening(key)
            listening = false
            if lkb then lkb:Disconnect(); lkb=nil end
            if lgp then lgp:Disconnect(); lgp=nil end
            chip.TextColor3 = C.chipText
            if key ~= nil then
                Keys[keyRef] = key
                chip.Text = getKeyName(key)
                task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
            else
                chip.Text = getKeyName(Keys[keyRef] or Enum.KeyCode.Unknown)
            end
        end
        chip.MouseButton1Click:Connect(function()
            if listening then stopListening(nil); return end
            listening = true; chip.Text = "..."; chip.TextColor3 = C.text
            lkb = UIS.InputBegan:Connect(function(inp)
                if not listening or inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if inp.KeyCode == Enum.KeyCode.Escape then stopListening(nil); return end
                stopListening(inp.KeyCode)
            end)
            lgp = UIS.InputBegan:Connect(function(inp)
                if not listening then return end
                local isGp = inp.UserInputType==Enum.UserInputType.Gamepad1 or inp.UserInputType==Enum.UserInputType.Gamepad2
                if not isGp or inp.KeyCode==Enum.KeyCode.Unknown then return end
                stopListening(inp.KeyCode)
            end)
        end)
        chip.MouseButton2Click:Connect(function()
            if listening then listening=false; if lkb then lkb:Disconnect();lkb=nil end; if lgp then lgp:Disconnect();lgp=nil end end
            Keys[keyRef]=Enum.KeyCode.Unknown; chip.Text="--"; chip.TextColor3=C.chipText
            task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        end)
    end

    local txtGroup = Instance.new("Frame", row)
    txtGroup.Size = UDim2.new(1,-(lblX+70),1,0)
    txtGroup.Position = UDim2.new(0,lblX,0,0)
    txtGroup.BackgroundTransparency = 1
    txtGroup.ZIndex = 8

    local mainLbl = Instance.new("TextLabel", txtGroup)
    mainLbl.Size = UDim2.new(1,0,0,22)
    mainLbl.Position = sublabel and UDim2.new(0,0,0,8) or UDim2.new(0,0,0.5,-9)
    mainLbl.BackgroundTransparency = 1
    mainLbl.Text = label
    mainLbl.TextColor3 = C.text
    mainLbl.Font = Enum.Font.GothamBold
    mainLbl.TextSize = 13
    mainLbl.TextXAlignment = Enum.TextXAlignment.Left
    mainLbl.ZIndex = 9

    if sublabel then
        local subLbl = Instance.new("TextLabel", txtGroup)
        subLbl.Size = UDim2.new(1,0,0,14)
        subLbl.Position = UDim2.new(0,0,0,28)
        subLbl.BackgroundTransparency = 1
        subLbl.Text = sublabel
        subLbl.TextColor3 = C.textDim
        subLbl.Font = Enum.Font.Gotham
        subLbl.TextSize = 10
        subLbl.TextXAlignment = Enum.TextXAlignment.Left
        subLbl.ZIndex = 9
    end

    local pill = Instance.new("Frame", row)
    pill.Size = UDim2.new(0,44,0,24)
    pill.Position = UDim2.new(1,-56,0.5,-12)
    pill.BackgroundColor3 = defaultOn and C.pillOn or C.pillOff
    pill.BorderSizePixel = 0
    pill.ZIndex = 9
    mkCorner(pill, 12)

    local dot = Instance.new("Frame", pill)
    dot.Size = UDim2.new(0,16,0,16)
    dot.Position = defaultOn and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8)
    dot.BackgroundColor3 = defaultOn and C.dotOn or C.dotOff
    dot.BorderSizePixel = 0
    dot.ZIndex = 10
    mkCorner(dot, 8)

    local isOn = defaultOn or false
    local function setV(on)
        isOn = on
        TweenService:Create(pill, TweenInfo.new(0.18,Enum.EasingStyle.Quad), {BackgroundColor3=on and C.pillOn or C.pillOff}):Play()
        TweenService:Create(dot, TweenInfo.new(0.18,Enum.EasingStyle.Back), {
            Position=on and UDim2.new(1,-19,0.5,-8) or UDim2.new(0,3,0.5,-8),
            BackgroundColor3=on and C.dotOn or C.dotOff
        }):Play()
        TweenService:Create(bar, TweenInfo.new(0.18), {BackgroundColor3=on and C.accent or C.borderDim}):Play()
    end
    local function toggle()
        isOn = not isOn; setV(isOn)
        if onToggle then pcall(onToggle, isOn) end
    end
    local clk = Instance.new("TextButton", row)
    clk.Size = UDim2.new(1,-60,1,0)
    clk.Position = UDim2.new(0,lblX,0,0)
    clk.BackgroundTransparency = 1; clk.Text = ""; clk.ZIndex = 9; clk.BorderSizePixel = 0
    clk.MouseButton1Click:Connect(toggle)
    local pClk = Instance.new("TextButton", pill)
    pClk.Size = UDim2.new(1,0,1,0)
    pClk.BackgroundTransparency = 1; pClk.Text = ""; pClk.ZIndex = 11; pClk.BorderSizePixel = 0
    pClk.MouseButton1Click:Connect(toggle)
    return setV
end

local function makeInputRow(parent, label, default, onChange)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1,0,0,50)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0
    row.LayoutOrder = #parent:GetChildren()+1
    row.ZIndex = 7
    mkCorner(row, 8)
    mkStroke(row, C.borderDim, 1)

    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(0,3,0,26); bar.Position = UDim2.new(0,0,0.5,-13)
    bar.BackgroundColor3 = C.accentAlt; bar.BorderSizePixel = 0; bar.ZIndex = 8
    mkCorner(bar, 2)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.6,0,1,0); lbl.Position = UDim2.new(0,14,0,0)
    lbl.BackgroundTransparency = 1; lbl.Text = label
    lbl.TextColor3 = C.text; lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 8

    local boxWrap = Instance.new("Frame", row)
    boxWrap.Size = UDim2.new(0,72,0,30); boxWrap.Position = UDim2.new(1,-84,0.5,-15)
    boxWrap.BackgroundColor3 = C.bg; boxWrap.BorderSizePixel = 0
    mkCorner(boxWrap, 6)
    local bs = mkStroke(boxWrap, C.borderDim, 1)

    local box = Instance.new("TextBox", boxWrap)
    box.Size = UDim2.new(1,-8,1,0); box.Position = UDim2.new(0,4,0,0)
    box.BackgroundTransparency = 1; box.Text = tostring(default)
    box.TextColor3 = C.text; box.Font = Enum.Font.GothamBold
    box.TextSize = 13; box.ClearTextOnFocus = false; box.ZIndex = 9
    box.TextXAlignment = Enum.TextXAlignment.Center
    box.Focused:Connect(function() TweenService:Create(bs,TweenInfo.new(0.15),{Color=C.borderGlow}):Play() end)
    box.FocusLost:Connect(function()
        TweenService:Create(bs,TweenInfo.new(0.15),{Color=C.borderDim}):Play()
        if onChange then
            local n = tonumber(box.Text)
            if n then onChange(n) else box.Text = tostring(default) end
        end
    end)
    return box
end

local function makeSliderRow(parent, label, minVal, maxVal, defaultVal, onChanged, fmtFn, accentColor)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1,0,0,62)
    row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0
    row.LayoutOrder = #parent:GetChildren()+1
    row.ZIndex = 7
    mkCorner(row, 8)
    mkStroke(row, C.borderDim, 1)

    local aCol = accentColor or C.accent

    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(0,3,0,30); bar.Position = UDim2.new(0,0,0.5,-15)
    bar.BackgroundColor3 = aCol; bar.BorderSizePixel = 0; bar.ZIndex = 8
    mkCorner(bar, 2)

    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(1,-80,0,22); lbl.Position = UDim2.new(0,14,0,6)
    lbl.BackgroundTransparency = 1; lbl.Text = label
    lbl.TextColor3 = C.text; lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 8

    local valLbl = Instance.new("TextLabel", row)
    valLbl.Size = UDim2.new(0,58,0,22); valLbl.Position = UDim2.new(1,-68,0,6)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = aCol; valLbl.Font = Enum.Font.GothamBlack
    valLbl.TextSize = 12; valLbl.TextXAlignment = Enum.TextXAlignment.Right; valLbl.ZIndex = 8
    valLbl.Text = fmtFn and fmtFn(defaultVal) or tostring(defaultVal)

    local trackBg = Instance.new("Frame", row)
    trackBg.Size = UDim2.new(1,-26,0,6); trackBg.Position = UDim2.new(0,14,1,-16)
    trackBg.BackgroundColor3 = C.bg; trackBg.BorderSizePixel = 0; trackBg.ZIndex = 8
    mkCorner(trackBg, 3)

    local currentVal = defaultVal
    local function getT() return (currentVal-minVal)/(maxVal-minVal) end

    local trackFill = Instance.new("Frame", trackBg)
    trackFill.Size = UDim2.new(getT(),0,1,0)
    trackFill.BackgroundColor3 = aCol; trackFill.BorderSizePixel = 0; trackFill.ZIndex = 9
    mkCorner(trackFill, 3)

    local handle = Instance.new("Frame", trackBg)
    handle.Size = UDim2.new(0,13,0,13); handle.Position = UDim2.new(getT(),-6,0.5,-6)
    handle.BackgroundColor3 = Color3.fromRGB(255,255,255); handle.BorderSizePixel = 0; handle.ZIndex = 10
    mkCorner(handle, 7)

    local hitArea = Instance.new("TextButton", trackBg)
    hitArea.Size = UDim2.new(1,0,0,28); hitArea.Position = UDim2.new(0,0,0.5,-14)
    hitArea.BackgroundTransparency = 1; hitArea.Text = ""; hitArea.ZIndex = 11; hitArea.BorderSizePixel = 0

    local function setValue(v)
        v = math.clamp(v, minVal, maxVal); currentVal = v
        local t = getT()
        trackFill.Size = UDim2.new(t,0,1,0)
        handle.Position = UDim2.new(t,-6,0.5,-6)
        valLbl.Text = fmtFn and fmtFn(v) or tostring(v)
        if onChanged then onChanged(v) end
    end

    local isDragging = false
    local function updateFromInput(inp)
        local abs = trackBg.AbsolutePosition; local w = trackBg.AbsoluteSize.X
        local rx = math.clamp(inp.Position.X - abs.X, 0, w)
        setValue(minVal + (rx/w)*(maxVal-minVal))
    end
    hitArea.InputBegan:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
            isDragging=true; updateFromInput(inp)
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if not isDragging then return end
        if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
            updateFromInput(inp)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
            isDragging=false
        end
    end)
    return setValue
end

-- ============================================================
-- SPEED / ESP LABELS
-- ============================================================
local function getSpeedModeLabel()
    if State.laggerMode==1 then return "[Lagger]"
    elseif State.laggerMode==2 then return "[LagCarry]"
    elseif State.speedToggled then return "[Carry]"
    else return "[Normal]" end
end

local function getCurrentModeSpeed()
    if State.laggerMode==1 then return State.laggerSpeed
    elseif State.laggerMode==2 then return State.lagCarrySpeed
    elseif State.speedToggled then return State.carrySpeed
    else return State.normalSpeed end
end

local function createSpeedLabel(char)
    local c = char or LP.Character; if not c then return end
    local hrp2 = c:FindFirstChild("HumanoidRootPart"); if not hrp2 then return end
    local old = hrp2:FindFirstChild("PhantomSpeedLabel"); if old then old:Destroy() end
    local bb = Instance.new("BillboardGui")
    bb.Name = "PhantomSpeedLabel"; bb.AlwaysOnTop = false
    bb.Size = UDim2.new(0,200,0,36); bb.StudsOffset = Vector3.new(0,3.2,0)
    bb.MaxDistance = 60; bb.Adornee = hrp2; bb.Parent = hrp2
    local lbl2 = Instance.new("TextLabel", bb)
    lbl2.Name = "PhantomSpeedLbl"; lbl2.Size = UDim2.new(1,0,1,0)
    lbl2.BackgroundTransparency = 1; lbl2.Text = "0 [Normal]"
    lbl2.TextColor3 = Color3.fromRGB(180,160,255)
    lbl2.TextStrokeColor3 = Color3.fromRGB(0,0,0); lbl2.TextStrokeTransparency = 0
    lbl2.Font = Enum.Font.GothamBold; lbl2.TextSize = 22
    lbl2.TextXAlignment = Enum.TextXAlignment.Center
end

task.spawn(function() task.wait(1); createSpeedLabel() end)
LP.CharacterAdded:Connect(function(char) task.wait(0.5); createSpeedLabel(char) end)

local _spdT = 0
RunService.Heartbeat:Connect(function()
    local now = tick(); if now - _spdT < 0.1 then return end; _spdT = now
    local c = LP.Character; if not c then return end
    local hrp2 = c:FindFirstChild("HumanoidRootPart"); if not hrp2 then return end
    local bb = hrp2:FindFirstChild("PhantomSpeedLabel")
    if not bb then createSpeedLabel(c); return end
    local lbl2 = bb:FindFirstChildOfClass("TextLabel")
    if lbl2 then
        local flatVel = Vector3.new(hrp2.AssemblyLinearVelocity.X,0,hrp2.AssemblyLinearVelocity.Z).Magnitude
        if flatVel > 2 then
            lbl2.Text = string.format("%d %s", getCurrentModeSpeed(), getSpeedModeLabel())
        else
            lbl2.Text = string.format("0 %s", getSpeedModeLabel())
        end
    end
end)

-- Others speed ESP
local _espT = 0
local function espRemoveFor(p)
    if espBillboards[p] then pcall(function() espBillboards[p]:Destroy() end); espBillboards[p]=nil end
    if espRemConns[p] then espRemConns[p]:Disconnect(); espRemConns[p]=nil end
end
local function espAttach(p, char)
    if p==LP then return end
    local hrp2=char:FindFirstChild("HumanoidRootPart"); if not hrp2 then return end
    espRemoveFor(p)
    local bb=Instance.new("BillboardGui"); bb.Name="PhantomSESP"; bb.AlwaysOnTop=true
    bb.Size=UDim2.new(0,160,0,28); bb.StudsOffset=Vector3.new(0,4,0)
    bb.Adornee=hrp2; bb.Parent=hrp2
    local lbl2=Instance.new("TextLabel",bb); lbl2.Size=UDim2.new(1,0,1,0)
    lbl2.BackgroundTransparency=1; lbl2.TextColor3=Color3.fromRGB(180,160,255)
    lbl2.TextStrokeColor3=Color3.fromRGB(0,0,0); lbl2.TextStrokeTransparency=0
    lbl2.Font=Enum.Font.GothamBold; lbl2.TextSize=22; lbl2.Text="0"
    lbl2.TextXAlignment=Enum.TextXAlignment.Center
    espBillboards[p]=bb
    espRemConns[p]=char.AncestryChanged:Connect(function() if not char.Parent then espRemoveFor(p) end end)
end
local function initOthersSpeedESP()
    for _,p in ipairs(Players:GetPlayers()) do if p~=LP and p.Character then espAttach(p,p.Character) end end
    Players.PlayerAdded:Connect(function(p)
        if p==LP then return end
        p.CharacterAdded:Connect(function(char) task.wait(0.5); espAttach(p,char) end)
    end)
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP then p.CharacterAdded:Connect(function(char) task.wait(0.5); espAttach(p,char) end) end
    end
    RunService.Heartbeat:Connect(function()
        local now=tick(); if now-_espT<0.1 then return end; _espT=now
        for p,bb in pairs(espBillboards) do
            pcall(function()
                local hrp2=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                local lbl2=bb:FindFirstChildOfClass("TextLabel")
                if hrp2 and lbl2 then
                    lbl2.Text=tostring(math.floor(hrp2.AssemblyLinearVelocity.Magnitude*10)/10)
                end
            end)
        end
    end)
end

-- ============================================================
-- ANTI AIMBOT DODGE SYSTEM
-- ============================================================
local function getDodgeDirection(myHRP, enemyHRP)
    local toMe = (myHRP.Position - enemyHRP.Position)
    local flat = Vector3.new(toMe.X, 0, toMe.Z)
    if flat.Magnitude < 0.1 then flat = Vector3.new(1,0,0) end
    flat = flat.Unit
    local right = Vector3.new(-flat.Z, 0, flat.X)
    local left  = Vector3.new( flat.Z, 0,-flat.X)
    if State.dodgeLastDir == "right" then
        State.dodgeLastDir = "left"; return left
    else
        State.dodgeLastDir = "right"; return right
    end
end

local function isApproachingFast(myHRP, enemyHRP)
    local vel = enemyHRP.AssemblyLinearVelocity
    local flatVel = Vector3.new(vel.X,0,vel.Z)
    if flatVel.Magnitude < State.dodgeSpeedThreshold then return false end
    local toMe = (myHRP.Position - enemyHRP.Position)
    local flatToMe = Vector3.new(toMe.X,0,toMe.Z)
    if flatToMe.Magnitude < 0.1 then return false end
    local dot = flatVel.Unit:Dot(flatToMe.Unit)
    return dot > 0.65
end

local function performDodge(myHRP, dir)
    if State.dodgeCooldown then return end
    State.dodgeCooldown = true
    local curY = myHRP.AssemblyLinearVelocity.Y
    myHRP.AssemblyLinearVelocity = Vector3.new(
        dir.X * State.dodgeForce,
        curY + 20,
        dir.Z * State.dodgeForce
    )
    task.delay(State.dodgeCooldownTime, function()
        State.dodgeCooldown = false
    end)
end

local function startDodgeSystem()
    if Conns.dodge then return end
    Conns.dodge = RunService.Heartbeat:Connect(function()
        if not State.dodgeEnabled then return end
        if State.dodgeCooldown then return end
        local char = LP.Character; if not char then return end
        local myHRP = char:FindFirstChild("HumanoidRootPart"); if not myHRP then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LP then continue end
            if not p.Character then continue end
            local eHRP = p.Character:FindFirstChild("HumanoidRootPart")
            local eHum = p.Character:FindFirstChildOfClass("Humanoid")
            if not eHRP or not eHum or eHum.Health <= 0 then continue end
            local dist = (eHRP.Position - myHRP.Position).Magnitude
            if dist > State.dodgeRadius then continue end
            if isApproachingFast(myHRP, eHRP) then
                performDodge(myHRP, getDodgeDirection(myHRP, eHRP))
                break
            end
        end
    end)
end

local function stopDodgeSystem()
    if Conns.dodge then Conns.dodge:Disconnect(); Conns.dodge=nil end
    State.dodgeCooldown = false
end

-- ============================================================
-- INFINITE JUMP
-- ============================================================
local function stopInfiniteJump()
    if Conns.infJumpHold then Conns.infJumpHold:Disconnect(); Conns.infJumpHold=nil end
    if Conns.infJumpFall then Conns.infJumpFall:Disconnect(); Conns.infJumpFall=nil end
end

local function startInfiniteJump()
    stopInfiniteJump()
    Conns.infJumpFall = RunService.Heartbeat:Connect(function()
        if not State.infJumpEnabled then return end
        local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); if not r then return end
        if r.AssemblyLinearVelocity.Y < -120 then
            r.AssemblyLinearVelocity=Vector3.new(r.AssemblyLinearVelocity.X,-120,r.AssemblyLinearVelocity.Z)
        end
    end)
    if State.infJumpMode=="manual" then
        Conns.infJumpHold = UIS.JumpRequest:Connect(function()
            if not State.infJumpEnabled then return end
            local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); if not r then return end
            r.AssemblyLinearVelocity=Vector3.new(r.AssemblyLinearVelocity.X,55,r.AssemblyLinearVelocity.Z)
        end)
    else
        Conns.infJumpHold = RunService.Heartbeat:Connect(function()
            if not State.infJumpEnabled then return end
            if not UIS:IsKeyDown(Enum.KeyCode.Space) then return end
            local c=LP.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); if not r then return end
            if r.AssemblyLinearVelocity.Y < 55 then
                r.AssemblyLinearVelocity=Vector3.new(r.AssemblyLinearVelocity.X,55,r.AssemblyLinearVelocity.Z)
            end
        end)
    end
end

-- ============================================================
-- TP DOWN
-- ============================================================
local function doTpDown()
    pcall(function()
        local c=LP.Character; if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart"); if not root then return end
        local rp=RaycastParams.new(); rp.FilterDescendantsInstances={c}; rp.FilterType=Enum.RaycastFilterType.Exclude
        local res=workspace:Raycast(root.Position,Vector3.new(0,-1000,0),rp)
        if res then
            root.CFrame=CFrame.new(res.Position+Vector3.new(0,root.Size.Y/2+0.5,0))
            root.AssemblyLinearVelocity=Vector3.zero
        end
    end)
end

-- ============================================================
-- DROP BRAINROT
-- ============================================================
local function runDropBrainrot()
    if State.dropEnabled then return end
    State.dropEnabled=true
    task.spawn(function()
        local colConn=RunService.Stepped:Connect(function()
            if not State.dropEnabled then return end
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=LP and p.Character then
                    for _,part in ipairs(p.Character:GetChildren()) do
                        if part:IsA("BasePart") then part.CanCollide=false end
                    end
                end
            end
        end)
        task.spawn(function()
            while State.dropEnabled do
                RunService.Heartbeat:Wait()
                local c=LP.Character; local root=c and c:FindFirstChild("HumanoidRootPart")
                if not root then continue end
                local vel=root.Velocity
                root.Velocity=vel*10000+Vector3.new(0,10000,0)
                RunService.RenderStepped:Wait()
                if root and root.Parent then root.Velocity=vel end
                RunService.Stepped:Wait()
                if root and root.Parent then root.Velocity=vel+Vector3.new(0,0.1,0) end
            end
        end)
        task.wait(DROP_AUTO_OFF_DELAY)
        State.dropEnabled=false; colConn:Disconnect()
    end)
end

-- ============================================================
-- AIMBOT
-- ============================================================
local function getNearestEnemy()
    local char=LP.Character; if not char then return nil,nil,nil end
    local myHRP=char:FindFirstChild("HumanoidRootPart"); if not myHRP then return nil,nil,nil end
    local pos=myHRP.Position
    local nearestHRP,nearestTorso,nearestHum=nil,nil,nil
    local nearestDist=math.huge
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LP and plr.Character then
            local ehRP=plr.Character:FindFirstChild("HumanoidRootPart")
            local eHum=plr.Character:FindFirstChildOfClass("Humanoid")
            local eTorso=plr.Character:FindFirstChild("UpperTorso") or plr.Character:FindFirstChild("Torso")
            if ehRP and eHum and eHum.Health>0 then
                local d=(ehRP.Position-pos).Magnitude
                if d<nearestDist then
                    nearestDist=d; nearestHRP=ehRP; nearestTorso=eTorso or ehRP; nearestHum=eHum
                end
            end
        end
    end
    return nearestHRP,nearestTorso,nearestHum
end

local function startBatAimbot()
    if Conns.aimbot then return end
    Conns.aimbot=RunService.RenderStepped:Connect(function()
        if not State.batAimbotToggled then return end
        pcall(function()
            local char=LP.Character; if not char then return end
            local myHRP=char:FindFirstChild("HumanoidRootPart")
            local myHum=char:FindFirstChildOfClass("Humanoid")
            if not myHRP or not myHum then return end
            local enemyHRP,enemyTorso=getNearestEnemy()
            if not enemyHRP then
                myHRP.AssemblyLinearVelocity=Vector3.new(0,myHRP.AssemblyLinearVelocity.Y,0); return
            end
            local enemyPos=(enemyTorso or enemyHRP).Position
            local enemyLook=(enemyTorso or enemyHRP).CFrame.LookVector
            local enemyVel=enemyHRP.AssemblyLinearVelocity
            local frontOffset=Vector3.new(enemyLook.X,0,enemyLook.Z)
            if frontOffset.Magnitude>0.1 then frontOffset=frontOffset.Unit*3.5 end
            local goalPos=enemyPos+frontOffset
            local toGoal=goalPos-myHRP.Position
            local flatToGoal=Vector3.new(toGoal.X,0,toGoal.Z)
            local flatDist=flatToGoal.Magnitude
            local yDiff=enemyPos.Y-myHRP.Position.Y
            local yVel=myHRP.AssemblyLinearVelocity.Y
            local enemyYVel=enemyVel.Y
            if myHum.FloorMaterial~=Enum.Material.Air then
                if yDiff>0.5 or enemyYVel>5 then yVel=55 end
            else
                yVel=yDiff*20+enemyYVel*0.5
                yVel=math.clamp(yVel,-100,100)
            end
            local speed=56.5
            if flatDist>1 then
                local moveDir=flatToGoal.Unit
                myHRP.AssemblyLinearVelocity=Vector3.new(moveDir.X*speed,yVel,moveDir.Z*speed)
            else
                local look=enemyLook
                myHRP.AssemblyLinearVelocity=Vector3.new(enemyVel.X+look.X*5,yVel,enemyVel.Z+look.Z*5)
            end
        end)
    end)
end

local function stopBatAimbot()
    if Conns.aimbot then Conns.aimbot:Disconnect(); Conns.aimbot=nil end
    local char=LP.Character; local myHRP=char and char:FindFirstChild("HumanoidRootPart")
    if myHRP then myHRP.AssemblyLinearVelocity=Vector3.new(0,myHRP.AssemblyLinearVelocity.Y,0) end
    State.hittingCooldown=false
end

-- ============================================================
-- MEDUSA COUNTER
-- ============================================================
local function findMedusa()
    local c=LP.Character; if not c then return nil end
    for _,t in ipairs(c:GetChildren()) do
        if t:IsA("Tool") then
            local n=t.Name:lower()
            if n:find("medusa") or n:find("head") or n:find("stone") then return t end
        end
    end
    local bp=LP:FindFirstChild("Backpack")
    if bp then
        for _,t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then
                local n=t.Name:lower()
                if n:find("medusa") or n:find("head") or n:find("stone") then return t end
            end
        end
    end
    return nil
end

local function useMedusaCounter()
    if State.medusaDebounce then return end
    if tick()-State.medusaLastUsed<MEDUSA_COOLDOWN then return end
    local c=LP.Character; if not c then return end
    State.medusaDebounce=true
    local med=findMedusa()
    if not med then State.medusaDebounce=false; return end
    if med.Parent~=c then
        local hum2=c:FindFirstChildOfClass("Humanoid")
        if hum2 then pcall(function() hum2:EquipTool(med) end) end
    end
    pcall(function() med:Activate() end)
    State.medusaLastUsed=tick(); State.medusaDebounce=false
end

local function onAnchorChanged(part)
    return part:GetPropertyChangedSignal("Anchored"):Connect(function()
        if part.Anchored and part.Transparency==1 then useMedusaCounter() end
    end)
end

local function setupMedusaCounter(char)
    for _,c2 in pairs(Conns.anchor) do pcall(function() c2:Disconnect() end) end
    Conns.anchor={}
    if not char then return end
    for _,part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then table.insert(Conns.anchor,onAnchorChanged(part)) end
    end
    table.insert(Conns.anchor,char.DescendantAdded:Connect(function(part)
        if part:IsA("BasePart") then table.insert(Conns.anchor,onAnchorChanged(part)) end
    end))
end

local function stopMedusaCounter()
    for _,c2 in pairs(Conns.anchor) do pcall(function() c2:Disconnect() end) end
    Conns.anchor={}
end

-- ============================================================
-- ANTI RAGDOLL
-- ============================================================
local function startAntiRagdoll()
    if Conns.antiRag then Conns.antiRag:Disconnect() end
    Conns.antiRag=RunService.Heartbeat:Connect(function()
        if not State.antiRagdollEnabled then return end
        local c=LP.Character; if not c then return end
        local hum2=c:FindFirstChildOfClass("Humanoid")
        local root=c:FindFirstChild("HumanoidRootPart")
        if not hum2 or not root then return end
        if hum2.Health<=0 then return end
        local st=hum2:GetState()
        if st==Enum.HumanoidStateType.Dead then return end
        if st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown then
            pcall(function() hum2:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            pcall(function() workspace.CurrentCamera.CameraSubject=hum2 end)
            root.Velocity=Vector3.new(0,0,0); root.RotVelocity=Vector3.new(0,0,0)
        end
        for _,obj in ipairs(c:GetDescendants()) do
            pcall(function() if obj:IsA("Motor6D") and obj.Enabled==false then obj.Enabled=true end end)
        end
    end)
end

local function stopAntiRagdoll()
    if Conns.antiRag then Conns.antiRag:Disconnect(); Conns.antiRag=nil end
end

-- ============================================================
-- BAT COUNTER
-- ============================================================
local BAT_COUNTER_SLAP_LIST={"Bat","Slap","Iron Slap","Gold Slap","Diamond Slap","Emerald Slap","Ruby Slap","Dark Matter Slap","Flame Slap","Nuclear Slap","Galaxy Slap","Glitched Slap"}

local function findBatForCounter()
    local c=LP.Character; if not c then return nil end
    local bp=LP:FindFirstChildOfClass("Backpack")
    for _,name in ipairs(BAT_COUNTER_SLAP_LIST) do
        local t=c:FindFirstChild(name) or (bp and bp:FindFirstChild(name))
        if t then return t end
    end
    for _,ch in ipairs(c:GetChildren()) do
        if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
    end
    if bp then
        for _,ch in ipairs(bp:GetChildren()) do
            if ch:IsA("Tool") and ch.Name:lower():find("bat") then return ch end
        end
    end
    return nil
end

local function swingBatForCounter(bat,char)
    local hum2=char:FindFirstChildOfClass("Humanoid")
    if bat.Parent~=char then
        if hum2 then pcall(function() hum2:EquipTool(bat) end) end
        task.wait(0.05)
    end
    local remote=bat:FindFirstChildOfClass("RemoteEvent") or bat:FindFirstChildOfClass("RemoteFunction")
    if remote and remote:IsA("RemoteEvent") then
        pcall(function() remote:FireServer() end)
        task.wait(0.15)
        pcall(function() remote:FireServer() end)
    else
        pcall(function() bat:Activate() end)
        task.wait(0.15)
        pcall(function() bat:Activate() end)
    end
end

local function startBatCounter()
    if Conns.batCounter then return end
    Conns.batCounter=RunService.Heartbeat:Connect(function()
        if not State.batCounterEnabled then return end
        if State.batCounterDebounce then return end
        local char=LP.Character; if not char then return end
        local hum2=char:FindFirstChildOfClass("Humanoid"); if not hum2 then return end
        local st=hum2:GetState()
        local isRagdolled=st==Enum.HumanoidStateType.Physics or st==Enum.HumanoidStateType.Ragdoll or st==Enum.HumanoidStateType.FallingDown
        if isRagdolled then
            State.batCounterDebounce=true
            task.spawn(function()
                local bat=findBatForCounter()
                if bat then swingBatForCounter(bat,char) end
                task.wait(0.5); State.batCounterDebounce=false
            end)
        end
    end)
end

local function stopBatCounter()
    if Conns.batCounter then Conns.batCounter:Disconnect(); Conns.batCounter=nil end
    State.batCounterDebounce=false
end

-- ============================================================
-- UNWALK
-- ============================================================
local _unwalkAnimations={}
local function _disableAnimations()
    local char=LP.Character; if not char then return end
    local hum2=char:FindFirstChildOfClass("Humanoid"); if not hum2 then return end
    for _,track in pairs(_unwalkAnimations) do pcall(function() track:Stop() end) end
    _unwalkAnimations={}
    local animator=hum2:FindFirstChildOfClass("Animator")
    if animator then
        for _,track in pairs(animator:GetPlayingAnimationTracks()) do
            track:Stop(); table.insert(_unwalkAnimations,track)
        end
    end
end
local function startUnwalk()
    _disableAnimations()
    if Conns.unwalk then Conns.unwalk:Disconnect() end
    Conns.unwalk=RunService.Heartbeat:Connect(function()
        if not State.unwalkEnabled then return end
        _disableAnimations()
    end)
end
local function stopUnwalk()
    if Conns.unwalk then Conns.unwalk:Disconnect(); Conns.unwalk=nil end
    _unwalkAnimations={}
end

-- ============================================================
-- AUTO MOVE
-- ============================================================
local function faceSouth()
    pcall(function()
        local c=LP.Character; if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame=CFrame.new(root.Position)*CFrame.Angles(0,0,0) end
    end)
end
local function faceNorth()
    pcall(function()
        local c=LP.Character; if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame=CFrame.new(root.Position)*CFrame.Angles(0,math.rad(180),0) end
    end)
end

local function setAutoMoveTravelMode()
    State.laggerEnabled=false; State.laggerMode=0; State.speedToggled=false
    if toggleRefs.laggerMode then toggleRefs.laggerMode(false) end
    if toggleRefs.carryMode then toggleRefs.carryMode(false) end
    if setLG then setLG(false) end; if setCS then setCS(false) end
end
local function setAutoMoveFinishMode()
    State.laggerEnabled=false; State.laggerMode=0
    if State.autoMoveSpeedMode=="autoswitch" then
        State.speedToggled=true
        if toggleRefs.carryMode then toggleRefs.carryMode(true) end
        if setCS then setCS(true) end
    end
    if setLG then setLG(false) end
end

local function startAutoLeft()
    if Conns.autoLeft then Conns.autoLeft:Disconnect() end
    State.autoLeftPhase=1; setAutoMoveTravelMode()
    Conns.autoLeft=RunService.Heartbeat:Connect(function()
        if not State.autoLeftEnabled then return end
        local c=LP.Character; if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart")
        local hum2=c:FindFirstChildOfClass("Humanoid")
        if not root or not hum2 then return end
        local spd=State.normalSpeed
        if State.autoLeftPhase==1 then
            local tgt=Vector3.new(POS.L1.X,root.Position.Y,POS.L1.Z)
            if (tgt-root.Position).Magnitude<1 then
                State.autoLeftPhase=2
                local d=(POS.L2-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
                hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd); return
            end
            local d=(POS.L1-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
            hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd)
        elseif State.autoLeftPhase==2 then
            local tgt=Vector3.new(POS.L2.X,root.Position.Y,POS.L2.Z)
            if (tgt-root.Position).Magnitude<1 then
                hum2:Move(Vector3.zero,false); root.AssemblyLinearVelocity=Vector3.zero
                State.autoLeftEnabled=false
                if Conns.autoLeft then Conns.autoLeft:Disconnect(); Conns.autoLeft=nil end
                State.autoLeftPhase=1; setAutoMoveFinishMode()
                if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end
                if setAL then setAL(false) end; faceSouth(); return
            end
            local d=(POS.L2-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
            hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd)
        end
    end)
end
local function stopAutoLeft()
    if Conns.autoLeft then Conns.autoLeft:Disconnect(); Conns.autoLeft=nil end
    State.autoLeftPhase=1; State.autoLeftEnabled=false
    local c=LP.Character
    if c then local hum2=c:FindFirstChildOfClass("Humanoid"); if hum2 then hum2:Move(Vector3.zero,false) end end
    if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end; if setAL then setAL(false) end
end

local function startAutoRight()
    if Conns.autoRight then Conns.autoRight:Disconnect() end
    State.autoRightPhase=1; setAutoMoveTravelMode()
    Conns.autoRight=RunService.Heartbeat:Connect(function()
        if not State.autoRightEnabled then return end
        local c=LP.Character; if not c then return end
        local root=c:FindFirstChild("HumanoidRootPart")
        local hum2=c:FindFirstChildOfClass("Humanoid")
        if not root or not hum2 then return end
        local spd=State.normalSpeed
        if State.autoRightPhase==1 then
            local tgt=Vector3.new(POS.R1.X,root.Position.Y,POS.R1.Z)
            if (tgt-root.Position).Magnitude<1 then
                State.autoRightPhase=2
                local d=(POS.R2-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
                hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd); return
            end
            local d=(POS.R1-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
            hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd)
        elseif State.autoRightPhase==2 then
            local tgt=Vector3.new(POS.R2.X,root.Position.Y,POS.R2.Z)
            if (tgt-root.Position).Magnitude<1 then
                hum2:Move(Vector3.zero,false); root.AssemblyLinearVelocity=Vector3.zero
                State.autoRightEnabled=false
                if Conns.autoRight then Conns.autoRight:Disconnect(); Conns.autoRight=nil end
                State.autoRightPhase=1; setAutoMoveFinishMode()
                if toggleRefs.autoRight then toggleRefs.autoRight(false) end
                if setAR then setAR(false) end; faceNorth(); return
            end
            local d=(POS.R2-root.Position); local mv=Vector3.new(d.X,0,d.Z).Unit
            hum2:Move(mv,false); root.AssemblyLinearVelocity=Vector3.new(mv.X*spd,root.AssemblyLinearVelocity.Y,mv.Z*spd)
        end
    end)
end
local function stopAutoRight()
    if Conns.autoRight then Conns.autoRight:Disconnect(); Conns.autoRight=nil end
    State.autoRightPhase=1; State.autoRightEnabled=false
    local c=LP.Character
    if c then local hum2=c:FindFirstChildOfClass("Humanoid"); if hum2 then hum2:Move(Vector3.zero,false) end end
    if toggleRefs.autoRight then toggleRefs.autoRight(false) end; if setAR then setAR(false) end
end

-- ============================================================
-- AUTO STEAL
-- ============================================================
local function isMyPlotByName(plotName)
    local ct=tick()
    if Steal.plotCache[plotName] and (ct-(Steal.plotCacheTime[plotName] or 0))<PLOT_CACHE_DURATION then
        return Steal.plotCache[plotName]
    end
    local plots=workspace:FindFirstChild("Plots")
    if not plots then Steal.plotCache[plotName]=false; Steal.plotCacheTime[plotName]=ct; return false end
    local plot=plots:FindFirstChild(plotName)
    if not plot then Steal.plotCache[plotName]=false; Steal.plotCacheTime[plotName]=ct; return false end
    local sign=plot:FindFirstChild("PlotSign")
    if sign then
        local yb=sign:FindFirstChild("YourBase")
        if yb and yb:IsA("BillboardGui") then
            local r=yb.Enabled==true
            Steal.plotCache[plotName]=r; Steal.plotCacheTime[plotName]=ct; return r
        end
    end
    Steal.plotCache[plotName]=false; Steal.plotCacheTime[plotName]=ct; return false
end

local function findNearestPrompt()
    local char=LP.Character; if not char then return nil end
    local root=char:FindFirstChild("HumanoidRootPart"); if not root then return nil end
    local ct=tick()
    if ct-Steal.promptCacheTime<PROMPT_CACHE_REFRESH and #Steal.cachedPrompts>0 then
        local np,nd,nn=nil,math.huge,nil
        for _,data in ipairs(Steal.cachedPrompts) do
            if data.spawn then
                local dist=(data.spawn.Position-root.Position).Magnitude
                if dist<=Steal.StealRadius and dist<nd then np=data.prompt; nd=dist; nn=data.name end
            end
        end
        if np then return np,nd,nn end
    end
    Steal.cachedPrompts={}; Steal.promptCacheTime=ct
    local plots=workspace:FindFirstChild("Plots"); if not plots then return nil end
    local np,nd,nn=nil,math.huge,nil
    for _,plot in ipairs(plots:GetChildren()) do
        if isMyPlotByName(plot.Name) then continue end
        local pods=plot:FindFirstChild("AnimalPodiums"); if not pods then continue end
        for _,pod in ipairs(pods:GetChildren()) do
            pcall(function()
                local base=pod:FindFirstChild("Base")
                local sp=base and base:FindFirstChild("Spawn")
                if sp then
                    local att=sp:FindFirstChild("PromptAttachment")
                    if att then
                        for _,child in ipairs(att:GetChildren()) do
                            if child:IsA("ProximityPrompt") then
                                local dist=(sp.Position-root.Position).Magnitude
                                table.insert(Steal.cachedPrompts,{prompt=child,spawn=sp,name=pod.Name})
                                if dist<=Steal.StealRadius and dist<nd then np=child; nd=dist; nn=pod.Name end
                                break
                            end
                        end
                    end
                end
            end)
        end
    end
    return np,nd,nn
end

local function executeSteal(prompt)
    local ct=tick()
    if ct-State.lastStealTick<STEAL_COOLDOWN then return end
    if State.isStealing then return end
    if not Steal.Data[prompt] then
        Steal.Data[prompt]={hold={},trigger={},ready=true}
        pcall(function()
            if getconnections then
                for _,c in ipairs(getconnections(prompt.PromptButtonHoldBegan)) do
                    if c.Function then table.insert(Steal.Data[prompt].hold,c.Function) end
                end
                for _,c in ipairs(getconnections(prompt.Triggered)) do
                    if c.Function then table.insert(Steal.Data[prompt].trigger,c.Function) end
                end
            else Steal.Data[prompt].useFallback=true end
        end)
    end
    local data=Steal.Data[prompt]
    if not data.ready then return end
    data.ready=false; State.isStealing=true; State.stealStartTime=ct; State.lastStealTick=ct
    if Conns.progress then Conns.progress:Disconnect(); Conns.progress=nil end
    Conns.progress=RunService.Heartbeat:Connect(function()
        if not State.isStealing then
            if Conns.progress then Conns.progress:Disconnect(); Conns.progress=nil end; return
        end
        local prog=math.clamp((tick()-State.stealStartTime)/STEAL_DURATION,0,1)
        if progressFill then progressFill.Size=UDim2.new(prog,0,1,0) end
        if stealPctLbl then stealPctLbl.Text=math.floor(prog*100).."%"  end
        if radValLbl then radValLbl.Text=tostring(Steal.StealRadius) end
    end)
    task.spawn(function()
        local ok=false
        pcall(function()
            if not data.useFallback then
                for _,fn in ipairs(data.hold) do task.spawn(fn) end
                task.wait(STEAL_DURATION)
                for _,fn in ipairs(data.trigger) do task.spawn(fn) end
                ok=true
            end
        end)
        if not ok and fireproximityprompt then
            pcall(function() fireproximityprompt(prompt); ok=true end)
        end
        if not ok then
            pcall(function() prompt:InputHoldBegin(); task.wait(STEAL_DURATION); prompt:InputHoldEnd() end)
        end
        task.wait(STEAL_DURATION*0.3)
        if Conns.progress then Conns.progress:Disconnect(); Conns.progress=nil end
        if resetProgressBar then resetProgressBar() end
        task.wait(0.05)
        data.ready=true; State.isStealing=false
    end)
end

local function startAutoSteal()
    if Conns.autoSteal then return end
    Conns.autoSteal=RunService.Heartbeat:Connect(function()
        if not Steal.AutoStealEnabled or State.isStealing then return end
        local p=findNearestPrompt(); if p then executeSteal(p) end
    end)
end
local function stopAutoSteal()
    if Conns.autoSteal then Conns.autoSteal:Disconnect(); Conns.autoSteal=nil end
    if Conns.progress then Conns.progress:Disconnect(); Conns.progress=nil end
    State.isStealing=false; State.lastStealTick=0
    Steal.plotCache={}; Steal.plotCacheTime={}; Steal.cachedPrompts={}
    if resetProgressBar then resetProgressBar() end
end

-- ============================================================
-- APPLY CONFIG
-- ============================================================
local function applyConfig(data)
    if data.normalSpeed then State.normalSpeed=data.normalSpeed; if speedBoxRefs.normalSpeed then speedBoxRefs.normalSpeed.Text=tostring(data.normalSpeed) end end
    if data.carrySpeed  then State.carrySpeed=data.carrySpeed;   if speedBoxRefs.carrySpeed  then speedBoxRefs.carrySpeed.Text=tostring(data.carrySpeed)   end end
    if data.laggerSpeed then State.laggerSpeed=data.laggerSpeed; if speedBoxRefs.laggerSpeed then speedBoxRefs.laggerSpeed.Text=tostring(data.laggerSpeed) end end
    if data.lagCarrySpeed then State.lagCarrySpeed=data.lagCarrySpeed; if lagCarrySpeedBox then lagCarrySpeedBox.Text=tostring(data.lagCarrySpeed) end end
    State.aimbotSpeed=56.5
    if data.stealRadius then Steal.StealRadius=data.stealRadius; Steal.cachedPrompts={}; Steal.promptCacheTime=0; if radValLbl then radValLbl.Text=tostring(Steal.StealRadius) end end
    if data.infJump~=nil and toggleRefs.infJump then State.infJumpEnabled=data.infJump; toggleRefs.infJump(data.infJump); if data.infJump then startInfiniteJump() else stopInfiniteJump() end end
    if data.antiRagdoll~=nil and toggleRefs.antiRagdoll then State.antiRagdollEnabled=data.antiRagdoll; toggleRefs.antiRagdoll(data.antiRagdoll); if data.antiRagdoll then startAntiRagdoll() else stopAntiRagdoll() end end
    if data.medusaCounter~=nil and toggleRefs.medusaCounter then State.medusaCounterEnabled=data.medusaCounter; toggleRefs.medusaCounter(data.medusaCounter); if data.medusaCounter then setupMedusaCounter(LP.Character) else stopMedusaCounter() end end
    if data.batCounter~=nil and toggleRefs.batCounter then State.batCounterEnabled=data.batCounter; toggleRefs.batCounter(data.batCounter); if data.batCounter then startBatCounter() else stopBatCounter() end end
    if data.autoSteal~=nil and toggleRefs.autoSteal then Steal.AutoStealEnabled=data.autoSteal; State.autoStealEnabled=data.autoSteal; toggleRefs.autoSteal(data.autoSteal); if data.autoSteal then pcall(startAutoSteal) else stopAutoSteal() end end
    if data.speedToggled~=nil and toggleRefs.carryMode then State.speedToggled=data.speedToggled; toggleRefs.carryMode(data.speedToggled); if setCS then setCS(data.speedToggled) end end
    if data.laggerEnabled~=nil and toggleRefs.laggerMode then State.laggerEnabled=data.laggerEnabled; toggleRefs.laggerMode(data.laggerEnabled); if setLG then setLG(data.laggerEnabled) end end
    if data.laggerMode~=nil then State.laggerMode=data.laggerMode end
    if data.unwalkEnabled~=nil and toggleRefs.unwalk then State.unwalkEnabled=data.unwalkEnabled; toggleRefs.unwalk(data.unwalkEnabled); if data.unwalkEnabled then startUnwalk() else stopUnwalk() end end
    if data.batAimbotToggled~=nil and toggleRefs.aimbot then State.batAimbotToggled=data.batAimbotToggled; toggleRefs.aimbot(data.batAimbotToggled); if setAB then setAB(data.batAimbotToggled) end; if data.batAimbotToggled then pcall(startBatAimbot) else stopBatAimbot() end end
    if data.dodgeEnabled~=nil and toggleRefs.dodge then State.dodgeEnabled=data.dodgeEnabled; toggleRefs.dodge(data.dodgeEnabled); if data.dodgeEnabled then startDodgeSystem() else stopDodgeSystem() end end
    if data.dodgeRadius       then State.dodgeRadius=data.dodgeRadius end
    if data.dodgeForce        then State.dodgeForce=data.dodgeForce end
    if data.dodgeCooldownTime then State.dodgeCooldownTime=data.dodgeCooldownTime end
    if data.dodgeSpeedThreshold then State.dodgeSpeedThreshold=data.dodgeSpeedThreshold end
    if type(data.keys)=="table" then
        local function tryRestoreKey(keyName,kt)
            if data.keys[keyName] then
                if data.keys[keyName]=="Unknown" or data.keys[keyName]=="--" then
                    Keys[kt]=Enum.KeyCode.Unknown; if keybindBtnRefs[kt] then keybindBtnRefs[kt].Text="--" end
                elseif Enum.KeyCode[data.keys[keyName]] then
                    Keys[kt]=Enum.KeyCode[data.keys[keyName]]; if keybindBtnRefs[kt] then keybindBtnRefs[kt].Text=getKeyName(Keys[kt]) end
                end
            end
        end
        tryRestoreKey("speed","speed"); tryRestoreKey("lagger","lagger"); tryRestoreKey("autoLeft","autoLeft")
        tryRestoreKey("autoRight","autoRight"); tryRestoreKey("drop","drop"); tryRestoreKey("tpDown","tpDown")
        tryRestoreKey("aimbot","aimbot"); tryRestoreKey("autoSteal","autoSteal")
    end
    if type(data.guiPositions)=="table" then
        for k,v in pairs(data.guiPositions) do SavedPositions[k]=v end
        task.defer(function()
            local frameMap={mainOuter=mainOuter, mainReopen=reopenBtn, autoStealBar=progressGui}
            local mbf=gui:FindFirstChild("MobileButtons"); if mbf then frameMap["mobilePanel"]=mbf end
            for name,frame in pairs(frameMap) do
                if frame and SavedPositions[name] then frame.Position=deserializePos(SavedPositions[name],frame.Position) end
            end
            pcall(saveConfig)
        end)
    end
end

-- ============================================================
-- MAIN WINDOW
-- ============================================================
local WIN_W    = 500
local WIN_H    = 400
local HEADER_H = 52
local STATS_H  = 52
local SIDEBAR_W= 118

mainOuter = Instance.new("Frame", gui)
mainOuter.Name = "MainOuter"
mainOuter.Size = UDim2.new(0, WIN_W, 0, WIN_H)
mainOuter.Position = UDim2.new(0, 10, 0, 10)
mainOuter.BackgroundColor3 = C.panel
mainOuter.BorderSizePixel = 0
mainOuter.ClipsDescendants = false
mainOuter.ZIndex = 2
mkCorner(mainOuter, 14)
mkStroke(mainOuter, C.border, 1)
makeDraggable(mainOuter)
applySavedPosition(mainOuter, "mainOuter")
watchFramePosition("mainOuter", mainOuter)

-- Subtle gradient on panel
local panelGrad = Instance.new("UIGradient", mainOuter)
panelGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(18,16,32)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10,10,14)),
})
panelGrad.Rotation = 135

-- HEADER
local headerFrame = Instance.new("Frame", mainOuter)
headerFrame.Size = UDim2.new(1,0,0,HEADER_H)
headerFrame.BackgroundColor3 = C.header
headerFrame.BorderSizePixel = 0
headerFrame.ZIndex = 3
mkCorner(headerFrame, 14)

-- Header accent line
local headerAccent = Instance.new("Frame", headerFrame)
headerAccent.Size = UDim2.new(1,-28,0,1)
headerAccent.Position = UDim2.new(0,14,1,-1)
headerAccent.BackgroundColor3 = C.accent
headerAccent.BorderSizePixel = 0
headerAccent.ZIndex = 4
mkGrad(headerAccent, C.accent, C.accentAlt, 0)

-- Logo dot
local logoDot = Instance.new("Frame", headerFrame)
logoDot.Size = UDim2.new(0,8,0,8)
logoDot.Position = UDim2.new(0,14,0.5,-4)
logoDot.BackgroundColor3 = C.accent
logoDot.BorderSizePixel = 0
logoDot.ZIndex = 5
mkCorner(logoDot, 4)
mkGrad(logoDot, C.accent, C.accentAlt, 90)

local titleLbl = Instance.new("TextLabel", headerFrame)
titleLbl.Size = UDim2.new(1,-120,1,0)
titleLbl.Position = UDim2.new(0,28,0,0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Phantom Duels"
titleLbl.TextColor3 = C.text
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 17
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 4

local versionLbl = Instance.new("TextLabel", headerFrame)
versionLbl.Size = UDim2.new(0,30,0,16)
versionLbl.Position = UDim2.new(0,162,0.5,-8)
versionLbl.BackgroundColor3 = C.accent
versionLbl.BorderSizePixel = 0
versionLbl.Text = "V6"
versionLbl.TextColor3 = Color3.fromRGB(255,255,255)
versionLbl.Font = Enum.Font.GothamBlack
versionLbl.TextSize = 9
versionLbl.TextXAlignment = Enum.TextXAlignment.Center
versionLbl.ZIndex = 5
mkCorner(versionLbl, 4)
mkGrad(versionLbl, C.accent, C.accentAlt, 90)

local lockBtn = Instance.new("TextButton", headerFrame)
lockBtn.Size = UDim2.new(0,28,0,28)
lockBtn.Position = UDim2.new(1,-72,0.5,-14)
lockBtn.BackgroundColor3 = C.card
lockBtn.BorderSizePixel = 0
lockBtn.Text = "🔓"
lockBtn.TextColor3 = C.text
lockBtn.Font = Enum.Font.GothamBold
lockBtn.TextSize = 13
lockBtn.ZIndex = 5
mkCorner(lockBtn, 7)
mkStroke(lockBtn, C.borderDim, 1)
lockBtn.MouseButton1Click:Connect(function()
    State.uiLocked = not State.uiLocked
    lockBtn.Text = State.uiLocked and "🔒" or "🔓"
end)

local closeBtn = Instance.new("TextButton", headerFrame)
closeBtn.Size = UDim2.new(0,28,0,28)
closeBtn.Position = UDim2.new(1,-36,0.5,-14)
closeBtn.BackgroundColor3 = Color3.fromRGB(40,12,16)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = C.accentRed
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.ZIndex = 5
mkCorner(closeBtn, 7)
mkStroke(closeBtn, Color3.fromRGB(60,20,24), 1)

-- STATS BAR
local statsRow = Instance.new("Frame", mainOuter)
statsRow.Size = UDim2.new(1,-20,0,STATS_H-8)
statsRow.Position = UDim2.new(0,10,0,HEADER_H+4)
statsRow.BackgroundTransparency = 1
statsRow.ZIndex = 3

local statDefs = {
    {"NORMAL", function() return tostring(State.normalSpeed) end, C.accentGreen},
    {"CARRY",  function() return tostring(State.carrySpeed)  end, C.accentAlt},
    {"LAGGER", function() return tostring(State.laggerSpeed) end, C.accentOrange},
    {"LAG CR", function() return tostring(State.lagCarrySpeed) end, C.accent},
}

for i, stat in ipairs(statDefs) do
    local cell = Instance.new("Frame", statsRow)
    cell.Size = UDim2.new(0.25,-4,1,0)
    cell.Position = UDim2.new((i-1)*0.25,4,0,0)
    cell.BackgroundColor3 = C.statBg
    cell.BorderSizePixel = 0
    cell.ZIndex = 4
    mkCorner(cell, 8)
    mkStroke(cell, C.borderDim, 1)

    local accentBar = Instance.new("Frame", cell)
    accentBar.Size = UDim2.new(1,0,0,2)
    accentBar.Position = UDim2.new(0,0,0,0)
    accentBar.BackgroundColor3 = stat[3]
    accentBar.BorderSizePixel = 0
    accentBar.ZIndex = 5
    mkCorner(accentBar, 2)
    mkGrad(accentBar, stat[3], Color3.fromRGB(stat[3].R*200, stat[3].G*200, stat[3].B*200), 0)

    local top = Instance.new("TextLabel", cell)
    top.Size = UDim2.new(1,-8,0,14)
    top.Position = UDim2.new(0,4,0,6)
    top.BackgroundTransparency = 1
    top.Text = stat[1]
    top.TextColor3 = stat[3]
    top.Font = Enum.Font.GothamBlack
    top.TextSize = 8
    top.ZIndex = 5

    local val = Instance.new("TextLabel", cell)
    val.Size = UDim2.new(1,-8,0,18)
    val.Position = UDim2.new(0,4,0,18)
    val.BackgroundTransparency = 1
    val.Text = stat[2]()
    val.TextColor3 = C.text
    val.Font = Enum.Font.GothamBlack
    val.TextSize = 14
    val.ZIndex = 5
    statsRefs[i] = {label=val, getter=stat[2]}
end

-- BODY
local bodyFrame = Instance.new("Frame", mainOuter)
bodyFrame.Size = UDim2.new(1,-12,1,-(HEADER_H+STATS_H+10))
bodyFrame.Position = UDim2.new(0,6,0,HEADER_H+STATS_H+4)
bodyFrame.BackgroundColor3 = C.bg
bodyFrame.BorderSizePixel = 0
bodyFrame.ZIndex = 3
mkCorner(bodyFrame, 12)
mkStroke(bodyFrame, C.borderDim, 1)

-- SIDEBAR
local sideBar = Instance.new("Frame", bodyFrame)
sideBar.Size = UDim2.new(0,SIDEBAR_W,1,0)
sideBar.BackgroundColor3 = C.header
sideBar.BorderSizePixel = 0
sideBar.ZIndex = 4
mkCorner(sideBar, 12)
mkStroke(sideBar, C.borderDim, 1)

local navWrap = Instance.new("Frame", sideBar)
navWrap.Size = UDim2.new(1,-14,1,-16)
navWrap.Position = UDim2.new(0,7,0,8)
navWrap.BackgroundTransparency = 1
navWrap.ZIndex = 5

local navList = Instance.new("UIListLayout", navWrap)
navList.SortOrder = Enum.SortOrder.LayoutOrder
navList.Padding = UDim.new(0,5)

-- Content area
local contentWrap = Instance.new("Frame", bodyFrame)
contentWrap.Size = UDim2.new(1,-(SIDEBAR_W+8),1,-6)
contentWrap.Position = UDim2.new(0,SIDEBAR_W+4,0,3)
contentWrap.BackgroundColor3 = C.bg
contentWrap.BorderSizePixel = 0
contentWrap.ZIndex = 4

-- Page system
local function showPage(name)
    for pageName, page in pairs(pages) do page.Visible = pageName==name end
    for pageName, ref in pairs(pageButtons) do
        local active = pageName==name
        TweenService:Create(ref.button, TweenInfo.new(0.14), {
            BackgroundColor3 = active and C.navActive or C.navIdle,
            TextColor3 = active and C.text or C.textDim,
        }):Play()
        if ref.bar then
            TweenService:Create(ref.bar, TweenInfo.new(0.14), {
                BackgroundColor3 = active and C.accent or Color3.fromRGB(0,0,0),
                BackgroundTransparency = active and 0 or 1,
            }):Play()
        end
        if ref.stroke then
            TweenService:Create(ref.stroke, TweenInfo.new(0.14), {
                Color = active and C.border or C.borderDim
            }):Play()
        end
    end
end

local function addPage(name, icon)
    local page = createPage(contentWrap)
    pages[name] = page

    local btn = Instance.new("TextButton", navWrap)
    btn.Size = UDim2.new(1,0,0,32)
    btn.BackgroundColor3 = C.navIdle
    btn.BorderSizePixel = 0
    btn.Text = (icon and (icon.." ") or "") .. name
    btn.TextColor3 = C.textDim
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.ZIndex = 6
    mkCorner(btn, 7)
    local stroke = mkStroke(btn, C.borderDim, 1)

    -- Left indicator bar
    local indBar = Instance.new("Frame", btn)
    indBar.Size = UDim2.new(0,3,0,16)
    indBar.Position = UDim2.new(0,0,0.5,-8)
    indBar.BackgroundColor3 = C.accent
    indBar.BackgroundTransparency = 1
    indBar.BorderSizePixel = 0
    indBar.ZIndex = 7
    mkCorner(indBar, 2)

    btn.MouseButton1Click:Connect(function() showPage(name) end)
    pageButtons[name] = {button=btn, stroke=stroke, bar=indBar}
    return page
end

-- ============================================================
-- AUTO PAGE
-- ============================================================
local autoPage = addPage("AUTO","⚡")

makeSectionLabel(autoPage, "Steal")
toggleRefs.autoSteal = makeToggleRow(autoPage, "Auto Steal", "Automatically steal from plots", false, function(on)
    Steal.AutoStealEnabled=on; State.autoStealEnabled=on
    if on then
        if not pcall(startAutoSteal) then
            Steal.AutoStealEnabled=false; State.autoStealEnabled=false
            if toggleRefs.autoSteal then toggleRefs.autoSteal(false) end
        end
    else stopAutoSteal() end
    task.spawn(syncActiveConfigSnapshot)
end, "autoSteal")

do
    local box = makeInputRow(autoPage, "Steal Radius", Steal.StealRadius, function(n)
        if n>=5 and n<=300 then
            Steal.StealRadius=math.floor(n); Steal.cachedPrompts={}; Steal.promptCacheTime=0
            if radValLbl then radValLbl.Text=tostring(Steal.StealRadius) end
            task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        end
    end)
end

makeSectionLabel(autoPage, "Auto Movement")
do
    local groupContainer = Instance.new("Frame", autoPage)
    groupContainer.Size = UDim2.new(1,0,0,0)
    groupContainer.AutomaticSize = Enum.AutomaticSize.Y
    groupContainer.BackgroundColor3 = C.card
    groupContainer.BorderSizePixel = 0
    groupContainer.LayoutOrder = #autoPage:GetChildren()+1
    groupContainer.ZIndex = 7
    mkCorner(groupContainer, 10)
    mkStroke(groupContainer, C.borderDim, 1)

    local groupPad = Instance.new("UIPadding", groupContainer)
    groupPad.PaddingLeft=UDim.new(0,0); groupPad.PaddingRight=UDim.new(0,0)
    groupPad.PaddingTop=UDim.new(0,6); groupPad.PaddingBottom=UDim.new(0,6)

    local groupLL = Instance.new("UIListLayout", groupContainer)
    groupLL.SortOrder=Enum.SortOrder.LayoutOrder; groupLL.Padding=UDim.new(0,4)

    toggleRefs.autoLeft = makeToggleRow(groupContainer, "Auto Left", "Move to left plinth", false, function(on)
        State.autoLeftEnabled=on
        if on and State.batAimbotToggled then State.batAimbotToggled=false; stopBatAimbot(); if toggleRefs.aimbot then toggleRefs.aimbot(false) end; if setAB then setAB(false) end end
        if on then startAutoLeft() else stopAutoLeft() end
        task.spawn(syncActiveConfigSnapshot)
    end, "autoLeft")

    toggleRefs.autoRight = makeToggleRow(groupContainer, "Auto Right", "Move to right plinth", false, function(on)
        State.autoRightEnabled=on
        if on and State.batAimbotToggled then State.batAimbotToggled=false; stopBatAimbot(); if toggleRefs.aimbot then toggleRefs.aimbot(false) end; if setAB then setAB(false) end end
        if on then startAutoRight() else stopAutoRight() end
        task.spawn(syncActiveConfigSnapshot)
    end, "autoRight")

    local modeNames = {"AUTO SWITCH SPEED","MANUAL"}
    local modeColors = {C.accentGreen, C.textDim}

    local speedModeBtnWrap = Instance.new("Frame", groupContainer)
    speedModeBtnWrap.Size = UDim2.new(1,0,0,44)
    speedModeBtnWrap.BackgroundTransparency = 1; speedModeBtnWrap.BorderSizePixel = 0
    speedModeBtnWrap.LayoutOrder = #groupContainer:GetChildren()+1; speedModeBtnWrap.ZIndex = 7

    local speedModeBtn = Instance.new("TextButton", speedModeBtnWrap)
    speedModeBtn.Size = UDim2.new(1,-16,0,32); speedModeBtn.Position = UDim2.new(0,8,0.5,-16)
    speedModeBtn.BackgroundColor3 = C.card; speedModeBtn.BorderSizePixel = 0
    speedModeBtn.Text = "⚡  AUTO SWITCH SPEED"; speedModeBtn.TextColor3 = C.accentGreen
    speedModeBtn.Font = Enum.Font.GothamBold; speedModeBtn.TextSize = 11; speedModeBtn.ZIndex = 8
    mkCorner(speedModeBtn, 7)
    mkStroke(speedModeBtn, C.accentGreen, 1)

    speedModeBtn.MouseButton1Click:Connect(function()
        if State.autoMoveSpeedMode=="autoswitch" then
            State.autoMoveSpeedMode="manual"
            speedModeBtn.Text = "🔧  MANUAL"
            speedModeBtn.TextColor3 = C.textDim
            TweenService:Create(speedModeBtn, TweenInfo.new(0.15), {BackgroundColor3=C.card}):Play()
        else
            State.autoMoveSpeedMode="autoswitch"
            speedModeBtn.Text = "⚡  AUTO SWITCH SPEED"
            speedModeBtn.TextColor3 = C.accentGreen
            TweenService:Create(speedModeBtn, TweenInfo.new(0.15), {BackgroundColor3=C.card}):Play()
        end
    end)
end

-- ============================================================
-- COMBAT PAGE
-- ============================================================
local combatPage = addPage("COMBAT","⚔️")

makeSectionLabel(combatPage, "Aimbot")
toggleRefs.aimbot = makeToggleRow(combatPage, "Bat Aimbot", "Lock onto nearest enemy", false, function(on)
    State.batAimbotToggled=on
    if on then
        if State.autoLeftEnabled then State.autoLeftEnabled=false; stopAutoLeft(); if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end; if setAL then setAL(false) end end
        if State.autoRightEnabled then State.autoRightEnabled=false; stopAutoRight(); if toggleRefs.autoRight then toggleRefs.autoRight(false) end; if setAR then setAR(false) end end
        pcall(startBatAimbot)
    else stopBatAimbot() end
    task.spawn(syncActiveConfigSnapshot)
end, "aimbot")

makeSectionLabel(combatPage, "Defense")

-- DODGE SYSTEM
do
    local dodgeGroup = Instance.new("Frame", combatPage)
    dodgeGroup.Size = UDim2.new(1,0,0,0)
    dodgeGroup.AutomaticSize = Enum.AutomaticSize.Y
    dodgeGroup.BackgroundColor3 = C.card
    dodgeGroup.BorderSizePixel = 0
    dodgeGroup.LayoutOrder = #combatPage:GetChildren()+1
    dodgeGroup.ZIndex = 7
    mkCorner(dodgeGroup, 10)
    mkStroke(dodgeGroup, C.borderDim, 1)

    local dgPad = Instance.new("UIPadding", dodgeGroup)
    dgPad.PaddingLeft=UDim.new(0,0); dgPad.PaddingRight=UDim.new(0,0)
    dgPad.PaddingTop=UDim.new(0,6); dgPad.PaddingBottom=UDim.new(0,10)

    local dgLL = Instance.new("UIListLayout", dodgeGroup)
    dgLL.SortOrder=Enum.SortOrder.LayoutOrder; dgLL.Padding=UDim.new(0,4)

    -- Section header inside group
    local dgHeader = Instance.new("Frame", dodgeGroup)
    dgHeader.Size = UDim2.new(1,0,0,28)
    dgHeader.BackgroundTransparency = 1; dgHeader.BorderSizePixel = 0
    dgHeader.LayoutOrder = 0; dgHeader.ZIndex = 8

    local dgTitle = Instance.new("TextLabel", dgHeader)
    dgTitle.Size = UDim2.new(1,-20,1,0); dgTitle.Position = UDim2.new(0,14,0,0)
    dgTitle.BackgroundTransparency = 1; dgTitle.Text = "🛡  ANTI AIMBOT DODGE"
    dgTitle.TextColor3 = C.accentAlt; dgTitle.Font = Enum.Font.GothamBlack
    dgTitle.TextSize = 10; dgTitle.TextXAlignment = Enum.TextXAlignment.Left; dgTitle.ZIndex = 9

    toggleRefs.dodge = makeToggleRow(dodgeGroup, "Dodge System", "Auto sidestep enemy aimbot", false, function(on)
        State.dodgeEnabled = on
        if on then startDodgeSystem() else stopDodgeSystem() end
        task.spawn(syncActiveConfigSnapshot)
    end)

    makeSliderRow(dodgeGroup, "Detection Radius", 8, 40, State.dodgeRadius, function(v)
        State.dodgeRadius = math.floor(v)
    end, function(v) return tostring(math.floor(v)) end, C.accentAlt)

    makeSliderRow(dodgeGroup, "Enemy Speed Threshold", 15, 80, State.dodgeSpeedThreshold, function(v)
        State.dodgeSpeedThreshold = math.floor(v)
    end, function(v) return tostring(math.floor(v)) end, C.accentAlt)

    makeSliderRow(dodgeGroup, "Dodge Force", 30, 150, State.dodgeForce, function(v)
        State.dodgeForce = math.floor(v)
    end, function(v) return tostring(math.floor(v)) end, C.accentAlt)

    makeSliderRow(dodgeGroup, "Cooldown (s)", 0.2, 2.0, State.dodgeCooldownTime, function(v)
        State.dodgeCooldownTime = math.clamp(math.floor(v*10)/10, 0.2, 2.0)
    end, function(v) return string.format("%.1f", math.clamp(math.floor(v*10)/10, 0.2, 2.0)) end, C.accentAlt)
end

toggleRefs.batCounter = makeToggleRow(combatPage, "Bat Counter", "Swing bat when ragdolled", false, function(on)
    State.batCounterEnabled=on; if on then startBatCounter() else stopBatCounter() end
    task.spawn(syncActiveConfigSnapshot)
end)

toggleRefs.medusaCounter = makeToggleRow(combatPage, "Medusa Counter", "Auto use medusa when stoned", false, function(on)
    State.medusaCounterEnabled=on; if on then setupMedusaCounter(LP.Character) else stopMedusaCounter() end
    task.spawn(syncActiveConfigSnapshot)
end)

-- ============================================================
-- SPEED PAGE
-- ============================================================
local speedPage = addPage("SPEED","💨")

makeSectionLabel(speedPage, "Speed Mode")
toggleRefs.carryMode = makeToggleRow(speedPage, "Carry Mode", "Use carry speed", false, function(on)
    State.speedToggled=on; task.spawn(syncActiveConfigSnapshot)
end, "speed")

-- Lagger row
do
    local row = Instance.new("Frame", speedPage)
    row.Size = UDim2.new(1,0,0,54); row.BackgroundColor3 = C.card
    row.BorderSizePixel = 0; row.LayoutOrder = #speedPage:GetChildren()+1; row.ZIndex = 7
    mkCorner(row, 8); mkStroke(row, C.borderDim, 1)

    local bar = Instance.new("Frame", row)
    bar.Size = UDim2.new(0,3,0,30); bar.Position = UDim2.new(0,0,0.5,-15)
    bar.BackgroundColor3 = C.accentOrange; bar.BorderSizePixel = 0; bar.ZIndex = 8
    mkCorner(bar, 2)

    local chip = Instance.new("TextButton", row)
    chip.Size = UDim2.new(0,36,0,22); chip.Position = UDim2.new(0,14,0.5,-11)
    chip.BackgroundColor3 = C.chipBg; chip.BorderSizePixel = 0
    chip.Text = getKeyName(Keys.lagger); chip.TextColor3 = C.chipText
    chip.Font = Enum.Font.GothamBold; chip.TextSize = 9; chip.ZIndex = 9
    mkCorner(chip, 5); mkStroke(chip, C.borderDim, 1)
    keybindBtnRefs.lagger = chip

    local listening = false
    local lkb, lgp
    local function stopListeningL(key)
        listening=false
        if lkb then lkb:Disconnect(); lkb=nil end
        if lgp then lgp:Disconnect(); lgp=nil end
        chip.TextColor3=C.chipText
        if key~=nil then Keys.lagger=key; chip.Text=getKeyName(key); task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        else chip.Text=getKeyName(Keys.lagger) end
    end
    chip.MouseButton1Click:Connect(function()
        if listening then stopListeningL(nil); return end
        listening=true; chip.Text="..."; chip.TextColor3=C.text
        lkb=UIS.InputBegan:Connect(function(inp)
            if not listening or inp.UserInputType~=Enum.UserInputType.Keyboard then return end
            if inp.KeyCode==Enum.KeyCode.Escape then stopListeningL(nil); return end
            stopListeningL(inp.KeyCode)
        end)
        lgp=UIS.InputBegan:Connect(function(inp)
            if not listening then return end
            local isGp=inp.UserInputType==Enum.UserInputType.Gamepad1 or inp.UserInputType==Enum.UserInputType.Gamepad2
            if not isGp or inp.KeyCode==Enum.KeyCode.Unknown then return end
            stopListeningL(inp.KeyCode)
        end)
    end)
    chip.MouseButton2Click:Connect(function()
        if listening then listening=false; if lkb then lkb:Disconnect();lkb=nil end; if lgp then lgp:Disconnect();lgp=nil end end
        Keys.lagger=Enum.KeyCode.Unknown; chip.Text="--"; chip.TextColor3=C.chipText
        task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
    end)

    local modeNames = {"Lagger Mode","Lagger Speed","Lag Carry"}
    local modeColors = {C.textDim, C.accentOrange, C.accentAlt}

    laggerModeBtn = Instance.new("TextLabel", row)
    laggerModeBtn.Size = UDim2.new(1,-(58+80),1,0); laggerModeBtn.Position = UDim2.new(0,58,0,0)
    laggerModeBtn.BackgroundTransparency = 1
    laggerModeBtn.Text = modeNames[State.laggerMode+1] or "Lagger Mode"
    laggerModeBtn.TextColor3 = modeColors[State.laggerMode+1] or C.text
    laggerModeBtn.Font = Enum.Font.GothamBold; laggerModeBtn.TextSize = 13
    laggerModeBtn.TextXAlignment = Enum.TextXAlignment.Left; laggerModeBtn.ZIndex = 8

    local cycleBtn = Instance.new("TextButton", row)
    cycleBtn.Size = UDim2.new(0,54,0,24); cycleBtn.Position = UDim2.new(1,-66,0.5,-12)
    cycleBtn.BackgroundColor3 = C.chipBg; cycleBtn.BorderSizePixel = 0
    cycleBtn.Text = "CYCLE"; cycleBtn.TextColor3 = C.accentOrange
    cycleBtn.Font = Enum.Font.GothamBold; cycleBtn.TextSize = 9; cycleBtn.ZIndex = 9
    mkCorner(cycleBtn, 5); mkStroke(cycleBtn, C.accentOrange, 1)

    local function advanceLaggerMode()
        State.laggerMode=(State.laggerMode+1)%3
        if State.laggerMode==0 then
            State.laggerEnabled=false; State.carrySpeed=State._laggerOriginalCarry or 30; State.speedToggled=State._prevSpeed or false
            if speedBoxRefs.carrySpeed then speedBoxRefs.carrySpeed.Text=tostring(State.carrySpeed) end
        elseif State.laggerMode==1 then
            State._laggerOriginalCarry=State.carrySpeed; State._prevSpeed=State.speedToggled
            State.laggerEnabled=true; State.speedToggled=false
        elseif State.laggerMode==2 then
            State.laggerEnabled=true; State.speedToggled=false
        end
        laggerModeBtn.Text=modeNames[State.laggerMode+1]
        laggerModeBtn.TextColor3=modeColors[State.laggerMode+1]
        if setLG then setLG(State.laggerMode>0) end
        if toggleRefs.laggerMode then toggleRefs.laggerMode(State.laggerMode>0) end
        task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
    end
    cycleBtn.MouseButton1Click:Connect(advanceLaggerMode)
    local clkArea = Instance.new("TextButton", row)
    clkArea.Size = UDim2.new(1,-(58+80),1,0); clkArea.Position = UDim2.new(0,58,0,0)
    clkArea.BackgroundTransparency=1; clkArea.Text=""; clkArea.ZIndex=9; clkArea.BorderSizePixel=0
    clkArea.MouseButton1Click:Connect(advanceLaggerMode)
    toggleRefs.laggerMode = function(on) end
end

makeSectionLabel(speedPage, "Speed Values")
do
    local box=makeInputRow(speedPage,"Normal Speed",State.normalSpeed,function(n)
        if n>=1 and n<=500 then State.normalSpeed=n; task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        elseif speedBoxRefs.normalSpeed then speedBoxRefs.normalSpeed.Text=tostring(State.normalSpeed) end
    end); speedBoxRefs.normalSpeed=box
end
do
    local box=makeInputRow(speedPage,"Carry Speed",State.carrySpeed,function(n)
        if n>=1 and n<=500 then State.carrySpeed=n; task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        elseif speedBoxRefs.carrySpeed then speedBoxRefs.carrySpeed.Text=tostring(State.carrySpeed) end
    end); speedBoxRefs.carrySpeed=box
end
do
    local box=makeInputRow(speedPage,"Lagger Speed",State.laggerSpeed,function(n)
        if n>=1 and n<=500 then State.laggerSpeed=n; task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        elseif speedBoxRefs.laggerSpeed then speedBoxRefs.laggerSpeed.Text=tostring(State.laggerSpeed) end
    end); speedBoxRefs.laggerSpeed=box
end
do
    local box=makeInputRow(speedPage,"Lag Carry Speed",State.lagCarrySpeed,function(n)
        if n>=1 and n<=500 then State.lagCarrySpeed=n; task.spawn(saveConfig); task.spawn(syncActiveConfigSnapshot)
        elseif lagCarrySpeedBox then lagCarrySpeedBox.Text=tostring(State.lagCarrySpeed) end
    end); lagCarrySpeedBox=box
end

-- ============================================================
-- MOVEMENT PAGE
-- ============================================================
local movementPage = addPage("MOVE","🏃")

makeSectionLabel(movementPage, "Physics")
toggleRefs.antiRagdoll = makeToggleRow(movementPage, "Anti Ragdoll", "Prevent ragdoll state", false, function(on)
    State.antiRagdollEnabled=on; if on then startAntiRagdoll() else stopAntiRagdoll() end
    task.spawn(syncActiveConfigSnapshot)
end)

makeSectionLabel(movementPage, "Jump")
do
    local jumpGroup = Instance.new("Frame", movementPage)
    jumpGroup.Size=UDim2.new(1,0,0,0); jumpGroup.AutomaticSize=Enum.AutomaticSize.Y
    jumpGroup.BackgroundColor3=C.card; jumpGroup.BorderSizePixel=0
    jumpGroup.LayoutOrder=#movementPage:GetChildren()+1; jumpGroup.ZIndex=7
    mkCorner(jumpGroup,10); mkStroke(jumpGroup, C.borderDim, 1)

    local jgPad=Instance.new("UIPadding",jumpGroup)
    jgPad.PaddingLeft=UDim.new(0,0); jgPad.PaddingRight=UDim.new(0,0)
    jgPad.PaddingTop=UDim.new(0,6); jgPad.PaddingBottom=UDim.new(0,6)

    local jgLL=Instance.new("UIListLayout",jumpGroup)
    jgLL.SortOrder=Enum.SortOrder.LayoutOrder; jgLL.Padding=UDim.new(0,4)

    toggleRefs.infJump = makeToggleRow(jumpGroup,"Infinite Jump","Hold or tap to keep jumping",false,function(on)
        State.infJumpEnabled=on; if on then startInfiniteJump() else stopInfiniteJump() end
        task.spawn(syncActiveConfigSnapshot)
    end)

    local jumpModeNames={"MANUAL","HOLD"}
    local jumpModeColors={C.textDim, C.accentAlt}

    local jmWrap=Instance.new("Frame",jumpGroup)
    jmWrap.Size=UDim2.new(1,0,0,42); jmWrap.BackgroundTransparency=1
    jmWrap.BorderSizePixel=0; jmWrap.LayoutOrder=#jumpGroup:GetChildren()+1; jmWrap.ZIndex=7

    local jumpModeBtn=Instance.new("TextButton",jmWrap)
    jumpModeBtn.Size=UDim2.new(1,-16,0,30); jumpModeBtn.Position=UDim2.new(0,8,0.5,-15)
    jumpModeBtn.BackgroundColor3=C.card; jumpModeBtn.BorderSizePixel=0
    jumpModeBtn.Text="🔧  MANUAL MODE"; jumpModeBtn.TextColor3=C.textDim
    jumpModeBtn.Font=Enum.Font.GothamBold; jumpModeBtn.TextSize=11; jumpModeBtn.ZIndex=8
    mkCorner(jumpModeBtn,7); mkStroke(jumpModeBtn, C.borderDim, 1)

    jumpModeBtn.MouseButton1Click:Connect(function()
        if State.infJumpMode=="manual" then
            State.infJumpMode="hold"
            jumpModeBtn.Text="🔵  HOLD MODE"; jumpModeBtn.TextColor3=C.accentAlt
            TweenService:Create(jumpModeBtn,TweenInfo.new(0.15),{BackgroundColor3=C.card}):Play()
        else
            State.infJumpMode="manual"
            jumpModeBtn.Text="🔧  MANUAL MODE"; jumpModeBtn.TextColor3=C.textDim
            TweenService:Create(jumpModeBtn,TweenInfo.new(0.15),{BackgroundColor3=C.card}):Play()
        end
        if State.infJumpEnabled then startInfiniteJump() end
    end)
end

makeSectionLabel(movementPage, "Utility")
makeToggleRow(movementPage,"Drop Brainrot","Burst upward velocity",false,function(on)
    if on and not State.dropEnabled then runDropBrainrot() end
end,"drop")

makeToggleRow(movementPage,"TP Down","Teleport to ground",false,function(on)
    if on then doTpDown() end
end,"tpDown")

toggleRefs.unwalk = makeToggleRow(movementPage,"Unwalk","Disable walk animations",false,function(on)
    State.unwalkEnabled=on; if on then startUnwalk() else stopUnwalk() end
    task.spawn(syncActiveConfigSnapshot)
end)

-- ============================================================
-- VISUALS PAGE
-- ============================================================
local visualsPage = addPage("VISUALS","👁")

makeSectionLabel(visualsPage, "Environment")
toggleRefs.removeAccessories = makeToggleRow(visualsPage,"Remove Accessories","Remove all hats/accessories",false,function(on)
    if on then
        for _,p in pairs(Players:GetPlayers()) do
            if p.Character then
                for _,obj in ipairs(p.Character:GetDescendants()) do
                    if obj:IsA("Accessory") or obj:IsA("Hat") then pcall(function() obj:Destroy() end) end
                end
            end
        end
    end
end)

local defBrightness=Lighting.Brightness
local defClockTime=Lighting.ClockTime
local defOutdoorAmbient=Lighting.OutdoorAmbient
local defExposureComp=Lighting.ExposureCompensation

toggleRefs.darkMode = makeToggleRow(visualsPage,"Dark Mode","Night time lighting",false,function(on)
    if on then
        local sky=Lighting:FindFirstChild("phantomDuelsDarkSky") or Instance.new("Sky")
        sky.Name="phantomDuelsDarkSky"
        sky.SkyboxBk="rbxassetid://159454299"; sky.SkyboxDn="rbxassetid://159454296"
        sky.SkyboxFt="rbxassetid://159454293"; sky.SkyboxLf="rbxassetid://159454286"
        sky.SkyboxRt="rbxassetid://159454289"; sky.SkyboxUp="rbxassetid://159454291"
        sky.Parent=Lighting
        Lighting.Brightness=0; Lighting.ClockTime=0; Lighting.ExposureCompensation=-2; Lighting.OutdoorAmbient=Color3.fromRGB(0,0,0)
    else
        local s=Lighting:FindFirstChild("phantomDuelsDarkSky"); if s then s:Destroy() end
        Lighting.Brightness=defBrightness; Lighting.ClockTime=defClockTime
        Lighting.ExposureCompensation=defExposureComp; Lighting.OutdoorAmbient=defOutdoorAmbient
    end
end)

makeSectionLabel(visualsPage, "Camera & UI")
do
    local cam=workspace.CurrentCamera
    local currentFOV=math.clamp(cam.FieldOfView,60,120)
    makeSliderRow(visualsPage,"Field of View",60,120,currentFOV,function(v)
        currentFOV=math.floor(v)
        pcall(function() workspace.CurrentCamera.FieldOfView=currentFOV end)
    end,function(v) return tostring(math.floor(v)) end, C.accentAlt)
    RunService.RenderStepped:Connect(function()
        if workspace.CurrentCamera.FieldOfView~=currentFOV then
            pcall(function() workspace.CurrentCamera.FieldOfView=currentFOV end)
        end
    end)
end

do
    local currentScale=1.0
    makeSliderRow(visualsPage,"UI Scale",0.5,1.0,currentScale,function(v)
        currentScale=math.clamp(math.floor(v*20+0.5)/20,0.5,1.0)
        if uiScaleObj then uiScaleObj.Scale=currentScale end
    end,function(v) return string.format("%.2f",math.clamp(math.floor(v*20+0.5)/20,0.5,1.0)) end, C.accent)
end

-- ============================================================
-- CONFIGS PAGE
-- ============================================================
local settingsPage = addPage("CONFIGS","💾")

makeSectionLabel(settingsPage, "Save Config")
do
    local pNameWrap=Instance.new("Frame",settingsPage)
    pNameWrap.Size=UDim2.new(1,0,0,50); pNameWrap.BackgroundColor3=C.card
    pNameWrap.BorderSizePixel=0; pNameWrap.LayoutOrder=#settingsPage:GetChildren()+1; pNameWrap.ZIndex=7
    mkCorner(pNameWrap,8); mkStroke(pNameWrap, C.borderDim, 1)

    local bar=Instance.new("Frame",pNameWrap)
    bar.Size=UDim2.new(0,3,0,26); bar.Position=UDim2.new(0,0,0.5,-13)
    bar.BackgroundColor3=C.accent; bar.BorderSizePixel=0; bar.ZIndex=8; mkCorner(bar,2)

    local pBoxWrap=Instance.new("Frame",pNameWrap)
    pBoxWrap.Size=UDim2.new(1,-24,0,30); pBoxWrap.Position=UDim2.new(0,12,0.5,-15)
    pBoxWrap.BackgroundColor3=C.bg; pBoxWrap.BorderSizePixel=0; mkCorner(pBoxWrap,7)
    local pbs=mkStroke(pBoxWrap, C.borderDim, 1)

    configNameBox=Instance.new("TextBox",pBoxWrap)
    configNameBox.Size=UDim2.new(1,-16,1,0); configNameBox.Position=UDim2.new(0,8,0,0)
    configNameBox.BackgroundTransparency=1; configNameBox.PlaceholderText="Config name..."
    configNameBox.PlaceholderColor3=C.textDim; configNameBox.Text=""
    configNameBox.TextColor3=C.text; configNameBox.Font=Enum.Font.GothamBold
    configNameBox.TextSize=12; configNameBox.ClearTextOnFocus=false; configNameBox.ZIndex=8
    configNameBox.TextXAlignment=Enum.TextXAlignment.Left
    configNameBox.Focused:Connect(function() TweenService:Create(pbs,TweenInfo.new(0.15),{Color=C.borderGlow}):Play() end)
    configNameBox.FocusLost:Connect(function() TweenService:Create(pbs,TweenInfo.new(0.15),{Color=C.borderDim}):Play() end)
end

local savePBtn=Instance.new("TextButton",settingsPage)
savePBtn.Size=UDim2.new(1,0,0,36); savePBtn.BackgroundColor3=C.accent
savePBtn.BorderSizePixel=0; savePBtn.Text="💾  Save Config"
savePBtn.TextColor3=Color3.fromRGB(255,255,255); savePBtn.Font=Enum.Font.GothamBold
savePBtn.TextSize=12; savePBtn.LayoutOrder=#settingsPage:GetChildren()+1; savePBtn.ZIndex=8
mkCorner(savePBtn,8)
mkGrad(savePBtn, C.accent, C.accentAlt, 0)

configListFrame=Instance.new("Frame",settingsPage)
configListFrame.Size=UDim2.new(1,0,0,0); configListFrame.AutomaticSize=Enum.AutomaticSize.Y
configListFrame.BackgroundTransparency=1; configListFrame.BorderSizePixel=0
configListFrame.LayoutOrder=#settingsPage:GetChildren()+1; configListFrame.ZIndex=7

local pListLL=Instance.new("UIListLayout",configListFrame)
pListLL.SortOrder=Enum.SortOrder.LayoutOrder; pListLL.Padding=UDim.new(0,5)

local emptyLbl=Instance.new("TextLabel",configListFrame)
emptyLbl.Name="EmptyLabel"; emptyLbl.Size=UDim2.new(1,0,0,28)
emptyLbl.BackgroundTransparency=1; emptyLbl.Text="No configs saved yet."
emptyLbl.TextColor3=C.textDim; emptyLbl.Font=Enum.Font.Gotham
emptyLbl.TextSize=11; emptyLbl.TextXAlignment=Enum.TextXAlignment.Center
emptyLbl.LayoutOrder=1; emptyLbl.ZIndex=8

-- ============================================================
-- DISCORD PAGE
-- ============================================================
local discordPage = addPage("DISCORD","💬")
do
    local DISCORD_LINK = "https://discord.gg/wk2tfk36bZ"

    local discordCard=Instance.new("Frame",discordPage)
    discordCard.Size=UDim2.new(1,0,0,100)
    discordCard.BackgroundColor3=Color3.fromRGB(30,28,60)
    discordCard.BorderSizePixel=0; discordCard.LayoutOrder=1; discordCard.ZIndex=8
    mkCorner(discordCard,12)
    mkStroke(discordCard, C.accent, 1)
    mkGrad(discordCard, Color3.fromRGB(40,30,80), Color3.fromRGB(20,18,45), 135)

    local dcBrand=Instance.new("TextLabel",discordCard)
    dcBrand.Size=UDim2.new(1,0,0,32); dcBrand.Position=UDim2.new(0,0,0,12)
    dcBrand.BackgroundTransparency=1; dcBrand.Text="PHANTOM DUELS"
    dcBrand.TextColor3=C.text; dcBrand.Font=Enum.Font.GothamBlack
    dcBrand.TextSize=18; dcBrand.TextXAlignment=Enum.TextXAlignment.Center; dcBrand.ZIndex=9

    local dcSub=Instance.new("TextLabel",discordCard)
    dcSub.Size=UDim2.new(1,-20,0,18); dcSub.Position=UDim2.new(0,10,0,46)
    dcSub.BackgroundTransparency=1; dcSub.Text="Official Discord Server"
    dcSub.TextColor3=C.textSub; dcSub.Font=Enum.Font.GothamBold
    dcSub.TextSize=11; dcSub.TextXAlignment=Enum.TextXAlignment.Center; dcSub.ZIndex=9

    local dcUrl=Instance.new("TextLabel",discordCard)
    dcUrl.Size=UDim2.new(1,-20,0,18); dcUrl.Position=UDim2.new(0,10,0,66)
    dcUrl.BackgroundTransparency=1; dcUrl.Text="discord.gg/wk2tfk36bZ"
    dcUrl.TextColor3=C.accent; dcUrl.Font=Enum.Font.GothamBold
    dcUrl.TextSize=12; dcUrl.TextXAlignment=Enum.TextXAlignment.Center; dcUrl.ZIndex=9

    local copyBtn2=Instance.new("TextButton",discordPage)
    copyBtn2.Size=UDim2.new(1,0,0,40); copyBtn2.BackgroundColor3=Color3.fromRGB(30,28,60)
    copyBtn2.BorderSizePixel=0; copyBtn2.Text="📋  Copy Discord Link"
    copyBtn2.TextColor3=C.text; copyBtn2.Font=Enum.Font.GothamBold
    copyBtn2.TextSize=13; copyBtn2.LayoutOrder=2; copyBtn2.ZIndex=8
    mkCorner(copyBtn2,8); mkStroke(copyBtn2, C.accent, 1)
    copyBtn2.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_LINK) end)
        copyBtn2.Text="✅  Copied to clipboard!"
        TweenService:Create(copyBtn2,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(20,40,20)}):Play()
        task.delay(1.8,function()
            if copyBtn2 and copyBtn2.Parent then
                copyBtn2.Text="📋  Copy Discord Link"
                TweenService:Create(copyBtn2,TweenInfo.new(0.15),{BackgroundColor3=Color3.fromRGB(30,28,60)}):Play()
            end
        end)
    end)
end

-- ============================================================
-- CONFIG LIST BUILDER
-- ============================================================
rebuildConfigList = function()
    if not configListFrame then return end
    for _,child in ipairs(configListFrame:GetChildren()) do
        if child.Name~="EmptyLabel" and not child:IsA("UIListLayout") then child:Destroy() end
    end
    local el=configListFrame:FindFirstChild("EmptyLabel")
    if el then el.Visible=(#Configs==0) end

    for i,cfg in ipairs(Configs) do
        local row=Instance.new("Frame",configListFrame)
        row.Name="Config_"..i; row.Size=UDim2.new(1,0,0,42)
        row.BackgroundColor3=C.card; row.BorderSizePixel=0
        row.LayoutOrder=i+1; row.ZIndex=8
        mkCorner(row,8)
        mkStroke(row, cfg.name==State.activeConfigName and C.accent or C.borderDim, 1)

        local indBar=Instance.new("Frame",row)
        indBar.Size=UDim2.new(0,3,0,24); indBar.Position=UDim2.new(0,0,0.5,-12)
        indBar.BackgroundColor3=cfg.name==State.activeConfigName and C.accent or C.borderDim
        indBar.BorderSizePixel=0; indBar.ZIndex=9; mkCorner(indBar,2)

        local nameLbl=Instance.new("TextLabel",row)
        nameLbl.Size=UDim2.new(1,-110,1,0); nameLbl.Position=UDim2.new(0,12,0,0)
        nameLbl.BackgroundTransparency=1; nameLbl.Text=cfg.name
        nameLbl.TextColor3=cfg.name==State.activeConfigName and C.text or C.textSub
        nameLbl.Font=Enum.Font.GothamBold; nameLbl.TextSize=12
        nameLbl.TextXAlignment=Enum.TextXAlignment.Left
        nameLbl.TextTruncate=Enum.TextTruncate.AtEnd; nameLbl.ZIndex=9

        local loadBtn=Instance.new("TextButton",row)
        loadBtn.Size=UDim2.new(0,44,0,26); loadBtn.Position=UDim2.new(1,-96,0.5,-13)
        loadBtn.BackgroundColor3=C.accent; loadBtn.BorderSizePixel=0
        loadBtn.Text="Load"; loadBtn.TextColor3=Color3.fromRGB(255,255,255)
        loadBtn.Font=Enum.Font.GothamBold; loadBtn.TextSize=11; loadBtn.ZIndex=9
        mkCorner(loadBtn,6)
        loadBtn.MouseButton1Click:Connect(function()
            applyConfig(cfg.data); State.activeConfigName=cfg.name
            saveLastConfigName(cfg.name); rebuildConfigList()
            loadBtn.Text="✓"
            task.delay(1.2,function() if loadBtn and loadBtn.Parent then loadBtn.Text="Load" end end)
        end)

        local delBtn=Instance.new("TextButton",row)
        delBtn.Size=UDim2.new(0,32,0,26); delBtn.Position=UDim2.new(1,-44,0.5,-13)
        delBtn.BackgroundColor3=Color3.fromRGB(40,12,16); delBtn.BorderSizePixel=0
        delBtn.Text="✕"; delBtn.TextColor3=C.accentRed
        delBtn.Font=Enum.Font.GothamBold; delBtn.TextSize=11; delBtn.ZIndex=9
        mkCorner(delBtn,6); mkStroke(delBtn, Color3.fromRGB(60,20,24), 1)
        delBtn.MouseButton1Click:Connect(function()
            if State.activeConfigName==cfg.name then State.activeConfigName=nil end
            table.remove(Configs,i); saveConfigsFile(); rebuildConfigList()
        end)
    end
end

performSaveNamedConfig = function(nm)
    local snapshot=buildConfigSnapshot()
    local found=false
    for i,p in ipairs(Configs) do if p.name==nm then Configs[i].data=snapshot; found=true; break end end
    if not found then table.insert(Configs,{name=nm,data=snapshot}) end
    State.activeConfigName=nm; saveLastConfigName(nm); saveConfigsFile(); rebuildConfigList()
end

savePBtn.MouseButton1Click:Connect(function()
    local nm=configNameBox.Text:match("^%s*(.-)%s*$")
    if nm=="" then
        savePBtn.Text="⚠  Name required!"; task.delay(1.5,function() savePBtn.Text="💾  Save Config" end); return
    end
    performSaveNamedConfig(nm); configNameBox.Text=""
    savePBtn.Text="✅  Saved!"; task.delay(1.5,function() savePBtn.Text="💾  Save Config" end)
end)

-- ============================================================
-- PROGRESS BAR
-- ============================================================
progressGui=Instance.new("Frame",gui)
progressGui.Name="PhantomAutoStealBar"
progressGui.Size=UDim2.new(0,240,0,52)
progressGui.Position=UDim2.new(0.5,-120,1,-66)
progressGui.BackgroundColor3=Color3.fromRGB(10,9,18)
progressGui.BorderSizePixel=0; progressGui.Active=true; progressGui.ZIndex=120
mkCorner(progressGui,10); mkStroke(progressGui, C.border, 1)
applySavedPosition(progressGui,"autoStealBar")
watchFramePosition("autoStealBar",progressGui)
makeDraggable(progressGui)

stealPctLbl=Instance.new("TextLabel",progressGui)
stealPctLbl.Size=UDim2.new(0,32,0,18); stealPctLbl.Position=UDim2.new(0,10,0,6)
stealPctLbl.BackgroundTransparency=1; stealPctLbl.Text="0%"
stealPctLbl.TextColor3=C.text; stealPctLbl.Font=Enum.Font.GothamBlack
stealPctLbl.TextSize=13; stealPctLbl.TextXAlignment=Enum.TextXAlignment.Left; stealPctLbl.ZIndex=121

local radLbl=Instance.new("TextLabel",progressGui)
radLbl.Size=UDim2.new(0,50,0,14); radLbl.Position=UDim2.new(0,48,0,7)
radLbl.BackgroundTransparency=1; radLbl.Text="Radius:"
radLbl.TextColor3=C.textDim; radLbl.Font=Enum.Font.GothamBold
radLbl.TextSize=9; radLbl.TextXAlignment=Enum.TextXAlignment.Left; radLbl.ZIndex=121

radValLbl=Instance.new("TextLabel",progressGui)
radValLbl.Size=UDim2.new(0,36,0,14); radValLbl.Position=UDim2.new(0,100,0,7)
radValLbl.BackgroundColor3=Color3.fromRGB(20,18,36); radValLbl.BorderSizePixel=0
radValLbl.Text=tostring(Steal.StealRadius); radValLbl.TextColor3=C.accent
radValLbl.Font=Enum.Font.GothamBlack; radValLbl.TextSize=9
radValLbl.TextXAlignment=Enum.TextXAlignment.Center; radValLbl.ZIndex=121; mkCorner(radValLbl,5)

local pTrack=Instance.new("Frame",progressGui)
pTrack.Size=UDim2.new(1,-10,0,12); pTrack.Position=UDim2.new(0,5,1,-18)
pTrack.BackgroundColor3=Color3.fromRGB(20,18,36); pTrack.BorderSizePixel=0
pTrack.ZIndex=121; mkCorner(pTrack,6)

progressFill=Instance.new("Frame",pTrack)
progressFill.Size=UDim2.new(0,0,1,0); progressFill.BackgroundColor3=C.accent
progressFill.BorderSizePixel=0; progressFill.ZIndex=122; mkCorner(progressFill,6)
mkGrad(progressFill, C.accent, C.accentAlt, 0)

resetProgressBar=function()
    if stealPctLbl then stealPctLbl.Text="0%" end
    if progressFill then progressFill.Size=UDim2.new(0,0,1,0) end
    if radValLbl then radValLbl.Text=tostring(Steal.StealRadius) end
end

-- ============================================================
-- REOPEN BUTTON
-- ============================================================
reopenBtn=Instance.new("TextButton",gui)
reopenBtn.Name="PhantomDuelsReopenBtn"
reopenBtn.Size=UDim2.new(0,155,0,34)
reopenBtn.Position=UDim2.new(0,10,0,90)
reopenBtn.BackgroundColor3=Color3.fromRGB(10,9,18)
reopenBtn.BorderSizePixel=0; reopenBtn.Text="⟐ Phantom Duels"
reopenBtn.TextColor3=C.textSub; reopenBtn.Font=Enum.Font.GothamBold
reopenBtn.TextSize=11; reopenBtn.ZIndex=200; reopenBtn.Visible=false
mkCorner(reopenBtn,8); mkStroke(reopenBtn, C.border, 1)
applySavedPosition(reopenBtn,"mainReopen")
watchFramePosition("mainReopen",reopenBtn)

closeBtn.MouseButton1Click:Connect(function()
    mainOuter.Visible=false; reopenBtn.Visible=true
end)

bindTapOnly(reopenBtn,function()
    mainOuter.Visible=true; reopenBtn.Visible=false
end)

do
    local rbDragging,rbDragStart,rbStartPos=false,nil,nil
    reopenBtn.InputBegan:Connect(function(inp)
        if State.uiLocked then return end
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
            rbDragging=true; rbDragStart=inp.Position; rbStartPos=reopenBtn.Position
            inp.Changed:Connect(function() if inp.UserInputState==Enum.UserInputState.End then rbDragging=false end end)
        end
    end)
    UIS.InputChanged:Connect(function(inp)
        if not rbDragging or State.uiLocked then return end
        if inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch then
            local d=inp.Position-rbDragStart
            reopenBtn.Position=UDim2.new(rbStartPos.X.Scale,rbStartPos.X.Offset+d.X,rbStartPos.Y.Scale,rbStartPos.Y.Offset+d.Y)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
            rbDragging=false; saveFramePosition("mainReopen",reopenBtn)
        end
    end)
end

-- ============================================================
-- MOBILE BUTTONS
-- ============================================================
local PANEL_WIDTH  = 148
local PANEL_HEIGHT = 264
local CELL_W = math.floor((PANEL_WIDTH-16-5)/2)
local CELL_H = math.floor((PANEL_HEIGHT-16-15)/4)

local MB_OFF = C.MB_off
local MB_ON  = Color3.fromRGB(55,40,120)
local LAGGER_COLORS = {
    [0] = C.MB_off,
    [1] = Color3.fromRGB(55,38,0),
    [2] = Color3.fromRGB(0,38,72),
}

local mbGroup=Instance.new("Frame",gui)
mbGroup.Name="MobileButtons"
mbGroup.Size=UDim2.new(0,PANEL_WIDTH,0,PANEL_HEIGHT)
mbGroup.Position=UDim2.new(1,-PANEL_WIDTH-10,0.5,-PANEL_HEIGHT/2)
mbGroup.BackgroundColor3=C.MB_bg; mbGroup.BorderSizePixel=0
mbGroup.Active=true; mbGroup.ZIndex=100; mkCorner(mbGroup,14)
mkStroke(mbGroup, C.border, 1)
applySavedPosition(mbGroup,"mobilePanel"); watchFramePosition("mobilePanel",mbGroup)

-- Subtle gradient on mobile panel
local mbGrad=Instance.new("UIGradient",mbGroup)
mbGrad.Color=ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(18,15,32)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(8,7,14)),
})
mbGrad.Rotation=135

local mbHeader=Instance.new("Frame",mbGroup)
mbHeader.Size=UDim2.new(1,0,0,20); mbHeader.BackgroundTransparency=1; mbHeader.ZIndex=101

local mbTitle=Instance.new("TextLabel",mbHeader)
mbTitle.Size=UDim2.new(1,-8,1,0); mbTitle.Position=UDim2.new(0,8,0,0)
mbTitle.BackgroundTransparency=1; mbTitle.Text="PHANTOM"
mbTitle.TextColor3=C.accent; mbTitle.Font=Enum.Font.GothamBlack
mbTitle.TextSize=9; mbTitle.TextXAlignment=Enum.TextXAlignment.Left; mbTitle.ZIndex=102

local mbButtonsWrap=Instance.new("Frame",mbGroup)
mbButtonsWrap.Size=UDim2.new(1,-16,1,-22); mbButtonsWrap.Position=UDim2.new(0,8,0,20)
mbButtonsWrap.BackgroundTransparency=1; mbButtonsWrap.ZIndex=101

local mbGrid=Instance.new("UIGridLayout",mbButtonsWrap)
mbGrid.CellSize=UDim2.new(0,CELL_W,0,CELL_H)
mbGrid.CellPadding=UDim2.new(0,5,0,5)
mbGrid.SortOrder=Enum.SortOrder.LayoutOrder; mbGrid.FillDirectionMaxCells=2

local toggleFrame=Instance.new("Frame",gui)
toggleFrame.Name="PhantomDuelsMobileToggle"
toggleFrame.Size=UDim2.new(0,PANEL_WIDTH,0,32)
toggleFrame.Position=UDim2.new(mbGroup.Position.X.Scale,mbGroup.Position.X.Offset,mbGroup.Position.Y.Scale,mbGroup.Position.Y.Offset+PANEL_HEIGHT+6)
toggleFrame.BackgroundColor3=Color3.fromRGB(10,9,18); toggleFrame.BorderSizePixel=0
toggleFrame.Active=true; toggleFrame.ZIndex=100; mkCorner(toggleFrame,8)
mkStroke(toggleFrame, C.border, 1)
applySavedPosition(toggleFrame,"mobileToggle"); watchFramePosition("mobileToggle",toggleFrame)

local toggleButton=Instance.new("TextButton",toggleFrame)
toggleButton.Size=UDim2.new(1,-4,1,-4); toggleButton.Position=UDim2.new(0,2,0,2)
toggleButton.BackgroundColor3=Color3.fromRGB(10,9,18); toggleButton.BorderSizePixel=0
toggleButton.Text="HIDE BUTTONS"; toggleButton.TextColor3=C.textSub
toggleButton.Font=Enum.Font.GothamBold; toggleButton.TextSize=10; toggleButton.ZIndex=101
toggleButton.AutoButtonColor=false; mkCorner(toggleButton,6)

local function makeMobileBtn(label, col, row, isToggle, onAction, accentCol)
    local aCol = accentCol or C.accent
    local frame=Instance.new("Frame",mbButtonsWrap)
    frame.LayoutOrder=row*2+col+1; frame.Size=UDim2.new(0,1,0,1)
    frame.BackgroundColor3=MB_OFF; frame.BorderSizePixel=0
    frame.Active=true; frame.ZIndex=102; mkCorner(frame,10)
    mkStroke(frame, C.borderDim, 1)

    local btn=Instance.new("TextButton",frame)
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""
    btn.Font=Enum.Font.GothamBold; btn.TextSize=10; btn.TextWrapped=true
    btn.BorderSizePixel=0; btn.AutoButtonColor=false; btn.ZIndex=103

    local parts=string.split(label,"\n")
    local topText=parts[1] or label; local bottomText=parts[2] or ""

    local topLbl=Instance.new("TextLabel",btn)
    topLbl.Size=UDim2.new(1,0,0.5,0); topLbl.Position=UDim2.new(0,0,0.05,0)
    topLbl.BackgroundTransparency=1; topLbl.Text=topText
    topLbl.TextColor3=C.textSub; topLbl.Font=Enum.Font.GothamBlack; topLbl.TextSize=10
    topLbl.TextXAlignment=Enum.TextXAlignment.Center; topLbl.ZIndex=104

    local bottomLbl=Instance.new("TextLabel",btn)
    bottomLbl.Size=UDim2.new(1,0,0.42,0); bottomLbl.Position=UDim2.new(0,0,0.52,0)
    bottomLbl.BackgroundTransparency=1; bottomLbl.Text=bottomText
    bottomLbl.TextColor3=C.textSub; bottomLbl.Font=Enum.Font.GothamBlack; bottomLbl.TextSize=10
    bottomLbl.TextXAlignment=Enum.TextXAlignment.Center; bottomLbl.ZIndex=104

    local isOn=false
    btn.MouseButton1Click:Connect(function()
        if isToggle then
            isOn=not isOn
            TweenService:Create(frame,TweenInfo.new(0.15),{BackgroundColor3=isOn and MB_ON or MB_OFF}):Play()
            topLbl.TextColor3=isOn and aCol or C.textSub
            bottomLbl.TextColor3=isOn and aCol or C.textSub
            if onAction then onAction(isOn) end
        else
            TweenService:Create(frame,TweenInfo.new(0.08),{BackgroundColor3=Color3.fromRGB(40,30,80)}):Play()
            task.delay(0.22,function() TweenService:Create(frame,TweenInfo.new(0.15),{BackgroundColor3=MB_OFF}):Play() end)
            if onAction then onAction() end
        end
    end)

    local function setter(s)
        isOn=s
        TweenService:Create(frame,TweenInfo.new(0.15),{BackgroundColor3=s and MB_ON or MB_OFF}):Play()
        topLbl.TextColor3=s and aCol or C.textSub
        bottomLbl.TextColor3=s and aCol or C.textSub
    end
    return frame, setter, topLbl, bottomLbl
end

-- Mobile button grid
makeMobileBtn("DROP\nBR",0,0,false,function() if not State.dropEnabled then runDropBrainrot() end end, C.accentOrange)

local _,setALfn=makeMobileBtn("AUTO\nLEFT",1,0,true,function(on)
    State.autoLeftEnabled=on
    if toggleRefs.autoLeft then toggleRefs.autoLeft(on) end
    if on then
        if State.autoRightEnabled then State.autoRightEnabled=false; if setAR then setAR(false) end; if toggleRefs.autoRight then toggleRefs.autoRight(false) end; stopAutoRight() end
        if State.batAimbotToggled then State.batAimbotToggled=false; if setAB then setAB(false) end; if toggleRefs.aimbot then toggleRefs.aimbot(false) end; stopBatAimbot() end
        startAutoLeft()
    else stopAutoLeft() end
end, C.accentGreen)
setAL=setALfn

local _,setABfn=makeMobileBtn("BAT\nLOCK",0,1,true,function(on)
    State.batAimbotToggled=on
    if toggleRefs.aimbot then toggleRefs.aimbot(on) end
    if on then
        if State.autoLeftEnabled then State.autoLeftEnabled=false; if setAL then setAL(false) end; if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end; stopAutoLeft() end
        if State.autoRightEnabled then State.autoRightEnabled=false; if setAR then setAR(false) end; if toggleRefs.autoRight then toggleRefs.autoRight(false) end; stopAutoRight() end
        startBatAimbot()
    else stopBatAimbot() end
end, C.accentAlt)
setAB=setABfn

local _,setARfn=makeMobileBtn("AUTO\nRIGHT",1,1,true,function(on)
    State.autoRightEnabled=on
    if toggleRefs.autoRight then toggleRefs.autoRight(on) end
    if on then
        if State.autoLeftEnabled then State.autoLeftEnabled=false; if setAL then setAL(false) end; if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end; stopAutoLeft() end
        if State.batAimbotToggled then State.batAimbotToggled=false; if setAB then setAB(false) end; if toggleRefs.aimbot then toggleRefs.aimbot(false) end; stopBatAimbot() end
        startAutoRight()
    else stopAutoRight() end
end, C.accentGreen)
setAR=setARfn

makeMobileBtn("TP\nDOWN",0,2,false,function() doTpDown() end, C.accent)

local _,setCSfn=makeMobileBtn("CARRY\nSPD",1,2,true,function(on)
    State.speedToggled=on; if toggleRefs.carryMode then toggleRefs.carryMode(on) end
end, C.accentAlt)
setCS=setCSfn

makeMobileBtn("BAT\nCTR",0,3,true,function(on)
    State.batCounterEnabled=on; if on then startBatCounter() else stopBatCounter() end
end, C.accentOrange)

local lagFrame,_,lagTopLbl,lagBottomLbl=makeMobileBtn("LAGGER\nSPEED",1,3,false,function()
    State.laggerMode=(State.laggerMode+1)%3
    if State.laggerMode==0 then
        State.laggerEnabled=false; State.carrySpeed=State._laggerOriginalCarry or 30; State.speedToggled=State._prevSpeed or false
        if speedBoxRefs.carrySpeed then speedBoxRefs.carrySpeed.Text=tostring(State.carrySpeed) end
        TweenService:Create(lagFrame,TweenInfo.new(0.15),{BackgroundColor3=LAGGER_COLORS[0]}):Play()
        lagTopLbl.TextColor3=C.textSub; lagBottomLbl.TextColor3=C.textSub
    elseif State.laggerMode==1 then
        State._laggerOriginalCarry=State.carrySpeed; State._prevSpeed=State.speedToggled
        State.laggerEnabled=true; State.speedToggled=false
        TweenService:Create(lagFrame,TweenInfo.new(0.15),{BackgroundColor3=LAGGER_COLORS[1]}):Play()
        lagTopLbl.TextColor3=C.accentOrange; lagBottomLbl.TextColor3=C.accentOrange
    elseif State.laggerMode==2 then
        State.laggerEnabled=true; State.speedToggled=false
        TweenService:Create(lagFrame,TweenInfo.new(0.15),{BackgroundColor3=LAGGER_COLORS[2]}):Play()
        lagTopLbl.TextColor3=C.accentAlt; lagBottomLbl.TextColor3=C.accentAlt
    end
    if setLG then setLG(State.laggerMode>0) end
    if toggleRefs.laggerMode then toggleRefs.laggerMode(State.laggerMode>0) end
    if laggerModeBtn then
        local names2={"Lagger Mode","Lagger Speed","Lag Carry"}
        local cols2={C.textDim,C.accentOrange,C.accentAlt}
        laggerModeBtn.Text=names2[State.laggerMode+1]
        laggerModeBtn.TextColor3=cols2[State.laggerMode+1]
    end
end, C.accentOrange)
setLG=function(on) end

-- Mobile panel toggle
local panelVisible=true
local toggleDraggingEnabled=false
local tDragActive,pDragActive=false,false
local tDragStart,tStartPos,pDragStart,pStartPos,tStartPosLinked=nil,nil,nil,nil,nil

toggleButton.MouseButton1Click:Connect(function()
    panelVisible=not panelVisible; mbGroup.Visible=panelVisible
    toggleButton.Text=panelVisible and "HIDE BUTTONS" or "SHOW BUTTONS"
    toggleButton.TextColor3=panelVisible and C.textSub or C.accent
    toggleDraggingEnabled=not panelVisible
    if not toggleDraggingEnabled then tDragActive=false end
end)

toggleFrame.InputBegan:Connect(function(input)
    if State.uiLocked or not toggleDraggingEnabled then return end
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    tDragActive=true; tDragStart=Vector2.new(input.Position.X,input.Position.Y)
    tStartPos=Vector2.new(toggleFrame.Position.X.Offset,toggleFrame.Position.Y.Offset)
end)

mbGroup.InputBegan:Connect(function(input)
    if State.uiLocked then return end
    if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
    pDragActive=true; pDragStart=Vector2.new(input.Position.X,input.Position.Y)
    pStartPos=Vector2.new(mbGroup.Position.X.Offset,mbGroup.Position.Y.Offset)
    tStartPosLinked=Vector2.new(toggleFrame.Position.X.Offset,toggleFrame.Position.Y.Offset)
end)

UIS.InputChanged:Connect(function(input)
    if pDragActive then
        if State.uiLocked then return end
        if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
        local delta=Vector2.new(input.Position.X,input.Position.Y)-pDragStart
        mbGroup.Position=UDim2.new(mbGroup.Position.X.Scale,pStartPos.X+delta.X,mbGroup.Position.Y.Scale,pStartPos.Y+delta.Y)
        toggleFrame.Position=UDim2.new(toggleFrame.Position.X.Scale,tStartPosLinked.X+delta.X,toggleFrame.Position.Y.Scale,tStartPosLinked.Y+delta.Y)
    elseif tDragActive and toggleDraggingEnabled then
        if State.uiLocked then return end
        if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
        local delta=Vector2.new(input.Position.X,input.Position.Y)-tDragStart
        toggleFrame.Position=UDim2.new(toggleFrame.Position.X.Scale,tStartPos.X+delta.X,toggleFrame.Position.Y.Scale,tStartPos.Y+delta.Y)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        if pDragActive then saveFramePosition("mobilePanel",mbGroup); saveFramePosition("mobileToggle",toggleFrame)
        elseif tDragActive then saveFramePosition("mobileToggle",toggleFrame) end
        pDragActive=false; tDragActive=false
    end
end)

-- ============================================================
-- CHARACTER SETUP
-- ============================================================
local function setupChar(char)
    task.wait(0.1)
    h=char:WaitForChild("Humanoid",5); hrp=char:WaitForChild("HumanoidRootPart",5)
    if not h or not hrp then return end
    createSpeedLabel(char)
    if Conns.unwalk then Conns.unwalk:Disconnect(); Conns.unwalk=nil end
    _unwalkAnimations={}
    if State.unwalkEnabled then task.wait(0.3); startUnwalk() end
    stopAntiRagdoll()
    if State.antiRagdollEnabled then task.wait(0.5); startAntiRagdoll() end
    if State.medusaCounterEnabled then setupMedusaCounter(char) end
    if State.batAimbotToggled then stopBatAimbot(); task.wait(0.2); pcall(startBatAimbot) end
    if State.batCounterEnabled then task.wait(0.3); startBatCounter() end
    if State.infJumpEnabled then stopInfiniteJump(); task.wait(0.1); startInfiniteJump() end
    if State.dodgeEnabled then stopDodgeSystem(); task.wait(0.1); startDodgeSystem() end
    task.spawn(function()
        task.wait(0.6)
        for p2 in pairs(espBillboards) do espRemoveFor(p2) end
        espBillboards={}; espRemConns={}
        for _,p2 in ipairs(Players:GetPlayers()) do
            if p2~=LP and p2.Character then espAttach(p2,p2.Character) end
        end
    end)
end

LP.CharacterAdded:Connect(setupChar)
if LP.Character then task.spawn(function() setupChar(LP.Character) end) end

-- ============================================================
-- MAIN LOOPS
-- ============================================================
RunService.Stepped:Connect(function()
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character then
            for _,part in ipairs(p.Character:GetChildren()) do
                if part:IsA("BasePart") then part.CanCollide=false end
            end
        end
    end
end)

local MOVE_KEYS={
    [Enum.KeyCode.W]=true,[Enum.KeyCode.A]=true,[Enum.KeyCode.S]=true,[Enum.KeyCode.D]=true,
    [Enum.KeyCode.Up]=true,[Enum.KeyCode.Left]=true,[Enum.KeyCode.Down]=true,[Enum.KeyCode.Right]=true
}

RunService.RenderStepped:Connect(function()
    if not (h and hrp) then return end
    if not State.batAimbotToggled and not State.autoLeftEnabled and not State.autoRightEnabled then
        local md=h.MoveDirection
        local spd
        if State.laggerMode==1 then spd=State.laggerSpeed
        elseif State.laggerMode==2 then spd=State.lagCarrySpeed
        elseif State.speedToggled then spd=State.carrySpeed
        else spd=State.normalSpeed end
        if md.Magnitude>0 then
            State.lastMoveDir=md
            hrp.Velocity=Vector3.new(md.X*spd,hrp.Velocity.Y,md.Z*spd)
        elseif State.antiRagdollEnabled and State.lastMoveDir.Magnitude>0 then
            local anyHeld=false
            for key in pairs(MOVE_KEYS) do if UIS:IsKeyDown(key) then anyHeld=true; break end end
            if anyHeld then hrp.Velocity=Vector3.new(State.lastMoveDir.X*spd,hrp.Velocity.Y,State.lastMoveDir.Z*spd) end
        end
    end
    for _,ref in ipairs(statsRefs) do
        if ref and ref.label and ref.getter then ref.label.Text=tostring(ref.getter()) end
    end
end)

-- ============================================================
-- KEYBINDS
-- ============================================================
UIS.InputBegan:Connect(function(inp, gp)
    if gp then return end
    local t=inp.UserInputType
    local isKb=t==Enum.UserInputType.Keyboard
    local isGP=t==Enum.UserInputType.Gamepad1 or t==Enum.UserInputType.Gamepad2
    if not isKb and not isGP then return end
    local kc=inp.KeyCode; if kc==Enum.KeyCode.Unknown then return end

    if Keys.speed~=Enum.KeyCode.Unknown and kc==Keys.speed then
        State.speedToggled=not State.speedToggled
        if toggleRefs.carryMode then toggleRefs.carryMode(State.speedToggled) end
    elseif Keys.lagger~=Enum.KeyCode.Unknown and kc==Keys.lagger then
        State.laggerMode=(State.laggerMode+1)%3
        if State.laggerMode==0 then
            State.laggerEnabled=false; State.carrySpeed=State._laggerOriginalCarry or 30; State.speedToggled=State._prevSpeed or false
            if speedBoxRefs.carrySpeed then speedBoxRefs.carrySpeed.Text=tostring(State.carrySpeed) end
        elseif State.laggerMode==1 then
            State._laggerOriginalCarry=State.carrySpeed; State._prevSpeed=State.speedToggled
            State.laggerEnabled=true; State.speedToggled=false
        elseif State.laggerMode==2 then State.laggerEnabled=true; State.speedToggled=false end
        if laggerModeBtn then
            local names={"Lagger Mode","Lagger Speed","Lag Carry"}
            local cols={C.textDim,C.accentOrange,C.accentAlt}
            laggerModeBtn.Text=names[State.laggerMode+1]; laggerModeBtn.TextColor3=cols[State.laggerMode+1]
        end
        if lagFrame then TweenService:Create(lagFrame,TweenInfo.new(0.15),{BackgroundColor3=LAGGER_COLORS[State.laggerMode]}):Play() end
        if setLG then setLG(State.laggerMode>0) end
        if toggleRefs.laggerMode then toggleRefs.laggerMode(State.laggerMode>0) end
    elseif Keys.autoLeft~=Enum.KeyCode.Unknown and kc==Keys.autoLeft then
        State.autoLeftEnabled=not State.autoLeftEnabled
        if toggleRefs.autoLeft then toggleRefs.autoLeft(State.autoLeftEnabled) end
        if setAL then setAL(State.autoLeftEnabled) end
        if State.autoLeftEnabled and State.batAimbotToggled then
            State.batAimbotToggled=false; stopBatAimbot()
            if setAB then setAB(false) end; if toggleRefs.aimbot then toggleRefs.aimbot(false) end
        end
        if State.autoLeftEnabled then startAutoLeft() else stopAutoLeft() end
    elseif Keys.autoRight~=Enum.KeyCode.Unknown and kc==Keys.autoRight then
        State.autoRightEnabled=not State.autoRightEnabled
        if toggleRefs.autoRight then toggleRefs.autoRight(State.autoRightEnabled) end
        if setAR then setAR(State.autoRightEnabled) end
        if State.autoRightEnabled and State.batAimbotToggled then
            State.batAimbotToggled=false; stopBatAimbot()
            if setAB then setAB(false) end; if toggleRefs.aimbot then toggleRefs.aimbot(false) end
        end
        if State.autoRightEnabled then startAutoRight() else stopAutoRight() end
    elseif Keys.drop~=Enum.KeyCode.Unknown and kc==Keys.drop then
        if not State.dropEnabled then runDropBrainrot() end
    elseif Keys.tpDown~=Enum.KeyCode.Unknown and kc==Keys.tpDown then
        doTpDown()
    elseif Keys.aimbot~=Enum.KeyCode.Unknown and kc==Keys.aimbot then
        State.batAimbotToggled=not State.batAimbotToggled
        if toggleRefs.aimbot then toggleRefs.aimbot(State.batAimbotToggled) end
        if setAB then setAB(State.batAimbotToggled) end
        if State.batAimbotToggled then
            if State.autoLeftEnabled then State.autoLeftEnabled=false; stopAutoLeft(); if setAL then setAL(false) end; if toggleRefs.autoLeft then toggleRefs.autoLeft(false) end end
            if State.autoRightEnabled then State.autoRightEnabled=false; stopAutoRight(); if setAR then setAR(false) end; if toggleRefs.autoRight then toggleRefs.autoRight(false) end end
            pcall(startBatAimbot)
        else stopBatAimbot() end
    elseif Keys.autoSteal~=Enum.KeyCode.Unknown and kc==Keys.autoSteal then
        Steal.AutoStealEnabled=not Steal.AutoStealEnabled; State.autoStealEnabled=Steal.AutoStealEnabled
        if toggleRefs.autoSteal then toggleRefs.autoSteal(Steal.AutoStealEnabled) end
        if Steal.AutoStealEnabled then
            if not pcall(startAutoSteal) then
                Steal.AutoStealEnabled=false; State.autoStealEnabled=false
                if toggleRefs.autoSteal then toggleRefs.autoSteal(false) end
            end
        else stopAutoSteal() end
    end
end)

-- ============================================================
-- INIT
-- ============================================================
loadConfigsFile()
loadConfig()
State.aimbotSpeed=56.5

applySavedPosition(mainOuter,"mainOuter")
applySavedPosition(reopenBtn,"mainReopen")
applySavedPosition(mbGroup,"mobilePanel")
applySavedPosition(toggleFrame,"mobileToggle")
if progressGui then applySavedPosition(progressGui,"autoStealBar") end

rebuildConfigList()

do
    local lastConfigName=loadLastConfigName()
    if lastConfigName and lastConfigName~="" then
        for _,cfg in ipairs(Configs) do
            if cfg.name==lastConfigName then
                State.activeConfigName=cfg.name; applyConfig(cfg.data); break
            end
        end
    end
end

for keyRef,btn in pairs(keybindBtnRefs) do
    if Keys[keyRef] then btn.Text=getKeyName(Keys[keyRef]) end
end

if speedBoxRefs.normalSpeed then speedBoxRefs.normalSpeed.Text=tostring(State.normalSpeed) end
if speedBoxRefs.carrySpeed   then speedBoxRefs.carrySpeed.Text=tostring(State.carrySpeed)   end
if speedBoxRefs.laggerSpeed  then speedBoxRefs.laggerSpeed.Text=tostring(State.laggerSpeed) end
if lagCarrySpeedBox then lagCarrySpeedBox.Text=tostring(State.lagCarrySpeed) end
if setCS then setCS(State.speedToggled) end
if radValLbl then radValLbl.Text=tostring(Steal.StealRadius) end

task.spawn(function() task.wait(1); initOthersSpeedESP() end)

showPage("AUTO")

-- Open animation
mainOuter.Size=UDim2.new(0,0,0,0); mainOuter.Visible=true; reopenBtn.Visible=false
TweenService:Create(mainOuter,TweenInfo.new(0.4,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{
    Size=UDim2.new(0,WIN_W,0,WIN_H)
}):Play()

-- Autosave loop
task.spawn(function()
    while task.wait(10) do pcall(saveConfig) end
end)

print("[Phantom Duels V6] Loaded - Dark/Purple theme + Anti Aimbot Dodge system")
