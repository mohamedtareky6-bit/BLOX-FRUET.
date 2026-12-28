-- ZEZ Blox Fruits Script (Lite/Optimized + Tiny Icon + Walk on Water ON + YAS/NO Unload)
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
pcall(function() vim = game:GetService("VirtualInputManager") end)

local MAX_BOAT_SPEED = 600
local ICON_SIZE = 44
local scriptUnloaded = false
local connections = {}

local function trackConn(c)
	connections[#connections + 1] = c
	return c
end

local state = {
	fastAttack = false,
	autoProximity = true,
	multiTarget = true,
	autoFace = false,
	walkOnWater = true,
	boatSpeedEnabled = false,
	boatSpeed = 120,
	AntiLagUsed = false,
	attackDelay = 0.06,
	attackRange = 75,
	maxTargets = 12,
	activeTab = "THE SEA",
	silentAim = true,
	camAimbot = false,
	pvpTeamCheck = false,
	pvpMaxDist = 250,
	pvpSmoothness = 0.25,
	pvpTargetPart = "Head"
}

local lastAttack, lastPvpScan, lastBoatScan = 0, 0, 0
local targetIndex = 0
local currentPvpTarget, cachedBoatSeat, cachedBoatModel = nil, nil, nil

pcall(function()
	for _, n in ipairs({ "ZezFastAttackGui", "KingFastAttackGui" }) do
		local g = playerGui:FindFirstChild(n) or game:GetService("CoreGui"):FindFirstChild(n)
		if g then g:Destroy() end
	end
	local plat = Workspace:FindFirstChild("KingWaterPlatform")
	if plat then plat:Destroy() end
end)

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ZezFastAttackGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999999
screenGui.Parent = playerGui

local function round(i, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = i
end
local function stroke(i, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Transparency = col, th, tr or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = i
end
local function bindClick(btn, fn)
	local busy = false
	local function fire()
		if scriptUnloaded or busy then return end
		busy = true
		pcall(fn)
		task.defer(function() busy = false end)
	end
	btn.MouseButton1Click:Connect(fire)
	btn.Activated:Connect(fire)
end

-- أيقونة ZEZ صغيرة
local zezButton = Instance.new("TextButton")
zezButton.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
zezButton.Position = UDim2.fromOffset(16, 140)
zezButton.BackgroundColor3 = Color3.fromRGB(28, 6, 10)
zezButton.Text = "ZEZ"
zezButton.Font = Enum.Font.SourceSansBold
zezButton.TextSize = 14
zezButton.TextColor3 = Color3.fromRGB(255, 32, 48)
zezButton.BorderSizePixel = 0
zezButton.Parent = screenGui
round(zezButton, 7)
stroke(zezButton, Color3.fromRGB(255, 32, 48), 1.6, 0.05)

-- القائمة الرئيسية
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(320, 344)
mainFrame.Position = UDim2.fromOffset(72, 140)
mainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui
round(mainFrame, 10)
stroke(mainFrame, Color3.fromRGB(90, 20, 28), 1.2)

local function positionMainNearIcon()
	local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
	local p, s = zezButton.AbsolutePosition, zezButton.AbsoluteSize
	local x = p.X + s.X + 10
	if x + 320 > vp.X - 8 then x = math.max(8, p.X - 330) end
	mainFrame.Position = UDim2.fromOffset(x, math.clamp(p.Y, 8, math.max(8, vp.Y - 352)))
end
task.defer(positionMainNearIcon)

-- زر X + تأكيد YAS / NO
local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.fromOffset(28, 28)
unloadBtn.Position = UDim2.new(1, -36, 0, 8)
unloadBtn.BackgroundColor3 = Color3.fromRGB(90, 16, 24)
unloadBtn.TextColor3 = Color3.fromRGB(255, 130, 140)
unloadBtn.Font = Enum.Font.SourceSansBold
unloadBtn.TextSize = 18
unloadBtn.Text = "X"
unloadBtn.BorderSizePixel = 0
unloadBtn.Parent = mainFrame
round(unloadBtn, 7)

local confirmFrame = Instance.new("Frame")
confirmFrame.Size = UDim2.fromOffset(236, 132)
confirmFrame.AnchorPoint = Vector2.new(0.5, 0.5)
confirmFrame.Position = UDim2.fromScale(0.5, 0.5)
confirmFrame.BackgroundColor3 = Color3.fromRGB(22, 12, 14)
confirmFrame.BorderSizePixel = 0
confirmFrame.Active = true
confirmFrame.Visible = false
confirmFrame.Parent = mainFrame
round(confirmFrame, 10)
stroke(confirmFrame, Color3.fromRGB(200, 40, 60), 1.5)

local confirmTitle = Instance.new("TextLabel")
confirmTitle.Size = UDim2.new(1, -16, 0, 48)
confirmTitle.Position = UDim2.new(0, 8, 0, 10)
confirmTitle.BackgroundTransparency = 1
confirmTitle.Text = "Remove script & disable all?"
confirmTitle.TextColor3 = Color3.fromRGB(245, 245, 245)
confirmTitle.Font = Enum.Font.SourceSansBold
confirmTitle.TextSize = 16
confirmTitle.TextWrapped = true
confirmTitle.Parent = confirmFrame

local yasBtn = Instance.new("TextButton")
yasBtn.Size = UDim2.new(0.42, 0, 0, 38)
yasBtn.Position = UDim2.new(0.06, 0, 1, -50)
yasBtn.BackgroundColor3 = Color3.fromRGB(155, 24, 38)
yasBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
yasBtn.Font = Enum.Font.SourceSansBold
yasBtn.TextSize = 16
yasBtn.Text = "YAS"
yasBtn.BorderSizePixel = 0
yasBtn.Parent = confirmFrame
round(yasBtn, 8)

local noBtn = Instance.new("TextButton")
noBtn.Size = UDim2.new(0.42, 0, 0, 38)
noBtn.Position = UDim2.new(0.52, 0, 1, -50)
noBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
noBtn.TextColor3 = Color3.fromRGB(225, 225, 225)
noBtn.Font = Enum.Font.SourceSansBold
noBtn.TextSize = 16
noBtn.Text = "NO"
noBtn.BorderSizePixel = 0
noBtn.Parent = confirmFrame
round(noBtn, 8)

-- التبويبات والصفحات
local tabs, pages = {}, {}
local tabNames = { "THE SEA", "FAST ATTACK", "PVP", "Quality" }
for idx, name in ipairs(tabNames) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.25, -6, 0, 30)
	b.Position = UDim2.new((idx - 1) * 0.25, 6, 0, 42)
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = 13
	b.Text = name
	b.BorderSizePixel = 0
	b.Parent = mainFrame
	round(b, 7)
	tabs[name] = b

	local p = Instance.new("Frame")
	p.Size = UDim2.new(1, -24, 1, -84)
	p.Position = UDim2.new(0, 12, 0, 78)
	p.BackgroundTransparency = 1
	p.Parent = mainFrame
	pages[name] = p
end

local function styleToggle(btn, active, txt)
	btn.Text = txt .. (active and ": ON" or ": OFF")
	btn.TextColor3 = active and Color3.fromRGB(90, 255, 140) or Color3.fromRGB(255, 90, 90)
	btn.BackgroundColor3 = active and Color3.fromRGB(20, 42, 28) or Color3.fromRGB(28, 28, 28)
end

local function makeToggle(parent, baseTxt, y, h, size, active, onClick)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, h)
	b.Position = UDim2.fromOffset(0, y)
	b.Font = Enum.Font.SourceSansBold
	b.TextSize = size
	b.BorderSizePixel = 0
	b.Parent = parent
	round(b, 8)
	styleToggle(b, active, baseTxt)
	bindClick(b, function() onClick(b) end)
	return b
end

local function makeStepper(parent, labelText, y, onMinus, onPlus)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, 0, 0, 30)
	lbl.Position = UDim2.fromOffset(0, y)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(185, 185, 185)
	lbl.Font = Enum.Font.SourceSans
	lbl.TextSize = 15
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = parent

	for i, cfg in ipairs({ { "-", -86, onMinus }, { "+", -44, onPlus } }) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(36, 28)
		b.Position = UDim2.new(1, cfg[2], 0, y + 1)
		b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.SourceSansBold
		b.TextSize = 18
		b.Text = cfg[1]
		b.BorderSizePixel = 0
		b.Parent = parent
		round(b, 6)
		bindClick(b, cfg[3])
	end
	return lbl
