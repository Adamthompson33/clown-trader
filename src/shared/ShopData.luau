-- ShopData — Egg prices and shop constants

local ShopData = {}

ShopData.Eggs = {
	{
		name = "Common Egg",
		icon = "🥚",
		price = 100,
		description = "A basic egg. Mostly Commons, but you never know...",
	},
	{
		name = "Rare Egg",
		icon = "🥚✨",
		price = 500,
		description = "Better odds for Rare+ Jesters.",
		rarityBoost = true, -- shifts weights toward higher rarities
	},
}

-- Rare Egg rarity weights (boosted)
ShopData.RareEggWeights = {
	{ name = "Common",    weight = 30 },
	{ name = "Rare",      weight = 40 },
	{ name = "Epic",      weight = 20 },
	{ name = "Legendary", weight = 8 },
	{ name = "Mythic",    weight = 2 },
}

ShopData.RareEggTotalWeight = 0
for _, r in ShopData.RareEggWeights do
	ShopData.RareEggTotalWeight += r.weight
end

return ShopData
