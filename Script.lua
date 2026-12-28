-- ZEZ Blox Fruits Script (Fixed Toggle + Square Red ZEZ Icon + Slider Max 300 + THE SEA + FAST ATTACK + QUALITY)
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
    hideWaterVfx = false,
    attackDelay = 0.06,
    attackRange = 75,
    maxTargets = 12,
    activeTab = "THE SEA"
}

local lastAttack = 0
local targetIndex = 0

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
screenGui.DisplayOrder = 999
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
zezButton.Active = true
zezButton.ZIndex = 20
zezButton.Parent = screenGui
round(zezButton, 10)
stroke(zezButton, Color3.fromRGB(255, 32, 48), 2.2, 0.05)

local zezGrad = Instance.new("UIGradient")
zezGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 95, 95)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(235, 18, 36)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 0, 14))
})
zezGrad.Rotation = 90
zezGrad.Parent = zezButton

-- القائمة الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 285, 0, 320)
mainFrame.Position = UDim2.fromOffset(96, 120)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Active = true
mainFrame.ZIndex = 19
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

local function syncMainFramePosition()
    local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
    local iconAbs = zezButton.AbsolutePosition
    local frameW = 285
    local frameH = 320

    local targetX = iconAbs.X + zezButton.AbsoluteSize.X + 10
    if targetX + frameW > vp.X - 10 then
        targetX = math.max(10, iconAbs.X - frameW - 10)
    end

    local targetY = math.clamp(iconAbs.Y, 10, math.max(10, vp.Y - frameH - 10))
    mainFrame.Position = UDim2.fromOffset(targetX, targetY)
end

task.defer(syncMainFramePosition)

-- التبويبات الثلاثة
local seaTabBtn = Instance.new("TextButton")
seaTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
seaTabBtn.Position = UDim2.new(0, 10, 0, 10)
seaTabBtn.Font = Enum.Font.GothamBold
seaTabBtn.TextSize = 11
seaTabBtn.Text = "THE SEA"
seaTabBtn.BorderSizePixel = 0
seaTabBtn.ZIndex = 21
seaTabBtn.Parent = mainFrame
round(seaTabBtn, 7)

local attackTabBtn = Instance.new("TextButton")
attackTabBtn.Size = UDim2.new(0.333, -8, 0, 32)
attackTabBtn.Position = UDim2.new(0.333, 4, 0, 10)
attackTabBtn.Font = Enum.Font.GothamBold
attackTabBtn.TextSize = 11
attackTabBtn.Text = "FAST ATTACK"
attackTabBtn.BorderSizePixel = 0
attackTabBtn.ZIndex = 21
attackTabBtn.Parent = mainFrame
round(attackTabBtn, 7)

local qualityTabBtn = Instance.new("TextButton")
qualityTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
qualityTabBtn.Position = UDim2.new(0.666, 0, 0, 10)
qualityTabBtn.Font = Enum.Font.GothamBold
qualityTabBtn.TextSize = 11
qualityTabBtn.Text = "Quality"
qualityTabBtn.BorderSizePixel = 0
qualityTabBtn.ZIndex = 21
qualityTabBtn.Parent = mainFrame
round(qualityTabBtn, 7)

local seaPage = Instance.new("Frame")
seaPage.Size = UDim2.new(1, -24, 1, -54)
seaPage.Position = UDim2.new(0, 12, 0, 48)
seaPage.BackgroundTransparency = 1
seaPage.ZIndex = 20
seaPage.Parent = mainFrame

local attackPage = Instance.new("Frame")
attackPage.Size = UDim2.new(1, -24, 1, -54)
attackPage.Position = UDim2.new(0, 12, 0, 48)
attackPage.BackgroundTransparency = 1
attackPage.ZIndex = 20
attackPage.Parent = mainFrame

local qualityPage = Instance.new("Frame")
qualityPage.Size = UDim2.new(1, -24, 1, -54)
qualityPage.Position = UDim2.new(0, 12, 0, 48)
qualityPage.BackgroundTransparency = 1
qualityPage.ZIndex = 20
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
    b.ZIndex = 21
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
    lbl.ZIndex = 21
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
        b.ZIndex = 21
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
meterCard.ZIndex = 20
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
speedMeterLabel.ZIndex = 21
speedMeterLabel.Parent = meterCard

