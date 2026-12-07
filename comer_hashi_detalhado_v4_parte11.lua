        if dynamic.chopstickB then dynamic.chopstickB.Transparency = (packing or finished) and 1 or 0 end
        safeSetCFrame(dynamic.chopstickA, camera, stickFrame * CFrame.new(-0.055, 0, 0))
        safeSetCFrame(dynamic.chopstickB, camera, stickFrame * CFrame.new(0.055, 0, 0))
    end
    renderConnection = RunService.RenderStepped:Connect(renderCallback)
end

keepConnection(eatButton.Activated:Connect(startScene))
keepConnection(viewButton.Activated:Connect(function()
    avatarView = not avatarView
    viewButton.Text = avatarView and "VISÃO: AVATAR" or "VISÃO: 1ª PESSOA"
    if active then
        pcall(function()
            player.CameraMode = avatarView and Enum.CameraMode.Classic or Enum.CameraMode.LockFirstPerson
            player.CameraMinZoomDistance = avatarView and math.max(8, savedCameraMinZoom or 8) or (savedCameraMinZoom or 0.5)
        end)
        status.Text = avatarView and "Avatar visível · só você vê" or "Primeira pessoa · só você vê"
    end
end))
keepConnection(stopButton.Activated:Connect(function()
    stopScene()
    status.Text = "Desligada · só você vê"
end))

-- Arrastar o painel pelo cabeçalho, sem capturar os controles de jogo.
do
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    keepConnection(header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = panel.Position
            dragInput = input
        end
    end))

    keepConnection(header.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end))

    keepConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end))

    keepConnection(UserInputService.InputEnded:Connect(function(input)
        if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

keepConnection(player.CharacterAdded:Connect(function()
    if active then
        stopScene()
        status.Text = "Desligada · respawn seguro"
    end
end))

keepConnection(gui.Destroying:Connect(shutdown))

-- Garante a limpeza mesmo se o objeto for removido de outra forma.
keepConnection(gui.AncestryChanged:Connect(function(_, parent)
    if parent == nil then shutdown() end
end))
