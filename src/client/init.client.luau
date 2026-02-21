-- Clown Trader Client
-- Handles UI — mission buttons, results display, inventory view

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer

-- Disable Roblox chat overlay
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, false)
end)

-- Wait for remotes to be created by server
local doTradeRun = ReplicatedStorage:WaitForChild("DoTradeRun")
local doRoyalCourt = ReplicatedStorage:WaitForChild("DoRoyalCourt")
local missionResult = ReplicatedStorage:WaitForChild("MissionResult")
local getInventory = ReplicatedStorage:WaitForChild("GetInventory")
local getKingMood = ReplicatedStorage:WaitForChild("GetKingMood")
local getLeaderboard = ReplicatedStorage:WaitForChild("GetLeaderboard")
local buyEgg = ReplicatedStorage:WaitForChild("BuyEgg")
local eggResult = ReplicatedStorage:WaitForChild("EggResult")
local jesterDance = ReplicatedStorage:WaitForChild("JesterDance")
local jesterJoke = ReplicatedStorage:WaitForChild("JesterJoke")
local jokeResult = ReplicatedStorage:WaitForChild("JokeResult")
local switchJester = ReplicatedStorage:WaitForChild("SwitchJester")

-- ═══ Create UI ═══

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ClownTraderUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

-- ── Main Panel ──

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainPanel"
mainFrame.Size = UDim2.new(0, 300, 0, 380)
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Title
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 30)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundTransparency = 1
title.Text = "🎪 CLOWN TRADER 🎪"
title.TextColor3 = Color3.fromRGB(255, 215, 0)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- Jester Info
local jesterInfo = Instance.new("TextLabel")
jesterInfo.Name = "JesterInfo"
jesterInfo.Size = UDim2.new(1, -20, 0, 60)
jesterInfo.Position = UDim2.new(0, 10, 0, 32)
jesterInfo.BackgroundColor3 = Color3.fromRGB(50, 35, 60)
jesterInfo.BackgroundTransparency = 0.3
jesterInfo.Text = "Loading Jester..."
jesterInfo.TextColor3 = Color3.fromRGB(220, 220, 220)
jesterInfo.TextSize = 14
jesterInfo.Font = Enum.Font.Gotham
jesterInfo.TextWrapped = true
jesterInfo.TextXAlignment = Enum.TextXAlignment.Left
jesterInfo.Parent = mainFrame

local infoCorner = Instance.new("UICorner")
infoCorner.CornerRadius = UDim.new(0, 8)
infoCorner.Parent = jesterInfo

-- Gold display
local goldLabel = Instance.new("TextLabel")
goldLabel.Name = "GoldLabel"
goldLabel.Size = UDim2.new(1, -20, 0, 22)
goldLabel.Position = UDim2.new(0, 10, 0, 95)
goldLabel.BackgroundTransparency = 1
goldLabel.Text = "💰 Gold: 0"
goldLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
goldLabel.TextSize = 16
goldLabel.Font = Enum.Font.GothamBold
goldLabel.TextXAlignment = Enum.TextXAlignment.Left
goldLabel.Parent = mainFrame

-- King Mood display
local kingLabel = Instance.new("TextLabel")
kingLabel.Name = "KingMood"
kingLabel.Size = UDim2.new(1, -20, 0, 20)
kingLabel.Position = UDim2.new(0, 10, 0, 118)
kingLabel.BackgroundTransparency = 1
kingLabel.Text = "👑 King's Mood: ..."
kingLabel.TextColor3 = Color3.fromRGB(200, 180, 255)
kingLabel.TextSize = 14
kingLabel.Font = Enum.Font.Gotham
kingLabel.TextXAlignment = Enum.TextXAlignment.Left
kingLabel.Parent = mainFrame

-- ── Buttons ──

local function createButton(name: string, text: string, color: Color3, yPos: number): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = name
	btn.Size = UDim2.new(1, -20, 0, 50)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = color
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 18
	btn.Font = Enum.Font.GothamBold
	btn.BorderSizePixel = 0
	btn.Parent = mainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 8)
	btnCorner.Parent = btn

	return btn
end

