-- Blox Fruits KING UI (THE SEA + Live Boat Speed Meter Max 200 + FAST ATTACK)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

local vim = nil
pcall(function()
    vim = game:GetService("VirtualInputManager")
end)

-- إعدادات الحالة
local fastAttackEnabled = false
local autoProximityEnabled = true
local multiTargetEnabled = true
local autoFaceEnabled = false
local walkOnWaterEnabled = false
local boatSpeedEnabled = false
local boatSpeed = 120 -- الحد الأقصى 200
local attackDelay = 0.06
local attackRange = 75
local maxTargetsPerTick = 12
local lastAttack = 0
local targetIndex = 0
local activeTab = "THE SEA"

-- حذف واجهة سابقة إن وجدت
local existingGui = playerGui:FindFirstChild("KingFastAttackGui")
if existingGui then
    existingGui:Destroy()
end

local oldPlatform = Workspace:FindFirstChild("KingWaterPlatform")
if oldPlatform then
    oldPlatform:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KingFastAttackGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local function addCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
end

local function addStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Parent = parent
end

-- زر KING
local kingButton = Instance.new("TextButton")
kingButton.Name = "KingToggle"
kingButton.Size = UDim2.new(0, 95, 0, 38)
kingButton.Position = UDim2.new(0, 20, 0.5, -180)
kingButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
kingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
kingButton.Font = Enum.Font.GothamBold
kingButton.TextSize = 16
kingButton.Text = "KING"
kingButton.BorderSizePixel = 0
kingButton.Parent = screenGui
addCorner(kingButton, 8)
addStroke(kingButton, Color3.fromRGB(70, 70, 70), 1.2)

-- القائمة السوداء الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 265, 0, 360)
mainFrame.Position = UDim2.new(0, 125, 0.5, -180)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 10)
addStroke(mainFrame, Color3.fromRGB(55, 55, 55), 1.2)

-- شريط التبويبات (THE SEA / FAST ATTACK)
local seaTabBtn = Instance.new("TextButton")
seaTabBtn.Size = UDim2.new(0.5, -16, 0, 32)
seaTabBtn.Position = UDim2.new(0, 12, 0, 10)
seaTabBtn.Font = Enum.Font.GothamBold
seaTabBtn.TextSize = 12
seaTabBtn.Text = "THE SEA"
seaTabBtn.BorderSizePixel = 0
seaTabBtn.Parent = mainFrame
addCorner(seaTabBtn, 7)

local attackTabBtn = Instance.new("TextButton")
attackTabBtn.Size = UDim2.new(0.5, -16, 0, 32)
attackTabBtn.Position = UDim2.new(0.5, 4, 0, 10)
attackTabBtn.Font = Enum.Font.GothamBold
attackTabBtn.TextSize = 12
attackTabBtn.Text = "FAST ATTACK"
attackTabBtn.BorderSizePixel = 0
attackTabBtn.Parent = mainFrame
addCorner(attackTabBtn, 7)

-- حاوية تبويب THE SEA
local seaPage = Instance.new("Frame")
seaPage.Size = UDim2.new(1, -24, 1, -54)
seaPage.Position = UDim2.new(0, 12, 0, 48)
seaPage.BackgroundTransparency = 1
seaPage.Visible = true
seaPage.Parent = mainFrame

-- حاوية تبويب FAST ATTACK
local attackPage = Instance.new("Frame")
attackPage.Size = UDim2.new(1, -24, 1, -54)
attackPage.Position = UDim2.new(0, 12, 0, 48)
attackPage.BackgroundTransparency = 1
attackPage.Visible = false
attackPage.Parent = mainFrame

local function setToggleStyle(btn, state, onText, offText)
    if state then
        btn.Text = onText
        btn.TextColor3 = Color3.fromRGB(90, 255, 140)
        btn.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
    else
        btn.Text = offText
        btn.TextColor3 = Color3.fromRGB(255, 90, 90)
        btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    end
end

local function makeToggleBtn(parent, text, yPos, height, textSize, active)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, height)
    b.Position = UDim2.new(0, 0, 0, yPos)
    b.Font = Enum.Font.GothamBold
    b.TextSize = textSize
    b.Text = text
    b.BorderSizePixel = 0
    b.Parent = parent
    addCorner(b, 8)
    if active then
        b.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
        b.TextColor3 = Color3.fromRGB(90, 255, 140)
    else
        b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
        b.TextColor3 = Color3.fromRGB(255, 90, 90)
    end
    return b
end

