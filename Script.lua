-- ZEZ Blox Fruits Script (Custom ZEZ Image Icon + Slider Max 600 + THE SEA + FAST ATTACK + PVP + QUALITY)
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
-- ضع هنا Asset ID الخاص بالصورة بعد رفعها على Roblox (مثال: "rbxassetid://1234567890")
local ZEZ_ICON_ASSET_ID = "rbxassetid://0"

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
    -- إعدادات PVP Aimbot + ESP
    playerESP = false,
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

-- أيقونة مربعة ZEZ بصورة مرفوعة
local zezButton = Instance.new("ImageButton")
zezButton.Name = "ZezIcon"
zezButton.Size = UDim2.new(0, 68, 0, 68)
zezButton.Position = UDim2.new(0, 20, 0.5, -190)
zezButton.BackgroundColor3 = Color3.fromRGB(22, 6, 9)
zezButton.Image = ZEZ_ICON_ASSET_ID
zezButton.ScaleType = Enum.ScaleType.Crop
zezButton.BorderSizePixel = 0
zezButton.Parent = screenGui
round(zezButton, 10)
stroke(zezButton, Color3.fromRGB(218, 178, 86), 2.2, 0.05)

-- القائمة الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 380)
mainFrame.Position = UDim2.new(0, 100, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

-- 4 تبويبات: THE SEA / FAST ATTACK / PVP / Quality
local function makeTab(text, xScale, xOff, wScale, wOff)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(wScale, wOff, 0, 32)
    b.Position = UDim2.new(xScale, xOff, 0, 10)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Text = text
    b.BorderSizePixel = 0
    b.Parent = mainFrame
    round(b, 7)
    return b
end

local seaTabBtn     = makeTab("THE SEA",     0.00, 8,  0.25, -8)
local attackTabBtn  = makeTab("FAST ATTACK", 0.25, 2,  0.25, -6)
local pvpTabBtn     = makeTab("PVP",         0.50, -2, 0.25, -6)
local qualityTabBtn = makeTab("Quality",     0.75, -6, 0.25, -2)

local seaPage = Instance.new("Frame")
seaPage.Size = UDim2.new(1, -24, 1, -54)
seaPage.Position = UDim2.new(0, 12, 0, 48)
seaPage.BackgroundTransparency = 1
seaPage.Parent = mainFrame

local attackPage = Instance.new("Frame")
attackPage.Size = UDim2.new(1, -24, 1, -54)
attackPage.Position = UDim2.new(0, 12, 0, 48)
attackPage.BackgroundTransparency = 1
attackPage.Parent = mainFrame

local pvpPage = Instance.new("Frame")
pvpPage.Size = UDim2.new(1, -24, 1, -54)
pvpPage.Position = UDim2.new(0, 12, 0, 48)
pvpPage.BackgroundTransparency = 1
pvpPage.Parent = mainFrame

local qualityPage = Instance.new("Frame")
qualityPage.Size = UDim2.new(1, -24, 1, -54)
qualityPage.Position = UDim2.new(0, 12, 0, 48)
qualityPage.BackgroundTransparency = 1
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

-- THE SEA: شريط تحكم مباشر بالسرعة (0 - 600)
local meterCard = Instance.new("Frame")
meterCard.Size = UDim2.new(1, 0, 0, 78)
meterCard.Position = UDim2.new(0, 0, 0, 4)
meterCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
meterCard.BorderSizePixel = 0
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
speedMeterLabel.Parent = meterCard

local sliderHitbox = Instance.new("TextButton")
sliderHitbox.Size = UDim2.new(1, -16, 0, 32)
sliderHitbox.Position = UDim2.new(0, 8, 0, 36)
sliderHitbox.BackgroundTransparency = 1
sliderHitbox.Text = ""
sliderHitbox.AutoButtonColor = false
sliderHitbox.Parent = meterCard

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, 0, 0, 14)
meterBg.Position = UDim2.new(0, 0, 0.5, -7)
meterBg.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
meterBg.BorderSizePixel = 0
meterBg.Parent = sliderHitbox
round(meterBg, 7)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 1, 0)
meterFill.BackgroundColor3 = Color3.fromRGB(255, 36, 54)
meterFill.BorderSizePixel = 0
meterFill.Parent = meterBg
round(meterFill, 7)

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 20, 0, 24)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderKnob.BorderSizePixel = 0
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

-- PVP: ESP Players + Aimbot + Silent (360)
local espBtn       = makeToggle(pvpPage, "ESP Players: OFF", 0, 36, 13, state.playerESP)
local silentBtn    = makeToggle(pvpPage, "Silent (360): ON", 42, 36, 13, state.silentAim)
local camAimBtn    = makeToggle(pvpPage, "Cam Lock: OFF", 84, 34, 12, state.camAimbot)
local pvpTeamBtn   = makeToggle(pvpPage, "Team Check: OFF", 124, 34, 12, state.pvpTeamCheck)
local pvpPartBtn   = makeToggle(pvpPage, "Target: Head", 164, 34, 12, false)
pvpPartBtn.TextColor3 = Color3.fromRGB(160, 220, 255)
pvpPartBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)

