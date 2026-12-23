local Players = game:GetService("Players")
local player = Players.LocalPlayer

local colors = {
    "Orange", "Yellow", "Red",
    "Green", "Blue", "Purple"
}

local history = {}

local gui = Instance.new("ScreenGui")
gui.Name = "DiceTracker"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(210, 260)
frame.Position = UDim2.new(0.5, -105, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(18, 15, 30)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.Text = "SAB RNG TRACKER"
title.TextColor3 = Color3.fromRGB(190, 120, 255)
title.BackgroundTransparency = 1
title.TextSize = 15
title.Parent = frame

local result = Instance.new("TextLabel")
result.Size = UDim2.new(1, -16, 0, 35)
result.Position = UDim2.fromOffset(8, 38)
result.Text = "RECORDED: NONE"
result.TextColor3 = Color3.new(1,1,1)
result.BackgroundColor3 = Color3.fromRGB(40, 30, 55)
result.TextSize = 12
result.Parent = frame

Instance.new("UICorner", result).CornerRadius = UDim.new(0, 8)

local function addButton(color, index)
    local button = Instance.new("TextButton")
    button.Size = UDim2.fromOffset(86, 32)
    button.Position = UDim2.fromOffset(
        12 + ((index - 1) % 2) * 96,
        85 + math.floor((index - 1) / 2) * 39
    )

    button.Text = color:upper()
    button.TextSize = 12
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(105, 55, 160)
    button.Parent = frame

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    button.MouseButton1Click:Connect(function()
        table.insert(history, color)

        if #history > 50 then
            table.remove(history, 1)
        end

        result.Text = "RECORDED: " .. color:upper()
    end)
end

for i, color in ipairs(colors) do
    addButton(color, i)
end

local historyLabel = Instance.new("TextLabel")
historyLabel.Size = UDim2.new(1, -16, 0, 25)
historyLabel.Position = UDim2.fromOffset(8, 210)
historyLabel.Text = "ROLLS: 0 / 50"
historyLabel.TextColor3 = Color3.fromRGB(190, 120, 255)
historyLabel.BackgroundTransparency = 1
historyLabel.TextSize = 12
historyLabel.Parent = frame

for _, button in ipairs(frame:GetChildren()) do
    if button:IsA("TextButton") then
        button.MouseButton1Click:Connect(function()
            historyLabel.Text = "ROLLS: " .. #history .. " / 50"
        end)
    end
end
