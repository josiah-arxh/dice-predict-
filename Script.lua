-- SAB Color Tracker + Frequency Guesser
-- Draggable mobile and PC GUI

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local colors = {
    "Orange",
    "Yellow",
    "Red",
    "Green",
    "Blue",
    "Purple"
}

local counts = {}
local history = {}

for _, color in ipairs(colors) do
    counts[color] = 0
end

local gui = Instance.new("ScreenGui")
gui.Name = "ColorTracker"
gui.ResetOnSpawn = false
gui.Parent = game.CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(220, 310)
main.Position = UDim2.new(0.5, -110, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

-- Dragging support for touch and mouse
local dragging = false
local dragStart, startPos

local function updateDrag(input)
    local delta = input.Position - dragStart
    main.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        updateDrag(input)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundTransparency = 1
title.Text = "SAB COLOR TRACKER"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextSize = 15
title.Font = Enum.Font.GothamBold
title.Parent = main

local stats = Instance.new("TextLabel")
stats.Position = UDim2.fromOffset(10, 42)
stats.Size = UDim2.new(1, -20, 0, 100)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.new(1, 1, 1)
stats.TextSize = 13
stats.Font = Enum.Font.Gotham
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Top
stats.Parent = main

local prediction = Instance.new("TextLabel")
prediction.Position = UDim2.fromOffset(10, 145)
prediction.Size = UDim2.new(1, -20, 0, 30)
prediction.BackgroundTransparency = 1
prediction.TextColor3 = Color3.fromRGB(255, 220, 100)
prediction.TextSize = 13
prediction.Font = Enum.Font.GothamBold
prediction.Parent = main

local function refresh()
    local total = #history
    local text = "Total rolls: " .. total .. "\n"

    for _, color in ipairs(colors) do
        text ..= color .. ": " .. counts[color] .. "\n"
    end

    stats.Text = text

    if total == 0 then
        prediction.Text = "Guess: waiting for rolls"
        return
    end

    local best = colors[1]

    for _, color in ipairs(colors) do
        if counts[color] > counts[best] then
            best = color
        end
    end

    local rate = math.floor((counts[best] / total) * 100)
    prediction.Text = "Frequency guess: " .. best .. " (" .. rate .. "%)"
end

for i, color in ipairs(colors) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(62, 34)
    button.Position = UDim2.fromOffset(
        10 + ((i - 1) % 3) * 68,
        185 + math.floor((i - 1) / 3) * 40
    )
    button.Text = color
    button.TextSize = 10
    button.Font = Enum.Font.GothamBold
    button.TextColor3 = Color3.new(1, 1, 1)
    button.BackgroundColor3 = Color3.fromRGB(65, 65, 80)
    button.Parent = main
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

    button.MouseButton1Click:Connect(function()
        counts[color] += 1
        table.insert(history, color)

        if #history > 100 then
            local removed = table.remove(history, 1)
            counts[removed] -= 1
        end

        refresh()
    end)
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.fromOffset(200, 28)
reset.Position = UDim2.fromOffset(10, 270)
reset.Text = "RESET HISTORY"
reset.TextColor3 = Color3.new(1, 1, 1)
reset.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
reset.Font = Enum.Font.GothamBold
reset.TextSize = 12
reset.Parent = main

reset.MouseButton1Click:Connect(function()
    table.clear(history)
    for _, color in ipairs(colors) do
        counts[color] = 0
    end
    refresh()
end)

refresh()