end

local function refreshTabs()
	local showPages = not confirmFrame.Visible
	for name, p in pairs(pages) do
		local active = (state.activeTab == name)
		p.Visible = showPages and active
		local t = tabs[name]
		t.BackgroundColor3 = active and Color3.fromRGB(68, 16, 24) or Color3.fromRGB(20, 20, 20)
		t.TextColor3 = active and Color3.fromRGB(255, 90, 105) or Color3.fromRGB(150, 150, 150)
	end
end
refreshTabs()
for name, t in pairs(tabs) do
	bindClick(t, function() state.activeTab = name; refreshTabs() end)
end

-- THE SEA
local seaPage = pages["THE SEA"]
local meterCard = Instance.new("Frame")
meterCard.Size = UDim2.new(1, 0, 0, 78)
meterCard.Position = UDim2.fromOffset(0, 4)
meterCard.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
meterCard.BorderSizePixel = 0
meterCard.Parent = seaPage
round(meterCard, 8)
stroke(meterCard, Color3.fromRGB(55, 55, 55), 1)

local speedMeterLabel = Instance.new("TextLabel")
speedMeterLabel.Size = UDim2.new(1, -16, 0, 24)
speedMeterLabel.Position = UDim2.fromOffset(8, 6)
speedMeterLabel.BackgroundTransparency = 1
speedMeterLabel.Text = string.format("Boat Speed: %d / %d", state.boatSpeed, MAX_BOAT_SPEED)
speedMeterLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
speedMeterLabel.Font = Enum.Font.SourceSansBold
speedMeterLabel.TextSize = 15
speedMeterLabel.TextXAlignment = Enum.TextXAlignment.Left
speedMeterLabel.Parent = meterCard

