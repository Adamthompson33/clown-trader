-- JesterData — Shared constants and types for the Jester system
-- Used by both server and client

local JesterData = {}

-- ═══ Name Pools ═══

JesterData.MaleNames = {
	"Bongo", "Tumbles", "Sprocket", "Wobble", "Cheddar",
	"Noodle", "Pickles", "Bumble", "Fizz", "Crackers",
	"Jinx", "Muddle", "Rascal", "Twitch", "Bonkers",
	"Doodle", "Giggles", "Presto", "Quirk", "Zippy",
}

JesterData.FemaleNames = {
	"Sparkle", "Twirl", "Poppy", "Dazzle", "Bubbles",
	"Trixie", "Pepper", "Shimmer", "Whimsy", "Jingle",
	"Flicker", "Taffy", "Pixie", "Maple", "Glimmer",
	"Rosie", "Snapper", "Tinsel", "Wink", "Zara",
}

-- ═══ Rarity Config ═══

JesterData.Rarities = {
	{ name = "Common",    weight = 60, statMin = 20, statMax = 50 },
	{ name = "Rare",      weight = 25, statMin = 35, statMax = 65 },
	{ name = "Epic",      weight = 10, statMin = 50, statMax = 80 },
	{ name = "Legendary", weight = 4,  statMin = 65, statMax = 90 },
	{ name = "Mythic",    weight = 1,  statMin = 80, statMax = 100 },
}

-- Total weight for roll calculation
JesterData.TotalRarityWeight = 0
for _, r in JesterData.Rarities do
	JesterData.TotalRarityWeight += r.weight
end

-- ═══ Personalities ═══

JesterData.Personalities = { "contrarian", "risk-averse", "copycat", "gambler" }

-- ═══ Stat Names ═══

JesterData.StatNames = { "Luck", "Charm", "Intelligence", "Chaos" }

return JesterData
