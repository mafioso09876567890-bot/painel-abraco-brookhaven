 local homeHand = Vector3.new(0.72, -0.70, -2.55)
        local homeArm = Vector3.new(0.70, -0.75, -2.85)
        local mouthPos = Vector3.new(0.20, -0.18, -1.95)
        local handPos, armPos
        local chopstickTarget = nil
        if finished then
            handPos, armPos = homeHand, homeArm
            chopstickTarget = handPos + Vector3.new(0, 0, -0.65)
            if dynamic.carriedCube then dynamic.carriedCube.Transparency = 1 end
            if not sceneComplete then
                sceneComplete = true
                status.Text = "Porção vazia · COMER reinicia"
            end
        elseif drinking or settling then
            local p = drinking and ease((elapsed - drinkStart) / CONFIG.drinkDuration) or (1 - ease((elapsed - drinkStart - CONFIG.drinkDuration) / CONFIG.settleDuration))
            handPos = homeHand:Lerp(Vector3.new(0.15, -0.50 + CONFIG.drinkLift * p, -2.38), p)
            armPos = homeArm:Lerp(Vector3.new(0.18, -0.58 + CONFIG.drinkLift * p, -2.70), p)
            chopstickTarget = handPos + Vector3.new(0, 0, -0.65)
            if dynamic.carriedCube then dynamic.carriedCube.Transparency = 1 end
        else
            local picked = foodParts[biteIndex]
            local pickPos = (bowlPose * (picked and picked.offset or CFrame.new(0, 0.16, 0))).Position + Vector3.new(0, 0.11, 0)
            local t = biteT
            local a, r, l, pause = CONFIG.anticipation, CONFIG.reach, CONFIG.liftToMouth, CONFIG.mouthPause
            local anticipationPos = homeHand + Vector3.new(-0.04, 0.07, 0.02)
            if t < a then
                handPos = homeHand:Lerp(anticipationPos, segment(t, a))
            elseif t < a + r then
                handPos = anticipationPos:Lerp(pickPos, segment(t - a, r))
            elseif t < a + r + l then
                handPos = pickPos:Lerp(mouthPos, segment(t - a - r, l))
            elseif t < a + r + l + pause then
                handPos = mouthPos + Vector3.new(0, math.sin((t - a - r - l) * 18) * 0.012, 0)
            else
                handPos = mouthPos:Lerp(homeHand, segment(t - a - r - l - pause, CONFIG.returnHand))
            end
            armPos = homeArm:Lerp(handPos + Vector3.new(-0.02, -0.05, -0.28), 0.72)
            if t < a + r then
                chopstickTarget = pickPos
            elseif t < a + r + l + pause then
                chopstickTarget = mouthPos
            else
                chopstickTarget = handPos + Vector3.new(0, 0, -0.65)
            end
            local fadeStart = a + r + l * 0.55
            local carryTransparency = 1
            if t >= a + r then
                local carryPos = pickPos:Lerp(mouthPos, ease((t - a - r) / math.max(l, 0.01)))
                safeSetCFrame(dynamic.carriedCube, camera, CFrame.new(carryPos))
                carryTransparency = math.clamp((t - fadeStart) / math.max(0.1, l * 0.45 + pause), 0, 1)
                if picked and picked.color and dynamic.carriedCube then dynamic.carriedCube.Color = picked.color end
            end
            if dynamic.carriedCube then dynamic.carriedCube.Transparency = carryTransparency end
        end

        safeSetCFrame(dynamic.rightArm, camera, CFrame.new(armPos) * CFrame.Angles(-0.18, 0, -0.16))
        safeSetCFrame(dynamic.rightHand, camera, CFrame.new(handPos))
        local leftHandPos, leftArmPos
        if drinking or settling then
            local p = drinking and ease((elapsed - drinkStart) / CONFIG.drinkDuration) or (1 - ease((elapsed - drinkStart - CONFIG.drinkDuration) / CONFIG.settleDuration))
            leftHandPos = Vector3.new(-0.55, -0.78 + CONFIG.drinkLift * p, -2.72):Lerp(Vector3.new(-0.35, -0.48 + CONFIG.drinkLift * p, -2.48), p)
            leftArmPos = Vector3.new(-0.74, -0.78, -2.95):Lerp(Vector3.new(-0.50, -0.60 + CONFIG.drinkLift * p, -2.75), p)
        else
            leftHandPos = Vector3.new(-0.56, -0.82, -2.78)
            leftArmPos = Vector3.new(-0.74, -0.78, -2.95)
        end
        safeSetCFrame(dynamic.leftArm, camera, CFrame.new(leftArmPos) * CFrame.Angles(-0.12, 0, 0.12))
        safeSetCFrame(dynamic.leftHand, camera, CFrame.new(leftHandPos))

        local stickTarget = chopstickTarget or (handPos + Vector3.new(0, 0, -0.65))
        local stickDirection = stickTarget - handPos
        local stickLength = math.max(0.15, stickDirection.Magnitude)
        local stickMid = handPos + stickDirection * 0.5
        local stickFrame = CFrame.lookAt(stickMid, stickTarget)
        if dynamic.chopstickA then dynamic.chopstickA.Size = Vector3.new(0.045, 0.045, stickLength) end
        if dynamic.chopstickB then dynamic.chopstickB.Size = Vector3.new(0.045, 0.045, stickLength) end
        safeSetCFrame(dynamic.chopstickA, camera, stickFrame * CFrame.new(-0.055, 0, 0))
        safeSetCFrame(dynamic.chopstickB, camera, stickFrame * CFrame.new(0.055, 0, 0))
    end
    renderConnection = RunService.RenderStepped:Connect(renderCallback)
end

keepConnection(eatButton.Activated:Connect(startScene))
keepConnection(stopButton.Activated:Connect(function()
    stopScene()
    status.Text = "Desligada · só você vê"
end))

-- Arrastar o painel pelo cabeçalho, sem capturar os controles de jogo.
do
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    keepConnection(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = panel.Position
            dragInput = input
        end
    end))

    keepConnection(header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    keepConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end))

    keepConnection(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

keepConnection(player.CharacterAdded:Connect(function()
    if active then
        stopScene()
        status.Text = "Desligada · respawn seguro"
    end
end))

keepConnection(gui.Destroying:Connect(shutdown))

-- Garante a limpeza mesmo se o objeto for removido de outra forma.
keepConnection(gui.AncestryChanged:Connect(function(_, parent)
    if parent == nil then shutdown() end
end))
