-- Blue Void Hub: versao experimental
-- Funcoes dependem das regras e limitacoes do jogo.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")
local old = guiParent:FindFirstChild("PainelFogoLocal")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PainelFogoLocal"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = guiParent

local orange = Color3.fromRGB(35, 170, 255)
local dark = Color3.fromRGB(5, 12, 28)
local inner = Color3.fromRGB(8, 28, 53)
local light = Color3.fromRGB(220, 242, 255)

local function create(class, properties, parent)
    local object = Instance.new(class)
    for key, value in pairs(properties) do object[key] = value end
    object.Parent = parent
    return object
end
local function corner(object, radius)
    create("UICorner", {CornerRadius = UDim.new(0, radius or 7)}, object)
end
local function stroke(object, color, thickness)
    create("UIStroke", {Color = color or orange, Thickness = thickness or 1}, object)
end
local function text(parent, label, position, size, textSize, color)
    return create("TextLabel", {BackgroundTransparency = 1, Position = position, Size = size,
        Text = label, TextColor3 = color or light, Font = Enum.Font.GothamBold,
        TextSize = textSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, parent)
end
local function button(parent, label, position, size)
    local b = create("TextButton", {Position = position, Size = size, Text = label,
        BackgroundColor3 = inner, TextColor3 = light, Font = Enum.Font.GothamBold,
        TextSize = 11, AutoButtonColor = true, TextTruncate = Enum.TextTruncate.AtEnd}, parent)
    corner(b, 7); stroke(b, Color3.fromRGB(22, 93, 158), 1)
    return b
end

local frame = create("Frame", {Name = "Janela", Size = UDim2.fromOffset(540, 300),
    Position = UDim2.new(0.5, -270, 0.5, -150), BackgroundColor3 = dark, BorderSizePixel = 0}, gui)
corner(frame, 12); stroke(frame, orange, 2)
-- Escala para caber em telas menores, incluindo celulares.
local scale = create("UIScale", {Scale = 1}, frame)
local function fit()
    local camera = workspace.CurrentCamera
    if camera then
        local size = camera.ViewportSize
        scale.Scale = math.min(1, math.max(0.35, math.min((size.X - 20) / 540, (size.Y - 20) / 300)))
        frame.Position = UDim2.new(0.5, -270 * scale.Scale, 0.5, -150 * scale.Scale)
    end
end
fit()
local camera = workspace.CurrentCamera
if camera then camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

local bar = create("Frame", {Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = Color3.fromRGB(5, 24, 47), BorderSizePixel = 0, Active = true}, frame)
corner(bar, 11)
text(bar, "BLUE VOID HUB", UDim2.fromOffset(12, 0), UDim2.new(1, -100, 1, 0), 13, orange)
local hide = button(bar, "—", UDim2.new(1, -70, 0, 6), UDim2.fromOffset(28, 26))
local close = button(bar, "×", UDim2.new(1, -36, 0, 6), UDim2.fromOffset(28, 26))
local open = button(gui, "BV", UDim2.new(0, 12, 0.45, 0), UDim2.fromOffset(44, 44))
open.Visible = false
hide.MouseButton1Click:Connect(function() frame.Visible = false; open.Visible = true end)
open.MouseButton1Click:Connect(function() frame.Visible = true; open.Visible = false end)
close.MouseButton1Click:Connect(function()
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid and workspace.CurrentCamera then workspace.CurrentCamera.CameraSubject = humanoid end
    gui:Destroy()
end)

local dragging, startInput, startPosition
bar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; startInput = input.Position; startPosition = frame.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - startInput
        frame.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

local nav = create("Frame", {Position = UDim2.fromOffset(10, 48), Size = UDim2.fromOffset(150, 242), BackgroundColor3 = Color3.fromRGB(7, 22, 42)}, frame)
corner(nav, 9); stroke(nav, Color3.fromRGB(18, 120, 225), 1)
local body = create("Frame", {Position = UDim2.fromOffset(170, 48), Size = UDim2.fromOffset(360, 242), BackgroundColor3 = Color3.fromRGB(4, 14, 31)}, frame)
corner(body, 9); stroke(body, Color3.fromRGB(18, 120, 225), 1)
body.Visible = false
frame.Size = UDim2.fromOffset(170, 300)
local status = text(body, "Escolha uma aba", UDim2.new(0, 12, 1, -25), UDim2.new(1, -24, 0, 17), 10, Color3.fromRGB(120, 203, 255))
local content = create("ScrollingFrame", {Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, 405)}, body)
local tabs = {}
local selected = nil
local viewing = false
local following = false
local spinning = false
local followTimer = 0
local function stopTroll()
    following = false
    spinning = false
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid then
        humanoid.AutoRotate = true
        if root then humanoid:MoveTo(root.Position) end
    end
end
local trollConnection = RunService.Heartbeat:Connect(function(dt)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return end
    if spinning then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(300) * dt, 0) end
    if following then
        local target = selected and selected.Parent == Players and selected.Character
        local targetRoot = target and target:FindFirstChild("HumanoidRootPart")
        if not targetRoot then
            following = false
            humanoid:MoveTo(root.Position)
            status.Text = "Jogador indisponível; o seguir parou."
        else
            followTimer = followTimer + dt
            if followTimer >= 0.25 then
                followTimer = 0
                humanoid:MoveTo((targetRoot.CFrame * CFrame.new(0, 0, 3)).Position)
            end
        end
    end
