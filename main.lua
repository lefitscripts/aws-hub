--[[
    AWS Hub | Full Edition (GitHub Hosted)
    Features: Train, Bosses, Event, Tokens, Season, Eggs, Legit Mode, Anti-AFK, Bypass.
    Max Efficiency Cap: 2.5x
    Educational use only.
]]

-- ============================================================
-- 1. CORE & RATE LIMITER (Max 2.5x Efficiency)
-- ============================================================
getgenv().AWS = getgenv().AWS or {}
local AWS = getgenv().AWS

AWS.BaseDelay = {
    Train  = 0.10,
    Eggs   = 0.10,
    Bosses = 0.50,
    Event  = 1.00,
    Tokens = 2.00,
    Season = 0.10,
}

AWS.MaxEfficiency = 2.5
AWS.CurrentEfficiency = 2.5
AWS.Jitter = 0.15 -- ±15% randomness to avoid bot-pattern detection
AWS.BackoffMultiplier = 1.0
AWS.BackoffUntil = 0
AWS.LegitPause = false
AWS.LegitEnabled = false

-- Centralized wait function
function AWS:Wait(moduleName)
    local base = self.BaseDelay[moduleName] or 0.5
    -- Divide by efficiency (higher efficiency = lower delay)
    local delay = base / math.min(self.CurrentEfficiency, self.MaxEfficiency)
    
    -- Apply random jitter
    local jitterFactor = 1 + (math.random() - 0.5) * 2 * self.Jitter
    delay = delay * jitterFactor
    
    -- Apply backoff if server flagged us
    if tick() < self.BackoffUntil then
        delay = delay * self.BackoffMultiplier
    end
    
    -- Hard floor to prevent crashing (50ms minimum)
    task.wait(math.max(delay, 0.05))
end

-- Call this if server rejects an action (e.g., "Too fast")
function AWS:FlagSuspicious()
    self.BackoffMultiplier = math.min(self.BackoffMultiplier * 1.5, 4.0)
    self.BackoffUntil = tick() + 30
    Rayfield:Notify({
        Title = "RATE LIMIT WARNING",
        Content = "Server rejected action. Backing off for 30s.",
        Duration = 5,
        Image = "alert-triangle"
    })
    task.spawn(function()
        while tick() < self.BackoffUntil do task.wait(5) end
        self.BackoffMultiplier = math.max(1.0, self.BackoffMultiplier * 0.8)
    end)
end

-- ============================================================
-- 2. UI INITIALIZATION
-- ============================================================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "AWS Hub | Delta",
   LoadingTitle = "Loading AWS Hub...",
   LoadingSubtitle = "by lefitscripts",
   ConfigurationSaving = { Enabled = false, FolderName = "AWS_Hub", FileName = "MainConfig" },
   KeySystem = false,
   ToggleUIKeybind = "RightShift",
})

-- ============================================================
-- 3. TAB: TRAINING
-- ============================================================
local TabTraining = Window:CreateTab("Training", "dumbbell")
TabTraining:CreateSection("Auto Training")

TabTraining:CreateToggle({
   Name = "Auto Train (Bicep / Knuckle)",
   CurrentValue = false,
   Flag = "Toggle_Train",
   Callback = function(Value)
       AWS.AutoTrain = Value
       if Value then
           task.spawn(function()
               while AWS.AutoTrain do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE] Example:
                   -- game.ReplicatedStorage.Remotes.Train:FireServer()
                   
                   AWS:Wait("Train")
               end
           end)
       end
   end,
})

-- ============================================================
-- 4. TAB: BOSSES
-- ============================================================
local TabBosses = Window:CreateTab("Bosses", "swords")
TabBosses:CreateSection("Auto Bosses")

TabBosses:CreateToggle({
   Name = "Auto Fight Boss",
   CurrentValue = false,
   Flag = "Toggle_Boss",
   Callback = function(Value)
       AWS.AutoBoss = Value
       if Value then
           task.spawn(function()
               while AWS.AutoBoss do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE] Example:
                   -- game.ReplicatedStorage.Remotes.FightBoss:FireServer()
                   
                   AWS:Wait("Bosses")
               end
           end)
       end
   end,
})

