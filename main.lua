--[[ AWS Hub | Debug Safe Edition ]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
if not Rayfield then
    game:GetService("StarterGui"):SetCore("SendNotification", {Title = "Error", Text = "Rayfield failed to load."})
    return
end

local Window = Rayfield:CreateWindow({
   Name = "AWS Hub | Delta",
   LoadingTitle = "Loading AWS Hub...",
   LoadingSubtitle = "by lefitscripts",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false,
})

-- Если Window не создалось, скрипт остановится здесь
if not Window then return end

local TabTraining = Window:CreateTab("Training", "dumbbell")
local TabBosses = Window:CreateTab("Bosses", "sword")
local TabEvent = Window:CreateTab("Event", "calendar")
local TabTokens = Window:CreateTab("Tokens", "coins")
local TabSeason = Window:CreateTab("Season", "star")
local TabEggs = Window:CreateTab("Eggs", "egg")
local TabLegit = Window:CreateTab("Legit", "shield")
local TabSettings = Window:CreateTab("Settings", "settings")

-- ТЕСТОВАЯ ВКЛАДКА (чтобы проверить, работает ли меню вообще)
TabTraining:CreateSection("Auto Training")
TabTraining:CreateToggle({
   Name = "Auto Train (Test)",
   CurrentValue = false,
   Flag = "TestTrain",
   Callback = function(Value)
       print("Toggle clicked: ", Value)
   end,
})

TabSettings:CreateSection("Info")
TabSettings:CreateLabel("If you see this, UI is working!", "info", Color3.fromRGB(0, 255, 0), false)
