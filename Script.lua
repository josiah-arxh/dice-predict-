
-- SAB Color History Predictor
-- Draggable mobile and PC GUI
-- History based estimates only

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "ColorPredictor"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local colors = {
    "Orange", "Yellow", "Red",
    "Green", "Blue", "Purple"
}

local colorValues = {
    Orange = Color3.fromRGB(255,145,30),
    Yellow = Color3.fromRGB(255,220,40),
    Red = Color3.fromRGB(235,55,55),
    Green = Color3.fromRGB(55,190,95),
    Blue = Color3.fromRGB(55,125,245),
    Purple = Color3.fromRGB(160,80,220)
}

local counts = {}
local history = {}
local correct = 0
local attempts = 0
local pending = nil

for _, color in ipairs(colors) do
    counts[color] = 0
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(245,390)
main.Position = UDim2.new(0.5,-122,0.5,-195)
main.BackgroundColor3 = Color3.fromRGB(24,24,32)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner",main).CornerRadius = UDim.new(0,12)

local drag = Instance.new("UIDragDetector")
drag.Parent = mainmain.Active = true

local dragDetector = Instance.new("UIDragDetector")
dragDetector.Parent = main
dragDetector.DragStyle = Enum.UIDragDetectorDragStyle.TranslatePlane

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(40,40,52)
title.Text = "SAB COLOR PREDICTOR"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main

Instance.new("UICorner",title).CornerRadius = UDim.new(0,12)

local guessLabel = Instance.new("TextLabel")
guessLabel.Position = UDim2.fromOffset(10,50)
guessLabel.Size = UDim2.new(1,-20,0,55)
guessLabel.BackgroundColor3 = Color3.fromRGB(38,38,48)
guessLabel.Text = "Best guess: waiting for rolls"
guessLabel.TextColor3 = Color3.new(1,1,1)
guessLabel.TextSize = 14
guessLabel.Font = Enum.Font.GothamBold
guessLabel.Parent = main

Instance.new("UICorner",guessLabel).CornerRadius = UDim.new(0,8)

local stats = Instance.new("TextLabel")
stats.Position = UDim2.fromOffset(12,115)
stats.Size = UDim2.new(1,-24,0,125)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.new(1,1,1)
stats.TextSize = 12
stats.Font = Enum.Font.Gotham
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Top
stats.Parent = main

local accuracy = Instance.new("TextLabel")
accuracy.Position = UDim2.fromOffset(10,240)
accuracy.Size = UDim2.new(1,-20,0,28)
accuracy.BackgroundTransparency = 1
accuracy.TextColor3 = Color3.fromRGB(100,220,140)
accuracy.Font = Enum.Font.GothamBold
accuracy.TextSize = 12
accuracy.Parent = main

local function getGuess()
    if #history == 0 then return nil,0 end

    local scores = {}

    for _, color in ipairs(colors) do
        local recent = 0

        for i = math.max(1,#history-9),#history do
            if history[i] == color then
                recent += 1
            end
        end

        local overall = counts[color]
        scores[color] = overall + recent * 2
    end

    local best = colors[1]

    for _, color in ipairs(colors) do
        if scores[color] > scores[best] then
            best = color
        end
    end

    local total = 0
    for _, score in pairs(scores) do
        total += score
    end

    local confidence = total > 0
        and math.floor(scores[best]/total*100)
        or 0

    return best,confidence
end

local function refresh()
    local output = "Recorded rolls: "..#history.."\n\n"

    for _, color in ipairs(colors) do
        output ..= color..": "..counts[color].."\n"
    end

    stats.Text = output

    local guess,confidence = getGuess()

    if guess then
        guessLabel.Text = "Best guess: "..guess..
            "\nHistorical score: "..confidence.."%"
        guessLabel.TextColor3 = colorValues[guess]
    else
        guessLabel.Text = "Best guess: waiting for rolls"
        guessLabel.TextColor3 = Color3.new(1,1,1)
    end

    local rate = attempts > 0
        and math.floor(correct/attempts*100)
        or 0

    accuracy.Text = "Accuracy: "..correct.."/"..attempts.." ("..rate.."%)"
end

local function record(color)
    if pending then
        attempts += 1
        if pending == color then
            correct += 1
        end
    end

    counts[color] += 1
    table.insert(history,color)

    if #history > 100 then
        local removed = table.remove(history,1)
        counts[removed] -= 1
    end

    pending = getGuess()
    refresh()
end

for i,color in ipairs(colors) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(68,35)
    button.Position = UDim2.fromOffset(
        12+((i-1)%3)*73,
        275+math.floor((i-1)/3)*40
    )
    button.BackgroundColor3 = colorValues[color]
    button.Text = color
    button.TextColor3 = Color3.new(1,1,1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = main

    Instance.new("UICorner",button).CornerRadius = UDim.new(0,6)

    button.Activated:Connect(function()
        record(color)
    end)
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.fromOffset(220,28)
reset.Position = UDim2.fromOffset(12,360)
reset.BackgroundColor3 = Color3.fromRGB(160,45,45)
reset.Text = "RESET"
reset.TextColor3 = Color3.new(1,1,1)
reset.Font = Enum.Font.GothamBold
reset.TextSize = 12
reset.Parent = main

Instance.new("UICorner",reset).CornerRadius = UDim.new(0,6)

reset.Activated:Connect(function()
    table.clear(history)

    for _,color in ipairs(colors) do
        counts[color] = 0
    end

    correct = 0
    attempts = 0
    pending = nil

    refresh()
end)

refresh()
