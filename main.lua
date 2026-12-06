-- AWS Hub - UI Foundation
-- Place this LocalScript inside StarterPlayerScripts.

local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("AWSHub")
if oldGui then
    oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "AWSHub"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for key, value in pairs(props) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local black = Color3.fromRGB(13, 13, 15)
local panel = Color3.fromRGB(20, 20, 23)
local buttonColor = Color3.fromRGB(29, 29, 33)
local green = Color3.fromRGB(70, 220, 130)
local white = Color3.fromRGB(240, 240, 240)
local gray = Color3.fromRGB(145, 145, 150)

local main = create("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(570, 370),
    Position = UDim2.new(0.5, -285, 0.5, -185),
    BackgroundColor3 = black,
    BorderSizePixel = 0
}, gui)

create("UICorner", {CornerRadius = UDim.new(0, 9)}, main)
create("UIStroke", {
    Color = Color3.fromRGB(48, 48, 53),
    Thickness = 1
}, main)

local top = create("Frame", {
    Size = UDim2.new(1, 0, 0, 45),
    BackgroundColor3 = panel,
    BorderSizePixel = 0
}, main)

create("UICorner", {CornerRadius = UDim.new(0, 9)}, top)

create("TextLabel", {
    Text = "AWS HUB",
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextColor3 = white,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(17, 0),
    Size = UDim2.fromOffset(150, 45),
    TextXAlignment = Enum.TextXAlignment.Left
}, top)

local minimize = create("TextButton", {
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = white,
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(42, 42),
    Position = UDim2.new(1, -48, 0, 1)
}, top)

local sidebar = create("Frame", {
    Position = UDim2.fromOffset(0, 45),
    Size = UDim2.new(0, 155, 1, -45),
    BackgroundColor3 = panel,
    BorderSizePixel = 0
}, main)

local content = create("Frame", {
    Position = UDim2.fromOffset(155, 45),
    Size = UDim2.new(1, -155, 1, -45),
    BackgroundTransparency = 1
}, main)

