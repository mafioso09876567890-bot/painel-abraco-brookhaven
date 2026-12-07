--[=[
Brookhaven — cena local de comer V4 (LocalScript)

Coreografia local em primeira pessoa: mochila geométrica sai do campo de visão,
vem à frente, abre, recebe a tigela e volta; braços artificiais, hashis, comida
e tigela são somente props locais. Uma tentativa opcional usa animação R6 no
Animator existente; replicação depende do jogo. Sem remotes ou assets externos.
]=]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then return end
local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "BrookhavenComerLocalGuiV4"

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
local avatarView = false -- primeira pessoa por padrão; alternância opcional para avatar
local sceneCharacter = nil
local sceneHead = nil
local sceneRoot = nil
local shoulderJoints = {}
local backpackParts = {}
local backpackPartOffsets = {}
local backpackFlap = nil
local backpackOpening = nil
local bowlParts = {}
local foodParts = {}
local sceneBowlPose = CFrame.new()
local CONFIG -- definida abaixo
local eatAnimation = nil
local eatAnimationTrack = nil
local eatAnimationPlaying = false

local function stopEatAnimation()
    eatAnimationPlaying = false
    if eatAnimationTrack then
        pcall(function() eatAnimationTrack:Stop(0.12) end)
        pcall(function() eatAnimationTrack:Destroy() end)
        eatAnimationTrack = nil
    end
    if eatAnimation then
        pcall(function() eatAnimation:Destroy() end)
        eatAnimation = nil
    end
end

local function prepareEatAnimation(character, humanoid)
    stopEatAnimation()
    local ok, rigType = pcall(function() return humanoid.RigType end)
    if not ok or rigType ~= Enum.HumanoidRigType.R6 then return end
    -- Nunca cria Animator: usa apenas o que já pertence ao Humanoid atual.
    local animator
    pcall(function() animator = humanoid:FindFirstChildOfClass("Animator") end)
    if not animator or not animator.Parent or character ~= player.Character then return end
    local animation
    local loadedTrack
    local loaded = pcall(function()
        animation = Instance.new("Animation")
        animation.AnimationId = "rbxassetid://103822775"
        loadedTrack = animator:LoadAnimation(animation)
        if not loadedTrack then error("LoadAnimation indisponível") end
        loadedTrack.Looped = true
    end)
    if loaded then
