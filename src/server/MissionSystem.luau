-- MissionSystem — Server-side mission logic
-- Handles Trade Runs, Royal Court, King mood, jail, cooldowns
-- ALL outcomes calculated server-side. No exceptions.

local MemoryStoreService = game:GetService("MemoryStoreService")

local JesterData = require(game.ReplicatedStorage.Shared.JesterData)
local MissionData = require(game.ReplicatedStorage.Shared.MissionData)

local MissionSystem = {}

-- ═══ State ═══

-- King mood (shared across all players in the server)
local currentKingMood = MissionData.KingMoods[math.random(1, #MissionData.KingMoods)]
local lastMoodChange = os.time()

-- Per-player cooldowns: { [userId] = { tradeRun = timestamp, royalCourt = timestamp } }
local cooldowns: { [number]: { [string]: number } } = {}

-- Per-jester jail times: { [jesterId] = releaseTimestamp }
local jailedJesters: { [string]: number } = {}

-- ═══ King Mood ═══

function MissionSystem.updateKingMood()
	local now = os.time()
	if now - lastMoodChange >= MissionData.KingMoodDuration then
		currentKingMood = MissionData.KingMoods[math.random(1, #MissionData.KingMoods)]
		lastMoodChange = now
		print("👑 The King's mood changed to: " .. currentKingMood.name .. " " .. currentKingMood.icon)
	end
end

function MissionSystem.getKingMood()
	MissionSystem.updateKingMood()
	return currentKingMood
end

-- ═══ Cooldowns ═══

function MissionSystem.isOnCooldown(userId: number, missionType: string): (boolean, number)
	local playerCooldowns = cooldowns[userId]
	if not playerCooldowns then return false, 0 end

	local lastRun = playerCooldowns[missionType]
	if not lastRun then return false, 0 end

	local cooldownTime = if missionType == "tradeRun"
		then MissionData.TradeRunCooldown
		else MissionData.RoyalCourtCooldown

	local elapsed = os.time() - lastRun
	if elapsed < cooldownTime then
		return true, cooldownTime - elapsed
	end

	return false, 0
end

function MissionSystem.setCooldown(userId: number, missionType: string)
	if not cooldowns[userId] then
		cooldowns[userId] = {}
	end
	cooldowns[userId][missionType] = os.time()
end

-- ═══ Jail ═══

function MissionSystem.isJailed(jesterId: string): (boolean, number)
	local releaseTime = jailedJesters[jesterId]
	if not releaseTime then return false, 0 end

	local now = os.time()
	if now < releaseTime then
		return true, releaseTime - now
	end

	-- Jail time served
	jailedJesters[jesterId] = nil
	return false, 0
end

function MissionSystem.jailJester(jesterId: string)
	jailedJesters[jesterId] = os.time() + MissionData.JailTime
end

-- ═══ Trade Run ═══

function MissionSystem.doTradeRun(player: Player, jester: { [string]: any }): { [string]: any }
	-- Check cooldown
	local onCooldown, remaining = MissionSystem.isOnCooldown(player.UserId, "tradeRun")
	if onCooldown then
		return { success = false, error = "Trade Run on cooldown! " .. remaining .. "s remaining." }
	end

	-- Check jail
	local jailed, jailRemaining = MissionSystem.isJailed(jester.id)
	if jailed then
		return { success = false, error = jester.name .. " is in jail! " .. jailRemaining .. "s remaining." }
	end

	-- Calculate weighted outcome using Intelligence + Luck
	local statBonus = (jester.stats.Intelligence + jester.stats.Luck) / 200 -- 0 to 1
	
	-- Better stats = higher chance of good outcomes
	-- Shift weights: good outcomes get bonus, bad outcomes get penalty
	local outcomes = {}
	for _, outcome in MissionData.TradeRunOutcomes do
		local adjustedWeight = outcome.weight
		if outcome.goldMin > 0 then
			-- Good outcome — boost with stats
			adjustedWeight = outcome.weight * (1 + statBonus)
		else
			-- Bad outcome — reduce with stats
			adjustedWeight = outcome.weight * (1 - statBonus * 0.5)
		end
		table.insert(outcomes, { outcome = outcome, weight = math.max(1, adjustedWeight) })
	end

	-- Roll
	local totalWeight = 0
	for _, o in outcomes do
		totalWeight += o.weight
	end

	local roll = math.random() * totalWeight
	local cumulative = 0
	local selectedOutcome = outcomes[1].outcome

	for _, o in outcomes do
		cumulative += o.weight
		if roll <= cumulative then
			selectedOutcome = o.outcome
			break
		end
	end

	-- Calculate gold
	local gold = math.random(selectedOutcome.goldMin, selectedOutcome.goldMax)

	-- Stat bonus to gold for positive outcomes
	if gold > 0 then
		gold = math.floor(gold * (1 + statBonus * 0.3))
	end

	-- Set cooldown
	MissionSystem.setCooldown(player.UserId, "tradeRun")

	print("📊 " .. player.Name .. "'s " .. jester.name .. ": " .. selectedOutcome.name 
		.. " → " .. (if gold >= 0 then "+" else "") .. gold .. " gold")

	return {
		success = true,
		missionType = "Trade Run",
		outcomeName = selectedOutcome.name,
		icon = selectedOutcome.icon,
		gold = gold,
		message = jester.name .. selectedOutcome.message,
	}
end

-- ═══ Royal Court ═══

function MissionSystem.doRoyalCourt(player: Player, jester: { [string]: any }): { [string]: any }
	-- Check cooldown
	local onCooldown, remaining = MissionSystem.isOnCooldown(player.UserId, "royalCourt")
	if onCooldown then
		return { success = false, error = "Royal Court on cooldown! " .. remaining .. "s remaining." }
	end

	-- Check jail
	local jailed, jailRemaining = MissionSystem.isJailed(jester.id)
	if jailed then
		return { success = false, error = jester.name .. " is in jail! " .. jailRemaining .. "s remaining." }
	end

	-- Update King mood
	MissionSystem.updateKingMood()

	-- Pick a random performance
	local performance = MissionData.PerformanceTypes[math.random(1, #MissionData.PerformanceTypes)]

	-- Calculate outcome using Charm + Chaos + King mood
	local charmBonus = jester.stats.Charm / 100      -- 0 to 1
	local chaosBonus = jester.stats.Chaos / 100       -- 0 to 1
	local performanceSkill = (charmBonus * 0.7) + (chaosBonus * 0.3)

	-- Roll for King's reaction
	local laughChance = currentKingMood.laughChance + (performanceSkill * 20)
	local rageChance = currentKingMood.rageChance - (performanceSkill * 15)
	rageChance = math.max(2, rageChance) -- always at least 2% rage chance

	local roll = math.random(1, 100)

	local result
	if roll <= laughChance then
		-- King laughs!
		result = MissionData.CourtOutcomes.laugh
		local gold = math.random(result.goldMin, result.goldMax)
		gold = math.floor(gold * currentKingMood.goldMultiplier)
		gold = math.floor(gold * (1 + performanceSkill * 0.3))

		MissionSystem.setCooldown(player.UserId, "royalCourt")

		print("😂 " .. player.Name .. "'s " .. jester.name .. " performed: " .. performance 
			.. " → King LAUGHED! +" .. gold .. " gold")

		return {
			success = true,
			missionType = "Royal Court",
			outcomeName = "King Laughs",
			icon = result.icon,
			gold = gold,
			message = jester.name .. " performed " .. performance .. ". " .. result.message,
			kingMood = currentKingMood.name,
			performance = performance,
		}
	elseif roll > (100 - rageChance) then
		-- King rages! Jester jailed!
		result = MissionData.CourtOutcomes.rage
		MissionSystem.jailJester(jester.id)
		MissionSystem.setCooldown(player.UserId, "royalCourt")

		print("🤬 " .. player.Name .. "'s " .. jester.name .. " performed: " .. performance 
			.. " → King RAGED! JAILED for " .. MissionData.JailTime .. "s!")

		return {
			success = true,
			missionType = "Royal Court",
			outcomeName = "King Rages",
			icon = result.icon,
			gold = 0,
			message = jester.name .. " performed " .. performance .. ". " .. result.message,
			kingMood = currentKingMood.name,
			performance = performance,
			jailed = true,
			jailTimeRemaining = MissionData.JailTime,
		}
	else
		-- King unimpressed
		result = MissionData.CourtOutcomes.neutral
		local gold = math.random(result.goldMin, result.goldMax)
		MissionSystem.setCooldown(player.UserId, "royalCourt")

		print("😐 " .. player.Name .. "'s " .. jester.name .. " performed: " .. performance 
			.. " → King unimpressed. +" .. gold .. " gold")

		return {
			success = true,
			missionType = "Royal Court",
			outcomeName = "King Unimpressed",
			icon = result.icon,
			gold = gold,
			message = jester.name .. " performed " .. performance .. ". " .. result.message,
			kingMood = currentKingMood.name,
			performance = performance,
		}
	end
end

return MissionSystem
