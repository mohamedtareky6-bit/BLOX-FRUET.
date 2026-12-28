-- ZEZ Blox Fruits Script (Fixed Empty Menu + Tiny ZEZ Icon + Working YAS/NO Unload)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

local vim = nil
pcall(function()
    vim = game:GetService("VirtualInputManager")
end)

local MAX_BOAT_SPEED = 600
local ICON_SIZE = 44
local scriptUnloaded = false
local connections = {}

local function trackConn(conn)
    table.insert(connections, conn)
    return conn
end

local state = {
    fastAttack = false,
    autoProximity = true,
    multiTarget = true,
    autoFace = false,
    walkOnWater = false,
    boatSpeedEnabled = false,
    boatSpeed = 120,
    AntiLagUsed = false,
    attackDelay = 0.06,
    attackRange = 75,
    maxTargets = 12,
    activeTab = "THE SEA",
    silentAim = true,
    camAimbot = false,
    pvpTeamCheck = false,
    pvpMaxDist = 250,
    pvpSmoothness = 0.25,
    pvpTargetPart = "Head"
}

local lastAttack = 0
local targetIndex = 0
local currentPvpTarget = nil

pcall(function()
    for _, name in ipairs({ "ZezFastAttackGui", "KingFastAttackGui" }) do
        local g = playerGui:FindFirstChild(name)
        if g then g:Destroy() end
    end
    local plat = Workspace:FindFirstChild("KingWaterPlatform")
    if plat then plat:Destroy() end
end)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ZezFastAttackGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.Parent = playerGui

local function round(inst, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = inst
end

local function stroke(inst, col, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = th
    s.Transparency = tr or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
end

-- أيقونة مربعة ZEZ حمراء صغيرة جدًا
local zezButton = Instance.new("TextButton")
zezButton.Name = "ZezIcon"
zezButton.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
zezButton.Position = UDim2.fromOffset(16, 140)
zezButton.BackgroundColor3 = Color3.fromRGB(28, 6, 10)
zezButton.Text = "ZEZ"
zezButton.Font = Enum.Font.FredokaOne
zezButton.TextSize = 14
zezButton.TextColor3 = Color3.fromRGB(255, 32, 48)
zezButton.TextStrokeColor3 = Color3.fromRGB(70, 0, 8)
zezButton.TextStrokeTransparency = 0
zezButton.BorderSizePixel = 0
zezButton.ZIndex = 10
zezButton.Parent = screenGui
round(zezButton, 7)
stroke(zezButton, Color3.fromRGB(255, 32, 48), 1.6, 0.05)

local zezGrad = Instance.new("UIGradient")
zezGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 95)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(235, 18, 36)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 0, 14))
}
zezGrad.Rotation = 90
zezGrad.Parent = zezButton

-- القائمة الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(320, 344)
mainFrame.Position = UDim2.fromOffset(76, 140)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.ZIndex = 9
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

local function positionMainNearIcon()
    local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
    local iconPos = zezButton.AbsolutePosition
    local iconSize = zezButton.AbsoluteSize
    local frameSize = mainFrame.AbsoluteSize
    if frameSize.X == 0 then frameSize = Vector2.new(320, 344) end

    local targetX = iconPos.X + iconSize.X + 12
    if targetX + frameSize.X > vp.X - 10 then
        targetX = math.max(10, iconPos.X - frameSize.X - 12)
    end

    local targetY = math.clamp(iconPos.Y, 10, math.max(10, vp.Y - frameSize.Y - 10))
    mainFrame.Position = UDim2.fromOffset(targetX, targetY)
end

task.defer(positionMainNearIcon)