end)
gui.Destroying:Connect(function() stopTroll(); trollConnection:Disconnect() end)
local function clear()
    for _, object in ipairs(content:GetChildren()) do object:Destroy() end
end
local function label(s, y)
    return text(content, s, UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, 24), 12, orange)
end
local function row(s, y, callback)
    local b = button(content, s, UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, 30))
    b.MouseButton1Click:Connect(callback)
    return b
end
local function restoreCamera()
    viewing = false
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if workspace.CurrentCamera and humanoid then workspace.CurrentCamera.CameraSubject = humanoid end
end
local playerOptions = {}
local function refreshPlayerOptions()
    playerOptions = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then table.insert(playerOptions, p) end
    end
    table.sort(playerOptions, function(a, b) return a.Name:lower() < b.Name:lower() end)
    if selected and not table.find(playerOptions, selected) then selected = nil end
end
refreshPlayerOptions()
-- As funcoes que deslocam outros jogadores nao estao disponiveis nesta versao.
local function unavailable() status.Text = "Esta funcao nao esta disponivel." end
local function toggleSofa(mode) unavailable() end
local function alternarBola() unavailable() end
local function alternarBus() unavailable() end
local function showPlayers()
    clear(); label("TROLL PLAYERS", 0)
    local choose = row("Jogador: nenhum  ▼", 25, function()
        if #playerOptions == 0 then selected = nil; status.Text = "Atualize a lista: não há outros jogadores."; return end
        local index = table.find(playerOptions, selected) or 0
        selected = playerOptions[(index % #playerOptions) + 1]
        status.Text = "Selecionado: " .. selected.Name
        showPlayers()
    end)
    if selected and selected.Parent == Players then choose.Text = "Jogador: " .. selected.Name .. "  ▼" end
    row("Atualizar Player List  ›", 59, function()
        refreshPlayerOptions()
        showPlayers()
        status.Text = "Lista atualizada: " .. #playerOptions .. " jogador(es)."
    end)
    row("Teleportar até o Player  ›", 93, function()
        local target = selected and selected.Parent == Players and selected.Character
        local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot = target and target:FindFirstChild("HumanoidRootPart")
        if myRoot and targetRoot then
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(2, 0, 0)
            status.Text = "Tentativa de teleporte feita."
        else status.Text = "Selecione um jogador disponível." end
    end)
    local spectateButton
    spectateButton = row("Spectar Player  " .. (viewing and "●" or "○"), 127, function()
        if viewing then
            restoreCamera()
            spectateButton.Text = "Spectar Player  ○"
            status.Text = "Câmera restaurada."
            return
        end
        local target = selected and selected.Parent == Players and selected.Character
        local humanoid = target and target:FindFirstChildOfClass("Humanoid")
        if humanoid and workspace.CurrentCamera then
            workspace.CurrentCamera.CameraSubject = humanoid; viewing = true
            spectateButton.Text = "Spectar Player  ●"
            status.Text = "Observando " .. selected.Name
        else status.Text = "Selecione um jogador disponível." end
    end)
    label("Couch", 163)
    row("Sofa Void  ›", 190, function() toggleSofa('void') end)
    row("Trazer Player  ›", 224, function() toggleSofa('trazer') end)
    label("Bola Kill Player", 260)
    row("Bola V2  ›", 288, alternarBola)
    label("Bus", 320)
    row("Bus  ›", 347, alternarBus)
end
local function showPlayer()
    clear(); label("MEU JOGADOR", 0)
    row("Velocidade normal", 30, function()
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 16; status.Text = "Velocidade normal aplicada localmente." end
    end)
    row("Velocidade 24", 68, function()
        local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 24; status.Text = "Tentativa de velocidade aplicada." end
    end)
    row("Restaurar câmera", 106, function() restoreCamera(); status.Text = "Câmera restaurada." end)
    label("Alguns jogos podem desfazer ajustes locais.", 154)
end
local function showInfo()
    clear(); label("SOBRE O RASCUNHO", 0)
    local info = text(content, "Blue Void Hub experimental.\nSelecione TROLL para abrir as funções.\nAlgumas opções estão indisponíveis.", UDim2.fromOffset(0, 34), UDim2.new(1, 0, 0, 90), 12, light)
    info.TextWrapped = true; info.TextYAlignment = Enum.TextYAlignment.Top
end
local function tab(labelText, y, action)
    local b = button(nav, labelText, UDim2.fromOffset(8, y), UDim2.new(1, -16, 0, 32))
    b.MouseButton1Click:Connect(function()
        body.Visible = true
        game:GetService("TweenService"):Create(frame, TweenInfo.new(0.2), {Size = UDim2.fromOffset(540, 300)}):Play()
        status.Text = ""; action()
    end)
end
tab("TROLL", 12, showPlayers)
tab("JOGADOR", 52, showPlayer)
tab("INFO", 92, showInfo)
player.CharacterAdded:Connect(function() if viewing then task.wait(1); restoreCamera() end end)
status.Text = "Toque em TROLL para escolher."
