-- ZEZ Blox Fruits Script (Lightweight + Fixed Drag & Menu Toggle)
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

local MAX_BOAT_SPEED = 300

local state = {
    fastAttack = false,
    autoProximity = true,
    multiTarget = true,
    autoFace = false,
    walkOnWater = false,
    boatSpeedEnabled = false,
    boatSpeed = 120,
    antiLagMedium = false,
    attackDelay = 0.08,
    attackRange = 75,
    maxTargets = 10,
    activeTab = "THE SEA"
}

local lastAttack = 0
local lastScan = 0
local targetIndex = 0
local cachedTargets = {}
local cachedBoatSeat = nil
local lastBoatCheck = 0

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
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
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

-- أيقونة مربعة ZEZ حمراء
local zezButton = Instance.new("TextButton")
zezButton.Name = "ZezIcon"
zezButton.Size = UDim2.new(0, 66, 0, 66)
zezButton.Position = UDim2.new(0, 20, 0.5, -165)
zezButton.BackgroundColor3 = Color3.fromRGB(28, 6, 10)
zezButton.Text = "ZEZ"
zezButton.Font = Enum.Font.FredokaOne
zezButton.TextSize = 23
zezButton.TextColor3 = Color3.fromRGB(255, 32, 48)
zezButton.TextStrokeColor3 = Color3.fromRGB(70, 0, 8)
zezButton.TextStrokeTransparency = 0
zezButton.BorderSizePixel = 0
zezButton.AutoButtonColor = false
zezButton.ZIndex = 20
zezButton.Parent = screenGui
round(zezButton, 10)
stroke(zezButton, Color3.fromRGB(255, 32, 48), 2.2, 0.05)

local zezGrad = Instance.new("UIGradient")
zezGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 95)),
    ColorSequenceKeypoint.new(0.5, ColorSequenceKeypoint.new(235, 18, 36) and Color3.fromRGB(235, 18, 36)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 0, 14))
})
zezGrad.Rotation = 90
zezGrad.Parent = zezButton

-- القائمة الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 285, 0, 315)
mainFrame.Position = UDim2.new(0, 96, 0.5, -165)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.ZIndex = 15
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

-- التبويبات الثلاثة
local seaTabBtn = Instance.new("TextButton")
seaTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
seaTabBtn.Position = UDim2.new(0, 10, 0, 10)
seaTabBtn.Font = Enum.Font.GothamBold
seaTabBtn.TextSize = 11
seaTabBtn.Text = "THE SEA"
seaTabBtn.BorderSizePixel = 0
seaTabBtn.ZIndex = 16
seaTabBtn.Parent = mainFrame
round(seaTabBtn, 7)

local attackTabBtn = Instance.new("TextButton")
attackTabBtn.Size = UDim2.new(0.333, -8, 0, 32)
attackTabBtn.Position = UDim2.new(0.333, 4, 0, 10)
attackTabBtn.Font = Enum.Font.GothamBold
attackTabBtn.TextSize = 11
attackTabBtn.Text = "FAST ATTACK"
attackTabBtn.BorderSizePixel = 0
attackTabBtn.ZIndex = 16
attackTabBtn.Parent = mainFrame
round(attackTabBtn, 7)

local qualityTabBtn = Instance.new("TextButton")
qualityTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
qualityTabBtn.Position = UDim2.new(0.666, 0, 0, 10)
qualityTabBtn.Font = Enum.Font.GothamBold
qualityTabBtn.TextSize = 11
qualityTabBtn.Text = "Quality"
qualityTabBtn.BorderSizePixel = 0
qualityTabBtn.ZIndex = 16
qualityTabBtn.Parent = mainFrame
round(qualityTabBtn, 7)

local seaPage = Instance.new("Frame")
seaPage.Size = UDim2.new(1, -24, 1, -54)
seaPage.Position = UDim2.new(0, 12, 0, 48)
seaPage.BackgroundTransparency = 1
seaPage.ZIndex = 16
seaPage.Parent = mainFrame

