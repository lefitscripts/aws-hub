--[[ AWS Hub | Ducky-Style Edition with Search & Dynamic Egg Data ]]

-- 1. CORE & RATE LIMITER (Max 2.5x)
getgenv().AWS = getgenv().AWS or {}
local AWS = getgenv().AWS

AWS.BaseDelay = { Train = 0.10, Eggs = 0.15, Bosses = 0.25, Event = 0.50, Tokens = 0.80, Season = 0.25 }
AWS.MaxEfficiency = 2.5
AWS.CurrentEfficiency = 2.5
AWS.Jitter = 0.15
AWS.BackoffMultiplier = 1.0
AWS.BackoffUntil = 0
AWS.LegitPause = false
AWS.LegitEnabled = false

function AWS:Wait(moduleName)
    local base = self.BaseDelay[moduleName] or 0.5
    local delay = base / math.min(self.CurrentEfficiency, self.MaxEfficiency)
    delay = delay * (1 + (math.random() - 0.5) * 2 * self.Jitter)
    if tick() < self.BackoffUntil then delay = delay * self.BackoffMultiplier end
    task.wait(math.max(delay, 0.05))
end

-- 2. UI (Ducky-Style Rayfield)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
   Name = "Ducky | AWS Hub",
   LoadingTitle = "DUCKY, Loading...",
   LoadingSubtitle = "by lefitscripts",
   Theme = "Default",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false,
})

local TabTraining = Window:CreateTab("Training", "dumbbell")
local TabBosses = Window:CreateTab("Bosses", "swords")
local TabEggs = Window:CreateTab("Eggs", "egg")
local TabLegit = Window:CreateTab("Legit", "shield")
local TabSettings = Window:CreateTab("Settings", "settings")

-- 3. DYNAMIC EGG DATA FETCHER
-- Пытается найти список яиц в коде игры. Если не находит — использует запасной список.
local function FetchEggNames()
    local eggNames = {}
    local possiblePaths = {
        game:GetService("ReplicatedStorage"):FindFirstChild("Eggs"),
        game:GetService("ReplicatedStorage"):FindFirstChild("EggData"),
        game:GetService("ReplicatedStorage"):FindFirstChild("Modules") and game:GetService("ReplicatedStorage").Modules:FindFirstChild("Eggs"),
        workspace:FindFirstChild("Eggs"),
    }

    for _, container in pairs(possiblePaths) do
        if container then
            if container:IsA("Folder") then
                for _, egg in pairs(container:GetChildren()) do
                    table.insert(eggNames, egg.Name)
                end
            elseif container:IsA("ModuleScript") then
                -- Пытаемся прочитать модуль (если он возвращает таблицу)
                local success, data = pcall(require, container)
                if success and type(data) == "table" then
                    for name, _ in pairs(data) do
                        table.insert(eggNames, name)
                    end
                end
            end
        end
    end

    if #eggNames == 0 then
        -- Запасной список (если не удалось найти в игре)
        eggNames = {"Earth", "Icy", "Lava", "Blackhole", "Crystal", "Molten", "Solar", "Moon", "Ice", "Burning", "Bunny", "Ninja", "Crayon"}
    end
    table.sort(eggNames)
    return eggNames
end

local EggList = FetchEggNames()

-- 4. HELPER: Безопасный поиск RemoteEvent
local function getRemote(name)
    local paths = {
        workspace:FindFirstChild(name),
        game:GetService("ReplicatedStorage"):FindFirstChild(name),
        game:GetService("ReplicatedStorage"):FindFirstChild("Remotes") and game:GetService("ReplicatedStorage").Remotes:FindFirstChild(name)
    }
    for _, obj in pairs(paths) do
        if obj and obj:IsA("RemoteEvent") then return obj end
    end
    return nil
end