local sliderHitbox = Instance.new("TextButton")
sliderHitbox.Size = UDim2.new(1, -16, 0, 32)
sliderHitbox.Position = UDim2.new(0, 8, 0, 36)
sliderHitbox.BackgroundTransparency = 1
sliderHitbox.Text = ""
sliderHitbox.AutoButtonColor = false
sliderHitbox.ZIndex = 22
sliderHitbox.Parent = meterCard

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, 0, 0, 14)
meterBg.Position = UDim2.new(0, 0, 0.5, -7)
meterBg.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
meterBg.BorderSizePixel = 0
meterBg.ZIndex = 21
meterBg.Parent = sliderHitbox
round(meterBg, 7)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 1, 0)
meterFill.BackgroundColor3 = Color3.fromRGB(255, 36, 54)
meterFill.BorderSizePixel = 0
meterFill.ZIndex = 22
meterFill.Parent = meterBg
round(meterFill, 7)

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 20, 0, 24)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.BorderSizePixel = 0
sliderKnob.ZIndex = 23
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

-- Quality: مقلل لاج متوسط + إخفاء تأثيرات وخطوط الماء
local antiLagBtn = makeToggle(qualityPage, "Anti-Lag (Medium): OFF", 8, 44, 13, false)
local hideWaterBtn = makeToggle(qualityPage, "Hide Water VFX: OFF", 62, 44, 13, false)

local qualityInfo = Instance.new("TextLabel")
qualityInfo.Size = UDim2.new(1, 0, 0, 74)
qualityInfo.Position = UDim2.new(0, 0, 0, 118)
qualityInfo.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
qualityInfo.Text = "Medium anti-lag trims emitter rates safely. Hide Water VFX disables splash/foam/water textures and restores on toggle off."
qualityInfo.TextWrapped = true
qualityInfo.TextColor3 = Color3.fromRGB(185, 185, 185)
qualityInfo.Font = Enum.Font.Gotham
qualityInfo.TextSize = 11
qualityInfo.BorderSizePixel = 0
qualityInfo.ZIndex = 21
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

-- سحب الأيقونة وفتح/إغلاق القائمة بدون تعليق
local dragging = false
local dragStart = Vector2.zero
local startPos = zezButton.Position
local didDrag = false

local function toggleMenu()
    mainFrame.Visible = not mainFrame.Visible
    if mainFrame.Visible then
        syncMainFramePosition()
    end
end

zezButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        didDrag = false
        dragStart = Vector2.new(input.Position.X, input.Position.Y)
        startPos = zezButton.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local cur = Vector2.new(input.Position.X, input.Position.Y)
        local delta = cur - dragStart
        if delta.Magnitude > 12 then
            didDrag = true
        end
        if didDrag then
            zezButton.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
            syncMainFramePosition()
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging and not didDrag then
            toggleMenu()
        end
        dragging = false
    end
end)

-- Anti-Lag (Medium) آمن
local savedRates = {}
local savedEffects = {}
local savedLighting = {}
local antiLagConn = nil

local function trimMediumObject(obj)
    if not obj or not obj.Parent then return end
    if obj:IsA("ParticleEmitter") then
        if savedRates[obj] == nil then savedRates[obj] = obj.Rate end
        pcall(function()
            obj.Rate = math.max(2, math.floor(savedRates[obj] * 0.6))
        end)
    elseif obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        if savedEffects[obj] == nil then savedEffects[obj] = obj.Enabled end
        pcall(function() obj.Enabled = false end)
    end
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

        for _, obj in ipairs(Workspace:GetDescendants()) do
            trimMediumObject(obj)
        end

        if not antiLagConn then
            antiLagConn = Workspace.DescendantAdded:Connect(function(obj)
                if not state.antiLagMedium then return end
                task.defer(function() trimMediumObject(obj) end)
            end)
        end
    else
        if antiLagConn then
            antiLagConn:Disconnect()
            antiLagConn = nil
        end

        for obj, rate in pairs(savedRates) do
            if obj and obj.Parent then pcall(function() obj.Rate = rate end) end
        end
        table.clear(savedRates)

        for obj, enabled in pairs(savedEffects) do
            if obj and obj.Parent then pcall(function() obj.Enabled = enabled end) end
        end
        table.clear(savedEffects)

        pcall(function()
            if savedLighting.GlobalShadows ~= nil then Lighting.GlobalShadows = savedLighting.GlobalShadows end
            if savedLighting.EnvironmentSpecularScale ~= nil then Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale end
            if savedLighting.EnvironmentDiffuseScale ~= nil then Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale end
        end)
        table.clear(savedLighting)
    end
end

-- إخفاء/استرجاع تأثيرات وخطوط الماء بأمان
local savedWaterVfx = {}
local savedWaterLines = {}
local savedTerrainWater = nil
local waterVfxConn = nil