local pageTitle = create("TextLabel", {
    Text = "Training",
    Position = UDim2.fromOffset(20, 15),
    Size = UDim2.new(1, -40, 0, 30),
    BackgroundTransparency = 1,
    TextColor3 = white,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local pages = {}
local currentPage = nil

local function clearPage()
    for _, child in ipairs(content:GetChildren()) do
        if child ~= pageTitle then
            child:Destroy()
        end
    end
end

local function addLabel(parent, text, y)
    return create("TextLabel", {
        Text = text,
        Position = UDim2.fromOffset(20, y),
        Size = UDim2.new(1, -40, 0, 30),
        BackgroundTransparency = 1,
        TextColor3 = white,
        Font = Enum.Font.Gotham,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent)
end

local function addSearch(placeholder, y)
    local search = create("TextBox", {
        PlaceholderText = placeholder,
        Text = "",
        Position = UDim2.fromOffset(20, y),
        Size = UDim2.new(1, -40, 0, 36),
        BackgroundColor3 = buttonColor,
        TextColor3 = white,
        PlaceholderColor3 = gray,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        ClearTextOnFocus = false
    }, content)

    create("UICorner", {CornerRadius = UDim.new(0, 6)}, search)
    return search
end

local function addToggle(parent, text, y)
    local state = false

    local row = create("Frame", {
        Position = UDim2.fromOffset(20, y),
        Size = UDim2.new(1, -40, 0, 38),
        BackgroundColor3 = buttonColor,
        BorderSizePixel = 0
    }, parent)

    create("UICorner", {CornerRadius = UDim.new(0, 6)}, row)

    create("TextLabel", {
        Text = text,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -70, 1, 0),
        BackgroundTransparency = 1,
        TextColor3 = white,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    }, row)

    local toggle = create("TextButton", {
        Text = "OFF",
        Position = UDim2.new(1, -57, 0.5, -12),
        Size = UDim2.fromOffset(46, 24),
        BackgroundColor3 = Color3.fromRGB(65, 65, 70),
        TextColor3 = white,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    }, row)

    create("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

    toggle.MouseButton1Click:Connect(function()
        state = not state
        toggle.Text = state and "ON" or "OFF"
        toggle.BackgroundColor3 = state and green or Color3.fromRGB(65, 65, 70)
        toggle.TextColor3 = state and black or white
    end)

    return function()
        return state
    end
end

local function showPage(name)
    currentPage = name
    clearPage()
    pageTitle.Text = name

    if name == "Training" then
        addLabel(content, "Training information", 65)
        addToggle(content, "Training Assistant", 105)

    elseif name == "Bosses" then
        addSearch("Search bosses...", 65)
        addLabel(content, "Boss information will appear here", 115)

    elseif name == "Eggs" then
        addSearch("Search eggs...", 65)
        addToggle(content, "Hide Opening Animation", 115)
        addLabel(content, "Egg information will appear here", 165)

    elseif name == "Tokens" then
        addToggle(content, "Auto Tokens", 65)
        addLabel(content, "Duration", 115)

        local duration = create("TextButton", {
            Text = "30 Minutes  ▼",
            Position = UDim2.fromOffset(20, 150),
            Size = UDim2.fromOffset(180, 34),
            BackgroundColor3 = buttonColor,
            TextColor3 = white,
            Font = Enum.Font.Gotham,
            TextSize = 12
        }, content)

        create("UICorner", {CornerRadius = UDim.new(0, 6)}, duration)

        local options = {"30 Minutes", "1 Hour", "3 Hours", "6 Hours"}
        local index = 1

        duration.MouseButton1Click:Connect(function()
            index = index % #options + 1
            duration.Text = options[index] .. "  ▼"
        end)

    elseif name == "Settings" then
        addToggle(content, "Notifications", 65)
        addToggle(content, "LEGIT Mode", 110)
        addToggle(content, "Anti-AFK", 155)
        addLabel(content, "AWS Hub UI Prototype", 215)
        addLabel(content, "Version 1.0", 245)
    end
end

local tabs = {
    {"Training", "💪"},
    {"Bosses", "👹"},
    {"Eggs", "🥚"},
    {"Tokens", "🪙"},
    {"Settings", "⚙"}
}

for index, data in ipairs(tabs) do
    local name = data[1]

    local tab = create("TextButton", {
        Text = data[2] .. "  " .. name,
        Position = UDim2.fromOffset(9, 12 + (index - 1) * 47),
        Size = UDim2.new(1, -18, 0, 38),
        BackgroundColor3 = buttonColor,
        TextColor3 = gray,
        Font = Enum.Font.GothamMedium,
        TextSize = 12
    }, sidebar)

    create("UICorner", {CornerRadius = UDim.new(0, 6)}, tab)

    tab.MouseButton1Click:Connect(function()
        for _, item in ipairs(sidebar:GetChildren()) do
            if item:IsA("TextButton") then
                item.BackgroundColor3 = buttonColor
                item.TextColor3 = gray
            end
        end

        tab.BackgroundColor3 = Color3.fromRGB(38, 55, 45)
        tab.TextColor3 = green
        showPage(name)
    end)

    pages[name] = tab
end

local eye = create("TextButton", {
    Text = "◉",
    Visible = false,
    Position = UDim2.new(1, -65, 0, 20),
    Size = UDim2.fromOffset(45, 40),
    BackgroundColor3 = panel,
    TextColor3 = green,
    Font = Enum.Font.GothamBold,
    TextSize = 20
}, gui)

create("UICorner", {CornerRadius = UDim.new(0, 8)}, eye)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    eye.Visible = true
end)

eye.MouseButton1Click:Connect(function()
    main.Visible = true
    eye.Visible = false
end)

showPage("Training")
pages.Training.BackgroundColor3 = Color3.fromRGB(38, 55, 45)
pages.Training.TextColor3 = green