local pvpDistLbl
pvpDistLbl = makeStepper(pvpPage, "Max Dist: 250", 208,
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
pvpSmoothLbl = makeStepper(pvpPage, "Smooth: 0.25", 246,
    function()
        state.pvpSmoothness = math.max(0.05, tonumber(string.format("%.2f", state.pvpSmoothness - 0.05)))
        pvpSmoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness)
    end,
    function()
        state.pvpSmoothness = math.min(1.00, tonumber(string.format("%.2f", state.pvpSmoothness + 0.05)))
        pvpSmoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness)
    end
)

-- Quality: Anti-Lag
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

-- سحب الأيقونة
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
UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local d = input.Position - dragStart
        if d.Magnitude > 6 then moved = true end
        zezButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        mainFrame.Position = UDim2.new(zezButton.Position.X.Scale, zezButton.Position.X.Offset + 80, zezButton.Position.Y.Scale, zezButton.Position.Y.Offset)
    end
end)
zezButton.MouseButton1Click:Connect(function()
    if not moved then mainFrame.Visible = not mainFrame.Visible end
end)

-- ===== ESP اللاعبين =====
local function getBodyAimPart(character)
    if not character then return nil end
    return character:FindFirstChild("UpperTorso")
        or character:FindFirstChild("Torso")
        or character:FindFirstChild("HumanoidRootPart")
        or character:FindFirstChild("Head")
end

local function getDistance(targetPos)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not root or not targetPos then return 0 end
    return math.floor((root.Position - targetPos).Magnitude)
end

local function getTeamColor(plr)
    local teamName = plr.Team and string.lower(plr.Team.Name) or ""
    if string.find(teamName, "marine", 1, true) then
        return Color3.fromRGB(0, 229, 255)
    end
    return Color3.fromRGB(255, 42, 85)
end

local function clearPlayerESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        local body = plr.Character and getBodyAimPart(plr.Character)
        local existing = body and body:FindFirstChild("ZezPlayerESP")
        if existing then existing:Destroy() end
    end
end

local function updatePlayerESP()
    if not state.playerESP then
        clearPlayerESP()
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local body = getBodyAimPart(plr.Character)
            local hum = plr.Character:FindFirstChildOfClass("Humanoid")

            if body and hum and hum.Health > 0 then
                local bill = body:FindFirstChild("ZezPlayerESP")
                if not bill then
                    bill = Instance.new("BillboardGui")
                    bill.Name = "ZezPlayerESP"
                    bill.Adornee = body
                    bill.Size = UDim2.new(0, 220, 0, 40)
                    bill.StudsOffset = Vector3.new(0, 2.7, 0)
                    bill.AlwaysOnTop = true
                    bill.Parent = body

                    local lbl = Instance.new("TextLabel")
                    lbl.Name = "Label"
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.TextStrokeTransparency = 0.2
                    lbl.TextSize = 13
                    lbl.Font = Enum.Font.GothamBold
                    lbl.Parent = bill
                end

                local lbl = bill:FindFirstChild("Label")
                if lbl then
                    lbl.TextColor3 = getTeamColor(plr)
                    local dist = getDistance(body.Position)
                    lbl.Text = string.format(">[ %s | %dm ]", plr.Name, dist)
                end
            elseif body and body:FindFirstChild("ZezPlayerESP") then
                body.ZezPlayerESP:Destroy()
            end
        end
    end
end

task.spawn(function()
    while task.wait(1.5) do
        if state.playerESP then updatePlayerESP() end
    end
end)

Players.PlayerRemoving:Connect(function(plr)
    local body = plr.Character and getBodyAimPart(plr.Character)
    if body and body:FindFirstChild("ZezPlayerESP") then
        body.ZezPlayerESP:Destroy()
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

espBtn.MouseButton1Click:Connect(function()
    state.playerESP = not state.playerESP
    styleToggle(espBtn, state.playerESP, "ESP Players: ON", "ESP Players: OFF")
    updatePlayerESP()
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

RunService.RenderStepped:Connect(function(dt)
    camera = Workspace.CurrentCamera
    currentPvpTarget = getClosestPvpTarget()

    if state.camAimbot and camera and currentPvpTarget and currentPvpTarget.Parent then
        local targetCF = CFrame.new(camera.CFrame.Position, currentPvpTarget.Position)
        local alpha = math.clamp(state.pvpSmoothness * (dt * 60), 0, 1)
        camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
    end
end)

-- توجيه الرمي للهدف في PVP حتى لو وراك (يعتمد على دعم hookmetamethod في المُنفِّذ)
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

            if state.silentAim and currentPvpTarget and currentPvpTarget.Parent then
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
