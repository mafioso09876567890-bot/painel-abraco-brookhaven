                local carryPos = pickPos:Lerp(mouthPos, ease((t - a - r) / math.max(l, 0.01)))
                safeSetCFrame(dynamic.carriedCube, camera, CFrame.new(carryPos))
                carryTransparency = math.clamp((t - fadeStart) / math.max(0.1, l * 0.45 + pause), 0, 1)
                if picked and picked.color and dynamic.carriedCube then dynamic.carriedCube.Color = picked.color end
            end
            if dynamic.carriedCube then dynamic.carriedCube.Transparency = carryTransparency end
        end

        if packing then
            local p = ease(math.clamp((packT - 0.10) / 0.62, 0, 1))
            handPos = homeHand:Lerp(Vector3.new(0.52, -0.40, -1.35), p)
            armPos = homeArm:Lerp(Vector3.new(0.48, -0.55, -1.58), p)
        end
        safeSetCFrame(dynamic.rightArm, camera, CFrame.new(armPos) * CFrame.Angles(-0.18, 0, -0.16))
        safeSetCFrame(dynamic.rightHand, camera, CFrame.new(handPos))
        local fakeLimbTransparency = (avatarView or finished) and 1 or 0
        for _, limb in ipairs({dynamic.rightArm, dynamic.rightHand, dynamic.leftArm, dynamic.leftHand}) do
            if limb then limb.Transparency = fakeLimbTransparency end
        end
        for _, joint in ipairs(shoulderJoints) do
            if joint.motor and joint.motor.Parent then
                local raise = math.clamp((homeArm.Y - armPos.Y) * 0.55 + (homeArm.Z - armPos.Z) * 0.16, -0.5, 0.8)
                local reachForward = math.clamp((homeHand.Z - handPos.Z) * 0.18, -0.2, 0.55)
                local side = joint.side == "right" and -1 or 1
                pcall(function()
                    joint.motor.Transform = joint.transform * CFrame.Angles(-raise - reachForward, 0, side * (raise * 0.25))
                end)
            end
        end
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
        if dynamic.chopstickA then dynamic.chopstickA.Transparency = (packing or finished) and 1 or 0 end
        if dynamic.chopstickB then dynamic.chopstickB.Transparency = (packing or finished) and 1 or 0 end
        safeSetCFrame(dynamic.chopstickA, camera, stickFrame * CFrame.new(-0.055, 0, 0))
        safeSetCFrame(dynamic.chopstickB, camera, stickFrame * CFrame.new(0.055, 0, 0))
    end
    renderConnection = RunService.RenderStepped:Connect(renderCallback)
end

keepConnection(eatButton.Activated:Connect(startScene))
keepConnection(viewButton.Activated:Connect(function()
    avatarView = not avatarView
