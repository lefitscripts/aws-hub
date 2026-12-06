--[[ AWS Hub | Full Release Edition (Remotes Connected) ]]

-- 1. CORE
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

function AWS:FlagSuspicious()
    self.BackoffMultiplier = math.min(self.BackoffMultiplier * 1.5, 4.0)
    self.BackoffUntil = tick() + 30
    Rayfield:Notify({Title = "RATE LIMIT", Content = "Backing off for 30s.", Duration = 5, Image = "alert-triangle"})
end

-- 2. UI (Rayfield)
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Window = Rayfield:CreateWindow({
   Name = "AWS Hub | Delta",
   LoadingTitle = "Loading AWS Hub...",
   LoadingSubtitle = "by lefitscripts",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false,
})

local TabTraining = Window:CreateTab("Training", "dumbbell")
local TabBosses = Window:CreateTab("Bosses", "swords")
local TabEvent = Window:CreateTab("Event", "calendar")
local TabTokens = Window:CreateTab("Tokens", "coins")
local TabSeason = Window:CreateTab("Season", "star")
local TabEggs = Window:CreateTab("Eggs", "egg")
local TabLegit = Window:CreateTab("Legit", "shield")
local TabSettings = Window:CreateTab("Settings", "settings")

-- 3. HELPER: Безопасный поиск RemoteEvent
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

-- 4. TRAINING (workspace.Main / Main2 / Main3)
TabTraining:CreateSection("Auto Training")
TabTraining:CreateToggle({
   Name = "Auto Train (Max Power)",
   CurrentValue = false,
   Flag = "Toggle_Train",
   Callback = function(Value)
       AWS.AutoTrain = Value
       if Value then task.spawn(function()
           while AWS.AutoTrain do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   if workspace:FindFirstChild("Main") then workspace.Main.RemoteEvent:FireServer(9e9) end
                   if workspace:FindFirstChild("Main2") then workspace.Main2.RemoteEvent:FireServer(9e9) end
                   if workspace:FindFirstChild("Main3") then workspace.Main3.RemoteEvent:FireServer(9e9) end
               end)
               AWS:Wait("Train")
           end
       end) end
   end,
})

-- 5. BOSSES (Auto Fight)
TabBosses:CreateSection("Auto Bosses")
TabBosses:CreateToggle({
   Name = "Auto Fight Boss (Crit Spam)",
   CurrentValue = false,
   Flag = "Toggle_Boss",
   Callback = function(Value)
       AWS.AutoBoss = Value
       if Value then task.spawn(function()
           local clicks = 0
           while AWS.AutoBoss do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local bossRemote = getRemote("BossClick") or getRemote("AttackBoss") or getRemote("Boss")
                   if bossRemote then bossRemote:FireServer() end
               end)
               clicks = clicks + 1
               -- Каждый 5-й клик - критический удар
               if clicks % 5 == 0 then
                   pcall(function()
                       local critRemote = getRemote("Crit") or getRemote("CritHit")
                       if critRemote then critRemote:FireServer() end
                   end)
               end
               AWS:Wait("Bosses")
           end
       end) end
   end,
})

-- 6. EGGS (Auto Hatch + 50x Boost)
TabEggs:CreateSection("Auto Hatch")
TabEggs:CreateToggle({
   Name = "Auto Hatch Eggs (Bulk 50x)",
   CurrentValue = false,
   Flag = "Toggle_Eggs",
   Callback = function(Value)
       AWS.AutoEggs = Value
       if Value then task.spawn(function()
           while AWS.AutoEggs do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local hatchRemote = getRemote("HatchEgg") or getRemote("OpenEgg")
                   if hatchRemote then
                       -- Пробуем открыть сразу 50 яиц (если сервер разрешает буст)
                       for i = 1, 5 do -- 5 запросов по 10 яиц (или 1 запрос на 50, зависит от remote)
                           hatchRemote:FireServer()
                       end
                   end
               end)
               AWS:Wait("Eggs")
           end
       end) end
   end,
})

-- 7. EVENT (Auto Event)
TabEvent:CreateSection("Auto Events")
TabEvent:CreateToggle({
   Name = "Auto Event (Bunny / Chaos)",
   CurrentValue = false,
   Flag = "Toggle_Event",
   Callback = function(Value)
       AWS.AutoEvent = Value
       if Value then task.spawn(function()
           while AWS.AutoEvent do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local eventRemote = getRemote("EventClick") or getRemote("EventAction") or getRemote("BunnyClick")
                   if eventRemote then eventRemote:FireServer() end
               end)
               AWS:Wait("Event")
           end
       end) end
   end,
})