-- علامة X في أعلى يمين القائمة
local unloadBtn = Instance.new("TextButton")
unloadBtn.Name = "UnloadScriptBtn"
unloadBtn.Size = UDim2.fromOffset(26, 26)
unloadBtn.Position = UDim2.new(1, -34, 0, 8)
unloadBtn.BackgroundColor3 = Color3.fromRGB(68, 14, 20)
unloadBtn.TextColor3 = Color3.fromRGB(255, 110, 120)
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.TextSize = 14
unloadBtn.Text = "✕"
unloadBtn.BorderSizePixel = 0
unloadBtn.ZIndex = 15
unloadBtn.Parent = mainFrame
round(unloadBtn, 7)
stroke(unloadBtn, Color3.fromRGB(165, 36, 52), 1)

-- رسالة تأكيد إغلاق السكربت (YAS OR NO)
local confirmBackdrop = Instance.new("Frame")
confirmBackdrop.Name = "ConfirmUnloadFrame"
confirmBackdrop.Size = UDim2.fromScale(1, 1)
confirmBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
confirmBackdrop.BackgroundTransparency = 0.45
confirmBackdrop.BorderSizePixel = 0
confirmBackdrop.Active = true
confirmBackdrop.Visible = false
confirmBackdrop.ZIndex = 40
confirmBackdrop.Parent = mainFrame
round(confirmBackdrop, 10)

local confirmBox = Instance.new("Frame")
confirmBox.Size = UDim2.fromOffset(230, 126)
confirmBox.AnchorPoint = Vector2.new(0.5, 0.5)
confirmBox.Position = UDim2.fromScale(0.5, 0.5)
confirmBox.BackgroundColor3 = Color3.fromRGB(20, 12, 14)
confirmBox.BorderSizePixel = 0
confirmBox.Active = true
confirmBox.ZIndex = 41
confirmBox.Parent = confirmBackdrop
round(confirmBox, 10)
stroke(confirmBox, Color3.fromRGB(185, 38, 56), 1.4)

local confirmTitle = Instance.new("TextLabel")
confirmTitle.Size = UDim2.new(1, -16, 0, 44)
confirmTitle.Position = UDim2.new(0, 8, 0, 12)
confirmTitle.BackgroundTransparency = 1
confirmTitle.Text = "Remove script & disable all?"
confirmTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
confirmTitle.Font = Enum.Font.GothamBold
confirmTitle.TextSize = 13
confirmTitle.TextWrapped = true
confirmTitle.ZIndex = 42
confirmTitle.Parent = confirmBox

local yasBtn = Instance.new("TextButton")
yasBtn.Name = "YasBtn"
yasBtn.Size = UDim2.new(0.42, 0, 0, 36)
yasBtn.Position = UDim2.new(0.06, 0, 1, -50)
yasBtn.BackgroundColor3 = Color3.fromRGB(140, 22, 34)
yasBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
yasBtn.Font = Enum.Font.GothamBold
yasBtn.TextSize = 13
yasBtn.Text = "YAS"
yasBtn.BorderSizePixel = 0
yasBtn.ZIndex = 42
yasBtn.Parent = confirmBox
round(yasBtn, 8)

local noBtn = Instance.new("TextButton")
noBtn.Name = "NoBtn"
noBtn.Size = UDim2.new(0.42, 0, 0, 36)
noBtn.Position = UDim2.new(0.52, 0, 1, -50)
noBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
noBtn.TextColor3 = Color3.fromRGB(215, 215, 215)
noBtn.Font = Enum.Font.GothamBold
noBtn.TextSize = 13
noBtn.Text = "NO"
noBtn.BorderSizePixel = 0
noBtn.ZIndex = 42
noBtn.Parent = confirmBox
round(noBtn, 8)

-- 4 تبويبات
local function makeTab(text, xScale, xOff, wScale, wOff)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(wScale, wOff, 0, 30)
    b.Position = UDim2.new(xScale, xOff, 0, 40)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Text = text
    b.BorderSizePixel = 0
    b.ZIndex = 11
    b.Parent = mainFrame
    round(b, 7)
    return b
end