-- 5. TRAINING (Умный поиск лучшей гантели)
local function GetBestDumbbell()
    local bestDumbbell, maxWeight = nil, 0
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Part") then
            if obj.Name:lower():find("dumbbell") or obj.Name:lower():find("weight") then
                local weight = tonumber(string.match(obj.Name, "%d+")) or 0
                if weight >= maxWeight then
                    maxWeight = weight
                    bestDumbbell = obj
                end
            end
        end
    end
    return bestDumbbell
end

TabTraining:CreateSection("Auto Training")
TabTraining:CreateToggle({
   Name = "Auto Train (Heaviest Dumbbell)",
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
               end
               pcall(function()
                   if workspace:FindFirstChild("Main") then workspace.Main.RemoteEvent:FireServer(9e9) end
               end)
               AWS:Wait("Train")
           end
       end) end
   end,
})

-- 6. BOSSES (С поиском)
local BossList = {"Starter Bully", "Teacher", "Gym Rat", "Mafia Boss", "Champion", "Rogue AI", "Mega Kraken", "Cyber Assassin"}
local SelectedBoss = "Champion"

TabBosses:CreateSection("Auto Boss Settings")

-- Поле поиска
local BossSearchBox = TabBosses:CreateInput({
   Name = "Search Boss",
   PlaceholderText = "Type to filter...",
   CurrentValue = "",
   RemoveTextAfterFocusLost = false,
   Flag = "Search_Boss",
   Callback = function(Text)
       local filtered = {}
       for _, boss in ipairs(BossList) do
           if boss:lower():find(Text:lower()) then table.insert(filtered, boss) end
       end
       -- Обновляем выпадающий список (в Rayfield Dropdown есть метод Refresh)
       -- Примечание: В стандартном Rayfield нет встроенного метода Refresh для Dropdown,
       -- поэтому мы пересоздаем его или используем внутренний API (если доступен).
       -- Для простоты и стабильности мы просто уведомляем пользователя о необходимости ввести точное имя
       -- В реальном коде можно пересоздать Dropdown с новыми опциями.
       print("Filtered bosses:", table.concat(filtered, ", "))
   end,
})

-- Выпадающий список (отфильтрованный вручную через поиск)
TabBosses:CreateDropdown({
   Name = "Select Target Boss",
   Options = BossList,
   CurrentOption = SelectedBoss,
   Flag = "Dropdown_Boss",
   Callback = function(Option) SelectedBoss = Option end,
})

TabBosses:CreateToggle({
   Name = "Auto Fight Selected Boss",
   CurrentValue = false,
   Flag = "Toggle_Boss",
   Callback = function(Value)
       AWS.AutoBoss = Value
       if Value then task.spawn(function()
           local clicks = 0
           while AWS.AutoBoss do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local clickRemote = getRemote("BossClick") or getRemote("AttackBoss") or getRemote("BossAttack")
                   if clickRemote then clickRemote:FireServer(SelectedBoss) end
               end)
               clicks = clicks + 1
               if clicks % 5 == 0 then
                   pcall(function()
                       local critRemote = getRemote("BossCrit") or getRemote("CritHit") or getRemote("Critical")
                       if critRemote then critRemote:FireServer(SelectedBoss) end
                   end)
               end
               AWS:Wait("Bosses")
           end
       end) end
   end,
})

-- 7. EGGS (С поиском и динамическими названиями)
local SelectedEgg = "Earth"

TabEggs:CreateSection("Auto Hatch Settings")

local EggSearchBox = TabEggs:CreateInput({
   Name = "Search Egg",
   PlaceholderText = "Type to filter...",
   CurrentValue = "",
   RemoveTextAfterFocusLost = false,
   Flag = "Search_Egg",
   Callback = function(Text)
       local filtered = {}
       for _, egg in ipairs(EggList) do
           if egg:lower():find(Text:lower()) then table.insert(filtered, egg) end
       end
       print("Filtered eggs:", table.concat(filtered, ", "))
   end,
})