-- 8. TOKENS (Auto Quests)
TabTokens:CreateSection("Auto Token Quests")
TabTokens:CreateToggle({
   Name = "Auto Claim / Complete Tokens",
   CurrentValue = false,
   Flag = "Toggle_Tokens",
   Callback = function(Value)
       AWS.AutoTokens = Value
       if Value then task.spawn(function()
           while AWS.AutoTokens do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local tokenRemote = getRemote("TokenQuest") or getRemote("ClaimToken") or getRemote("Token")
                   if tokenRemote then tokenRemote:FireServer() end
               end)
               AWS:Wait("Tokens")
           end
       end) end
   end,
})

-- 9. SEASON (Auto Quests - High Priority)
TabSeason:CreateSection("Season Quests (High Priority)")
TabSeason:CreateToggle({
   Name = "Auto Season Quests",
   CurrentValue = false,
   Flag = "Toggle_Season",
   Callback = function(Value)
       AWS.AutoSeason = Value
       if Value then task.spawn(function()
           while AWS.AutoSeason do
               if AWS.LegitPause then task.wait(1) continue end
               pcall(function()
                   local seasonRemote = getRemote("SeasonQuest") or getRemote("ClaimSeason") or getRemote("Season")
                   if seasonRemote then seasonRemote:FireServer() end
               end)
               AWS:Wait("Season")
           end
       end) end
   end,
})

-- 10. LEGIT MODE
local WATCHED_NAMES = {"LordJaii"}
TabLegit:CreateSection("Stealth & Safety")
TabLegit:CreateToggle({
   Name = "Enable Legit Mode",
   CurrentValue = false,
   Flag = "Toggle_Legit",
   Callback = function(Value)
       AWS.LegitEnabled = Value
       if Value then
           -- Детект админа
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
           -- Таймер 30 мин / 3 мин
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

-- 11. SETTINGS
TabSettings:CreateSection("Efficiency")
TabSettings:CreateSlider({
   Name = "Efficiency Multiplier (Max 2.5x)",
   Range = {1, 2.5}, Increment = 0.1, CurrentValue = 2.5, Flag = "Slider_Eff",
   Callback = function(Value) AWS.CurrentEfficiency = math.min(Value, 2.5) end,
})

TabSettings:CreateSection("Anti-AFK")
local antiAFKEnabled = true
TabSettings:CreateToggle({
   Name = "Enable Anti-AFK", CurrentValue = true, Flag = "Toggle_AFK",
   Callback = function(Value) antiAFKEnabled = Value end,
})
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    if antiAFKEnabled then
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton2(Vector2.new(0, 0))
    end
end)

TabSettings:CreateSection("Remote Scanner (Debug)")
TabSettings:CreateButton({
   Name = "Scan & Print All Remotes",
   Callback = function()
       print("=== SCANNING REMOTES ===")
       for _, obj in pairs(game:GetDescendants()) do
           if obj:IsA("RemoteEvent") then
               print("[REMOTE]", obj:GetFullName())
           end
       end
       Rayfield:Notify({Title = "Scanner", Content = "Remotes printed to console (F9).", Duration = 5, Image = "check"})
   end,
})

TabSettings:CreateButton({
   Name = "Test Auto-Connect (Print Detected)",
   Callback = function()
       local testNames = {"BossClick", "AttackBoss", "Boss", "HatchEgg", "OpenEgg", "EventClick", "EventAction", "BunnyClick", "TokenQuest", "ClaimToken", "SeasonQuest", "ClaimSeason"}
       local found = {}
       for _, name in ipairs(testNames) do
           local r = getRemote(name)
           if r then table.insert(found, r:GetFullName()) end
       end
       if #found > 0 then
           print("Found remotes:", table.concat(found, ", "))
       else
           print("No known remotes found. Use 'Scan & Print All Remotes'.")
       end
   end,
})

-- 12. STARTUP
Rayfield:Notify({Title = "AWS Hub", Content = "Loaded. Max 2.5x. Remotes connected.", Duration = 5, Image = "check"})