local seaTabBtn     = makeTab("THE SEA",     0.00, 8,  0.25, -8)
local attackTabBtn  = makeTab("FAST ATTACK", 0.25, 2,  0.25, -6)
local pvpTabBtn     = makeTab("PVP",         0.50, -2, 0.25, -6)
local qualityTabBtn = makeTab("Quality",     0.75, -6, 0.25, -2)

local function makePage()
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -24, 1, -82)
    f.Position = UDim2.new(0, 12, 0, 76)
    f.BackgroundTransparency = 1
    f.ZIndex = 10
    f.Parent = mainFrame
    return f
end

local seaPage     = makePage()
local attackPage  = makePage()
local pvpPage     = makePage()
local qualityPage = makePage()

local function styleToggle(btn, active, onTxt, offTxt)
    btn.Text = active and onTxt or offTxt
    btn.TextColor3 = active and Color3.fromRGB(90, 255, 140) or Color3.fromRGB(255, 90, 90)
    btn.BackgroundColor3 = active and Color3.fromRGB(20, 42, 28) or Color3.fromRGB(28, 28, 28)
end

local function makeToggle(parent, text, y, h, size, active)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, h)
    b.Position = UDim2.new(0, 0, 0, y)
    b.Font = Enum.Font.GothamBold
    b.TextSize = size
    b.Text = text
    b.BorderSizePixel = 0
    b.ZIndex = 11
    b.Parent = parent
    round(b, 8)
    styleToggle(b, active, text, text)
    return b
end

local function makeStepper(parent, labelText, y, onMinus, onPlus)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.58, 0, 0, 30)
    lbl.Position = UDim2.new(0, 0, 0, y)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 11
    lbl.Parent = parent

    local function smallBtn(txt, xOff)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 36, 0, 28)
        b.Position = UDim2.new(1, xOff, 0, y + 1)
        b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.Text = txt
        b.BorderSizePixel = 0
        b.ZIndex = 11
        b.Parent = parent
        round(b, 6)
        return b
    end

    local minus = smallBtn("-", -86)
    local plus = smallBtn("+", -44)
    minus.MouseButton1Click:Connect(onMinus)
    plus.MouseButton1Click:Connect(onPlus)
    return lbl
end

-- THE SEA
local meterCard = Instance.new("Frame")
meterCard.Size = UDim2.new(1, 0, 0, 78)
meterCard.Position = UDim2.new(0, 0, 0, 4)
meterCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
meterCard.BorderSizePixel = 0
meterCard.ZIndex = 11
meterCard.Parent = seaPage
round(meterCard, 8)
stroke(meterCard, Color3.fromRGB(55, 55, 55), 1)

local speedMeterLabel = Instance.new("TextLabel")
speedMeterLabel.Size = UDim2.new(1, -16, 0, 24)
speedMeterLabel.Position = UDim2.new(0, 8, 0, 6)
speedMeterLabel.BackgroundTransparency = 1
speedMeterLabel.Text = string.format("Boat Speed: %d / %d", state.boatSpeed, MAX_BOAT_SPEED)
speedMeterLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
speedMeterLabel.Font = Enum.Font.GothamBold
speedMeterLabel.TextSize = 12
speedMeterLabel.TextXAlignment = Enum.TextXAlignment.Left
speedMeterLabel.ZIndex = 12
speedMeterLabel.Parent = meterCard

local sliderHitbox = Instance.new("TextButton")
sliderHitbox.Size = UDim2.new(1, -16, 0, 32)
sliderHitbox.Position = UDim2.new(0, 8, 0, 36)
sliderHitbox.BackgroundTransparency = 1
sliderHitbox.Text = ""
sliderHitbox.AutoButtonColor = false
sliderHitbox.ZIndex = 13
sliderHitbox.Parent = meterCard

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, 0, 0, 14)
meterBg.Position = UDim2.new(0, 0, 0.5, -7)
meterBg.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
meterBg.BorderSizePixel = 0
meterBg.ZIndex = 12
meterBg.Parent = sliderHitbox
round(meterBg, 7)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 1, 0)
meterFill.BackgroundColor3 = Color3.fromRGB(255, 36, 54)
meterFill.BorderSizePixel = 0
meterFill.ZIndex = 12
meterFill.Parent = meterBg
round(meterFill, 7)

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 20, 0, 24)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.BorderSizePixel = 0
sliderKnob.ZIndex = 12
sliderKnob.Parent = meterBg
round(sliderKnob, 6)

