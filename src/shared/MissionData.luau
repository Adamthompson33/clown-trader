-- MissionData — Shared mission constants
-- Used by both server (logic) and client (UI display)

local MissionData = {}

-- ═══ Trade Run Outcomes ═══

MissionData.TradeRunOutcomes = {
	{
		name = "Great Trade",
		icon = "💰",
		goldMin = 50,
		goldMax = 150,
		weight = 20,        -- weighted by Intelligence + Luck
		message = " pulled off a brilliant trade!",
	},
	{
		name = "Fair Trade",
		icon = "🪙",
		goldMin = 10,
		goldMax = 40,
		weight = 50,
		message = " made a decent deal.",
	},
	{
		name = "Bad Trade",
		icon = "📉",
		goldMin = -30,
		goldMax = -5,
		weight = 25,
		message = " got fleeced at the market.",
	},
	{
		name = "Special Event",
		icon = "🎪",
		goldMin = 80,
		goldMax = 200,
		weight = 5,
		message = " found a barrel of golden rubber chickens!",
	},
}

-- ═══ Royal Court Performance Types ═══

MissionData.PerformanceTypes = {
	"juggling flaming pies",
	"telling jokes about the royal accountant",
	"doing a backflip off the throne",
	"impersonating the court wizard",
	"playing a tiny violin very badly",
	"pulling coins from the King's ear",
	"dancing with an invisible partner",
	"reciting poetry about cheese",
	"balancing a fish on their nose",
	"doing magic tricks with a rubber chicken",
}

-- ═══ King Moods ═══

MissionData.KingMoods = {
	{
		name = "Generous",
		icon = "👑",
		goldMultiplier = 2.0,
		laughChance = 60,   -- % chance King laughs
		rageChance = 5,     -- % chance King rages
	},
	{
		name = "Neutral",
		icon = "😐",
		goldMultiplier = 1.0,
		laughChance = 40,
		rageChance = 15,
	},
	{
		name = "Grumpy",
		icon = "😠",
		goldMultiplier = 0.5,
		laughChance = 20,
		rageChance = 40,
	},
}

-- ═══ Court Outcomes ═══

MissionData.CourtOutcomes = {
	laugh = {
		icon = "😂",
		goldMin = 40,
		goldMax = 120,
		message = "The King roared with laughter!",
	},
	neutral = {
		icon = "😐",
		goldMin = 5,
		goldMax = 20,
		message = "The King was unimpressed.",
	},
	rage = {
		icon = "🤬",
		goldMin = 0,
		goldMax = 0,
		jailTimeSeconds = 60,
		message = "The King threw a goblet! Jester is JAILED!",
	},
}

-- ═══ Cooldowns ═══

MissionData.TradeRunCooldown = 30    -- seconds
MissionData.RoyalCourtCooldown = 45  -- seconds
MissionData.JailTime = 60            -- seconds

-- ═══ King Mood Rotation ═══

MissionData.KingMoodDuration = 180   -- seconds before mood changes (3 min)

return MissionData
