    local brothColor = Color3.fromRGB(221, 161, 83)
    local brown = Color3.fromRGB(112, 72, 42)
    bowlParts = {}
    foodParts = {}
    backpackParts = {}
    local bagColor = Color3.fromRGB(92, 57, 34)
    backpackParts.shell = addPart("Mochila_local", Vector3.new(1.38, 1.24, 0.50), bagColor, CFrame.new(), 0)
    backpackFlap = addPart("Tampa_mochila_local", Vector3.new(1.38, 0.38, 0.12), Color3.fromRGB(125, 83, 48), CFrame.new(), 0)
    backpackOpening = addPart("Abertura_mochila_local", Vector3.new(1.00, 0.66, 0.04), Color3.fromRGB(35, 24, 18), CFrame.new(), 0)
    if backpackParts.shell then table.insert(backpackParts, backpackParts.shell) end
    if backpackFlap then table.insert(backpackParts, backpackFlap) end
    if backpackOpening then table.insert(backpackParts, backpackOpening) end
    for _, bagPart in ipairs(backpackParts) do bagPart.Transparency = avatarView and 0 or 1 end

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