local function makeControlRow(parent, labelText, yPos, minusCallback, plusCallback)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.58, 0, 0, 30)
    lbl.Position = UDim2.new(0, 0, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = parent

    local function makeBtn(txt, xOff)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0, 36, 0, 28)
        b.Position = UDim2.new(1, xOff, 0, yPos + 1)
        b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.Text = txt
        b.BorderSizePixel = 0
        b.Parent = parent
        addCorner(b, 6)
        return b
    end

    local minusB = makeBtn("-", -86)
    local plusB  = makeBtn("+", -44)
    minusB.MouseButton1Click:Connect(minusCallback)
    plusB.MouseButton1Click:Connect(plusCallback)
    return lbl
end

-- عناصر تبويب THE SEA
local seaTitle = Instance.new("TextLabel")
seaTitle.Size = UDim2.new(1, 0, 0, 26)
seaTitle.Position = UDim2.new(0, 0, 0, 0)
seaTitle.BackgroundTransparency = 1
seaTitle.Text = "THE SEA"
seaTitle.TextColor3 = Color3.fromRGB(210, 210, 210)
seaTitle.Font = Enum.Font.GothamBold
seaTitle.TextSize = 13
seaTitle.TextXAlignment = Enum.TextXAlignment.Left
seaTitle.Parent = seaPage

-- عدّاد سرعة القارب الحي
local meterCard = Instance.new("Frame")
meterCard.Size = UDim2.new(1, 0, 0, 62)
meterCard.Position = UDim2.new(0, 0, 0, 30)
meterCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
meterCard.BorderSizePixel = 0
meterCard.Parent = seaPage
addCorner(meterCard, 8)
addStroke(meterCard, Color3.fromRGB(48, 48, 48), 1)

local speedMeterLabel = Instance.new("TextLabel")
speedMeterLabel.Size = UDim2.new(1, -16, 0, 24)
speedMeterLabel.Position = UDim2.new(0, 8, 0, 4)
speedMeterLabel.BackgroundTransparency = 1
speedMeterLabel.Text = "Boat Speed Meter: 0 / 200"
speedMeterLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
speedMeterLabel.Font = Enum.Font.GothamBold
speedMeterLabel.TextSize = 12
speedMeterLabel.TextXAlignment = Enum.TextXAlignment.Left
speedMeterLabel.Parent = meterCard

local meterBg = Instance.new("Frame")
meterBg.Size = UDim2.new(1, -16, 0, 12)
meterBg.Position = UDim2.new(0, 8, 0, 38)
meterBg.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
meterBg.BorderSizePixel = 0
meterBg.Parent = meterCard
addCorner(meterBg, 6)

local meterFill = Instance.new("Frame")
meterFill.Size = UDim2.new(0, 0, 1, 0)
meterFill.BackgroundColor3 = Color3.fromRGB(90, 255, 140)
meterFill.BorderSizePixel = 0
meterFill.Parent = meterBg
addCorner(meterFill, 6)

local waterBtn = makeToggleBtn(seaPage, "Walk on Water: OFF", 104, 42, 13, walkOnWaterEnabled)
local boatBtn  = makeToggleBtn(seaPage, "Boat Speed: OFF", 154, 42, 13, boatSpeedEnabled)

local boatSpeedLabel
boatSpeedLabel = makeControlRow(
    seaPage,
    string.format("Target Speed: %d / 200", boatSpeed),
    206,
    function()
        boatSpeed = math.max(20, boatSpeed - 20)
        boatSpeedLabel.Text = string.format("Target Speed: %d / 200", boatSpeed)
    end,
    function()
        boatSpeed = math.min(200, boatSpeed + 20)
        boatSpeedLabel.Text = string.format("Target Speed: %d / 200", boatSpeed)
    end
)

-- عناصر تبويب FAST ATTACK
local fastAttackBtn = makeToggleBtn(attackPage, "Fast Attack: OFF", 0, 40, 14, fastAttackEnabled)
local multiBtn      = makeToggleBtn(attackPage, "Multi-Target All: ON", 48, 34, 12, multiTargetEnabled)
local proxBtn       = makeToggleBtn(attackPage, "Auto on Proximity: ON", 88, 34, 12, autoProximityEnabled)
local faceBtn       = makeToggleBtn(attackPage, "Auto-Face NPC: OFF", 128, 34, 12, autoFaceEnabled)

local speedLabel
speedLabel = makeControlRow(
    attackPage,
    string.format("Delay: %.2fs", attackDelay),
    174,
    function()
        attackDelay = math.max(0.02, tonumber(string.format("%.2f", attackDelay - 0.02)))
        speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
    end,
    function()
        attackDelay = math.min(0.50, tonumber(string.format("%.2f", attackDelay + 0.02)))
        speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
    end
)

local rangeLabel
rangeLabel = makeControlRow(
    attackPage,
    string.format("Range: %d", attackRange),
    218,
    function()
        attackRange = math.max(10, attackRange - 10)
        rangeLabel.Text = string.format("Range: %d", attackRange)
    end,
    function()
        attackRange = math.min(300, attackRange + 10)
        rangeLabel.Text = string.format("Range: %d", attackRange)
    end
)