local sliderHitbox = Instance.new("TextButton")
sliderHitbox.Size = UDim2.new(1, -16, 0, 32)
sliderHitbox.Position = UDim2.fromOffset(8, 36)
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
sliderKnob.Size = UDim2.fromOffset(20, 24)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.Position = UDim2.new(state.boatSpeed / MAX_BOAT_SPEED, 0, 0.5, 0)
sliderKnob.BackgroundColor3 = Color3.new(1, 1, 1)
sliderKnob.BorderSizePixel = 0
sliderKnob.Parent = meterBg
round(sliderKnob, 6)

local slidingSpeed = false
local function setBoatSpeedFromX(posX)
	if meterBg.AbsoluteSize.X <= 0 then return end
	local r = math.clamp((posX - meterBg.AbsolutePosition.X) / meterBg.AbsoluteSize.X, 0, 1)
	state.boatSpeed = math.floor(r * MAX_BOAT_SPEED + 0.5)
	local fr = state.boatSpeed / MAX_BOAT_SPEED
	meterFill.Size = UDim2.new(fr, 0, 1, 0)
	sliderKnob.Position = UDim2.new(fr, 0, 0.5, 0)
	speedMeterLabel.Text = string.format("Boat Speed: %d / %d", state.boatSpeed, MAX_BOAT_SPEED)
end

sliderHitbox.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		slidingSpeed = true
		setBoatSpeedFromX(input.Position.X)
	end
end)
trackConn(UserInputService.InputChanged:Connect(function(input)
	if not scriptUnloaded and slidingSpeed and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		setBoatSpeedFromX(input.Position.X)
	end
end))
trackConn(UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		slidingSpeed = false
	end
end))

makeToggle(seaPage, "Walk on Water", 98, 44, 15, state.walkOnWater, function(b)
	state.walkOnWater = not state.walkOnWater; styleToggle(b, state.walkOnWater, "Walk on Water")
end)
makeToggle(seaPage, "Boat Speed", 154, 44, 15, state.boatSpeedEnabled, function(b)
	state.boatSpeedEnabled = not state.boatSpeedEnabled; styleToggle(b, state.boatSpeedEnabled, "Boat Speed")
end)

