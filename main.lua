-- AWS HUB | Ducky-inspired UI
-- LocalScript for StarterPlayer > StarterPlayerScripts
-- UI prototype for your own Roblox Studio experience.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local guiParent = player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("AWSHub")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AWSHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = guiParent

local C = {
    window = Color3.fromRGB(20, 22, 24),
    sidebar = Color3.fromRGB(17, 19, 21),
    row = Color3.fromRGB(29, 32, 34),
    rowHover = Color3.fromRGB(38, 42, 44),
    white = Color3.fromRGB(230, 233, 234),
    muted = Color3.fromRGB(135, 143, 146),
    green = Color3.fromRGB(75, 220, 125),
    border = Color3.fromRGB(48, 53, 55),
}

local function make(class, parent, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function corner(obj, radius)
    make("UICorner", obj, {
        CornerRadius = UDim.new(0, radius or 5)
    })
end

local function stroke(obj, color, transparency)
    make("UIStroke", obj, {
        Color = color or C.border,
        Transparency = transparency or 0,
        Thickness = 1
    })
end

local function label(parent, text, pos, size, textSize, color, font)
    return make("TextLabel", parent, {
        Text = text,
        Position = pos,
        Size = size,
        BackgroundTransparency = 1,
        TextColor3 = color or C.white,
        TextSize = textSize or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center
    })
end

-- Main window
local main = make("Frame", gui, {
    Name = "MainWindow",
    Size = UDim2.fromOffset(590, 390),
    Position = UDim2.new(0.5, -295, 0.5, -195),
    BackgroundColor3 = C.window,
    BackgroundTransparency = 0.10,
    BorderSizePixel = 0
})
corner(main, 8)
stroke(main)

-- Header
local header = make("Frame", main, {
    Size = UDim2.new(1, 0, 0, 43),
    BackgroundColor3 = C.sidebar,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0
})
corner(header, 8)

label(header, "●", UDim2.fromOffset(13, 0),
    UDim2.fromOffset(20, 43), 15, C.green,
    Enum.Font.GothamBold)

label(header, "AWS HUB", UDim2.fromOffset(37, 0),
    UDim2.fromOffset(110, 43), 13, C.white,
    Enum.Font.GothamBold)

label(header, "Ultimate Wrestling Simulator",
    UDim2.fromOffset(145, 0), UDim2.fromOffset(240, 43),
    10, C.muted)

local minimize = make("TextButton", header, {
    Text = "—",
    Position = UDim2.new(1, -75, 0, 5),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = C.row,
    TextColor3 = C.white,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    AutoButtonColor = true
})
corner(minimize, 5)

local close = make("TextButton", header, {
    Text = "×",
    Position = UDim2.new(1, -38, 0, 5),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = C.row,
    TextColor3 = C.white,
    Font = Enum.Font.Gotham,
    TextSize = 19,
    AutoButtonColor = true
})
corner(close, 5)

-- Sidebar
local sidebar = make("Frame", main, {
    Position = UDim2.fromOffset(0, 43),
    Size = UDim2.new(0, 150, 1, -43),
    BackgroundColor3 = C.sidebar,
    BackgroundTransparency = 0.05,
    BorderSizePixel = 0
})

label(sidebar, "NAVIGATION", UDim2.fromOffset(13, 9),
    UDim2.new(1, -20, 0, 20), 9, C.muted,
    Enum.Font.GothamBold)

local nav = make("Frame", sidebar, {
    Position = UDim2.fromOffset(7, 37),
    Size = UDim2.new(1, -14, 0, 250),
    BackgroundTransparency = 1
})

make("UIListLayout", nav, {
    Padding = UDim.new(0, 5),
    SortOrder = Enum.SortOrder.LayoutOrder
})

-- Content
local content = make("Frame", main, {
    Position = UDim2.fromOffset(150, 43),
    Size = UDim2.new(1, -150, 1, -43),
    BackgroundTransparency = 1,
    ClipsDescendants = true
})

local title = label(content, "Training",
    UDim2.fromOffset(20, 12),
    UDim2.new(1, -40, 0, 31), 19, C.white,
    Enum.Font.GothamBold)

label(content, "AWS HUB  /  CONTROL PANEL",
    UDim2.fromOffset(20, 42),
    UDim2.new(1, -40, 0, 17), 9, C.muted)

local pageArea = make("Frame", content, {
    Position = UDim2.fromOffset(15, 69),
    Size = UDim2.new(1, -30, 1, -82),
    BackgroundTransparency = 1
})

local currentPage = "Training"
local navButtons = {}

local function clearPage()
    for _, child in ipairs(pageArea:GetChildren()) do
        child:Destroy()
    end
end

local function makeRow(text, y, height)
    local row = make("Frame", pageArea, {
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, height or 42),
        BackgroundColor3 = C.row,
        BorderSizePixel = 0
    })
    corner(row, 5)

    label(row, text, UDim2.fromOffset(12, 0),
        UDim2.new(1, -100, 1, 0), 12, C.white)

    return row
