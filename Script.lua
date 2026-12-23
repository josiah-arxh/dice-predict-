local Players = game:GetService("Players")
local player = Players.LocalPlayer

local colors = {
    "Orange", "Yellow", "Red",
    "Green", "Blue", "Purple"
}

local history = {}
local correct = 0
local total = 0
local pendingPrediction = nil

local gui = Instance.new("ScreenGui")
gui.Name = "SABPredictor"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(220, 330)
frame.Position = UDim2.new(0.5, -110, 0.5, -165)
frame.BackgroundColor3 = Color3.fromRGB(18, 15, 30)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local function label(text, y, height)
    local obj = Instance.new("TextLabel")
    obj.Size = UDim2.new(1, -16, 0, height)
    obj.Position = UDim2.fromOffset(8, y)
    obj.BackgroundTransparency = 1
    obj.TextColor3 = Color3.new(1,1,1)
    obj.TextSize = 13
    obj.Text = text
    obj.Parent = frame
    return obj
end

label("SAB RNG PREDICTOR", 5, 30)

local prediction = label("PREDICTION: NONE", 38, 35)
prediction.BackgroundTransparency = 0
prediction.BackgroundColor3 = Color3.fromRGB(45, 30, 65)

local stats = label("ACCURACY: 0%", 78, 22)
local probability = label("PROBABILITY: WAITING", 100, 25)
local status = label("Record actual dice colors below", 125, 25)

local function predict()
    if #history == 0 then
        prediction.Text = "NEED MORE ROLLS"
        return
    end

    local counts = {}
    for _, color in ipairs(colors) do
        counts[color] = 0
    end

    for _, color in ipairs(history) do
        counts[color] = counts[color] + 1
    end

    local best = colors[1]
    for _, color in ipairs(colors) do
        if counts[color] > counts[best] then
            best = color
        end
    end

    pendingPrediction = best
    prediction.Text = "GUESS: " .. best

    probability.Text = "HISTORICAL RATE: " ..
        math.floor(counts[best] / #history * 100) .. "%"
end

local predictButton = Instance.new("TextButton")
predictButton.Size = UDim2.new(1, -24, 0, 30)
predictButton.Position = UDim2.fromOffset(12, 153)
predictButton.Text = "PREDICT COLOR"
predictButton.TextColor3 = Color3.new(1,1,1)
predictButton.BackgroundColor3 = Color3.fromRGB(105, 55, 160)
predictButton.Parent = frame
predictButton.MouseButton1Click:Connect(predict)

local function record(color)
    if pendingPrediction then
        total = total + 1
        if pendingPrediction == color then
            correct = correct + 1
        end
        stats.Text = "ACCURACY: " ..
            math.floor(correct / total * 100) .. "%"
    end

    table.insert(history, color)

    if #history > 50 then
        table.remove(history, 1)
    end

    pendingPrediction = nil
    prediction.Text = "PREDICTION: NONE"
    status.Text = "RECORDED: " .. color:upper()
end

for i, color in ipairs(colors) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(90, 30)
    button.Position = UDim2.fromOffset(
        12 + ((i-1)%2)*98,
        192 + math.floor((i-1)/2)*34
    )
    button.Text = color:upper()
    button.TextSize = 11
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(85, 45, 130)
    button.Parent = frame

    button.MouseButton1Click:Connect(function()
        record(color)
    end)
end

local count = label("ROLLS RECORDED: 0", 300, 22)

task.spawn(function()
    while gui.Parent do
        count.Text = "ROLLS RECORDED: " .. #history
        task.wait(0.5)
    end
end)