local function refreshTabs()
    local isSea = (activeTab == "THE SEA")
    seaPage.Visible = isSea
    attackPage.Visible = not isSea

    if isSea then
        seaTabBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
        seaTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        attackTabBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        attackTabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
    else
        attackTabBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
        attackTabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        seaTabBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        seaTabBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
    end
end

refreshTabs()

seaTabBtn.MouseButton1Click:Connect(function()
    activeTab = "THE SEA"
    refreshTabs()
end)

attackTabBtn.MouseButton1Click:Connect(function()
    activeTab = "FAST ATTACK"
    refreshTabs()
end)

-- سحب زر KING
local dragging, dragInput, dragStart, startPos
kingButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = kingButton.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

kingButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        kingButton.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
        mainFrame.Position = UDim2.new(
            kingButton.Position.X.Scale, kingButton.Position.X.Offset + 105,
            kingButton.Position.Y.Scale, kingButton.Position.Y.Offset
        )
    end
end)

kingButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- ربط الأزرار
waterBtn.MouseButton1Click:Connect(function()
    walkOnWaterEnabled = not walkOnWaterEnabled
    setToggleStyle(waterBtn, walkOnWaterEnabled, "Walk on Water: ON", "Walk on Water: OFF")
end)

boatBtn.MouseButton1Click:Connect(function()
    boatSpeedEnabled = not boatSpeedEnabled
    setToggleStyle(boatBtn, boatSpeedEnabled, "Boat Speed: ON", "Boat Speed: OFF")
end)

fastAttackBtn.MouseButton1Click:Connect(function()
    fastAttackEnabled = not fastAttackEnabled
    setToggleStyle(fastAttackBtn, fastAttackEnabled, "Fast Attack: ON", "Fast Attack: OFF")
end)

multiBtn.MouseButton1Click:Connect(function()
    multiTargetEnabled = not multiTargetEnabled
    setToggleStyle(multiBtn, multiTargetEnabled, "Multi-Target All: ON", "Multi-Target All: OFF")
end)

proxBtn.MouseButton1Click:Connect(function()
    autoProximityEnabled = not autoProximityEnabled
    setToggleStyle(proxBtn, autoProximityEnabled, "Auto on Proximity: ON", "Auto on Proximity: OFF")
end)

faceBtn.MouseButton1Click:Connect(function()
    autoFaceEnabled = not autoFaceEnabled
    setToggleStyle(faceBtn, autoFaceEnabled, "Auto-Face NPC: ON", "Auto-Face NPC: OFF")
end)

-- منصة المشي على المياه
local waterPlatform = Instance.new("Part")
waterPlatform.Name = "KingWaterPlatform"
waterPlatform.Size = Vector3.new(28, 1, 28)
waterPlatform.Anchored = true
waterPlatform.CanCollide = false
waterPlatform.Transparency = 1
waterPlatform.Parent = Workspace

local function updateWalkOnWater(root)
    if not walkOnWaterEnabled or not root then
        waterPlatform.CanCollide = false
        return
    end

    local waterLevel = 0
    local sea = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Water")
    if sea and sea:IsA("BasePart") then
        waterLevel = sea.Position.Y + (sea.Size.Y * 0.5)
    end

    if root.Position.Y <= waterLevel + 6 then
        waterPlatform.CanCollide = true
        waterPlatform.Position = Vector3.new(root.Position.X, waterLevel - 0.5, root.Position.Z)
    else
        waterPlatform.CanCollide = false
    end
end