TabBosses:CreateButton({
   Name = "Teleport to Boss",
   Callback = function()
       -- [INSERT LOGIC HERE]
       Rayfield:Notify({Title = "Bosses", Content = "Teleport function not configured yet.", Duration = 3, Image = "info"})
   end,
})

-- ============================================================
-- 5. TAB: EVENT
-- ============================================================
local TabEvent = Window:CreateTab("Event", "calendar")
TabEvent:CreateSection("Auto Events")

TabEvent:CreateToggle({
   Name = "Auto Event Actions",
   CurrentValue = false,
   Flag = "Toggle_Event",
   Callback = function(Value)
       AWS.AutoEvent = Value
       if Value then
           task.spawn(function()
               while AWS.AutoEvent do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE]
                   
                   AWS:Wait("Event")
               end
           end)
       end
   end,
})

-- ============================================================
-- 6. TAB: TOKENS
-- ============================================================
local TabTokens = Window:CreateTab("Tokens", "coins")
TabTokens:CreateSection("Auto Token Quests")

TabTokens:CreateToggle({
   Name = "Auto Claim / Complete Tokens",
   CurrentValue = false,
   Flag = "Toggle_Tokens",
   Callback = function(Value)
       AWS.AutoTokens = Value
       if Value then
           task.spawn(function()
               while AWS.AutoTokens do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE]
                   
                   AWS:Wait("Tokens")
               end
           end)
       end
   end,
})

-- ============================================================
-- 7. TAB: SEASON (HIGH PRIORITY)
-- ============================================================
local TabSeason = Window:CreateTab("Season", "star")
TabSeason:CreateSection("Season Quests (High Priority)")

TabSeason:CreateToggle({
   Name = "Auto Season Quests (Fastest Allowed)",
   CurrentValue = false,
   Flag = "Toggle_Season",
   Callback = function(Value)
       AWS.AutoSeason = Value
       if Value then
           task.spawn(function()
               while AWS.AutoSeason do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE]
                   
                   AWS:Wait("Season")
               end
           end)
       end
   end,
})
TabSeason:CreateLabel("⚡ Runs at max allowed speed (2.5x cap)", "zap", Color3.fromRGB(255, 200, 0), false)

-- ============================================================
-- 8. TAB: EGGS
-- ============================================================
local TabEggs = Window:CreateTab("Eggs", "egg")
TabEggs:CreateSection("Auto Hatch")

TabEggs:CreateToggle({
   Name = "Auto Hatch Eggs",
   CurrentValue = false,
   Flag = "Toggle_Eggs",
   Callback = function(Value)
       AWS.AutoEggs = Value
       if Value then
           task.spawn(function()
               while AWS.AutoEggs do
                   if AWS.LegitPause then task.wait(1) continue end
                   
                   -- [INSERT LOGIC HERE] Example:
                   -- game.ReplicatedStorage.Remotes.HatchEgg:FireServer()
                   -- *Note: If you have the Admin Boost (50 eggs), this loop will 
                   -- simply keep firing until the server limit is reached.*
                   
                   AWS:Wait("Eggs")
               end
           end)
       end
   end,
})
TabEggs:CreateLabel("Supports 50x Hatch Boost if server allows it.", "info", Color3.fromRGB(200, 200, 200), false)

-- ============================================================
-- 9. TAB: LEGIT MODE (STEALTH)
-- ============================================================
local TabLegit = Window:CreateTab("Legit", "shield")
TabLegit:CreateSection("Stealth & Safety")

local WATCHED_NAMES = {"LordJaii"} -- Add more admin names here if needed

