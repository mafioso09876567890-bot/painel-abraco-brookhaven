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
        -- Só toca durante os ciclos de mordida; silencia ao beber, guardar,
        -- concluir ou em qualquer trecho fora da alimentação.
        setEatAnimationPlaying(elapsed < drinkStart and not finished)
        local drinking = elapsed >= drinkStart and elapsed < drinkStart + CONFIG.drinkDuration
        local settling = elapsed >= drinkStart + CONFIG.drinkDuration and elapsed < CONFIG.packStart
        local packing = elapsed >= CONFIG.packStart and not finished
        local packT = packing and math.clamp((elapsed - CONFIG.packStart) / CONFIG.packDuration, 0, 1) or (finished and 1 or 0)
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

        -- Mochila local: sai das costas, abre, recebe a tigela e volta fechada.
        local carriedBowlPose = nil
        if sceneRoot and backpackParts.shell then
            -- A câmera ancora toda a coreografia: a mochila parte atrás/ao lado do ombro,
            -- cruza para a frente, abre, recebe a tigela e volta para fora do enquadramento.
            -- Surge pela borda esquerda, como se viesse do ombro/costas,
            -- evitando nascer atrás do plano da câmera e atravessá-la.
            local backPose = CFrame.new(-1.55, -0.10, -1.05) * CFrame.Angles(0, math.rad(-22), math.rad(-12))
