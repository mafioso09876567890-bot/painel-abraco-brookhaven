
        -- COMER só inicia outra porção depois da conclusão; durante uma cena
        -- em andamento, um toque extra não reinicia nem duplica a animação.
        if not sceneComplete then return end
        animationStart = os.clock()
        sceneComplete = false
        for _, entry in ipairs(foodParts) do
            if entry.part and entry.part.Parent then entry.part.Transparency = 0 end
        end
        if brothPart and brothPart.Parent then brothPart.Transparency = 0 end
        status.Text = "Nova porção · só você vê"
        if not renderConnection and renderCallback then
            renderConnection = RunService.RenderStepped:Connect(renderCallback)
        end
        return
    end

    if not workspace.CurrentCamera then
        status.Text = "Câmera indisponível"
        return
    end

    local cameraOK = pcall(function()
        savedCameraMode = player.CameraMode
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    end)
    if not cameraOK then
        if savedCameraMode ~= nil then pcall(function() player.CameraMode = savedCameraMode end) end
        savedCameraMode = nil
        status.Text = "Câmera indisponível"
        return
    end

    local character = player.Character
    local rightColor = limbColor(character, { "RightHand", "RightLowerArm", "Right Arm" }, Color3.fromRGB(220, 184, 148))
    local leftColor = limbColor(character, { "LeftHand", "LeftLowerArm", "Left Arm" }, rightColor)
    local white = Color3.fromRGB(250, 250, 246)
    local orange = Color3.fromRGB(235, 132, 43)
    local green = Color3.fromRGB(82, 169, 92)
    local brothColor = Color3.fromRGB(221, 161, 83)
    local brown = Color3.fromRGB(112, 72, 42)
    local bowlParts = {}
    foodParts = {}

    local bowlPose = CFrame.new(CONFIG.bowlBase)
    local function addBowlPart(name, size, color, localOffset)
        local part = addPart(name, size, color, CFrame.new(), 0)
        if part then table.insert(bowlParts, { part = part, offset = localOffset }) end
        return part
    end
    -- Tigela quadrada branca: as peças seguem o mesmo pivô ao inclinar.
    addBowlPart("Tigela_base", Vector3.new(1.18, 0.12, 1.18), white, CFrame.new(0, 0, 0))
    addBowlPart("Tigela_parede_frente", Vector3.new(1.18, 0.24, 0.09), white, CFrame.new(0, 0.16, -0.545))
    addBowlPart("Tigela_parede_fundo", Vector3.new(1.18, 0.24, 0.09), white, CFrame.new(0, 0.16, 0.545))
    addBowlPart("Tigela_parede_esquerda", Vector3.new(0.09, 0.24, 1.0), white, CFrame.new(-0.545, 0.16, 0))
    addBowlPart("Tigela_parede_direita", Vector3.new(0.09, 0.24, 1.0), white, CFrame.new(0.545, 0.16, 0))
    brothPart = addBowlPart("Caldo", Vector3.new(0.86, 0.025, 0.86), brothColor, CFrame.new(0, 0.075, 0))

    local food = {
        { -0.33, 0.16, -0.23, orange }, { -0.05, 0.16, -0.23, green },
        {  0.23, 0.16, -0.23, orange }, { -0.33, 0.16,  0.06, green },
        { -0.05, 0.16,  0.06, orange }, {  0.23, 0.16,  0.06, green },
        { -0.33, 0.16,  0.29, orange }, { -0.05, 0.16,  0.29, green },
    }
    for index, item in ipairs(food) do
        local offset = CFrame.new(item[1], item[2], item[3])
        local part = addPart("Cubinho_" .. index, Vector3.new(0.14, 0.14, 0.14), item[4], CFrame.new(), 0)
        if part then table.insert(foodParts, { part = part, offset = offset, color = item[4] }) end
    end

    local rightArm = addPart("Braco_direito", Vector3.new(0.31, 0.32, 0.88), rightColor, CFrame.new())
    local rightHand = addPart("Mao_direita", Vector3.new(0.28, 0.25, 0.32), rightColor, CFrame.new())
    local leftArm = addPart("Braco_esquerdo", Vector3.new(0.31, 0.32, 0.88), leftColor, CFrame.new())
    local leftHand = addPart("Mao_esquerda", Vector3.new(0.29, 0.25, 0.30), leftColor, CFrame.new())
    local chopstickA = addPart("Hashi_1", Vector3.new(0.045, 0.045, 0.82), brown, CFrame.new())
    local chopstickB = addPart("Hashi_2", Vector3.new(0.045, 0.045, 0.82), brown, CFrame.new())
    local carriedCube = addPart("Cubinho_em_movimento", Vector3.new(0.13, 0.13, 0.13), orange, CFrame.new(), 1)
    dynamic = {
        rightArm = rightArm, rightHand = rightHand, leftArm = leftArm, leftHand = leftHand,
        chopstickA = chopstickA, chopstickB = chopstickB, carriedCube = carriedCube,
    }
    animationStart = os.clock()
    sceneComplete = false
    active = true
    status.Text = "Comendo · porção finita"

    renderCallback = function()
        if not active then return end
        local camera = workspace.CurrentCamera
        if not camera then return end

        local elapsed = math.max(0, os.clock() - animationStart)
        local finished = elapsed >= CONFIG.totalDuration
        local biteDuration = CONFIG.biteDuration
        local biteIndex = math.min(CONFIG.cubeCount, math.floor(elapsed / biteDuration) + 1)
        local biteT = elapsed - (biteIndex - 1) * biteDuration
        local drinkStart = biteDuration * CONFIG.cubeCount
        local drinking = elapsed >= drinkStart and elapsed < drinkStart + CONFIG.drinkDuration
        local settling = elapsed >= drinkStart + CONFIG.drinkDuration and not finished
        local bowlLift, bowlTilt = 0, 0

        if drinking then
            local p = ease((elapsed - drinkStart) / CONFIG.drinkDuration)
            bowlLift = CONFIG.drinkLift * p
            bowlTilt = CONFIG.drinkTilt * p
            if brothPart and brothPart.Parent then brothPart.Transparency = math.clamp(p * 1.08, 0, 1) end
        elseif settling then
            local p = ease((elapsed - drinkStart - CONFIG.drinkDuration) / CONFIG.settleDuration)
            bowlLift = CONFIG.drinkLift * (1 - p)
            bowlTilt = CONFIG.drinkTilt * (1 - p)
        elseif finished then
            bowlLift, bowlTilt = 0, 0
            if brothPart and brothPart.Parent then brothPart.Transparency = 1 end
        end
        bowlPose = CFrame.new(CONFIG.bowlBase + Vector3.new(0, bowlLift, 0)) * CFrame.Angles(bowlTilt, 0, 0)
        for _, entry in ipairs(bowlParts) do
            safeSetCFrame(entry.part, camera, bowlPose * entry.offset)
        end

        -- Cada cubo é removido uma única vez, com fade durante a mordida.
        for index, entry in ipairs(foodParts) do
            local alpha = 0
            if index < biteIndex then
                alpha = 1
            elseif index == biteIndex and not drinking and not settling and not finished then
                local fadeStart = CONFIG.anticipation + CONFIG.reach + CONFIG.liftToMouth * 0.55
                if biteT > fadeStart then
                    alpha = ease((biteT - fadeStart) / math.max(0.12, CONFIG.liftToMouth * 0.45 + CONFIG.mouthPause))
                end
            elseif finished or drinking or settling then
                alpha = 1
            end
            if entry.part and entry.part.Parent then
                entry.part.Transparency = alpha
                safeSetCFrame(entry.part, camera, bowlPose * entry.offset)
            end
        end

       