TabLegit:CreateToggle({
   Name = "Enable Legit Mode",
   CurrentValue = false,
   Flag = "Toggle_Legit",
   Callback = function(Value)
       AWS.LegitEnabled = Value
       if Value then
           -- 1. Player Detection Loop
           task.spawn(function()
               while AWS.LegitEnabled do
                   for _, player in pairs(game:GetService("Players"):GetPlayers()) do
                       if player ~= game:GetService("Players").LocalPlayer then
                           for _, watched in ipairs(WATCHED_NAMES) do
                               if player.Name:lower() == watched:lower() then
                                   AWS.LegitPause = true
                                   Rayfield:Notify({
                                       Title = "LEGIT MODE ACTIVE",
                                       Content = "Watched user detected: " .. player.Name .. ". Scripts paused.",
                                       Duration = 10,
                                       Image = "shield-alert"
                                   })
                               end
                           end
                       end
                   end
                   task.wait(5)
               end
           end)
           
           -- 2. 30-Minute Timer (3 mins of normal play)
           task.spawn(function()
               while AWS.LegitEnabled do
                   task.wait(1800) -- 30 minutes
                   if AWS.LegitEnabled then
                       AWS.LegitPause = true
                       Rayfield:Notify({
                           Title = "LEGIT: COOLDOWN",
                           Content = "3-minute normal play break started.",
                           Duration = 5,
                           Image = "clock"
                       })
                       task.wait(180) -- 3 minutes
                       AWS.LegitPause = false
                       Rayfield:Notify({
                           Title = "LEGIT: RESUMED",
                           Content = "Scripts re-enabled.",
                           Duration = 5,
                           Image = "check"
                       })
                   end
               end
           end)
       else
           AWS.LegitPause = false
       end
   end,
})

-- ============================================================
-- 10. TAB: SETTINGS
-- ============================================================
local TabSettings = Window:CreateTab("Settings", "settings")

TabSettings:CreateSection("Efficiency (Max 2.5x)")
TabSettings:CreateSlider({
   Name = "Efficiency Multiplier",
   Range = {1, 2.5},
   Increment = 0.1,
   CurrentValue = 2.5,
   Flag = "Slider_Efficiency",
   Callback = function(Value)
       AWS.CurrentEfficiency = math.min(Value, 2.5)
   end,
})

TabSettings:CreateSection("Anti-AFK")
local antiAFKEnabled = true
TabSettings:CreateToggle({
   Name = "Enable Anti-AFK",
   CurrentValue = true,
   Flag = "Toggle_AntiAFK",
   Callback = function(Value) antiAFKEnabled = Value end,
})
game:GetService("Players").LocalPlayer.Idled:Connect(function()
    if antiAFKEnabled then
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton2(Vector2.new(0, 0))
    end
end)

TabSettings:CreateSection("Anti-Anti-Cheat (Basic)")
TabSettings:CreateToggle({
   Name = "Enable Kick Bypass",
   CurrentValue = false,
   Flag = "Toggle_Bypass",
   Callback = function(Value)
       AWS.Bypass = Value
       if Value then
           local oldNamecall
           oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
               if not checkcaller() and AWS.Bypass and getnamecallmethod() == "Kick" then
                   return nil
               end
               return oldNamecall(self, ...)
           end)
           pcall(function() setreadonly(oldNamecall, true) end)
       end
   end,
})

TabSettings:CreateButton({
   Name = "Scan for Anti-Cheat Scripts",
   Callback = function()
       print("[AWS] Scanning...")
       for _, obj in pairs(game:GetDescendants()) do
           if obj:IsA("Script") or obj:IsA("LocalScript") then
               local n = obj.Name:lower()
               if n:find("anti") or n:find("check") or n:find("detect") then
                   print("[AWS] Found:", obj:GetFullName())
               end
           end
       end
   end,
})

-- ============================================================
-- 11. STARTUP NOTIFICATION
-- ============================================================
Rayfield:Notify({
   Title = "AWS Hub Loaded",
   Content = "All modules ready. Max efficiency: 2.5x",
   Duration = 5,
   Image = "check"
})
