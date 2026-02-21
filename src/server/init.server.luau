-- Clown Trader Server
-- Main server entry point — wires up all systems

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JesterSpawner = require(script.JesterSpawner)
local MissionSystem = require(script.MissionSystem)
local Leaderboard = require(script.Leaderboard)
local MapBuilder = require(script.MapBuilder)
local JesterCompanion = require(script.JesterCompanion)

print("🎪 Clown Trader server loaded!")

-- Build the map
MapBuilder.build()

-- ═══ Create RemoteEvents ═══

local function createRemote(name: string, className: string?): Instance
	local remote = Instance.new(className or "RemoteEvent")
	remote.Name = name
	remote.Parent = ReplicatedStorage
	return remote
end

local doTradeRunEvent = createRemote("DoTradeRun")
local doRoyalCourtEvent = createRemote("DoRoyalCourt")
local missionResultEvent = createRemote("MissionResult")

local getInventoryFunc = Instance.new("RemoteFunction")
getInventoryFunc.Name = "GetInventory"
getInventoryFunc.Parent = ReplicatedStorage

local getKingMoodEvent = Instance.new("RemoteFunction")
getKingMoodEvent.Name = "GetKingMood"
getKingMoodEvent.Parent = ReplicatedStorage

local getLeaderboardFunc = Instance.new("RemoteFunction")
getLeaderboardFunc.Name = "GetLeaderboard"
getLeaderboardFunc.Parent = ReplicatedStorage

local buyEggEvent = createRemote("BuyEgg")
local eggResultEvent = createRemote("EggResult")
local danceEvent = createRemote("JesterDance")
local jokeEvent = createRemote("JesterJoke")
local jokeResultEvent = createRemote("JokeResult")
local switchJesterEvent = createRemote("SwitchJester")

-- ═══ Player State ═══

local playerInventories: { [number]: { [string]: any } } = {}

-- ═══ Player Join/Leave ═══

Players.PlayerAdded:Connect(function(player: Player)
	print("🎪 " .. player.Name .. " joined!")

	local inventory = JesterSpawner.onPlayerJoin(player)
	if inventory then
		playerInventories[player.UserId] = inventory
		Leaderboard.createLeaderstats(player, inventory)
		Leaderboard.updatePlayerGold(player, inventory.gold or 0)

		-- Spawn companion when character loads
		local function spawnCompanion()
			if #inventory.jesters > 0 then
				task.delay(1, function()
					JesterCompanion.spawn(player, inventory.jesters[1])
				end)
			end
		end

		if player.Character then
			spawnCompanion()
		end
		player.CharacterAdded:Connect(function()
			spawnCompanion()
		end)
	end
end)

Players.PlayerRemoving:Connect(function(player: Player)
	JesterCompanion.despawn(player)
	local inventory = playerInventories[player.UserId]
	if inventory then
		JesterSpawner.saveInventory(player, inventory)
		playerInventories[player.UserId] = nil
		print("🎪 " .. player.Name .. " left. Inventory saved.")
	end
end)

-- Save all on server shutdown
game:BindToClose(function()
	for userId, inventory in playerInventories do
		local key = "player_" .. userId
		pcall(function()
			game:GetService("DataStoreService"):GetDataStore("JesterInventory_v1"):SetAsync(key, inventory)
		end)
	end
	print("🎪 Server shutting down. All inventories saved.")
end)

-- ═══ Remote Handlers ═══

-- Get inventory
getInventoryFunc.OnServerInvoke = function(player: Player)
	return playerInventories[player.UserId]
end

-- Get leaderboard
getLeaderboardFunc.OnServerInvoke = function(player: Player)
	return Leaderboard.getTopPlayers(10)
end

-- Get King mood
getKingMoodEvent.OnServerInvoke = function(player: Player)
	local mood = MissionSystem.getKingMood()
	return { name = mood.name, icon = mood.icon }
end

-- Helper: find jester in inventory
local function findJester(userId: number, jesterId: string): { [string]: any }?
	local inventory = playerInventories[userId]
	if not inventory then return nil end

	for _, jester in inventory.jesters do
		if jester.id == jesterId then
			return jester
		end
	end
	return nil
end

-- Helper: apply gold to inventory
local function applyGold(userId: number, gold: number)
	local inventory = playerInventories[userId]
	if not inventory then return end
	inventory.gold = math.max(0, (inventory.gold or 0) + gold)
end