-- FAST ATTACK
local attackPage = pages["FAST ATTACK"]
makeToggle(attackPage, "Fast Attack", 0, 40, 16, state.fastAttack, function(b)
	state.fastAttack = not state.fastAttack; styleToggle(b, state.fastAttack, "Fast Attack")
end)
makeToggle(attackPage, "Multi-Target All", 48, 34, 14, state.multiTarget, function(b)
	state.multiTarget = not state.multiTarget; styleToggle(b, state.multiTarget, "Multi-Target All")
end)
makeToggle(attackPage, "Auto on Proximity", 88, 34, 14, state.autoProximity, function(b)
	state.autoProximity = not state.autoProximity; styleToggle(b, state.autoProximity, "Auto on Proximity")
end)
makeToggle(attackPage, "Auto-Face NPC", 128, 34, 14, state.autoFace, function(b)
	state.autoFace = not state.autoFace; styleToggle(b, state.autoFace, "Auto-Face NPC")
end)

local speedLbl = makeStepper(attackPage, "Delay: 0.06s", 174,
	function() state.attackDelay = math.max(0.02, state.attackDelay - 0.02); speedLbl.Text = string.format("Delay: %.2fs", state.attackDelay) end,
	function() state.attackDelay = math.min(0.50, state.attackDelay + 0.02); speedLbl.Text = string.format("Delay: %.2fs", state.attackDelay) end
)
local rangeLbl = makeStepper(attackPage, "Range: 75", 218,
	function() state.attackRange = math.max(10, state.attackRange - 10); rangeLbl.Text = "Range: " .. state.attackRange end,
	function() state.attackRange = math.min(300, state.attackRange + 10); rangeLbl.Text = "Range: " .. state.attackRange end
)

-- PVP
local pvpPage = pages["PVP"]
makeToggle(pvpPage, "Silent (360)", 0, 38, 15, state.silentAim, function(b)
	state.silentAim = not state.silentAim; styleToggle(b, state.silentAim, "Silent (360)")
end)
makeToggle(pvpPage, "Cam Lock", 44, 34, 14, state.camAimbot, function(b)
	state.camAimbot = not state.camAimbot; styleToggle(b, state.camAimbot, "Cam Lock")
end)
makeToggle(pvpPage, "Team Check", 84, 34, 14, state.pvpTeamCheck, function(b)
	state.pvpTeamCheck = not state.pvpTeamCheck; styleToggle(b, state.pvpTeamCheck, "Team Check")
end)

local pvpPartBtn = makeToggle(pvpPage, "Target: Head", 124, 34, 14, false, function(b)
	state.pvpTargetPart = (state.pvpTargetPart == "Head") and "HumanoidRootPart" or "Head"
	b.Text = "Target: " .. (state.pvpTargetPart == "Head" and "Head" or "Body")
end)
pvpPartBtn.TextColor3 = Color3.fromRGB(160, 220, 255)
pvpPartBtn.BackgroundColor3 = Color3.fromRGB(24, 34, 48)

local distLbl = makeStepper(pvpPage, "Max Dist: 250", 168,
	function() state.pvpMaxDist = math.max(50, state.pvpMaxDist - 50); distLbl.Text = "Max Dist: " .. state.pvpMaxDist end,
	function() state.pvpMaxDist = math.min(1000, state.pvpMaxDist + 50); distLbl.Text = "Max Dist: " .. state.pvpMaxDist end
)
local smoothLbl = makeStepper(pvpPage, "Smooth: 0.25", 206,
	function() state.pvpSmoothness = math.max(0.05, state.pvpSmoothness - 0.05); smoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness) end,
	function() state.pvpSmoothness = math.min(1.00, state.pvpSmoothness + 0.05); smoothLbl.Text = string.format("Smooth: %.2f", state.pvpSmoothness) end
)

-- Quality
local qualityPage = pages["Quality"]
makeToggle(qualityPage, "Anti-Lag", 8, 44, 15, false, function(b)
	if state.AntiLagUsed then return end
	state.AntiLagUsed = true
	Lighting.GlobalShadows = false
	Lighting.FogEnd = 9e9
	task.spawn(function()
		local desc = Workspace:GetDescendants()
		for i = 1, #desc do
			local v = desc[i]
			if v:IsA("BasePart") then v.Material = Enum.Material.SmoothPlastic; v.Reflectance = 0
			elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
			elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false end
			if i % 600 == 0 then task.wait() end
		end
	end)
	styleToggle(b, true, "Anti-Lag")
end)

