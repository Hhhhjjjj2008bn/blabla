-- MAXGEN CUSTOM JOB POINTS
-- UI: scroll, drag (touch/mouse), minimize, hide/reopen, close.
-- This script stores named waypoint coordinates; it does not automate
-- movement or teleporting in a third-party game.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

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
frame.Name = "Main"
frame.Size = UDim2.fromOffset(340, 430)
frame.Position = UDim2.new(0.5, -170, 0.5, -215)
frame.BackgroundColor3 = Color3.fromRGB(19, 21, 29)
frame.BorderSizePixel = 0
frame.ClipsDescendants = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(29, 33, 46)
header.BorderSizePixel = 0
header.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -126, 1, 0)
title.Position = UDim2.fromOffset(12, 0)
title.BackgroundTransparency = 1
title.Text = "MAXGEN CUSTOM POINTS"
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function headerButton(text, x, width)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(width, 28)
    b.Position = UDim2.new(1, x, 0, 7)
    b.BackgroundColor3 = Color3.fromRGB(53, 61, 82)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.BorderSizePixel = 0
    b.Parent = header
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local minimizeButton = headerButton("—", -112, 30)
local hideButton = headerButton("◧", -76, 30)
local closeButton = headerButton("X", -40, 30)

-- Scrollable content
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "Content"
scroll.Position = UDim2.fromOffset(10, 50)
scroll.Size = UDim2.new(1, -20, 1, -60)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = Color3.fromRGB(115, 130, 165)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 2)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 2)
padding.PaddingRight = UDim.new(0, 7)
padding.Parent = scroll

local function getPosition()
    local character = player.Character
    if not character then return nil end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    return root.Position
end

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -2, 0, 28)
status.BackgroundTransparency = 1
status.Text = "Status: Ready"
status.TextColor3 = Color3.fromRGB(190, 205, 230)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.LayoutOrder = 1
status.Parent = scroll

local function updateStatus(message)
    status.Text = "Status: " .. tostring(message)
end

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(1, -2, 0, 36)
nameBox.BackgroundColor3 = Color3.fromRGB(35, 38, 49)
nameBox.TextColor3 = Color3.new(1, 1, 1)
nameBox.PlaceholderColor3 = Color3.fromRGB(155, 160, 175)
nameBox.PlaceholderText = "Masukkan nama titik..."
nameBox.Text = ""
nameBox.ClearTextOnFocus = false
nameBox.Font = Enum.Font.Gotham
nameBox.TextSize = 13
nameBox.LayoutOrder = 2
nameBox.Parent = scroll
Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 7)

local function makeButton(text, order, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -2, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(43, 53, 75)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Text = text
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 12
    b.BorderSizePixel = 0
    b.LayoutOrder = order
    b.Parent = scroll
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function saveJSON()
    if type(writefile) ~= "function" then
        updateStatus("Executor tidak mendukung writefile")
        return
    end

    local ok, err = pcall(function()
        writefile("MaxgenPoints.json", HttpService:JSONEncode(Config))
    end)

    if ok then
        updateStatus("Konfigurasi tersimpan")
    else
        updateStatus("Gagal menyimpan: " .. tostring(err))
    end
end

local function loadJSON()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        updateStatus("Executor tidak mendukung pembacaan file")
        return
    end

    if not isfile("MaxgenPoints.json") then
        updateStatus("File konfigurasi belum ada")
        return
    end

    local ok, data = pcall(function()
        return HttpService:JSONDecode(readfile("MaxgenPoints.json"))
    end)

    if ok and type(data) == "table" then
        Config.Maxgen = data.Maxgen
        Config.Points = type(data.Points) == "table" and data.Points or {}
        Config.Delay = tonumber(data.Delay) or 5
        Config.AutoRepeat = data.AutoRepeat ~= false
        updateStatus("Konfigurasi berhasil dimuat")
    else
        updateStatus("File konfigurasi tidak valid")
    end
end

makeButton("SAVE MAXGEN POSITION", 3, function()
    local pos = getPosition()
    if not pos then
        updateStatus("Karakter belum tersedia")
        return
    end

    Config.Maxgen = {X = pos.X, Y = pos.Y, Z = pos.Z}
    updateStatus("Posisi Maxgen tersimpan")
end)

makeButton("SAVE TITIK", 4, function()
    local name = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
    local pos = getPosition()

    if name == "" or not pos then
        updateStatus("Isi nama titik dan pastikan karakter tersedia")
        return
    end

    Config.Points[name] = {X = pos.X, Y = pos.Y, Z = pos.Z}
    updateStatus("Titik '" .. name .. "' tersimpan")
end)

makeButton("DELETE TITIK SESUAI NAMA", 5, function()
    local name = nameBox.Text
    if Config.Points[name] then
        Config.Points[name] = nil
        updateStatus("Titik '" .. name .. "' dihapus")
    else
        updateStatus("Nama titik tidak ditemukan")
    end
end)

makeButton("SAVE CONFIGURATION", 6, saveJSON)
makeButton("LOAD CONFIGURATION", 7, loadJSON)

makeButton("TOGGLE AUTO REPEAT", 8, function()
    Config.AutoRepeat = not Config.AutoRepeat
    updateStatus("Auto Repeat: " .. tostring(Config.AutoRepeat))
end)

makeButton("TAMBAH DELAY 1 DETIK", 9, function()
    Config.Delay = Config.Delay + 1
    updateStatus("Delay: " .. Config.Delay .. " detik")
end)

makeButton("KURANGI DELAY 1 DETIK", 10, function()
    Config.Delay = math.max(0, Config.Delay - 1)
    updateStatus("Delay: " .. Config.Delay .. " detik")
end)

-- Drag panel with mouse or touch, using the header as the handle.
local dragging = false
local dragInput
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input == dragInput
        or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

-- Minimize: keep the header visible.
local minimized = false
minimizeButton.MouseButton1Click:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    frame.Size = minimized and UDim2.fromOffset(340, 42)
        or UDim2.fromOffset(340, 430)
    minimizeButton.Text = minimized and "+" or "—"
end)

-- Hide: show a small reopen button on screen.
local reopenButton = Instance.new("TextButton")
reopenButton.Name = "Reopen"
reopenButton.Size = UDim2.fromOffset(92, 34)
reopenButton.Position = UDim2.new(0, 18, 0.5, 0)
reopenButton.BackgroundColor3 = Color3.fromRGB(43, 53, 75)
reopenButton.TextColor3 = Color3.new(1, 1, 1)
reopenButton.Text = "OPEN MAXGEN"
reopenButton.Font = Enum.Font.GothamBold
reopenButton.TextSize = 10
reopenButton.Visible = false
reopenButton.Parent = gui
Instance.new("UICorner", reopenButton).CornerRadius = UDim.new(0, 8)

hideButton.MouseButton1Click:Connect(function()
    frame.Visible = false
    reopenButton.Visible = true
end)

reopenButton.MouseButton1Click:Connect(function()
    frame.Visible = true
    reopenButton.Visible = false
end)

closeButton.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Load an existing configuration automatically when available.
if type(isfile) == "function" and type(readfile) == "function"
    and isfile("MaxgenPoints.json") then
    loadJSON()
end

print("MAXGEN CUSTOM POINTS UI LOADED")
