--[=[
Brookhaven — cena local de comer (LocalScript)

Cria uma cena visual somente para o jogador local: tigela quadrada, cubos
coloridos, braços em blocos e hashis animados junto à câmera. Não usa remotes,
assets externos ou IDs de animação; outros jogadores não veem a cena.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "BrookhavenComerLocalGui"

-- Ao reexecutar, destruir a interface anterior aciona sua limpeza/restauração.
local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then pcall(function() oldGui:Destroy() end) end

local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

gui.Parent = playerGui

local connections = {}
local sceneParts = {}
local active = false
local closing = false
local animationStart = 0
local staticParts = {}
local dynamic = {}
local foodParts = {}
local brothPart = nil
local sceneComplete = false
local renderConnection = nil
local renderCallback = nil
local savedCameraMode = nil
local savedCameraMinZoom = nil
local avatarView = true -- cena visível em terceira pessoa por padrão
local sceneCharacter = nil
local sceneHead = nil
local sceneRoot = nil
local shoulderJoints = {}
local backpackParts = {}
local backpackFlap = nil
local backpackOpening = nil
local bowlParts = {}
local foodParts = {}
local sceneBowlPose = CFrame.new()
local CONFIG -- definida abaixo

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