local qInfo = Instance.new("TextLabel")
qInfo.Size = UDim2.new(1, 0, 0, 66)
qInfo.Position = UDim2.fromOffset(0, 62)
qInfo.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
qInfo.Text = "Lite Anti-Lag: disables shadows/fog & simplifies parts in batches."
qInfo.TextWrapped = true
qInfo.TextColor3 = Color3.fromRGB(185, 185, 185)
qInfo.Font = Enum.Font.SourceSans
qInfo.TextSize = 14
qInfo.BorderSizePixel = 0
qInfo.Parent = qualityPage
round(qInfo, 8)

-- سحب الأيقونة وتبديل القائمة
local dragging, moved, dragStart, startPos, lastToggle = false, false, Vector2.zero, zezButton.Position, 0
zezButton.InputBegan:Connect(function(input)
	if not scriptUnloaded and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		dragging, moved = true, false
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		startPos = zezButton.Position
	end
end)
trackConn(UserInputService.InputChanged:Connect(function(input)
	if scriptUnloaded or not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local d = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		if d.Magnitude > 10 then moved = true end
		local vp = (camera and camera.ViewportSize) or Vector2.new(1280, 720)
		zezButton.Position = UDim2.fromOffset(
			math.clamp(startPos.X.Offset + d.X, 8, math.max(8, vp.X - ICON_SIZE - 8)),
			math.clamp(startPos.Y.Offset + d.Y, 8, math.max(8, vp.Y - ICON_SIZE - 8))
		)
		positionMainNearIcon()
	end
end))
trackConn(UserInputService.InputEnded:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		local wasTap = not moved
		dragging = false
		if wasTap and os.clock() - lastToggle > 0.18 then
			lastToggle = os.clock()
			mainFrame.Visible = not mainFrame.Visible
			if mainFrame.Visible then confirmFrame.Visible = false; refreshTabs(); positionMainNearIcon() end
		end
	end
end))

-- منصة الماء
local waterPlatform = Instance.new("Part")
waterPlatform.Name = "KingWaterPlatform"
waterPlatform.Size = Vector3.new(28, 1, 28)
waterPlatform.Anchored = true
waterPlatform.CanCollide = false
waterPlatform.Transparency = 1
waterPlatform.Parent = Workspace

local function getClosestPvpTarget(myRoot)
	local best, bestDist = nil, state.pvpMaxDist
	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr ~= player and plr.Character
		if char and (not state.pvpTeamCheck or plr.Team ~= player.Team) then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local part = char:FindFirstChild(state.pvpTargetPart) or char:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and part then
				local d = (myRoot.Position - part.Position).Magnitude
				if d < bestDist then bestDist, best = d, part end
			end
		end
	end
	return best
end

trackConn(RunService.RenderStepped:Connect(function(dt)
	if scriptUnloaded then return end
	camera = Workspace.CurrentCamera
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local now = os.clock()
	if root and now - lastPvpScan >= 0.12 then
		lastPvpScan = now
		currentPvpTarget = getClosestPvpTarget(root)
	end
	if state.camAimbot and camera and currentPvpTarget and currentPvpTarget.Parent then
		local cf = CFrame.new(camera.CFrame.Position, currentPvpTarget.Position)
		camera.CFrame = camera.CFrame:Lerp(cf, math.clamp(state.pvpSmoothness * dt * 60, 0, 1))
	end
end))

if hookmetamethod and getnamecallmethod then
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
		local method = getnamecallmethod()
		if not scriptUnloaded and state.silentAim and currentPvpTarget and currentPvpTarget.Parent and (method == "FireServer" or method == "InvokeServer") then
			local n = self.Name
			if not (string.find(n, "Analytics", 1, true) or string.find(n, "Ping", 1, true) or string.find(n, "Telemetry", 1, true) or n == "Location") then
				local args = { ... }
				local cam = Workspace.CurrentCamera
				local mod = false
				local tPos = currentPvpTarget.Position
				for i = 1, #args do
					local v, t = args[i], typeof(args[i])
					if t == "CFrame" then args[i] = CFrame.new(v.Position, tPos); mod = true
					elseif t == "Vector3" then
						if cam and v.Magnitude > 0.5 and v.Magnitude < 1.5 then args[i] = (tPos - cam.CFrame.Position).Unit; mod = true
						elseif v.Magnitude > 5 then args[i] = tPos; mod = true end
					end
				end
				if mod then return oldNamecall(self, table.unpack(args)) end
			end
		end
		return oldNamecall(self, ...)
	end)