local attackPage = Instance.new("Frame")
attackPage.Size = UDim2.new(1, -24, 1, -54)
attackPage.Position = UDim2.new(0, 12, 0, 48)
attackPage.BackgroundTransparency = 1
attackPage.ZIndex = 16
attackPage.Parent = mainFrame

local qualityPage = Instance.new("Frame")
qualityPage.Size = UDim2.new(1, -24, 1, -54)
qualityPage.Position = UDim2.new(0, 12, 0, 48)
qualityPage.BackgroundTransparency = 1
qualityPage.ZIndex = 16
qualityPage.Parent = mainFrame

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
    b.ZIndex = 17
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
    lbl.ZIndex = 17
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
        b.ZIndex = 17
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

-- THE SEA: سلايدر سرعة المركب (0 - 300)
local meterCard = Instance.new("Frame")
meterCard.Size = UDim2.new(1, 0, 0, 78)
meterCard.Position = UDim2.new(0, 0, 0, 4)
meterCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
meterCard.BorderSizePixel = 0
meterCard.ZIndex = 16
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
speedMeterLabel.ZIndex = 17
speedMeterLabel.Parent = meterCard

local sliderHitbox = Instance.new("TextButton")
sliderHitbox.Size = UDim2.new(1, -16, 0, 32)
sliderHitbox.Position = UDim2.new(0, 8, 0, 36)
sliderHitbox.BackgroundTransparency = 1
sliderHitbox.Text = ""
sliderHitbox.AutoButtonColor = false
sliderHitbox.ZIndex = 18
sliderHitbox.Parent = meterCard

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, 0, 0, 14)
meterBg.Position = UDim2.new(0, 0, 0.5, -7)
meterBg.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
meterBg.BorderSizePixel = 0
meterBg.ZIndex = 17
meterBg.Parent = sliderHitbox
round(meterBg, 7)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 1, 0)
meterFill.BackgroundColor3 = Color3.fromRGB(255, 36, 54)
meterFill.BorderSizePixel = 0
meterFill.ZIndex = 18
meterFill.Parent = meterBg
round(meterFill, 7)

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 20, 0, 24)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.BorderSizePixel = 0
sliderKnob.ZIndex = 19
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