local tradeRunBtn = createButton("TradeRunBtn", "📊 Trade Run", Color3.fromRGB(40, 120, 80), 142)
tradeRunBtn.Size = UDim2.new(0.48, -5, 0, 38)
local royalCourtBtn = createButton("RoyalCourtBtn", "👑 Royal Court", Color3.fromRGB(120, 50, 120), 142)
royalCourtBtn.Size = UDim2.new(0.48, -5, 0, 38)
royalCourtBtn.Position = UDim2.new(0.52, 5, 0, 142)

-- ── Shop Buttons ──

local shopLabel = Instance.new("TextLabel")
shopLabel.Size = UDim2.new(1, -20, 0, 18)
shopLabel.Position = UDim2.new(0, 10, 0, 185)
shopLabel.BackgroundTransparency = 1
shopLabel.Text = "🛒 EGG SHOP"
shopLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
shopLabel.TextSize = 14
shopLabel.Font = Enum.Font.GothamBold
shopLabel.TextXAlignment = Enum.TextXAlignment.Left
shopLabel.Parent = mainFrame

local commonEggBtn = createButton("CommonEggBtn", "🥚 100g", Color3.fromRGB(100, 80, 40), 205)
commonEggBtn.TextSize = 13
commonEggBtn.Size = UDim2.new(0.48, -5, 0, 35)

local rareEggBtn = createButton("RareEggBtn", "🥚✨ 500g", Color3.fromRGB(60, 60, 140), 205)
rareEggBtn.TextSize = 13
rareEggBtn.Size = UDim2.new(0.48, -5, 0, 35)
rareEggBtn.Position = UDim2.new(0.52, 5, 0, 205)

-- ── Emote Buttons ──

local danceBtn = createButton("DanceBtn", "💃 Dance", Color3.fromRGB(180, 60, 120), 245)
danceBtn.TextSize = 13
danceBtn.Size = UDim2.new(0.48, -5, 0, 30)

local jokeBtn = createButton("JokeBtn", "😂 Joke", Color3.fromRGB(180, 140, 40), 245)
jokeBtn.TextSize = 13
jokeBtn.Size = UDim2.new(0.48, -5, 0, 30)
jokeBtn.Position = UDim2.new(0.52, 5, 0, 245)

-- ── Result Display ──

local resultLabel = Instance.new("TextLabel")
resultLabel.Name = "Result"
resultLabel.Size = UDim2.new(1, -20, 0, 90)
resultLabel.Position = UDim2.new(0, 10, 0, 280)
resultLabel.BackgroundColor3 = Color3.fromRGB(40, 30, 50)
resultLabel.BackgroundTransparency = 0.3
resultLabel.Text = "Send your Jester on a mission!"
resultLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
resultLabel.TextSize = 14
resultLabel.Font = Enum.Font.Gotham
resultLabel.TextWrapped = true
resultLabel.TextYAlignment = Enum.TextYAlignment.Top
resultLabel.Parent = mainFrame

local resultCorner = Instance.new("UICorner")
resultCorner.CornerRadius = UDim.new(0, 8)
resultCorner.Parent = resultLabel

-- ── Leaderboard Panel ──

local lbFrame = Instance.new("Frame")
lbFrame.Name = "LeaderboardPanel"
lbFrame.Size = UDim2.new(0, 280, 0, 350)
lbFrame.Position = UDim2.new(1, -300, 0.5, -175)
lbFrame.BackgroundColor3 = Color3.fromRGB(30, 20, 40)
lbFrame.BackgroundTransparency = 0.1
lbFrame.BorderSizePixel = 0
lbFrame.Parent = screenGui

local lbCorner = Instance.new("UICorner")
lbCorner.CornerRadius = UDim.new(0, 12)
lbCorner.Parent = lbFrame

local lbTitle = Instance.new("TextLabel")
lbTitle.Size = UDim2.new(1, 0, 0, 40)
lbTitle.BackgroundTransparency = 1
lbTitle.Text = "🏆 LEADERBOARD"
lbTitle.TextColor3 = Color3.fromRGB(255, 215, 0)
lbTitle.TextSize = 20
lbTitle.Font = Enum.Font.GothamBold
lbTitle.Parent = lbFrame

