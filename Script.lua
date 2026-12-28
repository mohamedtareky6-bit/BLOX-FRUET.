-- مقلل لاج متوسط فعّال (يؤثر على الإضاءة/الظلال/التأثيرات الجديدة دون إعدام الشكل)
local savedRates = {}
local savedEffects = {}
local savedLighting = {}
local antiLagConn = nil

local function trimMediumObject(obj)
    if not obj or not obj.Parent then return end
    if obj:IsA("ParticleEmitter") then
        if savedRates[obj] == nil then
            savedRates[obj] = obj.Rate
        end
        pcall(function()
            -- تخفيف متوسط (~40% من المعدل الأصلي مع إبقاء حد أدنى واضح)
            obj.Rate = math.max(2, math.floor(savedRates[obj] * 0.6))
        end)
    elseif obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
        if savedEffects[obj] == nil then
            savedEffects[obj] = obj.Enabled
        end
        -- في المستوى المتوسط نترك Trail/Beam شغالين ونخفف Fire/Smoke/Sparkles فقط
        if obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") then
            pcall(function() obj.Enabled = false end)
        end
    end
end

local function applyMediumAntiLag(enable)
    if enable then
        -- حفظ إعدادات إضاءة متوسطة قابلة للاسترجاع
        if next(savedLighting) == nil then
            pcall(function()
                savedLighting.GlobalShadows = Lighting.GlobalShadows
                savedLighting.Brightness = Lighting.Brightness
                savedLighting.EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
                savedLighting.EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale
            end)
        end

        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.EnvironmentSpecularScale = 0.25
            Lighting.EnvironmentDiffuseScale = 0.5
        end)

        -- محاولة خفيفة لتقليل جودة الرندر إن سمح المنفذ
        pcall(function()
            local r = settings() and settings():FindFirstChild("Rendering")
            if r and r:FindFirstChild("QualityLevel") then
                if savedLighting.QualityLevel == nil then
                    savedLighting.QualityLevel = r.QualityLevel
                end
                r.QualityLevel = Enum.QualityLevel.Level04
            end
        end)

        -- مسح دفعة واحدة للعناصر الحالية
        for _, obj in ipairs(Workspace:GetDescendants()) do
            trimMediumObject(obj)
        end

        -- مراقبة التأثيرات الجديدة أثناء اللعب (مع احترام Hide Others VFX)
        if not antiLagConn then
            antiLagConn = Workspace.DescendantAdded:Connect(function(obj)
                if not state.antiLagMedium then return end
                if state.hideOthersVfx and shouldHideOthersVfx(obj) then return end
                task.defer(function()
                    trimMediumObject(obj)
                end)
            end)
        end
    else
        if antiLagConn then
            antiLagConn:Disconnect()
            antiLagConn = nil
        end

        for obj, rate in pairs(savedRates) do
            if obj and obj.Parent then
                pcall(function() obj.Rate = rate end)
            end
        end
        table.clear(savedRates)

        for obj, enabled in pairs(savedEffects) do
            if obj and obj.Parent then
                pcall(function() obj.Enabled = enabled end)
            end
        end
        table.clear(savedEffects)

        pcall(function()
            if savedLighting.GlobalShadows ~= nil then Lighting.GlobalShadows = savedLighting.GlobalShadows end
            if savedLighting.Brightness ~= nil then Lighting.Brightness = savedLighting.Brightness end
            if savedLighting.EnvironmentSpecularScale ~= nil then Lighting.EnvironmentSpecularScale = savedLighting.EnvironmentSpecularScale end
            if savedLighting.EnvironmentDiffuseScale ~= nil then Lighting.EnvironmentDiffuseScale = savedLighting.EnvironmentDiffuseScale end
            local r = settings() and settings():FindFirstChild("Rendering")
            if r and r:FindFirstChild("QualityLevel") and savedLighting.QualityLevel ~= nil then
                r.QualityLevel = savedLighting.QualityLevel
            end
        end)
        table.clear(savedLighting)
    end
end