end

local attackPartsCache = {}
trackConn(RunService.Heartbeat:Connect(function()
	if scriptUnloaded then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not root or not hum or hum.Health <= 0 then return end

	-- ماء
	if state.walkOnWater then
		local waterPart = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Water")
		local waterY = (waterPart and waterPart:IsA("BasePart")) and (waterPart.Position.Y + waterPart.Size.Y * 0.5) or 0
		if root.Position.Y <= waterY + 6 then
			waterPlatform.CanCollide = true
			waterPlatform.Position = Vector3.new(root.Position.X, waterY - 0.5, root.Position.Z)
		else
			waterPlatform.CanCollide = false
		end
	else
		waterPlatform.CanCollide = false
	end

	-- قارب (مخفف)
	if state.boatSpeedEnabled then
		local seat = hum.SeatPart
		if not seat or not seat.Parent then
			local now = os.clock()
			if now - lastBoatScan >= 0.5 then
				lastBoatScan = now
				cachedBoatSeat, cachedBoatModel = nil, nil
				local boats = Workspace:FindFirstChild("Boats")
				if boats then
					for _, m in ipairs(boats:GetChildren()) do
						local s = m:FindFirstChildWhichIsA("VehicleSeat", true) or m:FindFirstChildWhichIsA("Seat", true)
						local p = m.PrimaryPart or s
						if s and p and (p.Position - root.Position).Magnitude <= 30 then
							cachedBoatSeat, cachedBoatModel = s, m; break
						end
					end
				end
			end
			seat = cachedBoatSeat
		end
		if seat and seat:IsA("VehicleSeat") then
			local cap = math.clamp(state.boatSpeed, 0, MAX_BOAT_SPEED)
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

	-- هجوم
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool or not (state.fastAttack or state.autoProximity) then return end
	local now = os.clock()
	if now - lastAttack < state.attackDelay then return end

	local enemies = Workspace:FindFirstChild("Enemies")
	if not enemies then return end
	local targets = {}
	for _, m in ipairs(enemies:GetChildren()) do
		local eHum = m:FindFirstChildOfClass("Humanoid")
		local hrp = m:FindFirstChild("HumanoidRootPart")
		if eHum and hrp and eHum.Health > 0 then
			local d = (hrp.Position - root.Position).Magnitude
			if d <= state.attackRange then targets[#targets + 1] = { m, hrp, d } end
		end
	end
	if #targets == 0 then return end
	lastAttack = now
	table.sort(targets, function(a, b) return a[3] < b[3] end)
	targetIndex = (targetIndex % math.min(#targets, state.maxTargets)) + 1
	local focus = state.multiTarget and targets[targetIndex] or targets[1]

	if state.autoFace and focus then
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(focus[2].Position.X, root.Position.Y, focus[2].Position.Z))
	end

	local net = ReplicatedStorage:FindFirstChild("Modules")
	net = net and net:FindFirstChild("Net")
	if net then
		local regAtk = net:FindFirstChild("RE/RegisterAttack")
		local regHit = net:FindFirstChild("RE/RegisterHit")
		if regAtk then pcall(function() regAtk:FireServer(0) end) end
		if regHit then
			table.clear(attackPartsCache)
			local limit = math.min(#targets, state.maxTargets)
			for i = 1, limit do attackPartsCache[i] = { targets[i][1], targets[i][2] } end
			if state.multiTarget then
				for i = 1, limit do pcall(function() regHit:FireServer(targets[i][2], attackPartsCache) end) end
			else
				pcall(function() regHit:FireServer(focus[2], { { focus[1], focus[2] } }) end)
			end
		end
	end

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
	pcall(function() tool:Activate() end)
end))

local function unloadScript()
	if scriptUnloaded then return end
	scriptUnloaded = true
	for k in pairs(state) do if type(state[k]) == "boolean" then state[k] = false end end
	slidingSpeed, dragging, currentPvpTarget = false, false, nil
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	table.clear(connections)
	pcall(function() waterPlatform:Destroy() end)
	pcall(function() screenGui:Destroy() end)
end

bindClick(unloadBtn, function() confirmFrame.Visible = true; refreshTabs() end)
bindClick(yasBtn, unloadScript)
bindClick(noBtn, function() confirmFrame.Visible = false; refreshTabs() end)
