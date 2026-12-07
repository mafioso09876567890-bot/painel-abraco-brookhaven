        part.Parent = workspace.CurrentCamera
        if not part.Parent then error("Camera indisponivel") end
        table.insert(sceneParts, part)
    end)
    if not ok then
        if part then pcall(function() part:Destroy() end) end
        return nil
    end
    return part
end

local function addStatic(name, size, color, offset, transparency)
    local part = addPart(name, size, color, offset, transparency)
    if part then table.insert(staticParts, { part = part, offset = offset }) end
    return part
end

local function limbColor(character, names, fallback)
    if character then
        for _, name in ipairs(names) do
            local candidate = character:FindFirstChild(name)
            if candidate and candidate:IsA("BasePart") then
                local ok, color = pcall(function() return candidate.Color end)
                if ok and color then return color end
            end
        end
    end
    return fallback
end

local function makeButton(parent, name, text, color, y)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.new(0, 10, 0, y)
    button.BackgroundColor3 = color
    button.BorderSizePixel = 0
    button.AutoButtonColor = true
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 15
    button.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 9)
    corner.Parent = button
    return button
end

local panel = Instance.new("Frame")
panel.Name = "Painel"
panel.Size = UDim2.fromOffset(170, 205)
panel.Position = UDim2.new(0, 14, 0.34, 0)
panel.BackgroundColor3 = Color3.fromRGB(37, 35, 33)
panel.BorderSizePixel = 0
panel.Active = true
panel.Parent = gui
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = panel
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(112, 91, 69)
panelStroke.Thickness = 1
panelStroke.Parent = panel

local header = Instance.new("TextLabel")
header.Name = "Arrastar"
header.Size = UDim2.new(1, -16, 0, 27)
header.Position = UDim2.new(0, 8, 0, 4)
header.BackgroundTransparency = 1
header.Active = true
header.Font = Enum.Font.GothamBold
header.Text = "CENA LOCAL  ·  ARRASTE"
header.TextColor3 = Color3.fromRGB(239, 225, 207)
header.TextSize = 10
header.Parent = panel

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -16, 0, 18)
status.Position = UDim2.new(0, 8, 0, 30)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "Desligada · só você vê"
status.TextColor3 = Color3.fromRGB(207, 199, 187)
status.TextSize = 10
status.Parent = panel

local eatButton = makeButton(panel, "Comer", "COMER", Color3.fromRGB(54, 133, 83), 53)
local stopButton = makeButton(panel, "Parar", "PARAR", Color3.fromRGB(147, 70, 63), 101)
local viewButton = makeButton(panel, "Visao", "VISÃO: AVATAR", Color3.fromRGB(72, 97, 137), 149)

-- Parâmetros fáceis de ajustar (segundos e offsets locais à câmera).
CONFIG = {
    cubeCount = 8,
    anticipation = 0.24,
    reach = 0.34,
    liftToMouth = 0.34,
    mouthPause = 0.24,
    returnHand = 0.32,
    drinkDuration = 2.45,
    settleDuration = 0.42,
    bowlBase = Vector3.new(-0.34, -1.02, -3.25),
    drinkLift = 0.32,
    drinkTilt = -0.88,
}
CONFIG.biteDuration = CONFIG.anticipation + CONFIG.reach + CONFIG.liftToMouth + CONFIG.mouthPause + CONFIG.returnHand
CONFIG.packDuration = 4.2
CONFIG.packStart = CONFIG.biteDuration * CONFIG.cubeCount + CONFIG.drinkDuration + CONFIG.settleDuration
CONFIG.totalDuration = CONFIG.packStart + CONFIG.packDuration

local function ease(value)
