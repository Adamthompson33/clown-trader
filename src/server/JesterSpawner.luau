-- JesterSpawner — Server-side Jester creation and DataStore management
-- All Jester logic runs here. Client never touches inventory data.

local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")

local JesterData = require(game.ReplicatedStorage.Shared.JesterData)
local ShopData = require(game.ReplicatedStorage.Shared.ShopData)

local JesterSpawner = {}

-- DataStore for player inventories
local JesterStore = DataStoreService:GetDataStore("JesterInventory_v1")

-- ═══ Jester Generation ═══

-- Roll a rarity based on weights
function JesterSpawner.rollRarity(): { name: string, statMin: number, statMax: number }
	local roll = math.random(1, JesterData.TotalRarityWeight)
	local cumulative = 0

	for _, r in JesterData.Rarities do
		cumulative += r.weight
		if roll <= cumulative then
			return r
		end
	end

	-- Fallback (should never hit)
	return JesterData.Rarities[1]
end

-- Generate a random stat within rarity range
function JesterSpawner.rollStat(statMin: number, statMax: number): number
	return math.random(statMin, statMax)
end

-- Roll rarity with boosted weights (for rare eggs)
function JesterSpawner.rollBoostedRarity(): { name: string, statMin: number, statMax: number }
	local roll = math.random(1, ShopData.RareEggTotalWeight)
	local cumulative = 0

	for _, rw in ShopData.RareEggWeights do
		cumulative += rw.weight
		if roll <= cumulative then
			-- Find the full rarity data from JesterData
			for _, r in JesterData.Rarities do
				if r.name == rw.name then
					return r
				end
			end
		end
	end

	return JesterData.Rarities[1]
end

-- Generate a unique Jester
function JesterSpawner.createJester(forceRarity: string?, boosted: boolean?): { [string]: any }
	-- Roll rarity (or use forced rarity for starter egg)
	local rarity = nil
	if forceRarity then
		for _, r in JesterData.Rarities do
			if r.name == forceRarity then
				rarity = r
				break
			end
		end
	end
	if not rarity then
		if boosted then
			rarity = JesterSpawner.rollBoostedRarity()
		else
			rarity = JesterSpawner.rollRarity()
		end
	end

	-- Gender (50/50)
	local gender = if math.random(1, 2) == 1 then "male" else "female"

	-- Name from gender pool
	local namePool = if gender == "male" then JesterData.MaleNames else JesterData.FemaleNames
	local name = namePool[math.random(1, #namePool)]

	-- Personality
	local personality = JesterData.Personalities[math.random(1, #JesterData.Personalities)]

	-- Stats (rolled within rarity range)
	local stats = {}
	for _, statName in JesterData.StatNames do
		stats[statName] = JesterSpawner.rollStat(rarity.statMin, rarity.statMax)
	end

	-- Unique ID
	local id = HttpService:GenerateGUID(false)

	return {
		id = id,
		name = name,
		gender = gender,
		rarity = rarity.name,
		personality = personality,
		stats = stats,
		createdAt = os.time(),
		missionsCompleted = 0,
		totalGoldEarned = 0,
	}
end

-- ═══ DataStore Operations ═══

-- Load player's Jester inventory from DataStore
function JesterSpawner.loadInventory(player: Player): { [string]: any }
	local key = "player_" .. player.UserId

	local success, data = pcall(function()
		return JesterStore:GetAsync(key)
	end)

	if success and data then
		return data
	end

	-- Return empty inventory for new players
	return {
		jesters = {},
		gold = 0,
		eggsOpened = 0,
		joinedAt = os.time(),
	}
end

-- Save player's inventory to DataStore
function JesterSpawner.saveInventory(player: Player, inventory: { [string]: any }): boolean
	local key = "player_" .. player.UserId

	local success, err = pcall(function()
		JesterStore:SetAsync(key, inventory)
	end)

	if not success then
		warn("[JesterSpawner] Failed to save inventory for " .. player.Name .. ": " .. tostring(err))
	end

	return success
end

-- ═══ First Join Logic ═══

-- Handle a player joining — check if they need a starter Jester
function JesterSpawner.onPlayerJoin(player: Player): { [string]: any }?
	local inventory = JesterSpawner.loadInventory(player)

	-- Already has Jesters — just return inventory
	if #inventory.jesters > 0 then
		print("🎪 " .. player.Name .. " loaded with " .. #inventory.jesters .. " Jester(s)")
		return inventory
	end

	-- First join — spawn a free Common starter Jester
	print("🎪 " .. player.Name .. " is new! Spawning starter Jester...")

	local starterJester = JesterSpawner.createJester("Common")
	table.insert(inventory.jesters, starterJester)
	inventory.eggsOpened = 1

	-- Save immediately
	JesterSpawner.saveInventory(player, inventory)

	print("🎪 " .. player.Name .. " received: " .. starterJester.name 
		.. " (" .. starterJester.gender .. " " .. starterJester.rarity 
		.. " " .. starterJester.personality .. ")"
		.. " | Luck:" .. starterJester.stats.Luck
		.. " Charm:" .. starterJester.stats.Charm
		.. " Int:" .. starterJester.stats.Intelligence
		.. " Chaos:" .. starterJester.stats.Chaos)

	return inventory
end

-- ═══ Egg Opening ═══

-- Open an egg and add the Jester to player's inventory
function JesterSpawner.openEgg(player: Player, eggIndex: number?): { [string]: any }?
	local inventory = JesterSpawner.loadInventory(player)
	local idx = eggIndex or 1
	local eggInfo = ShopData.Eggs[idx]
	local boosted = eggInfo and eggInfo.rarityBoost or false

	local newJester = JesterSpawner.createJester(nil, boosted)
	table.insert(inventory.jesters, newJester)
	inventory.eggsOpened += 1

	JesterSpawner.saveInventory(player, inventory)

	print("🥚 " .. player.Name .. " opened a " .. (eggInfo and eggInfo.name or "egg") .. ": " .. newJester.name
		.. " (" .. newJester.gender .. " " .. newJester.rarity
		.. " " .. newJester.personality .. ")")

	return newJester, inventory
end

return JesterSpawner
