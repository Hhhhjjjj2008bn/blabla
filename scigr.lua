-- MAXGEN CUSTOM JOB POINTS
-- Waypoint Manager

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

local Config = {
    Maxgen = nil,
    Points = {},
    Delay = 5,
    AutoRepeat = true
}

local gui = Instance.new("ScreenGui")
gui.Name = "MaxgenCustomPoints"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 460)
frame.Position = UDim2.new(0.5, -170, 0.5, -230)
frame.BackgroundColor3 = Color3.fromRGB(19, 21, 29)
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius =
    UDim.new(0, 12)

local function label(text, pos, size)
    local obj = Instance.new("TextLabel")
    obj.Size = size
    obj.Position = pos
    obj.BackgroundTransparency = 1
    obj.Text = text
    obj.TextColor3 = Color3.fromRGB(240, 240, 245)
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 14
    obj.Parent = frame
    return obj
end

local function button(text, pos, callback)
    local obj = Instance.new("TextButton")
    obj.Size = UDim2.fromOffset(300, 36)
    obj.Position = pos
    obj.BackgroundColor3 = Color3.fromRGB(43, 53, 75)
    obj.TextColor3 = Color3.new(1, 1, 1)
    obj.Text = text
    obj.Font = Enum.Font.GothamSemibold
    obj.TextSize = 12
    obj.Parent = frame

    Instance.new("UICorner", obj).CornerRadius =
        UDim.new(0, 7)

    obj.MouseButton1Click:Connect(callback)
    return obj
end

label("MAXGEN CUSTOM JOB POINTS",
    UDim2.fromOffset(10, 10),
    UDim2.fromOffset(320, 35))

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.fromOffset(300, 35)
nameBox.Position = UDim2.fromOffset(20, 55)
nameBox.PlaceholderText = "Nama titik..."
nameBox.Text = ""
nameBox.BackgroundColor3 = Color3.fromRGB(35, 38, 49)
nameBox.TextColor3 = Color3.new(1, 1, 1)
nameBox.Parent = frame

local function getPosition()
    local character = player.Character
    if not character then return nil end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end

    return root.Position
end

local status = label("Status: Ready",
    UDim2.fromOffset(20, 100),
    UDim2.fromOffset(300, 25))

local function updateStatus(text)
    status.Text = "Status: " .. text
end

local function saveJSON()
    if not writefile then
        updateStatus("Executor tidak mendukung writefile")
        return
    end

    writefile(
        "MaxgenPoints.json",
        HttpService:JSONEncode(Config)
    )

    updateStatus("Configuration saved")
end

button("SAVE MAXGEN POSITION",
    UDim2.fromOffset(20, 135), function()

    local pos = getPosition()
    if not pos then return end

    Config.Maxgen = {
        X = pos.X,
        Y = pos.Y,
        Z = pos.Z
    }

    updateStatus("Maxgen tersimpan")
end)

button("SAVE TITIK",
    UDim2.fromOffset(20, 180), function()

    local name = nameBox.Text
    local pos = getPosition()

    if name == "" or not pos then
        updateStatus("Nama atau posisi kosong")
        return
    end

    Config.Points[name] = {
        X = pos.X,
        Y = pos.Y,
        Z = pos.Z
    }

    updateStatus("Titik " .. name .. " tersimpan")
end)

button("DELETE TITIK",
    UDim2.fromOffset(20, 225), function()

    local name = nameBox.Text

    if Config.Points[name] then
        Config.Points[name] = nil
        updateStatus("Titik dihapus: " .. name)
    else
        updateStatus("Titik tidak ditemukan")
    end
end)

button("SAVE CONFIGURATION",
    UDim2.fromOffset(20, 270), function()
    saveJSON()
end)

button("TOGGLE AUTO REPEAT",
    UDim2.fromOffset(20, 315), function()

    Config.AutoRepeat = not Config.AutoRepeat

    updateStatus(
        "Auto Repeat: " ..
        tostring(Config.AutoRepeat)
    )
end)

button("INCREASE DELAY",
    UDim2.fromOffset(20, 360), function()

    Config.Delay = Config.Delay + 1

    updateStatus("Delay: " .. Config.Delay .. " detik")
end)

button("CLOSE UI",
    UDim2.fromOffset(20, 405), function()
    gui:Destroy()
end)

print("MAXGEN CUSTOM JOB POINTS LOADED")