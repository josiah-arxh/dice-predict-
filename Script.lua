loadstring(game:HttpGet("YOUR_RAW_SCRIPT_URL"))()
-- SAB RNG Color Dice Tracker
-- Mobile friendly GUI

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "DicePredictor"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 340)
frame.Position = UDim2.new(0.5, -130, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(18, 15, 30)
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.Text = "SAB RNG | COLOR DICE"
title.TextColor3 = Color3.fromRGB(190, 120, 255)
title.BackgroundTransparency = 1
title.TextSize = 17
title.Parent = frame

local history = {}
local colors = {"Red", "Blue", "Green", "Yellow"}

local prediction = Instance.new("TextLabel")
prediction.Size = UDim2.new(1, -20, 0, 75)
prediction.Position = UDim2.new(0, 10, 0, 60)
prediction.Text = "PREDICTION: NONE"
prediction.TextColor3 = Color3.new(1,1,1)
prediction.BackgroundColor3 = Color3.fromRGB(35, 25, 55)
prediction.TextSize = 18
prediction.Parent = frame

local function makeButton(text, position, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -30, 0, 42)
    button.Position = position
    button.Text = text
    button.TextSize = 16
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(105, 55, 160)
    button.Parent = frame
    button.MouseButton1Click:Connect(callback)
    Instance.new("UICorner", button)
    return button
end

makeButton("PREDICT COLOR", UDim2.new(0,15,0,155), function()
    local counts = {}
    for _, color in ipairs(colors) do counts[color] = 0 end

    for _, color in ipairs(history) do
        counts[color] = counts[color] + 1
    end

    local best = colors[math.random(1,#colors)]
    local highest = -1

    for _, color in ipairs(colors) do
        if counts[color] > highest then
            highest = counts[color]
            best = color
        end
    end

    prediction.Text = "PREDICTION: " .. best
end)

local resultLabel = Instance.new("TextLabel")
resultLabel.Size = UDim2.new(1, -20, 0, 35)
resultLabel.Position = UDim2.new(0,10,0,210)
resultLabel.Text = "Enter the actual result below"
resultLabel.TextColor3 = Color3.new(1,1,1)
resultLabel.BackgroundTransparency = 1
resultLabel.Parent = frame

local buttons = {
    {"RED", "Red"},
    {"BLUE", "Blue"},
    {"GREEN", "Green"},
    {"YELLOW", "Yellow"}
}

for i, item in ipairs(buttons) do
    makeButton(item[1], UDim2.new(0,15 + ((i-1)%2)*120,0,250 + math.floor((i-1)/2)*42), function()
        table.insert(history,item[2])
        if #history > 50 then table.remove(history,1) end
        resultLabel.Text = "Recorded: " .. item[2]
    end)
end
