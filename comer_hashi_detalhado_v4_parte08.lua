            local frontPose = CFrame.new(0.42, -0.14, -1.28) * CFrame.Angles(0, math.rad(10), math.rad(5))
            local moveIn = ease(math.clamp(packT / 0.25, 0, 1))
            local moveOut = ease(math.clamp((packT - 0.82) / 0.18, 0, 1))
            local move = moveIn * (1 - moveOut)
            local bagCF = camera.CFrame * backPose:Lerp(frontPose, move)
            local open = ease(math.clamp((packT - 0.24) / 0.20, 0, 1)) * (1 - ease(math.clamp((packT - 0.72) / 0.13, 0, 1)))
            if backpackParts.shell then backpackParts.shell.CFrame = bagCF end
            if backpackOpening then backpackOpening.CFrame = bagCF * CFrame.new(0, -0.02, -0.225) end
            for _, bagPart in ipairs(backpackParts) do
                if bagPart ~= backpackParts.shell then
                    local localOffset = backpackPartOffsets[bagPart]
                    if localOffset then bagPart.CFrame = bagCF * localOffset end
                end
                local bagVisible = (packing or finished) and packT < 0.995
                bagPart.Transparency = bagVisible and 0 or 1
            end
            if backpackFlap then
                backpackFlap.CFrame = bagCF * CFrame.new(0, 0.42, -0.23) * CFrame.Angles(-open * 1.25, 0, 0)
                backpackFlap.Transparency = ((packing or finished) and packT < 0.995) and 0 or 1
            end
            if packing or finished then
                local bowlTarget = camera.CFrame * CFrame.new(0.58, -0.12, -1.48)
                local bowlMove = ease(math.clamp((packT - 0.42) / 0.31, 0, 1))
                local bowlFrom = camera.CFrame * bowlPose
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

        -- Cada cubo é removido uma única vez, com fade durante a mordida.
        for index, entry in ipairs(foodParts) do
            local alpha = 0
            if packing or finished or drinking or settling then
                alpha = 1
            elseif index < biteIndex then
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
                if carriedBowlPose then
