local Players = game:GetService("Players")

local remote = Instance.new("RemoteEvent")
remote.Name = "Attack"
remote.Parent = game.ReplicatedStorage

local COOLDOWN, RANGE, DAMAGE = 0.25, 10, 5
local last = {}

remote.OnServerEvent:Connect(function(player)
	local now = os.clock()
	if now - (last[player] or 0) < COOLDOWN then return end
	last[player] = now

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local me = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not me or me.Health <= 0 then return end

	for _, model in workspace:GetChildren() do
		local hum = model:FindFirstChildOfClass("Humanoid")
		local target = model:FindFirstChild("HumanoidRootPart")
		if model ~= char and hum and target
			and (target.Position - root.Position).Magnitude <= RANGE then
			hum:TakeDamage(DAMAGE)
		end
	end
end)

Players.PlayerRemoving:Connect(function(p) last[p] = nil end)