local function isWaterName(name)
    local n = string.lower(name)
    return string.find(n, "water", 1, true)
        or string.find(n, "splash", 1, true)
        or string.find(n, "foam", 1, true)
        or string.find(n, "ripple", 1, true)
        or string.find(n, "wave", 1, true)
        or string.find(n, "bubble", 1, true)
        or string.find(n, "spray", 1, true)
        or string.find(n, "sea", 1, true)
        or string.find(n, "ocean", 1, true)
        or string.find(n, "caustic", 1, true)
end

local function hideWaterObject(obj)
    if not obj or not obj.Parent or obj.Name == "KingWaterPlatform" then return end

    if (obj:IsA("Texture") or obj:IsA("Decal")) and savedWaterLines[obj] == nil then
        local parentWater = obj.Parent and isWaterName(obj.Parent.Name)
        local largeSeaPart = obj.Parent and obj.Parent:IsA("BasePart")
            and math.abs(obj.Parent.Position.Y) < 12
            and obj.Parent.Size.X > 80 and obj.Parent.Size.Z > 80
        if isWaterName(obj.Name) or parentWater or largeSeaPart then
            savedWaterLines[obj] = obj.Transparency
            pcall(function() obj.Transparency = 1 end)
        end
        return
    end

    if savedWaterVfx[obj] ~= nil then return end
    if obj:IsA("ParticleEmitter") or obj:IsA("Beam") or obj:IsA("Trail") then
        local parentWater = obj.Parent and isWaterName(obj.Parent.Name)
        if isWaterName(obj.Name) or parentWater then
            savedWaterVfx[obj] = { kind = "enabled", enabled = obj.Enabled }
            pcall(function() obj.Enabled = false end)
        end
    elseif obj:IsA("BasePart") and isWaterName(obj.Name) and obj.Name ~= "Water" then
        savedWaterVfx[obj] = { kind = "transparency", transparency = obj.Transparency }
        pcall(function() obj.Transparency = 1 end)
    end
end

local function applyHideWaterVfx(enable)
    local terrain = Workspace:FindFirstChildOfClass("Terrain")

    if enable then
        if terrain and savedTerrainWater == nil then
            pcall(function()
                savedTerrainWater = {
                    waveSize = terrain.WaterWaveSize,
                    waveSpeed = terrain.WaterWaveSpeed,
                    transparency = terrain.WaterTransparency
                }
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterTransparency = 1
            end)
        end

        local roots = {
            Workspace:FindFirstChild("Map"),
            Workspace:FindFirstChild("Sea"),
            Workspace:FindFirstChild("Water"),
            Workspace:FindFirstChild("Boats"),
            terrain
        }
        for _, root in ipairs(roots) do
            if root then
                for _, obj in ipairs(root:GetDescendants()) do
                    hideWaterObject(obj)
                end
            end
        end

        if not waterVfxConn then
            waterVfxConn = Workspace.DescendantAdded:Connect(function(obj)
                if not state.hideWaterVfx then return end
                task.defer(hideWaterObject, obj)
            end)
        end
    else
        if waterVfxConn then
            waterVfxConn:Disconnect()
            waterVfxConn = nil
        end

        for obj, tr in pairs(savedWaterLines) do
            if obj and obj.Parent then
                pcall(function() obj.Transparency = tr end)
            end
        end
        table.clear(savedWaterLines)

        for obj, data in pairs(savedWaterVfx) do
            if obj and obj.Parent then
                if data.kind == "enabled" then
                    pcall(function() obj.Enabled = data.enabled end)
                elseif data.kind == "transparency" then
                    pcall(function() obj.Transparency = data.transparency end)
                end
            end
        end
        table.clear(savedWaterVfx)

        if terrain and savedTerrainWater then
            pcall(function()
                terrain.WaterWaveSize = savedTerrainWater.waveSize
                terrain.WaterWaveSpeed = savedTerrainWater.waveSpeed
                terrain.WaterTransparency = savedTerrainWater.transparency
            end)
            savedTerrainWater = nil
        end
    end
end

antiLagBtn.MouseButton1Click:Connect(function()
    state.antiLagMedium = not state.antiLagMedium
    styleToggle(antiLagBtn, state.antiLagMedium, "Anti-Lag (Medium): ON", "Anti-Lag (Medium): OFF")
    pcall(applyMediumAntiLag, state.antiLagMedium)
end)

hideWaterBtn.MouseButton1Click:Connect(function()
    state.hideWaterVfx = not state.hideWaterVfx
    styleToggle(hideWaterBtn, state.hideWaterVfx, "Hide Water VFX: ON", "Hide Water VFX: OFF")
    pcall(applyHideWaterVfx, state.hideWaterVfx)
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
    if not state.walkOnWater or not root then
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
    if not state.boatSpeedEnabled then return end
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

RunService.Heartbeat:Connect(function()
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
end)
