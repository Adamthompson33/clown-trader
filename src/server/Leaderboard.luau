-- Leaderboard — Server-side leaderboard using OrderedDataStore
-- Updates on mission completion, displays top players

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Leaderboard = {}

-- OrderedDataStores (auto-sorted by Roblox)
local goldLeaderboard = DataStoreService:GetOrderedDataStore("Leaderboard_Gold_v1")

-- ═══ Update Leaderboard ═══

function Leaderboard.updatePlayerGold(player: Player, totalGold: number)
	local success, err = pcall(function()
		goldLeaderboard:SetAsync("player_" .. player.UserId, math.max(0, math.floor(totalGold)))
	end)
	if not success then
		warn("[Leaderboard] Failed to update gold for " .. player.Name .. ": " .. tostring(err))
	end
end

-- ═══ Get Top Players ═══

function Leaderboard.getTopPlayers(count: number?): { { name: string, gold: number, rank: number } }
	local top = {}
	count = count or 10

	local success, pages = pcall(function()
		return goldLeaderboard:GetSortedAsync(false, count)
	end)

	if not success or not pages then
		return top
	end

	local data = pages:GetCurrentPage()
	for rank, entry in data do
		local userId = tonumber(string.match(entry.key, "player_(%d+)"))
		local playerName = "Unknown"

		if userId then
			local nameSuccess, name = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)
			if nameSuccess and name then
				playerName = name
			end
		end

		table.insert(top, {
			name = playerName,
			gold = entry.value,
			rank = rank,
		})
	end

	return top
end

-- ═══ Leaderstats (Roblox built-in player list) ═══

function Leaderboard.createLeaderstats(player: Player, inventory: { [string]: any })
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local goldStat = Instance.new("IntValue")
	goldStat.Name = "Gold"
	goldStat.Value = inventory.gold or 0
	goldStat.Parent = leaderstats

	local jestersStat = Instance.new("IntValue")
	jestersStat.Name = "Jesters"
	jestersStat.Value = #(inventory.jesters or {})
	jestersStat.Parent = leaderstats
end

function Leaderboard.updateLeaderstats(player: Player, inventory: { [string]: any })
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return end

	local goldStat = leaderstats:FindFirstChild("Gold")
	if goldStat then
		goldStat.Value = inventory.gold or 0
	end

	local jestersStat = leaderstats:FindFirstChild("Jesters")
	if jestersStat then
		jestersStat.Value = #(inventory.jesters or {})
	end
end

return Leaderboard
