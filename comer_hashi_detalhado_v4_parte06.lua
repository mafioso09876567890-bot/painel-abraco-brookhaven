    if backpackFlap then table.insert(backpackParts, backpackFlap) end
    if backpackOpening then table.insert(backpackParts, backpackOpening) end
    for _, bagPart in ipairs(backpackParts) do bagPart.Transparency = 0 end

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
    local ceramicTrim = Color3.fromRGB(220, 99, 67)
    addBowlPart("Borda_frontal_colorida", Vector3.new(1.18, 0.045, 0.035), ceramicTrim, CFrame.new(0, 0.285, -0.55))
    addBowlPart("Borda_traseira_colorida", Vector3.new(1.18, 0.045, 0.035), ceramicTrim, CFrame.new(0, 0.285, 0.55))
    addBowlPart("Borda_esquerda_colorida", Vector3.new(0.035, 0.045, 1.04), ceramicTrim, CFrame.new(-0.55, 0.285, 0))
    addBowlPart("Borda_direita_colorida", Vector3.new(0.035, 0.045, 1.04), ceramicTrim, CFrame.new(0.55, 0.285, 0))
    addBowlPart("Pe_base_tigela", Vector3.new(0.72, 0.07, 0.72), Color3.fromRGB(225, 225, 218), CFrame.new(0, -0.085, 0))
    brothPart = addBowlPart("Caldo", Vector3.new(0.86, 0.025, 0.86), brothColor, CFrame.new(0, 0.075, 0))

    local food = {
        { -0.33, 0.16, -0.23, orange }, { -0.05, 0.16, -0.23, green },
        {  0.23, 0.16, -0.23, orange }, { -0.33, 0.16,  0.06, green },
        { -0.05, 0.16,  0.06, orange }, {  0.23, 0.16,  0.06, green },
        { -0.33, 0.16,  0.29, orange }, { -0.05, 0.16,  0.29, green },
    }
    for index, item in ipairs(food) do
        local offset = CFrame.new(item[1], item[2], item[3])
        local part = addPart("Comida_em_pedacos_" .. index, Vector3.new(0.16, 0.12, 0.15), item[4], CFrame.new(), 0)
        if part then
            part.Shape = Enum.PartType.Ball
            table.insert(foodParts, { part = part, offset = offset, color = item[4] })
        end
    end

    local rightArm = addPart("Braco_direito", Vector3.new(0.31, 0.32, 0.88), rightColor, CFrame.new())
    local rightHand = addPart("Mao_direita", Vector3.new(0.28, 0.25, 0.32), rightColor, CFrame.new())
    local leftArm = addPart("Braco_esquerdo", Vector3.new(0.31, 0.32, 0.88), leftColor, CFrame.new())
    local leftHand = addPart("Mao_esquerda", Vector3.new(0.29, 0.25, 0.30), leftColor, CFrame.new())
    local chopstickA = addPart("Hashi_1", Vector3.new(0.045, 0.045, 0.82), brown, CFrame.new())
    local chopstickB = addPart("Hashi_2", Vector3.new(0.045, 0.045, 0.82), brown, CFrame.new())
