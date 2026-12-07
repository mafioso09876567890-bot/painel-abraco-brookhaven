        local finished = elapsed >= CONFIG.totalDuration
        local biteDuration = CONFIG.biteDuration
        local biteIndex = math.min(CONFIG.cubeCount, math.floor(elapsed / biteDuration) + 1)
        local biteT = elapsed - (biteIndex - 1) * biteDuration
        local drinkStart = biteDuration * CONFIG.cubeCount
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
            local rootCF = sceneRoot.CFrame
            local moveIn = ease(math.clamp(packT / 0.18, 0, 1))
            local moveOut = ease(math.clamp((packT - 0.82) / 0.18, 0, 1))
            local move = moveIn * (1 - moveOut)
            local bagCF = rootCF * (CFrame.new(0, 0.12, 0.62):Lerp(CFrame.new(0.62, 0.05, -1.15), move))
            local open = ease(math.clamp((packT - 0.20) / 0.18, 0, 1)) * (1 - ease(math.clamp((packT - 0.70) / 0.14, 0, 1)))
            backpackParts.shell.CFrame = bagCF
            backpackParts.shell.Transparency = avatarView and 0 or 1
            if backpackOpening then backpackOpening.CFrame = bagCF * CFrame.new(0, -0.02, -0.255); backpackOpening.Transparency = avatarView and 0 or 1 end
            if backpackFlap then
                backpackFlap.CFrame = bagCF * CFrame.new(0, 0.48, -0.25) * CFrame.Angles(-open * 1.15, 0, 0)
                backpackFlap.Transparency = avatarView and 0 or 1
            end
            if packing or finished then
                local bowlTarget = rootCF * CFrame.new(0.62, 0.05, -1.36)
                local bowlMove = ease(math.clamp((packT - 0.34) / 0.34, 0, 1))
                local bowlFrom = avatarView and (sceneHead.CFrame * CFrame.new(bowlPose.Position * 0.55) * bowlPose.Rotation) or (camera.CFrame * bowlPose)
                carriedBowlPose = bowlFrom:Lerp(bowlTarget, bowlMove)
                for _, entry in ipairs(bowlParts) do
                    if entry.part and entry.part.Parent then
                        entry.part.CFrame = carriedBowlPose * entry.offset
                        entry.part.Transparency = (entry.part == brothPart or packT > 0.72) and 1 or 0
                    end
                end
                if packT > 0.72 then
                    for _, entry in ipairs(foodParts) do if entry.part then entry.part.Transparency = 1 end end
                end
            end
        end