local lbList = Instance.new("TextLabel")
lbList.Name = "LBList"
lbList.Size = UDim2.new(1, -20, 1, -50)
lbList.Position = UDim2.new(0, 10, 0, 45)
lbList.BackgroundTransparency = 1
lbList.Text = "Loading..."
lbList.TextColor3 = Color3.fromRGB(200, 200, 200)
lbList.TextSize = 14
lbList.Font = Enum.Font.Gotham
lbList.TextWrapped = true
lbList.TextYAlignment = Enum.TextYAlignment.Top
lbList.TextXAlignment = Enum.TextXAlignment.Left
lbList.Parent = lbFrame

local function refreshLeaderboard()
	local topPlayers = getLeaderboard:InvokeServer()
	if not topPlayers or #topPlayers == 0 then
		lbList.Text = "No players yet!\nStart trading to claim #1 🎪"
		return
	end

	local lines = {}
	for _, entry in topPlayers do
		local medal = if entry.rank == 1 then "🥇"
			elseif entry.rank == 2 then "🥈"
			elseif entry.rank == 3 then "🥉"
			else "#" .. entry.rank

		table.insert(lines, medal .. " " .. entry.name .. " — 💰 " .. entry.gold)
	end

	lbList.Text = table.concat(lines, "\n\n")
end

-- ═══ Logic ═══

local currentJesterId: string? = nil
local currentJesterIndex: number = 1
local buttonsEnabled = true
local cachedInventory: { [string]: any }? = nil

-- Jester navigation buttons
local prevBtn = Instance.new("TextButton")
prevBtn.Size = UDim2.new(0, 25, 0, 25)
prevBtn.Position = UDim2.new(0, 10, 0, 4)
prevBtn.BackgroundColor3 = Color3.fromRGB(80, 60, 100)
prevBtn.Text = "◀"
prevBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
prevBtn.TextSize = 14
prevBtn.Font = Enum.Font.GothamBold
prevBtn.BorderSizePixel = 0
prevBtn.Parent = mainFrame
local prevCorner = Instance.new("UICorner")
prevCorner.CornerRadius = UDim.new(0, 6)
prevCorner.Parent = prevBtn

local nextBtn = Instance.new("TextButton")
nextBtn.Size = UDim2.new(0, 25, 0, 25)
nextBtn.Position = UDim2.new(1, -35, 0, 4)
nextBtn.BackgroundColor3 = Color3.fromRGB(80, 60, 100)
nextBtn.Text = "▶"
nextBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
nextBtn.TextSize = 14
nextBtn.Font = Enum.Font.GothamBold
nextBtn.BorderSizePixel = 0
nextBtn.Parent = mainFrame
local nextCorner = Instance.new("UICorner")
nextCorner.CornerRadius = UDim.new(0, 6)
nextCorner.Parent = nextBtn

