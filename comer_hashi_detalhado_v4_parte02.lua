        eatAnimation, eatAnimationTrack = animation, loadedTrack
    else
        if loadedTrack then pcall(function() loadedTrack:Destroy() end) end
        if animation then pcall(function() animation:Destroy() end) end
    end
end

local function setEatAnimationPlaying(shouldPlay)
    local track = eatAnimationTrack
    if not track or eatAnimationPlaying == shouldPlay then return end
    local ok = pcall(function()
        if shouldPlay then
            -- Baixo peso e fade curto para não tomar o controle das poses do jogo.
            track:Play(0.15, 0.35, 1)
        else
            track:Stop(0.12)
        end
    end)
    -- Se Play falhar, não deixe a flag suprimir a pose manual dos ombros.
    eatAnimationPlaying = shouldPlay and ok or false
end

local function keepConnection(connection)
    table.insert(connections, connection)
    return connection
end

local function disconnectAll()
    for _, connection in ipairs(connections) do
        pcall(function() connection:Disconnect() end)
    end
    table.clear(connections)
end

local function destroySceneParts()
    for _, part in ipairs(sceneParts) do
        pcall(function() part:Destroy() end)
    end
    table.clear(sceneParts)
    table.clear(staticParts)
    table.clear(dynamic)
end

local function stopScene()
    active = false
    stopEatAnimation()
    if renderConnection then renderConnection:Disconnect() renderConnection = nil end
    renderCallback = nil
    destroySceneParts()
    for _, joint in ipairs(shoulderJoints) do
        if joint.motor and joint.motor.Parent then
            pcall(function() joint.motor.Transform = joint.transform end)
        end
    end
    table.clear(shoulderJoints)
    sceneCharacter, sceneHead, sceneRoot = nil, nil, nil
    table.clear(backpackParts)
    table.clear(backpackPartOffsets)
    backpackFlap, backpackOpening = nil, nil
    if savedCameraMode ~= nil then
        pcall(function() player.CameraMode = savedCameraMode end)
        savedCameraMode = nil
    end
    if savedCameraMinZoom ~= nil then
        pcall(function() player.CameraMinZoomDistance = savedCameraMinZoom end)
        savedCameraMinZoom = nil
    end
end

local function shutdown()
    if closing then return end
    closing = true
    stopScene()
    disconnectAll()
end

local function addPart(name, size, color, offset, transparency)
    local part
    local ok = pcall(function()
        part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Color = color
        part.Material = Enum.Material.SmoothPlastic
        part.Anchored = true
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.CastShadow = false
        part.Massless = true
        part.TopSurface = Enum.SurfaceType.Smooth
        part.BottomSurface = Enum.SurfaceType.Smooth
        part.Transparency = transparency or 0
        part.CFrame = offset
        part.Parent = workspace.CurrentCamera
        if not part.Parent then error("Camera indisponivel") end
        table.insert(sceneParts, part)
    end)
    if not ok then
        if part then pcall(function() part:Destroy() end) end
        return nil
    end
