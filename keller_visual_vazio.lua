-- Keller Hub: somente visual, abrir e fechar.
local player = game:GetService("Players").LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local anterior = playerGui:FindFirstChild("KellerVisualVazio")
if anterior then anterior:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "KellerVisualVazio"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.Parent = playerGui

local function cantos(obj, raio)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, raio)
    c.Parent = obj
end
local function criar(classe, parent, tamanho, posicao, cor)
    local o = Instance.new(classe)
    o.Size = tamanho
    o.Position = posicao
    o.BackgroundColor3 = cor
    o.BorderSizePixel = 0
    o.Parent = parent
    return o
end
local function texto(o, valor, tamanho)
    o.Text = valor
    o.Font = Enum.Font.GothamMedium
    o.TextSize = tamanho
    o.TextColor3 = Color3.fromRGB(235, 235, 235)
end

local painel = criar("Frame", gui, UDim2.fromOffset(360, 230), UDim2.fromScale(0.5, 0.5), Color3.fromRGB(18, 19, 22))
painel.AnchorPoint = Vector2.new(0.5, 0.5)
painel.Name = "Painel"
painel.ClipsDescendants = true
cantos(painel, 9)
local escala = Instance.new("UIScale")
escala.Parent = painel
local camera = workspace.CurrentCamera
if camera then
    local tela = camera.ViewportSize
    escala.Scale = math.min(1, tela.X / 380, tela.Y / 250)
end
local contorno = Instance.new("UIStroke")
contorno.Color = Color3.fromRGB(65, 67, 72)
contorno.Thickness = 1
contorno.Parent = painel

local topo = criar("Frame", painel, UDim2.new(1, 0, 0, 36), UDim2.fromOffset(0, 0), Color3.fromRGB(23, 24, 28))
local nome = criar("TextLabel", topo, UDim2.new(1, -55, 1, 0), UDim2.fromOffset(12, 0), Color3.new())
nome.BackgroundTransparency = 1
nome.TextXAlignment = Enum.TextXAlignment.Left
texto(nome, "KELLER HUB", 14)
local lateral = criar("Frame", painel, UDim2.new(0, 105, 1, -36), UDim2.fromOffset(0, 36), Color3.fromRGB(22, 23, 27))
local linha = criar("Frame", painel, UDim2.new(0, 1, 1, -36), UDim2.fromOffset(105, 36), Color3.fromRGB(47, 48, 52))
local conteudo = criar("Frame", painel, UDim2.new(1, -119, 1, -50), UDim2.fromOffset(112, 43), Color3.fromRGB(25, 26, 30))
cantos(conteudo, 7)

local fechar = criar("TextButton", topo, UDim2.fromOffset(34, 28), UDim2.new(1, -39, 0, 4), Color3.fromRGB(37, 38, 42))
texto(fechar, "X", 14)
cantos(fechar, 5)
local abrir = criar("TextButton", gui, UDim2.fromOffset(90, 36), UDim2.fromOffset(10, 90), Color3.fromRGB(22, 23, 27))
texto(abrir, "ABRIR", 13)
cantos(abrir, 7)
abrir.Visible = false
fechar.MouseButton1Click:Connect(function()
    painel.Visible = false
    abrir.Visible = true
end)
abrir.MouseButton1Click:Connect(function()
    painel.Visible = true
    abrir.Visible = false
end)