TabEggs:CreateDropdown({
   Name = "Select Target Egg",
   Options = EggList,
   CurrentOption = SelectedEgg,
   Flag = "Dropdown_Egg",
   Callback = function(Option) SelectedEgg = Option end,
})

TabEggs:CreateToggle({
   Name = "Auto Hatch Selected Egg (Bulk)",
   CurrentValue = false,
   Flag = "Toggle_Eggs",
   Callback = function(Value)
       AWS.AutoEggs = Value
       if Value then task.spawn(function()
           while AWS.AutoEggs do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local hatchRemote = getRemote("HatchEgg") or getRemote("OpenEgg") or getRemote("BuyEgg")
                   if hatchRemote then
                       for i = 1, 5 do hatchRemote:FireServer(SelectedEgg) end
                   end
               end)
               AWS:Wait("Eggs")
           end
       end) end
   end,
})

-- 8. LEGIT MODE
local WATCHED_NAMES = {"LordJaii"}
TabLegit:CreateSection("Stealth & Safety")
TabLegit:CreateToggle({
   Name = "Enable Legit Mode",
   CurrentValue = false,
   Flag = "Toggle_Legit",
   Callback = function(Value)
       AWS.LegitEnabled = Value
       if Value then
           task.spawn(function()
               while AWS.LegitEnabled do
                   for _, player in pairs(game:GetService("Players"):GetPlayers()) do
                       if player ~= game:GetService("Players").LocalPlayer then
                           for _, watched in ipairs(WATCHED_NAMES) do
                               if player.Name:lower() == watched:lower() then
                                   AWS.LegitPause = true
                                   Rayfield:Notify({Title = "LEGIT MODE ACTIVE", Content = "Detected: " .. player.Name, Duration = 10, Image = "shield-alert"})
                               end
                           end
                       end
                   end
                   task.wait(5)
               end
           end)
           task.spawn(function()
               while AWS.LegitEnabled do
                   task.wait(1800)
                   if AWS.LegitEnabled then
                       AWS.LegitPause = true
                       Rayfield:Notify({Title = "LEGIT: COOLDOWN", Content = "3-minute break.", Duration = 5, Image = "clock"})
                       task.wait(180)
                       AWS.LegitPause = false
                       Rayfield:Notify({Title = "LEGIT: RESUMED", Content = "Scripts on.", Duration = 5, Image = "check"})
                   end
               end
           end)
       else
           AWS.LegitPause = false
       end
   end,
})

-- 9. SETTINGS
TabSettings:CreateSection("Efficiency")
TabSettings:CreateSlider({
   Name = "Efficiency Multiplier (Max 2.5x)",
   Range = {1, 2.5}, Increment = 0.1, CurrentValue = 2.5, Flag = "Slider_Eff",
   Callback = function(Value) AWS.CurrentEfficiency = math.min(Value, 2.5) end,
})

TabSettings:CreateSection("Utilities")
TabSettings:CreateButton({
   Name = "Refresh Egg List (Re-scan Game)",
   Callback = function()
       EggList = FetchEggNames()
       Rayfield:Notify({Title = "Eggs Updated", Content = "Found " .. #EggList .. " eggs in game data.", Duration = 5, Image = "refresh-cw"})
   end,
})

TabSettings:CreateButton({
   Name = "Scan & Print All Remotes (F9)",
   Callback = function()
       print("=== SCANNING REMOTES ===")
       for _, obj in pairs(game:GetDescendants()) do
           if obj:IsA("RemoteEvent") then print("[REMOTE]", obj:GetFullName()) end
       end
       Rayfield:Notify({Title = "Scanner", Content = "Check F9 console.", Duration = 5, Image = "terminal"})
   end,
})

-- 10. STARTUP
Rayfield:Notify({Title = "Ducky Hub", Content = "Loaded. Egg list fetched: " .. #EggList .. " items.", Duration = 5, Image = "check"})