local function setBoatSpeedFromRatio(ratio)
    local r = math.clamp(ratio, 0, 1)
    state.boatSpeed = math.floor(r * MAX_BOAT_SPEED + 0.5)
    local fr = state.boatSpeed / MAX_BOAT_SPEED
    meterFill.Size = UDim2.new(fr, 0, 1, 0)
    sliderKnob.Position = UDim2.new(fr, 0, 0.5, 0)
    speedMeterLabel.Text = string.format("Boat Speed: %d / %d", state.boatSpeed, MAX_BOAT_SPEED)
end

local slidingSpeed = false
local function updateSliderFromX(posX)
    local absPos = meterBg.AbsolutePosition.X
    local absSize = meterBg.AbsoluteSize.X
    if absSize <= 0 then return end
    setBoatSpeedFromRatio((posX - absPos) / absSize)
end

sliderHitbox.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        slidingSpeed = true
        updateSliderFromX(input.Position.X)
    end
end)

trackConn(UserInputService.InputChanged:Connect(function(input)
    if scriptUnloaded then return end
    if slidingSpeed and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSliderFromX(input.Position.X)
    end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        slidingSpeed = false
    end
end))

local waterBtn = makeToggle(seaPage, "Walk on Water: OFF", 98, 44, 13, false)
local boatBtn  = makeToggle(seaPage, "Boat Speed: OFF", 154, 44, 13, false)

-- FAST ATTACK
local fastAttackBtn = makeToggle(attackPage, "Fast Attack: OFF", 0, 40, 14, false)
local multiBtn      = makeToggle(attackPage, "Multi-Target All: ON", 48, 34, 12, true)
local proxBtn       = makeToggle(attackPage, "Auto on Proximity: ON", 88, 34, 12, true)
local faceBtn       = makeToggle(attackPage, "Auto-Face NPC: OFF", 128, 34, 12, false)

local speedLabel
speedLabel = makeStepper(attackPage, "Delay: 0.06s", 174,
    function()
        state.attackDelay = math.max(0.02, tonumber(string.format("%.2f", state.attackDelay - 0.02)))
        speedLabel.Text = string.format("Delay: %.2fs", state.attackDelay)
    end,
    function()
        state.attackDelay = math.min(0.50, tonumber(string.format("%.2f", state.attackDelay + 0.02)))
        speedLabel.Text = string.format("Delay: %.2fs", state.attackDelay)
    end
)

local rangeLabel
rangeLabel = makeStepper(attackPage, "Range: 75", 218,
    function()
        state.attackRange = math.max(10, state.attackRange - 10)
        rangeLabel.Text = string.format("Range: %d", state.attackRange)
    end,
    function()
        state.attackRange = math.min(300, state.attackRange + 10)
        rangeLabel.Text = string.format("Range: %d", state.attackRange)
    end
)

-- PVP
local silentBtn = makeToggle(pvpPage, "Silent (360): ON", 0, 38, 13, state.silentAim)
local camAimBtn = makeToggle(pvpPage, "Cam Lock: OFF", 44, 34, 12, state.camAimbot)
local pvpTeamBtn = makeToggle(pvpPage, "Team Check: OFF", 84, 34, 12, state.pvpTeamCheck)
local pvpPartBtn = makeToggle(pvpPage, "Target: Head", 124, 34, 12, false)
pvpPartBtn.TextColor3 = Color3.fromRGB(160, 220, 255)
pvpPartBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)