UserInputService.InputChanged:Connect(function(input)
    if slidingSpeed and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSliderFromX(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        slidingSpeed = false
    end
end)

local waterBtn = makeToggle(seaPage, "Walk on Water: OFF", 98, 44, 13, false)
local boatBtn  = makeToggle(seaPage, "Boat Speed: OFF", 154, 44, 13, false)

-- FAST ATTACK
local fastAttackBtn = makeToggle(attackPage, "Fast Attack: OFF", 0, 40, 14, false)
local multiBtn      = makeToggle(attackPage, "Multi-Target All: ON", 48, 34, 12, true)
local proxBtn       = makeToggle(attackPage, "Auto on Proximity: ON", 88, 34, 12, true)
local faceBtn       = makeToggle(attackPage, "Auto-Face NPC: OFF", 128, 34, 12, false)

local speedLabel
speedLabel = makeStepper(attackPage, "Delay: 0.08s", 174,
    function()
        state.attackDelay = math.max(0.04, tonumber(string.format("%.2f", state.attackDelay - 0.02)))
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

-- Quality: مقلل لاج متوسط خفيف فقط
local antiLagBtn = makeToggle(qualityPage, "Anti-Lag (Medium): OFF", 8, 46, 13, false)

local qualityInfo = Instance.new("TextLabel")
qualityInfo.Size = UDim2.new(1, 0, 0, 70)
qualityInfo.Position = UDim2.new(0, 0, 0, 68)
qualityInfo.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
qualityInfo.Text = "Lightweight medium reduction: shadows & new emitters only, no heavy full-map scans."
qualityInfo.TextWrapped = true
qualityInfo.TextColor3 = Color3.fromRGB(185, 185, 185)
qualityInfo.Font = Enum.Font.Gotham
qualityInfo.TextSize = 11
qualityInfo.BorderSizePixel = 0
qualityInfo.ZIndex = 17
qualityInfo.Parent = qualityPage
round(qualityInfo, 8)

local function refreshTabs()
    local tab = state.activeTab
    seaPage.Visible = (tab == "THE SEA")
    attackPage.Visible = (tab == "FAST ATTACK")
    qualityPage.Visible = (tab == "Quality")

    local function styleTab(btn, active)
        btn.BackgroundColor3 = active and Color3.fromRGB(68, 16, 24) or Color3.fromRGB(20, 20, 20)
        btn.TextColor3 = active and Color3.fromRGB(255, 90, 105) or Color3.fromRGB(150, 150, 150)
    end

    styleTab(seaTabBtn, tab == "THE SEA")
    styleTab(attackTabBtn, tab == "FAST ATTACK")
    styleTab(qualityTabBtn, tab == "Quality")
end
refreshTabs()

seaTabBtn.MouseButton1Click:Connect(function() state.activeTab = "THE SEA"; refreshTabs() end)
attackTabBtn.MouseButton1Click:Connect(function() state.activeTab = "FAST ATTACK"; refreshTabs() end)
qualityTabBtn.MouseButton1Click:Connect(function() state.activeTab = "Quality"; refreshTabs() end)

-- سحب الأيقونة وفتح/إغلاق القائمة (مضمون على الموبايل والماوس)
local dragging = false
local dragStartPos = Vector2.zero
local iconStartPos = zezButton.Position
local moved = false
local lastToggleClock = 0

local function syncMenuPos()
    local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
    local absPos = zezButton.AbsolutePosition
    local x = absPos.X + zezButton.AbsoluteSize.X + 10
    if x + 285 > vp.X - 8 then
        x = math.max(8, absPos.X - 295)
    end
    local y = math.clamp(absPos.Y, 8, math.max(8, vp.Y - 323))
    mainFrame.Position = UDim2.fromOffset(x, y)
end

local function toggleMainMenu()
    local now = os.clock()
    if now - lastToggleClock < 0.15 then return end
    lastToggleClock = now
    mainFrame.Visible = not mainFrame.Visible
    if mainFrame.Visible then
        syncMenuPos()
    end
end

zezButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dragStartPos = Vector2.new(input.Position.X, input.Position.Y)
        iconStartPos = zezButton.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local delta = cur - dragStartPos
        if delta.Magnitude > 8 then
            moved = true
        end
        if moved then
            zezButton.Position = UDim2.new(
                iconStartPos.X.Scale,
                iconStartPos.X.Offset + delta.X,
                iconStartPos.Y.Scale,
                iconStartPos.Y.Offset + delta.Y
            )
            if mainFrame.Visible then
                syncMenuPos()
            end
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
        if not moved then
            toggleMainMenu()
        end
    end
end)

zezButton.MouseButton1Click:Connect(function()
    if not moved then
        toggleMainMenu()
    end
end)

-- Anti-Lag (Medium) خفيف بدون مسح شامل للخريطة
local savedLighting = {}
local antiLagConn = nil
local queuedEmitters = {}
local flushingEmitters = false

local function flushEmitters()
    if flushingEmitters then return end
    flushingEmitters = true
    task.spawn(function()
        local count = 0
        while #queuedEmitters > 0 and state.antiLagMedium do
            local emitter = table.remove(queuedEmitters)
            if emitter and emitter.Parent then
                pcall(function()
                    emitter.Rate = math.max(3, math.floor(emitter.Rate * 0.65))
                end)
            end
            count += 1
            if count % 60 == 0 then
                task.wait()
            end
        end
        table.clear(queuedEmitters)
        flushingEmitters = false
    end)
end

local function applyMediumAntiLag(enable)
    if enable then
        if next(savedLighting) == nil then
            pcall(function()
                savedLighting.GlobalShadows = Lighting.GlobalShadows
                savedLighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
                savedLighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
            end)
        end

        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.EnvironmentSpecularScale = 0.25
            Lighting.EnvironmentDiffuseScale = 0.5
        end)

        if not antiLagConn then
            antiLagConn = Workspace.DescendantAdded:Connect(function(obj)
                if not state.antiLagMedium then return end
                if obj:IsA("ParticleEmitter") then
                    table.insert(queuedEmitters, obj)
                    flushEmitters()
                elseif obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
                    pcall(function() obj.Enabled = false end)
                end
            end)
        end
    else
        if antiLagConn then
            antiLagConn:Disconnect()
            antiLagConn = nil
        end
        table.clear(queuedEmitters)

        pcall(function()
            if savedLighting.GlobalShadows ~= nil then Lighting.GlobalShadows = savedLighting.GlobalShadows end
            if savedLighting.EnvironmentSpecularScale ~= nil then Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale end
            if savedLighting.EnvironmentDiffuseScale ~= nil then Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale end
        end)
        table.clear(savedLighting)
    end