end

local states = {}

local function addToggle(id, text, y, default)
    local row = makeRow(text, y, 42)
    local enabled = default or false
    states[id] = enabled

    local toggle = make("TextButton", row, {
        Text = enabled and "ON" or "OFF",
        Position = UDim2.new(1, -65, 0.5, -12),
        Size = UDim2.fromOffset(53, 24),
        BackgroundColor3 = enabled and C.green or Color3.fromRGB(65, 69, 71),
        TextColor3 = enabled and Color3.fromRGB(15, 20, 17) or C.white,
        Font = Enum.Font.GothamBold,
        TextSize = 10
    })
    corner(toggle, 12)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        states[id] = enabled
        toggle.Text = enabled and "ON" or "OFF"
        toggle.BackgroundColor3 = enabled and C.green
            or Color3.fromRGB(65, 69, 71)
        toggle.TextColor3 = enabled
            and Color3.fromRGB(15, 20, 17) or C.white
    end)
end

local function addSearch(placeholder, y, items)
    local box = make("TextBox", pageArea, {
        PlaceholderText = placeholder,
        Text = "",
        Position = UDim2.fromOffset(0, y),
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.row,
        TextColor3 = C.white,
        PlaceholderColor3 = C.muted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ClearTextOnFocus = false
    })
    corner(box, 5)

    local results = make("Frame", pageArea, {
        Position = UDim2.fromOffset(0, y + 42),
        Size = UDim2.new(1, 0, 0, 180),
        BackgroundTransparency = 1
    })

    local function refresh()
        for _, child in ipairs(results:GetChildren()) do
            child:Destroy()
        end

        local query = string.lower(box.Text)
        local shown = 0

        for _, item in ipairs(items) do
            if query == "" or string.find(string.lower(item), query, 1, true) then
                shown += 1
                local result = make("TextLabel", results, {
                    Text = item,
                    Position = UDim2.fromOffset(0, (shown - 1) * 34),
                    Size = UDim2.new(1, 0, 0, 29),
                    BackgroundColor3 = C.row,
                    TextColor3 = C.white,
                    Font = Enum.Font.Gotham,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left
                })
                corner(result, 4)
            end
        end

        if shown == 0 then
            label(results, "No results found",
                UDim2.fromOffset(5, 0),
                UDim2.new(1, -10, 0, 28), 11, C.muted)
        end
    end

    box:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()
end

