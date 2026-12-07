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
                    entry.part.CFrame = carriedBowlPose * entry.offset
                else
                    safeSetCFrame(entry.part, camera, bowlPose * entry.offset)
                end
            end
        end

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
                status.Text = "Tigela guardada · COMER reinicia"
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
