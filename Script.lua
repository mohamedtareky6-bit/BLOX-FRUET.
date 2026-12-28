-- Blox Fruits Fast Attack UI (KING Toggle + Range)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- إعدادات الحالة
local fastAttackEnabled = false
local attackDelay = 0.08 -- ثواني بين كل ضربة
local attackRange = 60   -- نطاق البحث عن الأهداف (Studs)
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
mainFrame.Size = UDim2.new(0, 240, 0, 185)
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
Instance.new("UICorner", fastAttackBtn).CornerRadius = UDim.new(0, 8)

-- تحكم بالسرعة (- / +)
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(0.55, 0, 0, 30)
speedLabel.Position = UDim2.new(0, 12, 0, 98)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = string.format("Delay: %.2fs", attackDelay)
speedLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextSize = 12
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = mainFrame

local minusDelayBtn = Instance.new("TextButton")
minusDelayBtn.Size = UDim2.new(0, 36, 0, 28)
minusDelayBtn.Position = UDim2.new(1, -86, 0, 99)
minusDelayBtn.BackgroundColor3 = Color3.fromRGB(28