-- تسريع القارب وعدّاد السرعة (بحد أقصى 200)
local function getCurrentBoat(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    if seat and seat:IsA("VehicleSeat") then
        return seat, seat:FindFirstAncestorOfClass("Model")
    end

    local boatsFolder = Workspace:FindFirstChild("Boats")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if boatsFolder and root then
        for _, boat in ipairs(boatsFolder:GetChildren()) do
            local primary = boat.PrimaryPart or boat:FindFirstChildWhichIsA("VehicleSeat", true)
            if primary and (primary.Position - root.Position).Magnitude <= 25 then
                local vSeat = boat:FindFirstChildWhichIsA("VehicleSeat", true)
                if vSeat then
                    return vSeat, boat
                end
            end
        end
    end

    return nil, nil
end

local function updateBoatSpeed(character)
    local seat, boat = getCurrentBoat(character)
    if not seat then
        speedMeterLabel.Text = "Boat Speed Meter: 0 / 200"
        meterFill.Size = UDim2.new(0, 0, 1, 0)
        return
    end

    local horizSpeed = Vector3.new(seat.AssemblyLinearVelocity.X, 0, seat.AssemblyLinearVelocity.Z).Magnitude
    local displaySpeed = math.clamp(math.floor(horizSpeed + 0.5), 0, 200)
    speedMeterLabel.Text = string.format("Boat Speed Meter: %d / 200", displaySpeed)
    meterFill.Size = UDim2.new(displaySpeed / 200, 0, 1, 0)

    if not boatSpeedEnabled then return end

    local clampedSpeed = math.clamp(boatSpeed, 0, 200)
    seat.MaxSpeed = clampedSpeed

    local look = seat.CFrame.LookVector
    local throttle = seat.ThrottleFloat
    if throttle == 0 then
        throttle = seat.Throttle
    end

    if math.abs(throttle) > 0.05 then
        local targetVel = Vector3.new(look.X * clampedSpeed * throttle, seat.AssemblyLinearVelocity.Y, look.Z * clampedSpeed * throttle)
        seat.AssemblyLinearVelocity = targetVel
    end

    if boat then
        for _, part in ipairs(boat:GetDescendants()) do
            if part:IsA("BodyVelocity") then
                part.MaxForce = Vector3.new(1e5, 0, 1e5)
            end
        end
    end
end

-- أدوات القتال والأهداف
local function getEquippedCombatTool(character)
    return character and character:FindFirstChildOfClass("Tool")
end

local function getTargetsInRange(originPos)
    local targets = {}
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, model in ipairs(enemiesFolder:GetChildren()) do
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local hrp = model:FindFirstChild("HumanoidRootPart")
            if humanoid and hrp and humanoid.Health > 0 then
                local dist = (hrp.Position - originPos).Magnitude
                if dist <= attackRange then
                    table.insert(targets, {model = model, part = hrp, dist = dist})
                end
            end
        end
    end

    table.sort(targets, function(a, b)
        return a.dist < b.dist
    end)

    if #targets > maxTargetsPerTick then
        local trimmed = {}
        for i = 1, maxTargetsPerTick do
            trimmed[i] = targets[i]
        end
        targets = trimmed
    end

    return targets
end

local function fireClick(tool)
    if not UserInputService.TouchEnabled then
        if type(mouse1click) == "function" then
            pcall(mouse1click)
        end

        if vim then
            pcall(function()
                local vp = (camera and camera.ViewportSize) or Vector2.new(800, 600)
                local x, y = vp.X * 0.5, vp.Y * 0.5
                vim:SendMouseButtonEvent(x, y, 0, true, game, 1)
                vim:SendMouseButtonEvent(x, y, 0, false, game, 1)
            end)
        end
    end

    pcall(function()
        if tool then
            tool:Activate()
        end
    end)
end

local function performAttack(targets, tool)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root or #targets == 0 then return end

    targetIndex = (targetIndex % #targets) + 1
    local focusTarget = multiTargetEnabled and targets[targetIndex] or targets[1]

    if autoFaceEnabled and focusTarget and focusTarget.part then
        local lookPos = Vector3.new(focusTarget.part.Position.X, root.Position.Y, focusTarget.part.Position.Z)
        root.CFrame = CFrame.lookAt(root.Position, lookPos)
    end

    local net = ReplicatedStorage:FindFirstChild("Modules")
    if net and net:FindFirstChild("Net") then
        local registerAttack = net.Net:FindFirstChild("RE/RegisterAttack")
        local registerHit = net.Net:FindFirstChild("RE/RegisterHit")

        if registerAttack then
            pcall(function()
                registerAttack:FireServer(0)
            end)
        end

        if registerHit then
            if multiTargetEnabled then
                local hitParts = {}
                for _, entry in ipairs(targets) do
                    table.insert(hitParts, {entry.model, entry.part})
                end
                for _, entry in ipairs(targets) do
                    pcall(function()
                        registerHit:FireServer(entry.part, hitParts)
                    end)
                end
            else
                local hitParts = {{focusTarget.model, focusTarget.part}}
                pcall(function()
                    registerHit:FireServer(focusTarget.part, hitParts)
                end)
            end
        end
    end

    fireClick(tool)
end

RunService.Heartbeat:Connect(function()
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not root or not humanoid or humanoid.Health <= 0 then return end

    pcall(updateWalkOnWater, root)
    pcall(updateBoatSpeed, character)

    local tool = getEquippedCombatTool(character)
    if not tool then return end

    local targets = getTargetsInRange(root.Position)
    local shouldAttack = fastAttackEnabled or (autoProximityEnabled and #targets > 0)
    if not shouldAttack or #targets == 0 then return end

    local now = os.clock()
    if now - lastAttack >= attackDelay then
        lastAttack = now
        pcall(performAttack, targets, tool)
    end
end)
