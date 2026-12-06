--[[ AWS Hub | Universal Edition (No Remotes Needed) ]]

-- 1. CORE
getgenv().AWS = getgenv().AWS or {}
local AWS = getgenv().AWS
AWS.BaseDelay = { Train = 0.15, Eggs = 0.20, Bosses = 0.20, Event = 0.50 }
AWS.MaxEfficiency = 2.5
AWS.CurrentEfficiency = 2.5
AWS.LegitPause = false

function AWS:Wait(moduleName)
    local delay = (self.BaseDelay[moduleName] or 0.5) / math.min(self.CurrentEfficiency, self.MaxEfficiency)
    task.wait(math.max(delay, 0.05))
end

-- 2. UI
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
   Name = "AWS Hub | Auto-Farm",
   LoadingTitle = "Loading...",
   LoadingSubtitle = "by lefitscripts",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false,
})

local TabTraining = Window:CreateTab("Training", "dumbbell")
local TabBosses = Window:CreateTab("Bosses", "swords")
local TabEggs = Window:CreateTab("Eggs", "egg")
local TabLegit = Window:CreateTab("Legit", "shield")
local TabSettings = Window:CreateTab("Settings", "settings")

-- 3. UNIVERSAL HELPERS (Кликеры по интерфейсу и объектам)

-- Ищет и нажимает Проксимити-Промпт (кнопки E) по ключевому слову
local function FirePromptByKeyword(keyword)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            local parentName = obj.Parent and obj.Parent.Name:lower() or ""
            local promptName = obj.Name:lower()
            if parentName:find(keyword) or promptName:find(keyword) then
                fireproximityprompt(obj)
                return true
            end
        end
    end
    return false
end