local pvpDistLbl
pvpDistLbl = makeStepper(pvpPage, "Max Dist: 250", 168,
    function()
        state.pvpMaxDist = math.max(50, state.pvpMaxDist - 50)
        pvpDistLbl.Text = "Max Dist: " .. state.pvpMaxDist
    end,
    function()
        state.pvpMaxDist = math.min(1000, state.pvpMaxDist + 50)
        pvpDistLbl.Text = "Max Dist: " .. state.pvpMaxDist
    end
)

local pvpSmoothLbl
pvpSmoothLbl = makeStepper(pvpPage, "Smooth: 0.25", 206,
    function()
        state.pvpSmoothness = math.max(0.05, tonumber(string.format("%.2f", state.pvpSmoothness - 0.05)))
        pvpSmoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness)
    end,
    function()
        state.pvpSmoothness = math.min(1.00, tonumber(string.format("%.2f", state.pvpSmoothness + 0.05)))
        pvpSmoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness)
    end
)

-- Quality
local antiLagBtn = makeToggle(qualityPage, "Anti-Lag: OFF", 8, 44, 13, false)

local qualityInfo = Instance.new("TextLabel")
qualityInfo.Size = UDim2.new(1, 0, 0, 66)
qualityInfo.Position = UDim2.new(0, 0, 0, 62)
qualityInfo.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
qualityInfo.Text = "Disables shadows/fog, switches parts to SmoothPlastic, hides decals & particles."
qualityInfo.TextWrapped = true
qualityInfo.TextColor3 = Color3.fromRGB(185, 185, 185)
qualityInfo.Font = Enum.Font.Gotham
qualityInfo.TextSize = 11
qualityInfo.BorderSizePixel = 0
qualityInfo.ZIndex = 11
qualityInfo.Parent = qualityPage
round(qualityInfo, 8)

