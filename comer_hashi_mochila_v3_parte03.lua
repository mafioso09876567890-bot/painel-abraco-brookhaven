    value = math.clamp(value, 0, 1)
    return value * value * (3 - 2 * value)
end

local function segment(value, duration)
    return ease(duration > 0 and value / duration or 1)
end

local function safeSetCFrame(part, camera, offset)
    if not part or not part.Parent then return end
    pcall(function()
        if part.Parent ~= camera then part.Parent = camera end
        local origin = (avatarView and sceneHead and sceneHead.Parent) and sceneHead.CFrame or camera.CFrame
        local pose = offset
        if avatarView and sceneHead and sceneHead.Parent then
            pose = CFrame.new(offset.Position * 0.55) * offset.Rotation
        end
        part.CFrame = origin * pose
    end)
end

local function startScene()
    if closing then return end
    if active then
        -- COMER só inicia outra porção depois da conclusão; durante uma cena
        -- em andamento, um toque extra não reinicia nem duplica a animação.
        if not sceneComplete then return end
        animationStart = os.clock()
        sceneComplete = false
        for _, entry in ipairs(foodParts) do
            if entry.part and entry.part.Parent then entry.part.Transparency = 0 end
        end
        for _, entry in ipairs(bowlParts) do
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

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    sceneCharacter = character
    sceneHead = character and character:FindFirstChild("Head")
    sceneRoot = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso"))
    if not character or not sceneHead or not sceneRoot or not humanoid then
        status.Text = "Personagem indisponível"
        return
    end
    local cameraOK = pcall(function()
        savedCameraMode = player.CameraMode
        savedCameraMinZoom = player.CameraMinZoomDistance
        player.CameraMode = avatarView and Enum.CameraMode.Classic or Enum.CameraMode.LockFirstPerson
        if avatarView then player.CameraMinZoomDistance = math.max(8, savedCameraMinZoom) end
    end)
    if not cameraOK then
        if savedCameraMode ~= nil then pcall(function() player.CameraMode = savedCameraMode end) end
        if savedCameraMinZoom ~= nil then pcall(function() player.CameraMinZoomDistance = savedCameraMinZoom end) end
        savedCameraMode, savedCameraMinZoom = nil, nil
        sceneCharacter, sceneHead, sceneRoot = nil, nil, nil
        status.Text = "Câmera indisponível"
        return
    end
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