-- Trade Run
doTradeRunEvent.OnServerEvent:Connect(function(player: Player, jesterId: string)
	local jester = findJester(player.UserId, jesterId)
	if not jester then
		missionResultEvent:FireClient(player, { success = false, error = "Jester not found!" })
		return
	end

	local result = MissionSystem.doTradeRun(player, jester)

	if result.success and result.gold then
		applyGold(player.UserId, result.gold)
		jester.missionsCompleted = (jester.missionsCompleted or 0) + 1
		if result.gold > 0 then
			jester.totalGoldEarned = (jester.totalGoldEarned or 0) + result.gold
		end
		result.totalGold = playerInventories[player.UserId].gold
		Leaderboard.updateLeaderstats(player, playerInventories[player.UserId])
		Leaderboard.updatePlayerGold(player, playerInventories[player.UserId].gold)
	end

	missionResultEvent:FireClient(player, result)
end)

-- Royal Court
doRoyalCourtEvent.OnServerEvent:Connect(function(player: Player, jesterId: string)
	local jester = findJester(player.UserId, jesterId)
	if not jester then
		missionResultEvent:FireClient(player, { success = false, error = "Jester not found!" })
		return
	end

	local result = MissionSystem.doRoyalCourt(player, jester)

	if result.success and result.gold then
		applyGold(player.UserId, result.gold)
		jester.missionsCompleted = (jester.missionsCompleted or 0) + 1
		if result.gold > 0 then
			jester.totalGoldEarned = (jester.totalGoldEarned or 0) + result.gold
		end
		result.totalGold = playerInventories[player.UserId].gold
		Leaderboard.updateLeaderstats(player, playerInventories[player.UserId])
		Leaderboard.updatePlayerGold(player, playerInventories[player.UserId].gold)
	end

	missionResultEvent:FireClient(player, result)
end)

-- Buy Egg
local ShopData = require(game.ReplicatedStorage.Shared.ShopData)

buyEggEvent.OnServerEvent:Connect(function(player: Player, eggIndex: number)
	local inventory = playerInventories[player.UserId]
	if not inventory then
		eggResultEvent:FireClient(player, { success = false, error = "No inventory!" })
		return
	end

	-- Validate egg index
	local eggInfo = ShopData.Eggs[eggIndex]
	if not eggInfo then
		eggResultEvent:FireClient(player, { success = false, error = "Invalid egg!" })
		return
	end

	-- Check gold
	if (inventory.gold or 0) < eggInfo.price then
		eggResultEvent:FireClient(player, { success = false, error = "Not enough gold! Need " .. eggInfo.price .. " 💰" })
		return
	end

	-- Deduct gold
	inventory.gold = inventory.gold - eggInfo.price

	-- Open egg
	local newJester, updatedInventory = JesterSpawner.openEgg(player, eggIndex)
	if updatedInventory then
		playerInventories[player.UserId] = updatedInventory
		-- Restore gold (openEgg reloads from DataStore)
		playerInventories[player.UserId].gold = inventory.gold
		JesterSpawner.saveInventory(player, playerInventories[player.UserId])
	end

	Leaderboard.updateLeaderstats(player, playerInventories[player.UserId])

	if newJester then
		local genderIcon = if newJester.gender == "female" then "♀" else "♂"
		eggResultEvent:FireClient(player, {
			success = true,
			jester = newJester,
			message = "🥚 Hatched: " .. genderIcon .. " " .. newJester.name 
				.. " (" .. newJester.rarity .. " " .. newJester.personality .. ")"
				.. "\n⭐ Luck:" .. newJester.stats.Luck
				.. " 💎 Charm:" .. newJester.stats.Charm
				.. " 🧠 Int:" .. newJester.stats.Intelligence
				.. " 🌀 Chaos:" .. newJester.stats.Chaos,
			goldRemaining = playerInventories[player.UserId].gold,
		})
	end
end)

-- Emotes
danceEvent.OnServerEvent:Connect(function(player: Player)
	JesterCompanion.dance(player)
end)

jokeEvent.OnServerEvent:Connect(function(player: Player)
	local inventory = playerInventories[player.UserId]
	if not inventory or #inventory.jesters == 0 then return end
	local jesterName = inventory.jesters[1].name
	local joke = JesterCompanion.joke(player, jesterName)
	if joke then
		jokeResultEvent:FireClient(player, joke)
	end
end)

-- Switch visible companion
switchJesterEvent.OnServerEvent:Connect(function(player: Player, jesterId: string)
	local inventory = playerInventories[player.UserId]
	if not inventory then return end

	for _, jester in inventory.jesters do
		if jester.id == jesterId then
			JesterCompanion.spawn(player, jester)
			break
		end
	end
end)

print("🎪 All systems ready. Waiting for players...")