local function applyAntiLag()
    if state.AntiLagUsed then return end
    state.AntiLagUsed = true

    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9

    for _, v in ipairs(Workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Material = Enum.Material.SmoothPlastic
            v.Reflectance = 0
        elseif v:IsA("Decal") or v:IsA("Texture") then
            v.Transparency = 1
        elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
            v.Enabled = false
        end
    end
end

antiLagBtn.MouseButton1Click:Connect(function()
    applyAntiLag()
    styleToggle(antiLagBtn, true, "Anti-Lag: ON", "Anti-Lag: ON")
end)

local function refreshTabs()
    local tab = state.activeTab
    seaPage.Visible     = (tab == "THE SEA")
    attackPage.Visible  = (tab == "FAST ATTACK")
    pvpPage.Visible     = (tab == "PVP")
    qualityPage.Visible = (tab == "Quality")

    local function styleTab(btn, active)
        btn.BackgroundColor3 = active and Color3.fromRGB(68, 16, 24) or Color3.fromRGB(20, 20, 20)
        btn.TextColor3 = active and Color3.fromRGB(255, 90, 105) or Color3.fromRGB(150, 150, 150)
    end

    styleTab(seaTabBtn,     tab == "THE SEA")
    styleTab(attackTabBtn,  tab == "FAST ATTACK")
    styleTab(pvpTabBtn,     tab == "PVP")
    styleTab(qualityTabBtn, tab == "Quality")
end
refreshTabs()

seaTabBtn.MouseButton1Click:Connect(function()     state.activeTab = "THE SEA";     refreshTabs() end)
attackTabBtn.MouseButton1Click:Connect(function()  state.activeTab = "FAST ATTACK"; refreshTabs() end)
pvpTabBtn.MouseButton1Click:Connect(function()     state.activeTab = "PVP";         refreshTabs() end)
qualityTabBtn.MouseButton1Click:Connect(function() state.activeTab = "Quality";     refreshTabs() end)

-- سحب الأيقونة وتبديل القائمة
local dragging, dragInput, dragStart, startPos, moved
zezButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStart = input.Position
        startPos = zezButton.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
zezButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
trackConn(UserInputService.InputChanged:Connect(function(input)
    if scriptUnloaded then return end
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        if d.Magnitude > 10 then moved = true end
        local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
        local nx = math.clamp(startPos.X.Offset + d.X, 8, math.max(8, vp.X - ICON_SIZE - 8))
        local ny = math.clamp(startPos.Y.Offset + d.Y, 8, math.max(8, vp.Y - ICON_SIZE - 8))
        zezButton.Position = UDim2.fromOffset(nx, ny)
        positionMainNearIcon()
    end
end))
zezButton.MouseButton1Click:Connect(function()
    if not moved then
        mainFrame.Visible = not mainFrame.Visible
        if mainFrame.Visible then
            confirmBackdrop.Visible = false
            positionMainNearIcon()
        end
    end
end)

waterBtn.MouseButton1Click:Connect(function()
    state.walkOnWater = not state.walkOnWater
    styleToggle(waterBtn, state.walkOnWater, "Walk on Water: ON", "Walk on Water: OFF")
end)
boatBtn.MouseButton1Click:Connect(function()
    state.boatSpeedEnabled = not state.boatSpeedEnabled
    styleToggle(boatBtn, state.boatSpeedEnabled, "Boat Speed: ON", "Boat Speed: OFF")
end)
fastAttackBtn.MouseButton1Click:Connect(function()
    state.fastAttack = not state.fastAttack
    styleToggle(fastAttackBtn, state.fastAttack, "Fast Attack: ON", "Fast Attack: OFF")
end)
multiBtn.MouseButton1Click:Connect(function()
    state.multiTarget = not state.multiTarget
    styleToggle(multiBtn, state.multiTarget, "Multi-Target All: ON", "Multi-Target All: OFF")
end)
proxBtn.MouseButton1Click:Connect(function()
    state.autoProximity = not state.autoProximity
    styleToggle(proxBtn, state.autoProximity, "Auto on Proximity: ON", "Auto on Proximity: OFF")
end)
faceBtn.MouseButton1Click:Connect(function()
    state.autoFace = not state.autoFace
    styleToggle(faceBtn, state.autoFace, "Auto-Face NPC: ON", "Auto-Face NPC: OFF")
end)

silentBtn.MouseButton1Click:Connect(function()
    state.silentAim = not state.silentAim
    styleToggle(silentBtn, state.silentAim, "Silent (360): ON", "Silent (360): OFF")
end)
camAimBtn.MouseButton1Click:Connect(function()
    state.camAimbot = not state.camAimbot
    styleToggle(camAimBtn, state.camAimbot, "Cam Lock: ON", "Cam Lock: OFF")
end)
pvpTeamBtn.MouseButton1Click:Connect(function()
    state.pvpTeamCheck = not state.pvpTeamCheck
    styleToggle(pvpTeamBtn, state.pvpTeamCheck, "Team Check: ON", "Team Check: OFF")
end)
pvpPartBtn.MouseButton1Click:Connect(function()
    state.pvpTargetPart = (state.pvpTargetPart == "Head") and "HumanoidRootPart" or "Head"
    pvpPartBtn.Text = "Target: " .. (state.pvpTargetPart == "Head" and "Head" or "Body")
end)

-- منصة الماء
local waterPlatform = Instance.new("Part")
waterPlatform.Name = "KingWaterPlatform"
waterPlatform.Size = Vector3.new(28, 1, 28)
waterPlatform.Anchored = true
waterPlatform.CanCollide = false
waterPlatform.Transparency = 1
waterPlatform.Parent = Workspace

local function updateWater(root)
    if scriptUnloaded or not state.walkOnWater or not root then
        waterPlatform.CanCollide = false
        return
    end
    local waterY = 0
    local waterPart = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Water")
    if waterPart and waterPart:IsA("BasePart") then
        waterY = waterPart.Position.Y + (waterPart.Size.Y * 0.5)
    end
    if root.Position.Y <= waterY + 6 then
        waterPlatform.CanCollide = true
        waterPlatform.Position = Vector3.new(root.Position.X, waterY - 0.5, root.Position.Z)
    else
        waterPlatform.CanCollide = false
    end
end

-- القارب والسرعة
local function findBoat(character)
    local hum = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local seat = hum and hum.SeatPart
    if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
        return seat, seat:FindFirstAncestorOfClass("Model")
    end
    if not root then return nil, nil end
    local boatsFolder = Workspace:FindFirstChild("Boats")
    if boatsFolder then
        for _, m in ipairs(boatsFolder:GetChildren()) do
            local s = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
            local p = m.PrimaryPart or s
            if s and p and (p.Position - root.Position).Magnitude <= 30 then
                return s, m
            end
        end
    end
    return nil, nil
end

local function updateBoat(character)
    if scriptUnloaded or not state.boatSpeedEnabled then return end
    local seat, boat = findBoat(character)
    if not seat then return end

    local cap = math.clamp(state.boatSpeed, 0, MAX_BOAT_SPEED)
    if seat:IsA("VehicleSeat") then
        seat.MaxSpeed = cap
        local thr = (seat.ThrottleFloat ~= 0 and seat.ThrottleFloat) or seat.Throttle
        if math.abs(thr) > 0.05 then
            local look = seat.CFrame.LookVector
            local dir = Vector3.new(look.X, 0, look.Z)
            if dir.Magnitude > 0.001 then
                dir = dir.Unit * thr
                seat.AssemblyLinearVelocity = Vector3.new(dir.X * cap, seat.AssemblyLinearVelocity.Y, dir.Z * cap)
            end
        end
    end
    if boat then
        for _, d in ipairs(boat:GetDescendants()) do
            if d:IsA("BodyVelocity") then
                d.MaxForce = Vector3.new(1e5, 0, 1e5)
            end
        end
    end
end

-- الهجوم
local function getTargets(origin)
    local out = {}
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return out end
    for _, m in ipairs(enemies:GetChildren()) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local hrp = m:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            local d = (hrp.Position - origin).Magnitude
            if d <= state.attackRange then
                table.insert(out, {model = m, part = hrp, dist = d})
            end
        end
    end
    table.sort(out, function(a, b) return a.dist < b.dist end)
    if #out > state.maxTargets then
        local t = {}
        for i = 1, state.maxTargets do t[i] = out[i] end
        return t
    end
    return out
end

local function clickTool(tool)
    if not UserInputService.TouchEnabled then
        if type(mouse1click) == "function" then pcall(mouse1click) end
        if vim then
            pcall(function()
                local vp = (camera and camera.ViewportSize) or Vector2.new(800, 600)
                vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 1)
                vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 1)
            end)
        end
    end
    if tool then pcall(function() tool:Activate() end) end
