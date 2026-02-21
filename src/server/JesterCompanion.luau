-- JesterCompanion — Spawns a visible Jester NPC that follows the player
-- Jester appearance changes based on rarity and gender

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local JesterCompanion = {}

-- Rarity colors for the Jester body
local RARITY_COLORS = {
	Common = Color3.fromRGB(180, 180, 180),
	Rare = Color3.fromRGB(60, 120, 220),
	Epic = Color3.fromRGB(160, 50, 200),
	Legendary = Color3.fromRGB(255, 180, 0),
	Mythic = Color3.fromRGB(255, 50, 50),
}

local HAT_COLORS = {
	Common = Color3.fromRGB(200, 200, 100),
	Rare = Color3.fromRGB(80, 150, 255),
	Epic = Color3.fromRGB(200, 80, 255),
	Legendary = Color3.fromRGB(255, 215, 0),
	Mythic = Color3.fromRGB(255, 80, 80),
}

-- Active companions: { [userId] = { model, connection } }
local activeCompanions: { [number]: { model: Model, connection: RBXScriptConnection? } } = {}

function JesterCompanion.spawn(player: Player, jester: { [string]: any })
	-- Remove existing companion
	JesterCompanion.despawn(player)

	local character = player.Character
	if not character then return end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local bodyColor = RARITY_COLORS[jester.rarity] or RARITY_COLORS.Common
	local hatColor = HAT_COLORS[jester.rarity] or HAT_COLORS.Common

	-- Build Jester model
	local model = Instance.new("Model")
	model.Name = jester.name .. "_Companion"

	-- Body (torso)
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(1.5, 2, 1)
	body.Color = bodyColor
	body.Material = Enum.Material.SmoothPlastic
	body.Anchored = true
	body.CanCollide = false
	body.Parent = model

	-- Head
	local head = Instance.new("Part")
	head.Name = "Head"
	head.Shape = Enum.PartType.Ball
	head.Size = Vector3.new(1.2, 1.2, 1.2)
	head.Color = Color3.fromRGB(255, 220, 180)
	head.Material = Enum.Material.SmoothPlastic
	head.Anchored = true
	head.CanCollide = false
	head.Parent = model

	-- Jester hat (cone shape using wedge)
	local hat = Instance.new("Part")
	hat.Name = "Hat"
	hat.Size = Vector3.new(1.4, 1.5, 1.4)
	hat.Color = hatColor
	hat.Material = Enum.Material.Fabric
	hat.Anchored = true
	hat.CanCollide = false
	hat.Parent = model

	-- Hat bell (tip)
	local bell = Instance.new("Part")
	bell.Name = "Bell"
	bell.Shape = Enum.PartType.Ball
	bell.Size = Vector3.new(0.4, 0.4, 0.4)
	bell.Color = Color3.fromRGB(255, 215, 0)
	bell.Material = Enum.Material.Metal
	bell.Anchored = true
	bell.CanCollide = false
	bell.Parent = model

	-- Eyes
	local function makeEye(offset)
		local eye = Instance.new("Part")
		eye.Name = "Eye"
		eye.Shape = Enum.PartType.Ball
		eye.Size = Vector3.new(0.2, 0.2, 0.2)
		eye.Color = Color3.fromRGB(20, 20, 20)
		eye.Material = Enum.Material.SmoothPlastic
		eye.Anchored = true
		eye.CanCollide = false
		eye.Parent = model
		return eye
	end
	local eyeL = makeEye(-0.2)
	local eyeR = makeEye(0.2)

	-- Smile
	local smile = Instance.new("Part")
	smile.Name = "Smile"
	smile.Size = Vector3.new(0.5, 0.1, 0.1)
	smile.Color = Color3.fromRGB(200, 50, 50)
	smile.Material = Enum.Material.SmoothPlastic
	smile.Anchored = true
	smile.CanCollide = false
	smile.Parent = model

	-- Name tag
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 120, 0, 40)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = body

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0.6, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = jester.name
	nameLabel.TextColor3 = hatColor
	nameLabel.TextStrokeTransparency = 0.5
	nameLabel.TextScaled = true
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = billboard

	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size = UDim2.new(1, 0, 0.4, 0)
	rarityLabel.Position = UDim2.new(0, 0, 0.6, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = jester.rarity .. " " .. jester.personality
	rarityLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	rarityLabel.TextStrokeTransparency = 0.7
	rarityLabel.TextScaled = true
	rarityLabel.Font = Enum.Font.Gotham
	rarityLabel.Parent = billboard

	model.PrimaryPart = body
	model.Parent = workspace

	-- Follow player with bobbing animation
	local offset = Vector3.new(3, 0, 2)
	local time = 0

	local connection = RunService.Heartbeat:Connect(function(dt)
		time += dt
		local char = player.Character
		if not char then return end
		local root = char:FindFirstChild("HumanoidRootPart")
		if not root then return end

		local targetPos = root.Position + root.CFrame.RightVector * 3 + Vector3.new(0, -1, 0)
		local bob = math.sin(time * 3) * 0.3

		local bodyPos = targetPos + Vector3.new(0, bob + 1, 0)
		body.Position = bodyPos
		head.Position = bodyPos + Vector3.new(0, 1.3, 0)
		hat.Position = bodyPos + Vector3.new(0, 2.2, 0)
		bell.Position = bodyPos + Vector3.new(0, 3, 0) + Vector3.new(math.sin(time * 4) * 0.2, 0, 0)
		eyeL.Position = head.Position + Vector3.new(-0.2, 0.15, -0.5)
		eyeR.Position = head.Position + Vector3.new(0.2, 0.15, -0.5)
		smile.Position = head.Position + Vector3.new(0, -0.15, -0.55)
	end)

	activeCompanions[player.UserId] = { model = model, connection = connection }

	print("🎪 Spawned companion: " .. jester.name .. " (" .. jester.rarity .. ")")
end

function JesterCompanion.despawn(player: Player)
	local data = activeCompanions[player.UserId]
	if data then
		if data.connection then data.connection:Disconnect() end
		if data.model then data.model:Destroy() end
		activeCompanions[player.UserId] = nil
	end
end

-- ═══ Emotes ═══

function JesterCompanion.dance(player: Player)
	local data = activeCompanions[player.UserId]
	if not data or not data.model then return end

	local body = data.model:FindFirstChild("Body")
	if not body then return end

	-- Quick spin dance
	task.spawn(function()
		for i = 1, 8 do
			body.Orientation = Vector3.new(0, i * 45, 0)
			task.wait(0.1)
		end
		body.Orientation = Vector3.new(0, 0, 0)
	end)
end

function JesterCompanion.joke(player: Player, jesterName: string)
	local data = activeCompanions[player.UserId]
	if not data or not data.model then return end

	local jokes = {
		"Why did the trader cross the road? To get to the other SIDE of the spread!",
		"I told the King a joke about gold... it was PURE comedy!",
		"What's a Jester's favorite chart pattern? The LAUGHING stock!",
		"My portfolio is like my juggling... things keep DROPPING!",
		"The King said my act was PRICELESS... then paid me nothing!",
		"I invested in a ceiling fan company... business is looking UP!",
		"Why don't Jesters trade crypto? Too many CLOWN coins!",
		"My last trade was so bad, even the rubber chickens are laughing!",
		"The market crashed but at least my pratfalls are still UP!",
		"I asked the King for a raise. He raised the drawbridge!",
	}

	local joke = jokes[math.random(1, #jokes)]

	-- Show joke as chat bubble above Jester
	local body = data.model:FindFirstChild("Body")
	if not body then return end

	-- Remove old bubble
	local oldBubble = body:FindFirstChild("JokeBubble")
	if oldBubble then oldBubble:Destroy() end

	local bubble = Instance.new("BillboardGui")
	bubble.Name = "JokeBubble"
	bubble.Size = UDim2.new(0, 200, 0, 60)
	bubble.StudsOffset = Vector3.new(0, 5, 0)
	bubble.AlwaysOnTop = true
	bubble.Parent = body

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.fromRGB(255, 255, 240)
	bg.Parent = bubble
	local bgCorner = Instance.new("UICorner")
	bgCorner.CornerRadius = UDim.new(0, 8)
	bgCorner.Parent = bg

	local jokeLabel = Instance.new("TextLabel")
	jokeLabel.Size = UDim2.new(1, -10, 1, -6)
	jokeLabel.Position = UDim2.new(0, 5, 0, 3)
	jokeLabel.BackgroundTransparency = 1
	jokeLabel.Text = "😂 " .. joke
	jokeLabel.TextColor3 = Color3.fromRGB(40, 40, 40)
	jokeLabel.TextScaled = true
	jokeLabel.TextWrapped = true
	jokeLabel.Font = Enum.Font.Gotham
	jokeLabel.Parent = bg

	-- Remove after 5 seconds
	task.delay(5, function()
		if bubble and bubble.Parent then
			bubble:Destroy()
		end
	end)

	return joke
end

return JesterCompanion
