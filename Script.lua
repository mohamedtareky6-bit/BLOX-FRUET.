-- Blox Fruits Fast Attack UI (KING Toggle + Sword/Melee Auto Proximity)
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
local autoFaceEnabled = true
local attackDelay = 0.06
local attackRange = 75
local lastAttack = 0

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
kingButton.Position = UDim2.new(0, 20, 0.5, -135)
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
mainFrame.Size = UDim2.new(0, 255, 0, 265)
mainFrame.Position = UDim2.new(0, 125, 0.5, -135)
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

local fastAttackBtn = Instance.new("TextButton")
fastAttackBtn.Size = UDim2.new(1, -24, 0, 38)
fastAttackBtn.Position = UDim2.new(0, 12, 0, 42)
fastAttackBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
fastAttackBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
fastAttackBtn.Font = Enum.Font.GothamBold
fastAttackBtn.TextSize = 14
fastAttackBtn.Text = "Fast Attack: OFF"
fastAttackBtn.BorderSizePixel = 0
fastAttackBtn.Parent = mainFrame
addCorner(fastAttackBtn, 8)

local proxBtn = Instance.new("TextButton")
proxBtn.Size = UDim2.new(1, -24, 0, 32)
proxBtn.Position = UDim2.new(0, 12, 0, 86)
proxBtn.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
proxBtn.TextColor3 = Color3.fromRGB(90, 255, 140)
proxBtn.Font = Enum.Font.GothamBold
proxBtn.TextSize = 12
proxBtn.Text = "Auto on Proximity: ON"
proxBtn.BorderSizePixel = 0
proxBtn.Parent = mainFrame
addCorner(proxBtn, 8)

local faceBtn = Instance.new("TextButton")
faceBtn.Size = UDim2.new(1, -24, 0, 32)
faceBtn.Position = UDim2.new(0, 12, 0, 124)
faceBtn.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
faceBtn.TextColor3 = Color3.fromRGB(90, 255, 140)
faceBtn.Font = Enum.Font.GothamBold
faceBtn.TextSize = 12
faceBtn.Text = "Auto-Face NPC: ON"
faceBtn.BorderSizePixel = 0
faceBtn.Parent = mainFrame
addCorner(faceBtn, 8)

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
    168,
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
    212,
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

proxBtn.MouseButton1Click:Connect(function()
    autoProximityEnabled = not autoProximityEnabled
    setToggleStyle(proxBtn, autoProximityEnabled, "Auto on Proximity: ON", "Auto on Proximity: OFF")
end)

faceBtn.MouseButton1Click:Connect(function()
    autoFaceEnabled = not autoFaceEnabled
    setToggleStyle(faceBtn, autoFaceEnabled, "Auto-Face NPC: ON", "Auto-Face NPC: OFF")
end)

-- التحقق من أن الأداة الحالية سيف أو أسلوب قتال
local function getEquippedCombatTool(character)
    local tool = character and character:FindFirstChildOfClass("Tool")
    if not tool then return nil end

    local toolTip = tostring(tool.ToolTip or ""):lower()
    if toolTip == "sword" or toolTip == "melee" or toolTip == "fighting style" then
        return tool
    end

    -- احتياط: استبعاد الفواكه/الأدوات غير القتالية الواضحة إذا لم يكن ToolTip محدداً
    if tool:FindFirstChild("Handle") or tool:FindFirstChild("LeftClickRemote") then
        return tool
    end

    return tool
end

local function getTargetsInRange(originPos)
    local targets = {}
    local closestHRP = nil
    local closestDist = math.huge

    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, model in ipairs(enemiesFolder:GetChildren()) do
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local hrp = model:FindFirstChild("HumanoidRootPart")
            if humanoid and hrp and humanoid.Health > 0 then
                local dist = (hrp.Position - originPos).Magnitude
                if dist <= attackRange then
                    table.insert(targets, {model = model, part = hrp})
                    if dist < closestDist then
                        closestDist = dist
                        closestHRP = hrp
                    end
                end
            end
        end
    end

    return targets, closestHRP
end

local function fireClick(tool)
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

    pcall(function()
        if tool then
            tool:Activate()
        end
    end)
end

local function performAttack(targets, closestHRP, tool)
    local character = player.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    if autoFaceEnabled and closestHRP then
        local lookPos = Vector3.new(closestHRP.Position.X, root.Position.Y, closestHRP.Position.Z)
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

        if registerHit and closestHRP then
            local hitParts = {}
            for _, entry in ipairs(targets) do
                table.insert(hitParts, {entry.model, entry.part})
            end
            pcall(function()
                registerHit:FireServer(closestHRP, hitParts)
            end)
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

    local targets, closestHRP = getTargetsInRange(root.Position)
    local shouldAttack = fastAttackEnabled or (autoProximityEnabled and #targets > 0)
    if not shouldAttack or #targets == 0 then return end

    local now = os.clock()
    if now - lastAttack >= attackDelay then
        lastAttack = now
        pcall(performAttack, targets, closestHRP, tool)
    end
end)