end

antiLagBtn.MouseButton1Click:Connect(function()
    state.antiLagMedium = not state.antiLagMedium
    styleToggle(antiLagBtn, state.antiLagMedium, "Anti-Lag (Medium): ON", "Anti-Lag (Medium): OFF")
    pcall(applyMediumAntiLag, state.antiLagMedium)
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

-- منصة الماء
local waterPlatform = Instance.new("Part")
waterPlatform.Name = "KingWaterPlatform"
waterPlatform.Size = Vector3.new(28, 1, 28)
waterPlatform.Anchored = true
waterPlatform.CanCollide = false
waterPlatform.Transparency = 1
waterPlatform.Parent = Workspace

local function updateWater(root)
    if not state.walkOnWater then
        if waterPlatform.CanCollide then waterPlatform.CanCollide = false end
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
    elseif waterPlatform.CanCollide then
        waterPlatform.CanCollide = false
    end
end

-- القارب والسرعة (مع كاش للمقعد)
local function findBoat(character, now)
    local hum = character:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
        cachedBoatSeat = seat
        return seat
    end
    if cachedBoatSeat and cachedBoatSeat.Parent and (now - lastBoatCheck < 0.6) then
        return cachedBoatSeat
    end
    lastBoatCheck = now
    cachedBoatSeat = nil

    local root = character:FindFirstChild("HumanoidRootPart")
    local boatsFolder = root and Workspace:FindFirstChild("Boats")
    if boatsFolder then
        for _, m in ipairs(boatsFolder:GetChildren()) do
            local s = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
            local p = m.PrimaryPart or s
            if s and p and (p.Position - root.Position).Magnitude <= 30 then
                cachedBoatSeat = s
                return s
            end
        end
    end
    return nil
end

local function updateBoat(character, now)
    if not state.boatSpeedEnabled then return end
    local seat = findBoat(character, now)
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
end

-- الهجوم (فحص دوري مخفف)
local function scanTargets(origin)
    table.clear(cachedTargets)
    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end

    local maxR2 = state.attackRange * state.attackRange
    for _, m in ipairs(enemies:GetChildren()) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local hrp = m:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.Health > 0 then
            local d = hrp.Position - origin
            local d2 = d.X * d.X + d.Y * d.Y + d.Z * d.Z
            if d2 <= maxR2 then
                table.insert(cachedTargets, {model = m, part = hrp, dist2 = d2})
            end
        end
    end

    table.sort(cachedTargets, function(a, b) return a.dist2 < b.dist2 end)
    if #cachedTargets > state.maxTargets then
        for i = #cachedTargets, state.maxTargets + 1, -1 do
            cachedTargets[i] = nil
        end
    end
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

RunService.Heartbeat:Connect(function()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not root or not hum or hum.Health <= 0 then return end

    local now = os.clock()
    if state.walkOnWater then pcall(updateWater, root) elseif waterPlatform.CanCollide then waterPlatform.CanCollide = false end
    if state.boatSpeedEnabled then pcall(updateBoat, char, now) end

    if not (state.fastAttack or state.autoProximity) then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    if now - lastScan >= 0.12 then
        lastScan = now
        pcall(scanTargets, root.Position)
    end

    if #cachedTargets > 0 and (now - lastAttack >= state.attackDelay) then
        lastAttack = now
        pcall(doAttack, cachedTargets, tool)
    end
end)
