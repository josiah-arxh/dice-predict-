
-- SAB COLOR HISTORY TRACKER
-- Draggable mobile and PC GUI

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

for _, color in ipairs(colors) do
    counts[color] = 0
end

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(245,390)
main.Position = UDim2.new(0.5,-122,0.5,-195)
main.BackgroundColor3 = Color3.fromRGB(24,24,32)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui

Instance.new("UICorner",main).CornerRadius = UDim.new(0,12)

-- Single draggable detector
local dragDetector = Instance.new("UIDragDetector")
dragDetector.DragStyle = Enum.UIDragDetectorDragStyle.TranslatePlane
dragDetector.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,40)
title.BackgroundColor3 = Color3.fromRGB(40,40,52)
title.Text = "SAB COLOR TRACKER"
title.TextColor3 = Color3.new(1,1,1)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = main

Instance.new("UICorner",title).CornerRadius = UDim.new(0,12)

local stats = Instance.new("TextLabel")
stats.Position = UDim2.fromOffset(12,50)
stats.Size = UDim2.new(1,-24,0,190)
stats.BackgroundTransparency = 1
stats.TextColor3 = Color3.new(1,1,1)
stats.TextSize = 13
stats.Font = Enum.Font.Gotham
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Top
stats.Parent = main

local function refresh()
    local output = "Recorded rolls: "..#history.."\n\n"

    for _,color in ipairs(colors) do
        output ..= color..": "..counts[color].."\n"
    end

    stats.Text = output
end

for i,color in ipairs(colors) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(68,35)
    button.Position = UDim2.fromOffset(
        12+((i-1)%3)*73,
        255+math.floor((i-1)/3)*40
    )
    button.BackgroundColor3 = colorValues[color]
    button.Text = color
    button.TextColor3 = Color3.new(1,1,1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 10
    button.Parent = main

    Instance.new("UICorner",button).CornerRadius = UDim.new(0,6)

    button.Activated:Connect(function()
        counts[color] += 1
        table.insert(history,color)

        if #history > 100 then
            local removed = table.remove(history,1)
            counts[removed] -= 1
        end

        refresh()
    end)
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.fromOffset(220,28)
reset.Position = UDim2.fromOffset(12,340)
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

    refresh()
end)

refresh()