end

local function doAttack(targets, tool)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root or #targets == 0 then return end

    targetIndex = (targetIndex % #targets) + 1
    local focus = state.multiTarget and targets[targetIndex] or targets[1]

    if state.autoFace and focus and focus.part then
        local look = Vector3.new(focus.part.Position.X, root.Position.Y, focus.part.Position.Z)
        root.CFrame = CFrame.lookAt(root.Position, look)
    end

    local net = ReplicatedStorage:FindFirstChild("Modules")
    net = net and net:FindFirstChild("Net")
    if net then
        local regAtk = net:FindFirstChild("RE/RegisterAttack")
        local regHit = net:FindFirstChild("RE/RegisterHit")
        if regAtk then pcall(function() regAtk:FireServer(0) end) end
        if regHit then
            local parts = {}
            for _, e in ipairs(targets) do table.insert(parts, {e.model, e.part}) end
            if state.multiTarget then
                for _, e in ipairs(targets) do
                    pcall(function() regHit:FireServer(e.part, parts) end)
                end
            else
                pcall(function() regHit:FireServer(focus.part, {{focus.model, focus.part}}) end)
            end
        end
    end

    clickTool(tool)
end

-- أقرب لاعب حي لـ PVP Aimbot (360 درجة)
local function getClosestPvpTarget()
    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end

    local closestPart = nil
    local shortestDist = state.pvpMaxDist

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            if state.pvpTeamCheck and plr.Team == player.Team then
                continue
            end
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")
            local part = plr.Character:FindFirstChild(state.pvpTargetPart)
                or plr.Character:FindFirstChild("HumanoidRootPart")
            if hum and hum.Health > 0 and part then
                local dist = (myRoot.Position - part.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    closestPart = part
                end
            end
        end
    end

    return closestPart
end

trackConn(RunService.RenderStepped:Connect(function(dt)
    if scriptUnloaded then return end
    camera = Workspace.CurrentCamera
    currentPvpTarget = getClosestPvpTarget()

    if state.camAimbot and camera and currentPvpTarget and currentPvpTarget.Parent then
        local targetCF = CFrame.new(camera.CFrame.Position, currentPvpTarget.Position)
        local alpha = math.clamp(state.pvpSmoothness * (dt * 60), 0, 1)
        camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
    end
end))

do
    local function isNoise(self)
        local n = self.Name
        return string.find(n, "Analytics", 1, true)
            or string.find(n, "HumanoidActivity", 1, true)
            or string.find(n, "Ping", 1, true)
            or string.find(n, "Telemetry", 1, true)
            or n == "Location"
    end

    if hookmetamethod and getnamecallmethod then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()

            if not scriptUnloaded and state.silentAim and currentPvpTarget and currentPvpTarget.Parent then
                local targetPos = currentPvpTarget.Position

                if (method == "FireServer" or method == "InvokeServer") and not isNoise(self) then
                    local args = { ... }
                    local cam = Workspace.CurrentCamera
                    local modified = false

                    for i = 1, #args do
                        local v = args[i]
                        local t = typeof(v)
                        if t == "CFrame" then
                            args[i] = CFrame.new(v.Position, targetPos)
                            modified = true
                        elseif t == "Vector3" then
                            if cam and v.Magnitude > 0.5 and v.Magnitude < 1.5 then
                                args[i] = (targetPos - cam.CFrame.Position).Unit
                                modified = true
                            elseif v.Magnitude > 5 then
                                args[i] = targetPos
                                modified = true
                            end
                        end
                    end

                    if modified then
                        return oldNamecall(self, table.unpack(args))
                    end
                end
            end

            return oldNamecall(self, ...)
        end)
    end
end

trackConn(RunService.Heartbeat:Connect(function()
    if scriptUnloaded then return end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not root or not hum or hum.Health <= 0 then return end

    pcall(updateWater, root)
    pcall(updateBoat, char)

    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    local targets = getTargets(root.Position)
    if not ((state.fastAttack or state.autoProximity) and #targets > 0) then return end

    local now = os.clock()
    if now - lastAttack >= state.attackDelay then
        lastAttack = now
        pcall(doAttack, targets, tool)
    end
end))

local function unloadScript()
    if scriptUnloaded then return end
    scriptUnloaded = true

    state.fastAttack = false
    state.autoProximity = false
    state.multiTarget = false
    state.autoFace = false
    state.walkOnWater = false
    state.boatSpeedEnabled = false
    state.silentAim = false
    state.camAimbot = false
    slidingSpeed = false
    dragging = false
    currentPvpTarget = nil

    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(connections)

    pcall(function()
        if waterPlatform then waterPlatform:Destroy() end
    end)
    pcall(function()
        if screenGui then screenGui:Destroy() end
    end)
end

unloadBtn.MouseButton1Click:Connect(function()
    confirmBackdrop.Visible = true
end)

yasBtn.MouseButton1Click:Connect(unloadScript)

noBtn.MouseButton1Click:Connect(function()
    confirmBackdrop.Visible = false
end)