local function showPage(name)
    currentPage = name
    title.Text = name
    clearPage()

    if name == "Training" then
        addToggle("TrainingAssistant", "Training Assistant", 0, false)
        addToggle("TrainingInfo", "Show Training Information", 49, true)

    elseif name == "Bosses" then
        addSearch("Search bosses...", 0, {
            "Weakling", "Nerd", "Bully"
        })

    elseif name == "Eggs" then
        addSearch("Search eggs...", 0, {
            "Chicken Egg", "Wooden Egg", "Forest Egg"
        })
        addToggle("HideEggAnimation", "Hide Opening Animation", 230, false)

    elseif name == "Tokens" then
        addToggle("AutoTokens", "Auto Tokens", 0, false)

        label(pageArea, "FUNCTION DURATION",
            UDim2.fromOffset(2, 55),
            UDim2.new(1, -4, 0, 20), 9, C.muted,
            Enum.Font.GothamBold)

        local duration = make("TextButton", pageArea, {
            Text = "30 Minutes  ▼",
            Position = UDim2.fromOffset(0, 82),
            Size = UDim2.fromOffset(175, 34),
            BackgroundColor3 = C.row,
            TextColor3 = C.white,
            Font = Enum.Font.Gotham,
            TextSize = 11
        })
        corner(duration, 5)

        local choices = {"30 Minutes", "1 Hour", "3 Hours", "6 Hours"}
        local selected = 1

        duration.MouseButton1Click:Connect(function()
            selected = selected % #choices + 1
            duration.Text = choices[selected] .. "  ▼"
        end)

        local timerLabel = label(pageArea, "Timer: Not running",
            UDim2.fromOffset(0, 128),
            UDim2.new(1, -5, 0, 25), 11, C.muted)

        local start = make("TextButton", pageArea, {
            Text = "Start Timer",
            Position = UDim2.fromOffset(0, 162),
            Size = UDim2.fromOffset(115, 32),
            BackgroundColor3 = C.green,
            TextColor3 = Color3.fromRGB(15, 20, 17),
            Font = Enum.Font.GothamBold,
            TextSize = 11
        })
        corner(start, 5)

        local running = false
        local secondsLeft = 0

        local lengths = {1800, 3600, 10800, 21600}

        start.MouseButton1Click:Connect(function()
            if running then
                running = false
                start.Text = "Start Timer"
                timerLabel.Text = "Timer: Stopped"
                return
            end

            running = true
            secondsLeft = lengths[selected]
            start.Text = "Stop Timer"

            task.spawn(function()
                while running and secondsLeft > 0 do
                    local h = math.floor(secondsLeft / 3600)
                    local m = math.floor((secondsLeft % 3600) / 60)
                    local s = secondsLeft % 60

                    timerLabel.Text = string.format(
                        "Time remaining: %02d:%02d:%02d", h, m, s
                    )

                    task.wait(1)
                    secondsLeft -= 1
                end

                if running then
                    running = false
                    start.Text = "Start Timer"
                    timerLabel.Text = "Timer finished"
                end
            end)
        end)

    elseif name == "Settings" then
        addToggle("LegitMode", "LEGIT Mode", 0, true)
        addToggle("AntiAFK", "Anti-AFK", 49, true)
        addToggle("Notifications", "Notifications", 98, true)

        label(pageArea, "AWS HUB UI PROTOTYPE",
            UDim2.fromOffset(2, 165),
            UDim2.new(1, -4, 0, 20), 9, C.muted,
            Enum.Font.GothamBold)

        label(pageArea, "Version 1.0",
            UDim2.fromOffset(2, 190),
            UDim2.new(1, -4, 0, 20), 11, C.white)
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
    local name, icon = data[1], data[2]

    local button = make("TextButton", nav, {
        Name = name,
        Text = icon .. "   " .. name,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = C.row,
        TextColor3 = C.muted,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true,
        LayoutOrder = index
    })
    corner(button, 5)

    button.MouseButton1Click:Connect(function()
        for _, other in pairs(navButtons) do
            other.BackgroundColor3 = C.row
            other.TextColor3 = C.muted
        end

        button.BackgroundColor3 = Color3.fromRGB(37, 55, 44)
        button.TextColor3 = C.green
        showPage(name)
    end)

    navButtons[name] = button
end

-- Minimize / restore eye button
local eye = make("TextButton", gui, {
    Name = "RestoreButton",
    Text = "◉",
    Visible = false,
    Position = UDim2.new(0, 15, 0.5, -22),
    Size = UDim2.fromOffset(44, 44),
    BackgroundColor3 = C.window,
    TextColor3 = C.green,
    Font = Enum.Font.GothamBold,
    TextSize = 20
})
corner(eye, 8)
stroke(eye)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    eye.Visible = true
end)

eye.MouseButton1Click:Connect(function()
    main.Visible = true
    eye.Visible = false
end)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

navButtons.Training.BackgroundColor3 = Color3.fromRGB(37, 55, 44)
navButtons.Training.TextColor3 = C.green
showPage("Training")
