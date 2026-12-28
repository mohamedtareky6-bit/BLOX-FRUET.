-- Blox Fruits Fast Attack UI (KING Toggle)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- إعدادات الحالة
local fastAttackEnabled = false
local attackDelay = 0.08 -- ثواني بين كل ضربة (عدّل حسب الحاجة)
local lastAttack = 0

-- حذف واجهة سابقة إن وجدت
local existingGui = playerGui:FindFirstChild("KingFastAttackGui")
if existingGui then
    existingGui:Destroy()
end

-- إنشاء ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "KingFastAttackGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- زر KING لفتح وإغلاق القائمة
local kingButton = Instance.new("TextButton")
kingButton.Name = "KingToggle"
kingButton.Size = UDim2.new(0, 95, 0, 38)
kingButton.Position = UDim2.new(0, 20, 0.5, -120)
kingButton.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
kingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
kingButton.Font = Enum.Font.GothamBold
kingButton.TextSize = 16
kingButton.Text = "KING"
kingButton.BorderSizePixel = 0
kingButton.Parent = screenGui

local kingCorner = Instance.new("UICorner")
kingCorner.CornerRadius = UDimConstraint and UDim.new(0, 8) or UDim.new(0, 8)
kingCorner.Parent = kingButton

local kingStroke = Instance.new("UIStroke")
kingStroke.Color = Color3.fromRGB(70, 70, 70)
kingStroke.Thickness = 1.2
kingStroke.Parent = kingButton

-- القائمة السوداء الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 240, 0, 145)
mainFrame.Position = UDim2.new(0, 125, 0.5, -120)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 10)
frameCorner.Parent = mainFrame

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(55, 55, 55)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

-- العنوان
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 0, 32)
titleLabel.Position = UDim2.new(0, 10, 0, 6)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "KING | FAST ATTACK"
titleLabel.TextColor3 = Color3.fromRGB(235, 235, 235)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- زر تفعيل/إلغاء Fast Attack
local fastAttackBtn = Instance.new("TextButton")
fastAttackBtn.Size = UDim2.new(1, -24, 0, 42)
fastAttackBtn.Position = UDim2.new(0, 12, 0, 46)
fastAttackBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
fastAttackBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
fastAttackBtn.Font = Enum.Font.GothamBold
fastAttackBtn.TextSize = 14
fastAttackBtn.Text = "Fast Attack: OFF"
fastAttackBtn.BorderSizePixel = 0
fastAttackBtn.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = fastAttackBtn

-- تحكم بسيط بالسرعة (- / +)
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.55, 0, 0, 30)
speedLabel.Position = UDim2.new(0, 12, 0, 98)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Delay: 0.08s"
speedLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 12
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainFrame

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.new(0, 36, 0, 28)
minusBtn.Position = UDim2.new(1, -86, 0, 99)
minusBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
minusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 16
minusBtn.Text = "-"
minusBtn.BorderSizePixel = 0
minusBtn.Parent = mainFrame
Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.new(0, 36, 0, 28)
plusBtn.Position = UDim2.new(1, -44, 0, 99)
plusBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
plusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 16
plusBtn.Text = "+"
plusBtn.BorderSizePixel = 0
plusBtn.Parent = mainFrame
Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)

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

-- فتح وإغلاق القائمة بزر KING
kingButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- تبديل Fast Attack
fastAttackBtn.MouseButton1Click:Connect(function()
    fastAttackEnabled = not fastAttackEnabled
    if fastAttackEnabled then
        fastAttackBtn.Text = "Fast Attack: ON"
        fastAttackBtn.TextColor3 = Color3.fromRGB(90, 255, 140)
        fastAttackBtn.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
    else
        fastAttackBtn.Text = "Fast Attack: OFF"
        fastAttackBtn.TextColor3 = Color3.fromRGB(255, 90, 90)
        fastAttackBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    end
end)

-- تعديل السرعة
minusBtn.MouseButton1Click:Connect(function()
    attackDelay = math.max(0.02, tonumber(string.format("%.2f", attackDelay - 0.02)))
    speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
end)

plusBtn.MouseButton1Click:Connect(function()
    attackDelay = math.min(0.50, tonumber(string.format("%.2f", attackDelay + 0.02)))
    speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
end)

-- دالة الضرب على السلاح المجهز
local function performAttack()
    local character = player.Character
    if not character then return end

    local tool = character:FindFirstChildOfClass("Tool")
    if not tool then return end

    -- محاولة تفعيل الضربة عبر Remote/Combat الموجود إن أمكن
    local net = ReplicatedStorage:FindFirstChild("Modules")
    if net and net:FindFirstChild("Net") then
        local registerAttack = net.Net:FindFirstChild("RE/RegisterAttack")
        local registerHit = net.Net:FindFirstChild("RE/RegisterHit")
        if registerAttack and registerHit then
            pcall(function()
                registerAttack:FireServer(0)
            end)
        end
    end

    -- تفعيل أداة الهجوم محلياً
    pcall(function()
        if tool:FindFirstChild("LeftClickRemote") then
            tool.LeftClickRemote:FireServer()
        else
            tool:Activate()
        end
    end)
end

-- حلقة التنفيذ
RunService.Heartbeat:Connect(function()
    if not fastAttackEnabled then return end
    local now = os.clock()
    if now - lastAttack >= attackDelay then
        lastAttack = now
        performAttack()
    end
end)
