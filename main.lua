
--[[
    BLOX FRUITS TOOL - GIAO DIỆN THỬ NGHIỆM
    Chạy trong Roblox Studio.
    Phím RightControl: Ẩn hoặc hiện menu.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer

local Settings = {
    ESP = false,
    Nametag = true,
    FOV = true,
    Speed = 16,
    Jump = 50,
    FOVSize = 120
}

local Gui = Instance.new("ScreenGui")
Gui.Name = "FergusTool"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(310, 350)
Main.Position = UDim2.new(0.5, -155, 0.5, -175)
Main.BackgroundColor3 = Color3.fromRGB(22, 22, 29)
Main.BorderSizePixel = 0
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local function Label(text, y)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -20, 0, 30)
    L.Position = UDim2.fromOffset(10, y)
    L.BackgroundTransparency = 1
    L.Text = text
    L.TextColor3 = Color3.new(1, 1, 1)
    L.TextSize = 15
    L.Font = Enum.Font.GothamBold
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.Parent = Main
    return L
end

local function Button(text, y, callback)
    local B = Instance.new("TextButton")
    B.Size = UDim2.new(1, -20, 0, 32)
    B.Position = UDim2.fromOffset(10, y)
    B.BackgroundColor3 = Color3.fromRGB(48, 48, 62)
    B.TextColor3 = Color3.new(1, 1, 1)
    B.TextSize = 13
    B.Font = Enum.Font.Gotham
    B.Text = text
    B.Parent = Main

    Instance.new("UICorner", B).CornerRadius = UDim.new(0, 7)

    B.MouseButton1Click:Connect(callback)
    return B
end

Label("FERGUS TOOL", 8)
Label("CÀI ĐẶT HIỂN THỊ", 43)

local ESPButton = Button("ESP: TẮT", 78, function()
    Settings.ESP = not Settings.ESP
    ESPButton.Text = "ESP: " .. (Settings.ESP and "BẬT" or "TẮT")
end)

local NameButton = Button("NAMETAG: BẬT", 117, function()
    Settings.Nametag = not Settings.Nametag
    NameButton.Text = "NAMETAG: " ..
        (Settings.Nametag and "BẬT" or "TẮT")
end)

local FOVButton = Button("FOV: BẬT", 156, function()
    Settings.FOV = not Settings.FOV
    FOVButton.Text = "FOV: " ..
        (Settings.FOV and "BẬT" or "TẮT")
end)

Label("TỐC ĐỘ CHẠY", 195)

local SpeedButton = Button("TỐC ĐỘ: 16", 225, function()
    Settings.Speed = Settings.Speed + 4
    if Settings.Speed > 40 then
        Settings.Speed = 16
    end
    SpeedButton.Text = "TỐC ĐỘ: " .. Settings.Speed
end)

Label("ĐỘ CAO NHẢY", 264)

local JumpButton = Button("ĐỘ CAO: 50", 294, function()
    Settings.Jump = Settings.Jump + 10
    if Settings.Jump > 100 then
        Settings.Jump = 50
    end
    JumpButton.Text = "ĐỘ CAO: " .. Settings.Jump
end)

local Circle = Drawing and Drawing.new("Circle")

if Circle then
    Circle.Color = Color3.fromRGB(0, 200, 255)
    Circle.Thickness = 2
    Circle.NumSides = 64
    Circle.Filled = false
end

RunService.RenderStepped:Connect(function()
    local Character = Player.Character
    local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")

    if Humanoid then
        Humanoid.WalkSpeed = Settings.Speed
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Settings.Jump
    end

    if Circle then
        Circle.Visible = Settings.FOV
        Circle.Radius = Settings.FOVSize
        Circle.Position = UserInputService:GetMouseLocation()
    end
end)

local function UpdateESP()
    for _, Target in ipairs(Players:GetPlayers()) do
        if Target ~= Player and Target.Character then
            local Character = Target.Character
            local Head = Character:FindFirstChild("Head")

            if Head then
                local Tag = Head:FindFirstChild("FergusTag")

                if Settings.ESP or Settings.Nametag then
                    if not Tag then
                        Tag = Instance.new("BillboardGui")
                        Tag.Name = "FergusTag"
                        Tag.Size = UDim2.fromOffset(150, 35)
                        Tag.StudsOffset = Vector3.new(0, 2, 0)
                        Tag.AlwaysOnTop = true
                        Tag.Parent = Head

                        local Text = Instance.new("TextLabel")
                        Text.Size = UDim2.fromScale(1, 1)
                        Text.BackgroundTransparency = 1
                        Text.TextColor3 = Color3.fromRGB(0, 255, 180)
                        Text.TextStrokeTransparency = 0
                        Text.TextScaled = true
                        Text.Parent = Tag
                    end

                    Tag.Enabled = Settings.Nametag or Settings.ESP
                    Tag:FindFirstChildOfClass("TextLabel").Text =
                        Target.DisplayName
                elseif Tag then
                    Tag:Destroy()
                end
            end
        end
    end
end

RunService.Heartbeat:Connect(UpdateESP)

UserInputService.InputBegan:Connect(function(Input, Processed)
    if Processed then return end

    if Input.KeyCode == Enum.KeyCode.RightControl then
        Main.Visible = not Main.Visible
    end
end)

print("FERGUS TOOL ĐÃ KHỞI ĐỘNG")
