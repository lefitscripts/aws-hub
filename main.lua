--[[
    AWS Hub | Full Release Edition
    Features: Train, Bosses, Event, Tokens, Season, Eggs, Legit Mode, Anti-AFK.
    Max Efficiency: 2.5x
]]

-- ============================================================
-- 1. CORE & RATE LIMITER (Max 2.5x Efficiency)
-- ============================================================
getgenv().AWS = getgenv().AWS or {}
local AWS = getgenv().AWS

AWS.BaseDelay = { Train = 0.10, Eggs = 0.10, Bosses = 0.50, Event = 1.00, Tokens = 2.00, Season = 0.10 }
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
    local jitterFactor = 1 + (math.random() - 0.5) * 2 * self.Jitter
    delay = delay * jitterFactor
    if tick() < self.BackoffUntil then delay = delay * self.BackoffMultiplier end
    task.wait(math.max(delay, 0.05))
end

function AWS:FlagSuspicious()
    self.BackoffMultiplier = math.min(self.BackoffMultiplier * 1.5, 4.0)
    self.BackoffUntil = tick() + 30
    Rayfield:Notify({Title = "RATE LIMIT", Content = "Backing off for 30s.", Duration = 5, Image = "alert-triangle"})
end

-- ============================================================
-- 2. UI INITIALIZATION
-- ============================================================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "AWS Hub | Delta",
   LoadingTitle = "Loading AWS Hub...",
   LoadingSubtitle = "by lefitscripts",
   ConfigurationSaving = { Enabled = false }, -- ОТКЛЮЧЕНО для стабильности на телефоне
   KeySystem = false,
})

-- ============================================================
-- 3. TABS CREATION
-- ============================================================
local TabTraining = Window:CreateTab("Training", "dumbbell")
local TabBosses = Window:CreateTab("Bosses", "sword")
local TabEvent = Window:CreateTab("Event", "calendar")
local TabTokens = Window:CreateTab("Tokens", "coins")
local TabSeason = Window:CreateTab("Season", "star")
local TabEggs = Window:CreateTab("Eggs", "egg")
local TabLegit = Window:CreateTab("Legit", "shield")
local TabSettings = Window:CreateTab("Settings", "settings")

-- ============================================================
-- 4. TRAINING
-- ============================================================
TabTraining:CreateSection("Auto Training")
TabTraining:CreateToggle({
   Name = "Auto Train",
   CurrentValue = false,
   Flag = "Toggle_Train",
   Callback = function(Value)
       AWS.AutoTrain = Value
       if Value then task.spawn(function()
           while AWS.AutoTrain do
               if AWS.LegitPause then task.wait(1) continue end
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Train")
           end
       end) end
   end,
})

-- ============================================================
-- 5. BOSSES
-- ============================================================
TabBosses:CreateSection("Auto Bosses")
TabBosses:CreateToggle({
   Name = "Auto Fight Boss",
   CurrentValue = false,
   Flag = "Toggle_Boss",
   Callback = function(Value)
       AWS.AutoBoss = Value
       if Value then task.spawn(function()
           while AWS.AutoBoss do
               if AWS.LegitPause then task.wait(1) continue end
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Bosses")
           end
       end) end
   end,
})

-- ============================================================
-- 6. EVENT
-- ============================================================
TabEvent:CreateSection("Auto Events")
TabEvent:CreateToggle({
   Name = "Auto Event",
   CurrentValue = false,
   Flag = "Toggle_Event",
   Callback = function(Value)
       AWS.AutoEvent = Value
       if Value then task.spawn(function()
           while AWS.AutoEvent do
               if AWS.LegitPause then task.wait(1) continue end
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Event")
           end
       end) end
   end,
})

-- ============================================================
-- 7. TOKENS
-- ============================================================
TabTokens:CreateSection("Auto Token Quests")
TabTokens:CreateToggle({
   Name = "Auto Claim Tokens",
   CurrentValue = false,
   Flag = "Toggle_Tokens",
   Callback = function(Value)
       AWS.AutoTokens = Value
       if Value then task.spawn(function()
           while AWS.AutoTokens do
               if AWS.LegitPause then task.wait(1) continue end
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Tokens")
           end
       end) end
   end,
})

-- ============================================================
-- 8. SEASON
-- ============================================================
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
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Season")
           end
       end) end
   end,
})

-- ============================================================
-- 9. EGGS
-- ============================================================
TabEggs:CreateSection("Auto Hatch")
TabEggs:CreateToggle({
   Name = "Auto Hatch Eggs",
   CurrentValue = false,
   Flag = "Toggle_Eggs",
   Callback = function(Value)
       AWS.AutoEggs = Value
       if Value then task.spawn(function()
           while AWS.AutoEggs do
               if AWS.LegitPause then task.wait(1) continue end
               -- [INSERT REMOTE EVENT HERE]
               AWS:Wait("Eggs")
           end
       end) end
   end,
})

-- ============================================================
-- 10. LEGIT MODE
-- ============================================================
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

-- ============================================================
-- 11. SETTINGS
-- ============================================================
TabSettings:CreateSection("Efficiency")
TabSettings:CreateSlider({
   Name = "Efficiency Multiplier",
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

-- ============================================================
-- 12. STARTUP
-- ============================================================
Rayfield:Notify({Title = "AWS Hub", Content = "Loaded successfully!", Duration = 5, Image = "check"})
