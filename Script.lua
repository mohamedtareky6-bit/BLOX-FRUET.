-- ZEZ Blox Fruits Script (Square Red ZEZ Icon + Slider Max 300 + THE SEA + FAST ATTACK + QUALITY + HIDE OTHERS VFX)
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
    removeTrees = false,
    hideOthersVfx = false,
    attackDelay = 0.06,
    attackRange = 75,
    maxTargets = 12,
    activeTab = "THE SEA"
}

local lastAttack = 0
local targetIndex = 0
local lastOthersVfxScan = 0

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
    local c = Instance.new("UICcorner")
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
zezButton.Size = UDim2.new(0, 68, 0, 68)
zezButton.Position = UDim2.new(0, 20, 0.5, -165)
zezButton.BackgroundColor3 = Color3.fromRGB(28, 6, 10)
zezButton.Text = "ZEZ"
zezButton.Font = Enum.Font.FredokaOne
zezButton.TextSize = 24
zezButton.TextColor3 = Color3.fromRGB(255, 32, 48)
zezButton.TextStrokeColor3 = Color3.fromRGB(70, 0, 8)
zezButton.TextStrokeTransparency = 0
zezButton.BorderSizePixel = 0
zezButton.Parent = screenGui
round(zezButton, 10)
stroke(zezButton, Color3.fromRGB(255, 32, 48), 2.2, 0.05)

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
mainFrame.Size = UDim2.new(0, 290, 0, 340)
mainFrame.Position = UDim2.new(0, 100, 0.5, -170)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

-- 3 تبويبات: THE SEA / FAST ATTACK / Quality
local seaTabBtn = Instance.new("TextButton")
seaTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
seaTabBtn.Position = UDim2.new(0, 10, 0, 10)
seaTabBtn.Font = Enum.Font.GothamBold
seaTabBtn.TextSize = 11
seaTabBtn.Text = "THE SEA"
seaTabBtn.BorderSizePixel = 0
seaTabBtn.Parent = mainFrame
round(seaTabBtn, 7)

local attackTabBtn = Instance.new("TextButton")
attackTabBtn.Size = UDim2.new(0.333, -8, 0, 32)
attackTabBtn.Position = UDim2.new(0.333, 4, 0, 10)
attackTabBtn.Font = Enum.Font.GothamBold
attackTabBtn.TextSize = 11
attackTabBtn.Text = "FAST ATTACK"
attackTabBtn.BorderSizePixel = 0
attackTabBtn.Parent = mainFrame
round(attackTabBtn, 7)

local qualityTabBtn = Instance.new("TextButton")
qualityTabBtn.Size = UDim2.new(0.333, -10, 0, 32)
qualityTabBtn.Position = UDim2.new(0.666, 0, 0, 10)
qualityTabBtn.Font = Enum.Font.GothamBold
qualityTabBtn.TextSize = 11
qualityTabBtn.Text = "Quality"
qualityTabBtn.BorderSizePixel = 0
qualityTabBtn.Parent = mainFrame
round(qualityTabBtn, 7)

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

-- THE SEA: شريط تحكم مباشر بالسرعة (0 - 300)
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
