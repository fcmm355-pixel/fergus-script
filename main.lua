--[[
    FERGUS AIM ASSIST - ROBLOX STUDIO
    Đặt LocalScript này trong StarterPlayer > StarterPlayerScripts.
    Tạo thư mục workspace.Targets và đặt NPC/quái/boss vào đó.
    Phím RightControl: ẩn/hiện menu.
    Bản này chỉ nhắm các mô hình NPC trong trò chơi do bạn kiểm soát.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

local Settings = {
    Aim = false,
    ESP = true,
    FOVVisible = true,
    FOVSize = 150,
    Speed = 16,
    Jump = 50,
    Smoothness = 0.18,
}

local oldGui = PlayerGui:FindFirstChild("FergusAim")
if oldGui then oldGui:Destroy() end

local Gui = Instance.new("ScreenGui")
Gui.Name = "FergusAim"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(300, 390)
Main.Position = UDim2.new(0, 25, 0.25, 0)
Main.BackgroundColor3 = Color3.fromRGB(24, 25, 34)
Main.BorderSizePixel = 0
Main.Parent = Gui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Padding = Instance.new("UIPadding")
Padding.PaddingLeft = UDim.new(0, 12)
Padding.PaddingRight = UDim.new(0, 12)
Padding.PaddingTop = UDim.new(0, 10)
Padding.Parent = Main

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 7)
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = Main

local function makeLabel(text, height, bold)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, height or 24)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(240, 242, 255)
    label.TextSize = 14
    label.Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Main
    return label
end

local function makeButton(text, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 32)
    button.BackgroundColor3 = Color3.fromRGB(48, 53, 72)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.AutoButtonColor = true
    button.Parent = Main
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.MouseButton1Click:Connect(callback)
    return button
end

local function makeSlider(title, minValue, maxValue, initial, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 48)
    holder.BackgroundTransparency = 1
    holder.Parent = Main

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(1, 0, 0, 20)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = Color3.fromRGB(235, 238, 250)
    valueLabel.TextSize = 12
    valueLabel.Font = Enum.Font.Gotham
    valueLabel.TextXAlignment = Enum.TextXAlignment.Left
    valueLabel.Text = title .. ": " .. tostring(initial)
    valueLabel.Parent = holder

    local bar = Instance.new("TextButton")
    bar.Position = UDim2.fromOffset(0, 27)
    bar.Size = UDim2.new(1, 0, 0, 12)
    bar.BackgroundColor3 = Color3.fromRGB(65, 68, 86)
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = holder
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((initial - minValue) / (maxValue - minValue), 1)
    fill.BackgroundColor3 = Color3.fromRGB(0, 190, 255)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    local function updateFromX(x)
        local percent = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local value = math.floor(minValue + percent * (maxValue - minValue) + 0.5)
        fill.Size = UDim2.fromScale(percent, 1)
        valueLabel.Text = title .. ": " .. tostring(value)
        callback(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