local function displayJester(inventory, index)
	if not inventory or #inventory.jesters == 0 then
		jesterInfo.Text = "No Jesters!"
		return
	end

	index = math.clamp(index, 1, #inventory.jesters)
	currentJesterIndex = index
	local jester = inventory.jesters[index]
	currentJesterId = jester.id

	local genderIcon = if jester.gender == "female" then "♀" else "♂"
	local rarityColors = { Common = "⚪", Rare = "🔵", Epic = "🟣", Legendary = "🟡", Mythic = "🔴" }
	local rIcon = rarityColors[jester.rarity] or ""

	jesterInfo.Text = genderIcon .. " " .. jester.name .. " " .. rIcon .. jester.rarity 
		.. " [" .. index .. "/" .. #inventory.jesters .. "]\n"
		.. jester.personality
		.. " | ⭐" .. jester.stats.Luck 
		.. " 💎" .. jester.stats.Charm
		.. " 🧠" .. jester.stats.Intelligence 
		.. " 🌀" .. jester.stats.Chaos
end

-- Load inventory and display current jester
local function refreshUI()
	local inventory = getInventory:InvokeServer()
	if not inventory or #inventory.jesters == 0 then
		jesterInfo.Text = "No Jesters! Something went wrong."
		return
	end

	cachedInventory = inventory
	displayJester(inventory, currentJesterIndex)
	goldLabel.Text = "💰 Gold: " .. (inventory.gold or 0)

	-- Get King mood
	local mood = getKingMood:InvokeServer()
	if mood then
		kingLabel.Text = "👑 King's Mood: " .. mood.icon .. " " .. mood.name
	end
end

-- Navigation
prevBtn.MouseButton1Click:Connect(function()
	if cachedInventory and #cachedInventory.jesters > 1 then
		currentJesterIndex = if currentJesterIndex <= 1 then #cachedInventory.jesters else currentJesterIndex - 1
		displayJester(cachedInventory, currentJesterIndex)
		switchJester:FireServer(currentJesterId)
	end
end)

nextBtn.MouseButton1Click:Connect(function()
	if cachedInventory and #cachedInventory.jesters > 1 then
		currentJesterIndex = if currentJesterIndex >= #cachedInventory.jesters then 1 else currentJesterIndex + 1
		displayJester(cachedInventory, currentJesterIndex)
		switchJester:FireServer(currentJesterId)
	end
end)

-- Button click handlers
tradeRunBtn.MouseButton1Click:Connect(function()
	if not buttonsEnabled or not currentJesterId then return end
	buttonsEnabled = false
	tradeRunBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	resultLabel.Text = "🏃 Sending Jester to the market..."
	doTradeRun:FireServer(currentJesterId)
end)

royalCourtBtn.MouseButton1Click:Connect(function()
	if not buttonsEnabled or not currentJesterId then return end
	buttonsEnabled = false
	royalCourtBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	resultLabel.Text = "🎭 Sending Jester to the Royal Court..."
	doRoyalCourt:FireServer(currentJesterId)
end)

-- Emote handlers
danceBtn.MouseButton1Click:Connect(function()
	jesterDance:FireServer()
end)

jokeBtn.MouseButton1Click:Connect(function()
	jesterJoke:FireServer()
end)

jokeResult.OnClientEvent:Connect(function(joke)
	resultLabel.Text = "😂 " .. joke
end)

-- Egg purchase handlers
commonEggBtn.MouseButton1Click:Connect(function()
	if not buttonsEnabled then return end
	buttonsEnabled = false
	resultLabel.Text = "🥚 Opening Common Egg..."
	buyEgg:FireServer(1)
end)

rareEggBtn.MouseButton1Click:Connect(function()
	if not buttonsEnabled then return end
	buttonsEnabled = false
	resultLabel.Text = "🥚✨ Opening Rare Egg..."
	buyEgg:FireServer(2)
end)

-- Egg results
eggResult.OnClientEvent:Connect(function(result)
	if not result.success then
		resultLabel.Text = "❌ " .. (result.error or "Failed!")
	else
		resultLabel.Text = result.message
		goldLabel.Text = "💰 Gold: " .. (result.goldRemaining or 0)
	end

	task.delay(1, function()
		buttonsEnabled = true
		refreshUI()
		refreshLeaderboard()
	end)
end)

-- Handle mission results
missionResult.OnClientEvent:Connect(function(result)
	if not result.success then
		resultLabel.Text = "❌ " .. (result.error or "Mission failed!")
	else
		local goldText = if result.gold >= 0 
			then "+" .. result.gold .. " gold 💰" 
			else result.gold .. " gold 📉"

		local text = result.icon .. " " .. result.outcomeName .. "\n\n"
			.. result.message .. "\n\n"
			.. goldText

		if result.totalGold then
			text = text .. "\nTotal: " .. result.totalGold .. " gold"
		end

		if result.jailed then
			text = text .. "\n\n🔒 JAILED for " .. result.jailTimeRemaining .. "s!"
		end

		if result.kingMood then
			kingLabel.Text = "👑 King's Mood: " .. result.kingMood
		end

		resultLabel.Text = text
	end

	-- Re-enable buttons after short delay
	task.delay(1, function()
		buttonsEnabled = true
		tradeRunBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 80)
		royalCourtBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 120)
		refreshUI()
		refreshLeaderboard()
	end)
end)

-- Initial load
task.delay(1, function()
	refreshUI()
	refreshLeaderboard()
end)

-- Refresh King mood periodically
task.spawn(function()
	while true do
		task.wait(30)
		local mood = getKingMood:InvokeServer()
		if mood then
			kingLabel.Text = "👑 King's Mood: " .. mood.icon .. " " .. mood.name
		end
	end
end)

print("🎪 Clown Trader UI loaded!")
