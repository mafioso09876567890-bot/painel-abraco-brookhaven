        if savedCameraMinZoom ~= nil then pcall(function() player.CameraMinZoomDistance = savedCameraMinZoom end) end
        savedCameraMode, savedCameraMinZoom = nil, nil
        sceneCharacter, sceneHead, sceneRoot = nil, nil, nil
        status.Text = "Câmera indisponível"
        return
    end
    prepareEatAnimation(character, humanoid)
    for _, motor in ipairs(character:GetDescendants()) do
        if motor:IsA("Motor6D") and (motor.Name == "RightShoulder" or motor.Name == "LeftShoulder" or motor.Name == "Right Shoulder" or motor.Name == "Left Shoulder") then
            table.insert(shoulderJoints, { motor = motor, transform = motor.Transform, side = (motor.Name:lower():find("right") and "right" or "left") })
        end
    end

    local rightColor = limbColor(character, { "RightHand", "RightLowerArm", "Right Arm" }, Color3.fromRGB(220, 184, 148))
    local leftColor = limbColor(character, { "LeftHand", "LeftLowerArm", "Left Arm" }, rightColor)
    local white = Color3.fromRGB(250, 250, 246)
    local orange = Color3.fromRGB(235, 132, 43)
    local green = Color3.fromRGB(82, 169, 92)
    local brothColor = Color3.fromRGB(221, 161, 83)
    local brown = Color3.fromRGB(112, 72, 42)
    bowlParts = {}
    foodParts = {}
    backpackParts = {}
    backpackPartOffsets = {}
    local bagColor = Color3.fromRGB(92, 57, 34)
    -- Mochila compacta e detalhada (peças geométricas locais, sem meshes/assets).
    backpackParts.shell = addPart("Mochila_corpo_local", Vector3.new(1.18, 1.12, 0.42), bagColor, CFrame.new(), 0)
    backpackFlap = addPart("Mochila_tampa_local", Vector3.new(1.20, 0.30, 0.12), Color3.fromRGB(139, 91, 51), CFrame.new(), 0)
    backpackOpening = addPart("Mochila_boca_local", Vector3.new(0.88, 0.52, 0.035), Color3.fromRGB(35, 24, 18), CFrame.new(), 0)
    local bagTrim = Color3.fromRGB(190, 139, 80)
    local bagDark = Color3.fromRGB(65, 40, 26)
    local bagDetails = {
        {"Bolso_frontal_local", Vector3.new(0.78, 0.36, 0.10), Color3.fromRGB(111, 69, 39), CFrame.new(0, -0.29, -0.27)},
        {"Costura_bolso_local", Vector3.new(0.82, 0.035, 0.025), bagTrim, CFrame.new(0, -0.10, -0.325)},
        {"Fivela_local", Vector3.new(0.14, 0.17, 0.055), bagTrim, CFrame.new(0, 0.22, -0.34)},
        {"Alca_esquerda_local", Vector3.new(0.16, 0.82, 0.12), bagDark, CFrame.new(-0.48, 0.02, 0.22)},
        {"Alca_direita_local", Vector3.new(0.16, 0.82, 0.12), bagDark, CFrame.new(0.48, 0.02, 0.22)},
        {"Bolso_lateral_esquerdo_local", Vector3.new(0.12, 0.40, 0.30), Color3.fromRGB(100, 62, 36), CFrame.new(-0.59, -0.20, 0)},
        {"Bolso_lateral_direito_local", Vector3.new(0.12, 0.40, 0.30), Color3.fromRGB(100, 62, 36), CFrame.new(0.59, -0.20, 0)},
        {"Tira_vertical_local", Vector3.new(0.08, 0.36, 0.04), bagTrim, CFrame.new(0, -0.30, -0.34)},
    }
    for _, detail in ipairs(bagDetails) do
        local part = addPart(detail[1], detail[2], detail[3], CFrame.new(), 0)
        if part then backpackPartOffsets[part] = detail[4]; table.insert(backpackParts, part) end
    end
    if backpackParts.shell then table.insert(backpackParts, backpackParts.shell) end
