local function getCurrentBoat(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")

    local seat = humanoid and humanoid.SeatPart
    if seat and (seat:IsA("VehicleSeat") or seat:IsA("Seat")) then
        local model = seat:FindFirstAncestorOfClass("Model")
        return seat, model
    end

    if not root then return nil, nil end

    local candidateFolders = {
        Workspace:FindFirstChild("Boats"),
        Workspace:FindFirstChild("Vehicles"),
        Workspace
    }

    local bestModel, bestSeat, bestDist = nil, nil, 35
    for _, container in ipairs(candidateFolders) do
        if container then
            for _, obj in ipairs(container:GetChildren()) do
                if obj:IsA("Model") and obj ~= character then
                    local vSeat = obj:FindFirstChildWhichIsA("VehicleSeat", true) or obj:FindFirstChildWhichIsA("Seat", true)
                    local anchor = obj.PrimaryPart or vSeat or obj:FindFirstChildWhichIsA("BasePart", true)
                    if vSeat and anchor then
                        local dist = (anchor.Position - root.Position).Magnitude
                        if dist < bestDist then
                            bestDist = dist
                            bestSeat = vSeat
                            bestModel = obj
                        end
                    end
                end
            end
        end
    end

    return bestSeat, bestModel
end

local function getBoatVelocity(seat, boat, root)
    local parts = {}
    if boat then
        for _, d in ipairs(boat:GetDescendants()) do
            if d:IsA("BasePart") and not d.Anchored then
                table.insert(parts, d)
            end
        end
    end
    if #parts == 0 and seat then
        table.insert(parts, seat)
    end
    if #parts == 0 and root then
        table.insert(parts, root)
    end

    local maxSpeed = 0
    for _, p in ipairs(parts) do
        local v = p.AssemblyLinearVelocity
        local horiz = Vector3.new(v.X, 0, v.Z).Magnitude
        if horiz > maxSpeed then
            maxSpeed = horiz
        end
    end

    return maxSpeed, parts
end

local function updateBoatSpeed(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local seat, boat = getCurrentBoat(character)
    if not seat and not boat then
        speedMeterLabel.Text = "Boat Speed Meter: 0 / 200"
        meterFill.Size = UDim2.new(0, 0, 1, 0)
        return
    end

    local horizSpeed, parts = getBoatVelocity(seat, boat, root)
    local displaySpeed = math.clamp(math.floor(horizSpeed + 0.5), 0, 200)
    speedMeterLabel.Text = string.format("Boat Speed Meter: %d / 200", displaySpeed)
    meterFill.Size = UDim2.new(displaySpeed / 200, 0, 1, 0)

    if not boatSpeedEnabled then return end

    local clampedSpeed = math.clamp(boatSpeed, 0, 200)
    if seat and seat:IsA("VehicleSeat") then
        pcall(function()
            seat.MaxSpeed = clampedSpeed
        end)
    end

    local throttle = 0
    if seat and seat:IsA("VehicleSeat") then
        throttle = (seat.ThrottleFloat ~= 0 and seat.ThrottleFloat) or seat.Throttle
    end

    local moveDir = Vector3.zero
    if math.abs(throttle) > 0.05 and seat then
        local look = seat.CFrame.LookVector
        moveDir = Vector3.new(look.X, 0, look.Z)
        if moveDir.Magnitude > 0.001 then
            moveDir = moveDir.Unit * throttle
        end
    elseif root and root.AssemblyLinearVelocity.Magnitude > 2 then
        local rv = root.AssemblyLinearVelocity
        local horiz = Vector3.new(rv.X, 0, rv.Z)
        if horiz.Magnitude > 0.001 then
            moveDir = horiz.Unit
        end
    end

    if moveDir.Magnitude > 0.01 then
        for _, p in ipairs(parts) do
            pcall(function()
                local curY = p.AssemblyLinearVelocity.Y
                p.AssemblyLinearVelocity = Vector3.new(moveDir.X * clampedSpeed, curY, moveDir.Z * clampedSpeed)
            end)
        end
    end

    if boat then
        for _, obj in ipairs(boat:GetDescendants()) do
            if obj:IsA("BodyVelocity") then
                pcall(function()
                    obj.MaxForce = Vector3.new(1e5, 0, 1e5)
                    if moveDir.Magnitude > 0.01 then
                        obj.Velocity = Vector3.new(moveDir.X * clampedSpeed, obj.Velocity.Y, moveDir.Z * clampedSpeed)
                    end
                end)
            end
        end
    end
end
