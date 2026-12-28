-- Blox Fruits Fast Attack UI (KING Toggle + Multi-Target Range + Mobile Safe)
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
local attackDelay = 0.06
local attackRange = 75
local maxTargetsPerTick = 12
local lastAttack = 0
local targetIndex = 0

-- حذف واجهة سابقة إن وجدت
local existingGui = playerGui:FindFirstChild("KingFastAttackGui")
if existingGui then
    existingGui:Destroy()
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
kingButton.Position = UDim2.new(0, 20, 0.5, -155)
kingButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
kingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
kingButton.Font = Enum.Font.GothamBold
kingButton.TextSize = 16
kingButton.Text = "KING"
kingButton.BorderSizePixel = 0
kingButton.Parent = screenGui
addCorner(kingButton, 8)
addStroke(kingButton, Color3.fromRGB(70, 70, 70), 1.2)

-- القائمة السوداء
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 255, 0, 305)
mainFrame.Position = UDim2.new(0, 125, 0.5, -155)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 10)
addStroke(mainFrame, Color3.fromRGB(55, 55, 55), 1.2)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 0, 30)
titleLabel.Position = UDim2.new(0, 10, 0, 6)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "KING | FAST ATTACK"
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

local function makeToggleBtn(text, yPos, active)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 34)
    b.Position = UDim2.new(0, 12, 0, yPos)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Text = text
    b.BorderSizePixel = 0
    b.Parent = mainFrame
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

local fastAttackBtn = makeToggleBtn("Fast Attack: OFF", 42, false)
fastAttackBtn.Size = UDim2.new(1, -24, 0, 38)
fastAttackBtn.TextSize = 14

local multiBtn = makeToggleBtn("Multi-Target All: ON", 86, true)
local proxBtn  = makeToggleBtn("Auto on Proximity: ON", 126, true)
local faceBtn  = makeToggleBtn("Auto-Face NPC: OFF", 166, false)

local function makeControlRow(labelText, yPos, minusCallback, plusCallback)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.56, 0, 0, 30)
    lbl.Position = UDim2.new(0, 12, 0, yPos)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = mainFrame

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
        b.Parent = mainFrame
        addCorner(b, 6)
        return b
    end

    local minusB = makeBtn("-", -86)
    local plusB  = makeBtn("+", -44)
    minusB.MouseButton1Click:Connect(minusCallback)
    plusB.MouseButton1Click:Connect(plusCallback)
    return lbl
end

local speedLabel
speedLabel = makeControlRow(
    string.format("Delay: %.2fs", attackDelay),
    210,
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
    string.format("Range: %d", attackRange),
    254,
    function()
        attackRange = math.max(10, attackRange - 10)
        rangeLabel.Text = string.format("Range: %d", attackRange)
    end,
    function()
        attackRange = math.min(300, attackRange + 10)
        rangeLabel.Text = string.format("Range: %d", attackRange)
    end
)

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
