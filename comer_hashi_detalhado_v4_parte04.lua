CONFIG.biteDuration = CONFIG.anticipation + CONFIG.reach + CONFIG.liftToMouth + CONFIG.mouthPause + CONFIG.returnHand
CONFIG.packDuration = 4.2
CONFIG.packStart = CONFIG.biteDuration * CONFIG.cubeCount + CONFIG.drinkDuration + CONFIG.settleDuration
CONFIG.totalDuration = CONFIG.packStart + CONFIG.packDuration

local function ease(value)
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
    -- Cada nova execução começa em primeira pessoa; a alternância para avatar
    -- continua disponível depois que a cena já estiver rodando.
    avatarView = false
    viewButton.Text = "VISÃO: 1ª PESSOA"
    local cameraOK = pcall(function()
        savedCameraMode = player.CameraMode
        savedCameraMinZoom = player.CameraMinZoomDistance
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    end)
    if not cameraOK then
        if savedCameraMode ~= nil then pcall(function() player.CameraMode = savedCameraMode end) end