-- Ищет кнопку в интерфейсе (PlayerGui) по тексту и нажимает её
local function ClickGuiButton(keyword)
    local playerGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    if not playerGui then return false end
    
    for _, obj in pairs(playerGui:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
            if obj.Visible and obj.Text and obj.Text:lower():find(keyword) then
                -- Симулируем клик мыши
                local success, err = pcall(function()
                    firesignal(obj.MouseButton1Click)
                end)
                if success then return true end
            end
        end
    end
    return false
end

-- 4. TRAINING (Ищет самую тяжелую гантель и берет её)
local function GetBestDumbbell()
    local bestDumbbell, maxWeight = nil, 0
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Part") then
            local name = obj.Name:lower()
            if name:find("dumbbell") or name:find("weight") or name:find("barbell") then
                local weight = tonumber(string.match(obj.Name, "%d+")) or 0
                if weight >= maxWeight then maxWeight, bestDumbbell = weight, obj end
            end
        end
    end
    return bestDumbbell
end

TabTraining:CreateSection("Auto Training")
TabTraining:CreateToggle({
   Name = "Auto Train (Heaviest & Fastest)",
   CurrentValue = false,
   Flag = "Toggle_Train",
   Callback = function(Value)
       AWS.AutoTrain = Value
       if Value then task.spawn(function()
           while AWS.AutoTrain do
               if AWS.LegitPause then task.wait(1) continue end
               
               local bestDB = GetBestDumbbell()
               if bestDB then
                   local prompt = bestDB:FindFirstChildOfClass("ProximityPrompt")
                   if prompt then fireproximityprompt(prompt) end
               else
                   -- Если гантель не найдена по имени, жмем любую кнопку тренировки
                   FirePromptByKeyword("train")
               end
               
               -- Дополнительно пытаемся спамить кнопку в интерфейсе, если она есть
               ClickGuiButton("train")
               
               AWS:Wait("Train")
           end
       end) end
   end,
})

-- 5. BOSSES
local BossList = {"Starter Bully", "Teacher", "Gym Rat", "Mafia Boss", "Champion", "Rogue AI", "Mega Kraken", "Cyber Assassin"}
local SelectedBoss = "Champion"

TabBosses:CreateSection("Auto Boss Settings")
TabBosses:CreateInput({
   Name = "Type Boss Name (Search)",
   PlaceholderText = "e.g. Champion",
   CurrentValue = "",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
       if Text ~= "" then
           SelectedBoss = Text
       end
   end,
})
TabBosses:CreateDropdown({
   Name = "Or Select From List",
   Options = BossList,
   CurrentOption = SelectedBoss,
   Flag = "Dropdown_Boss",
   Callback = function(Option) SelectedBoss = Option end,
})

TabBosses:CreateToggle({
   Name = "Auto Fight Boss",
   CurrentValue = false,
   Flag = "Toggle_Boss",
   Callback = function(Value)
       AWS.AutoBoss = Value
       if Value then task.spawn(function()
           while AWS.AutoBoss do
               if AWS.LegitPause then task.wait(1) continue end
               
               -- Пытаемся найти кнопку босса по имени
               local foundPrompt = FirePromptByKeyword(SelectedBoss:lower())
               
               -- Если кнопки нет, пытаемся нажать кнопку "Fight" или "Attack" в интерфейсе
               if not foundPrompt then
                   ClickGuiButton("fight")
                   ClickGuiButton("attack")
               end
               
               AWS:Wait("Bosses")
           end
       end) end
   end,
})

-- 6. EGGS
local EggList = {"Earth", "Icy", "Lava", "Blackhole", "Crystal", "Molten", "Solar", "Bunny", "Ninja", "Crayon"}
local SelectedEgg = "Earth"

TabEggs:CreateSection("Auto Hatch Settings")
TabEggs:CreateInput({
   Name = "Type Egg Name (Search)",
   PlaceholderText = "e.g. Lava",
   CurrentValue = "",
   RemoveTextAfterFocusLost = false,
   Callback = function(Text)
       if Text ~= "" then
           SelectedEgg = Text
       end
   end,
})
TabEggs:CreateDropdown({
   Name = "Or Select From List",
   Options = EggList,
   CurrentOption = SelectedEgg,
   Flag = "Dropdown_Egg",
   Callback = function(Option) SelectedEgg = Option end,
})

TabEggs:CreateToggle({
   Name = "Auto Hatch (Spams UI Buttons)",
   CurrentValue = false,
   Flag = "Toggle_Eggs",
   Callback = function(Value)
       AWS.AutoEggs = Value
       if Value then task.spawn(function()
           while AWS.AutoEggs do
               if AWS.LegitPause then task.wait(1) continue end
               
               -- Ищем кнопку "Hatch" или "Open" на экране и жмем её
               local clicked = ClickGuiButton("hatch") or ClickGuiButton("open") or ClickGuiButton("buy")
               
               -- Если кнопка не найдена, возможно яйцо открывается через E (ProximityPrompt)
               if not clicked then
                   FirePromptByKeyword(SelectedEgg:lower())
                   FirePromptByKeyword("egg")
               end
               
               AWS:Wait("Eggs")
           end
       end) end
   end,
})

-- 7. LEGIT MODE (Без изменений)
local WATCHED_NAMES = {"LordJaii"}
TabLegit:CreateSection("Stealth")
TabLegit:CreateToggle({
   Name = "Enable Legit Mode",
   CurrentValue = false,
   Flag = "Toggle_Legit",
   Callback = function(Value)
       AWS.LegitEnabled = Value
       if Value then
           task.spawn(function()
               while AWS.LegitEnabled do
                   for _, p in pairs(game:GetService("Players"):GetPlayers()) do
                       if p ~= game:GetService("Players").LocalPlayer then
                           for _, w in ipairs(WATCHED_NAMES) do
                               if p.Name:lower() == w:lower() then
                                   AWS.LegitPause = true
                                   Rayfield:Notify({Title = "LEGIT MODE", Content = "Detected: "..p.Name, Duration = 10, Image = "shield-alert"})
                               end
                           end
                       end
                   end
                   task.wait(5)
               end
           end)
       else
           AWS.LegitPause = false
       end
   end,
})

-- 8. SETTINGS
TabSettings:CreateSection("Efficiency")
TabSettings:CreateSlider({
   Name = "Efficiency Multiplier (Max 2.5x)",
   Range = {1, 2.5}, Increment = 0.1, CurrentValue = 2.5, Flag = "Slider_Eff",
   Callback = function(Value) AWS.CurrentEfficiency = math.min(Value, 2.5) end,
})

-- 9. STARTUP
Rayfield:Notify({Title = "AWS Hub", Content = "Loaded successfully!", Duration = 5, Image = "check"})
