-- Blox Fruits Fast Attack UI (KING Toggle + Range + Click)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = Workspace.CurrentCamera

-- إعدادات الحالة
local fastAttackEnabled = false
local autoFaceEnabled = true
local attackDelay = 0.06 -- ثواني بين كل ضربة
local attackRange = 80   -- نطاق البحث عن الأهداف (Studs)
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

Instance.new("UICorner", kingButton).CornerRadius = UDim.new(0, 8)
local kingStroke = Instance.new("UIStroke")
kingStroke.Color = Color3.fromRGB(70, 70, 70)
kingStroke.Thickness = 1.2
kingStroke.Parent = kingButton

-- القائمة السوداء الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 245, 0, 225)
mainFrame.Position = UDim2.new(0, 125, 0.5, -120)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(55, 55, 55)
frameStroke.Thickness = 1.2
frameStroke.Parent = mainFrame

-- العنوان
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

-- زر تفعيل/إلغاء Fast Attack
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
Instance.new("UICorner", fastAttackBtn).CornerRadius = UDim.new(0, 8)

-- زر Auto-Face (توجيه نحو أقرب NPC)
local faceBtn = Instance.new("TextButton")
faceBtn.Size = UDim2.new(1, -24, 0, 32)
faceBtn.Position = UDim2.new(0, 12, 0, 86)
faceBtn.BackgroundColor3 = Color3.fromRGB(20, 42, 28)
faceBtn.TextColor3 = Color3.fromRGB(90, 255, 140)
faceBtn.Font = Enum.Font.GothamBold
faceBtn.TextSize = 12
faceBtn.Text = "Auto-Face NPC: ON"
faceBtn.BorderSizePixel = 0
faceBtn.Parent = mainFrame
Instance.new("UICorner", faceBtn).CornerRadius = UDim.new(0, 8)

-- تحكم بالسرعة (- / +)
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.55, 0, 0, 30)
speedLabel.Position = UDim2.new(0, 12, 0, 128)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
speedLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 12
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainFrame

local minusDelayBtn = Instance.new("TextButton")
minusDelayBtn.Size = UDim2.new(0, 36, 0, 28)
minusDelayBtn.Position = UDim2.new(1, -86, 0, 129)
minusDelayBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
minusDelayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusDelayBtn.Font = Enum.Font.GothamBold
minusDelayBtn.TextSize = 16
minusDelayBtn.Text = "-"
minusDelayBtn.BorderSizePixel = 0
minusDelayBtn.Parent = mainFrame
Instance.new("UICorner", minusDelayBtn).CornerRadius = UDim.new(0, 6)

local plusDelayBtn = Instance.new("TextButton")
plusDelayBtn.Size = UDim2.new(0, 36, 0, 28)
plusDelayBtn.Position = UDim2.new(1, -44, 0, 129)
plusDelayBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
plusDelayBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusDelayBtn.Font = Enum.Font.GothamBold
plusDelayBtn.TextSize = 16
plusDelayBtn.Text = "+"
plusDelayBtn.BorderSizePixel = 0
plusDelayBtn.Parent = mainFrame
Instance.new("UICorner", plusDelayBtn).CornerRadius = UDim.new(0, 6)

-- تحكم بالرينج (- / +)
local rangeLabel = Instance.new("TextLabel")
rangeLabel.Size = UDim2.new(0.55, 0, 0, 30)
rangeLabel.Position = UDim2.new(0, 12, 0, 172)
rangeLabel.BackgroundTransparency = 1
rangeLabel.Text = string.format("Range: %d", attackRange)
rangeLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
rangeLabel.Font = Enum.Font.Gotham
rangeLabel.TextSize = 12
rangeLabel.TextXAlignment = Enum.TextXAlignment.Left
rangeLabel.Parent = mainFrame

local minusRangeBtn = Instance.new("TextButton")
minusRangeBtn.Size = UDim2.new(0, 36, 0, 28)
minusRangeBtn.Position = UDim2.new(1, -86, 0, 173)
minusRangeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
minusRangeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minusRangeBtn.Font = Enum.Font.GothamBold
minusRangeBtn.TextSize = 16
minusRangeBtn.Text = "-"
minusRangeBtn.BorderSizePixel = 0
minusRangeBtn.Parent = mainFrame
Instance.new("UICorner", minusRangeBtn).CornerRadius = UDim.new(0, 6)

local plusRangeBtn = Instance.new("TextButton")
plusRangeBtn.Size = UDim2.new(0, 36, 0, 28)
plusRangeBtn.Position = UDim2.new(1, -44, 0, 173)
plusRangeBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
plusRangeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
plusRangeBtn.Font = Enum.Font.GothamBold
plusRangeBtn.TextSize = 16
plusRangeBtn.Text = "+"
plusRangeBtn.BorderSizePixel = 0
plusRangeBtn.Parent = mainFrame
Instance.new("UICorner", plusRangeBtn).CornerRadius = UDim.new(0, 6)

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
            
