-- MapBuilder — Creates the Clown Trader world
-- Medieval castle courtyard with market stalls and a throne room

local MapBuilder = {}

local function createPart(name, size, position, color, material, parent)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Anchored = true
	part.Locked = true
	part.Parent = parent or workspace
	return part
end

function MapBuilder.build()
	-- Remove default baseplate
	local oldBase = workspace:FindFirstChild("Baseplate")
	if oldBase then oldBase:Destroy() end

	local map = Instance.new("Folder")
	map.Name = "ClownTraderMap"
	map.Parent = workspace

	-- ═══ Ground ═══
	local ground = createPart("Ground", Vector3.new(300, 2, 300), Vector3.new(0, -1, 0),
		Color3.fromRGB(140, 120, 80), Enum.Material.Cobblestone, map)

	-- Grass borders
	createPart("GrassLeft", Vector3.new(100, 1, 300), Vector3.new(-200, -0.5, 0),
		Color3.fromRGB(60, 140, 40), Enum.Material.Grass, map)
	createPart("GrassRight", Vector3.new(100, 1, 300), Vector3.new(200, -0.5, 0),
		Color3.fromRGB(60, 140, 40), Enum.Material.Grass, map)
	createPart("GrassBack", Vector3.new(500, 1, 100), Vector3.new(0, -0.5, -200),
		Color3.fromRGB(60, 140, 40), Enum.Material.Grass, map)

	-- ═══ Castle Walls ═══
	local wallColor = Color3.fromRGB(130, 130, 130)
	local wallMat = Enum.Material.Brick

	-- Back wall
	createPart("WallBack", Vector3.new(200, 30, 5), Vector3.new(0, 14, -100),
		wallColor, wallMat, map)
	-- Left wall
	createPart("WallLeft", Vector3.new(5, 30, 200), Vector3.new(-100, 14, 0),
		wallColor, wallMat, map)
	-- Right wall
	createPart("WallRight", Vector3.new(5, 30, 200), Vector3.new(100, 14, 0),
		wallColor, wallMat, map)

	-- Towers (corners)
	for _, pos in {
		Vector3.new(-100, 17, -100),
		Vector3.new(100, 17, -100),
		Vector3.new(-100, 17, 100),
		Vector3.new(100, 17, 100),
	} do
		createPart("Tower", Vector3.new(12, 35, 12), pos,
			Color3.fromRGB(110, 110, 110), wallMat, map)
		-- Tower top
		createPart("TowerTop", Vector3.new(14, 3, 14), pos + Vector3.new(0, 19, 0),
			Color3.fromRGB(90, 90, 90), wallMat, map)
	end

	-- ═══ Throne Room (back center) ═══
	local throneArea = Instance.new("Folder")
	throneArea.Name = "ThroneRoom"
	throneArea.Parent = map

	-- Platform
	createPart("ThronePlatform", Vector3.new(40, 3, 20), Vector3.new(0, 0.5, -80),
		Color3.fromRGB(120, 40, 40), Enum.Material.Marble, throneArea)
	-- Steps
	createPart("Step1", Vector3.new(40, 1, 5), Vector3.new(0, -0.5, -68),
		Color3.fromRGB(140, 50, 50), Enum.Material.Marble, throneArea)
	-- Throne (chair)
	createPart("ThroneSeat", Vector3.new(6, 4, 4), Vector3.new(0, 4, -85),
		Color3.fromRGB(180, 150, 30), Enum.Material.Metal, throneArea)
	createPart("ThroneBack", Vector3.new(6, 10, 2), Vector3.new(0, 9, -87),
		Color3.fromRGB(180, 150, 30), Enum.Material.Metal, throneArea)
	-- Royal carpet
	createPart("Carpet", Vector3.new(8, 0.2, 60), Vector3.new(0, 0.1, -50),
		Color3.fromRGB(150, 20, 20), Enum.Material.Fabric, throneArea)

	-- ═══ Market Stalls ═══
	local stallColors = {
		Color3.fromRGB(180, 80, 40),
		Color3.fromRGB(40, 120, 160),
		Color3.fromRGB(140, 60, 140),
		Color3.fromRGB(60, 140, 80),
	}

	local stallPositions = {
		{ pos = Vector3.new(-40, 0, 20), name = "Trade Stall" },
		{ pos = Vector3.new(40, 0, 20), name = "Egg Merchant" },
		{ pos = Vector3.new(-40, 0, 60), name = "Curiosities" },
		{ pos = Vector3.new(40, 0, 60), name = "Fortune Teller" },
	}

	for i, stall in stallPositions do
		local stallFolder = Instance.new("Folder")
		stallFolder.Name = stall.name
		stallFolder.Parent = map

		-- Counter
		createPart("Counter", Vector3.new(14, 4, 6), stall.pos + Vector3.new(0, 2, 0),
			Color3.fromRGB(120, 80, 40), Enum.Material.Wood, stallFolder)
		-- Roof supports
		createPart("PoleL", Vector3.new(1, 8, 1), stall.pos + Vector3.new(-6, 4, 0),
			Color3.fromRGB(100, 70, 30), Enum.Material.Wood, stallFolder)
		createPart("PoleR", Vector3.new(1, 8, 1), stall.pos + Vector3.new(6, 4, 0),
			Color3.fromRGB(100, 70, 30), Enum.Material.Wood, stallFolder)
		-- Awning
		createPart("Awning", Vector3.new(16, 0.5, 8), stall.pos + Vector3.new(0, 8.5, 0),
			stallColors[i], Enum.Material.Fabric, stallFolder)

		-- Sign
		local sign = createPart("Sign", Vector3.new(10, 3, 0.5), stall.pos + Vector3.new(0, 10.5, 0),
			Color3.fromRGB(60, 40, 20), Enum.Material.Wood, stallFolder)
		local surfaceGui = Instance.new("SurfaceGui")
		surfaceGui.Parent = sign
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.Text = stall.name
		label.TextColor3 = Color3.fromRGB(255, 215, 0)
		label.TextScaled = true
		label.Font = Enum.Font.GothamBold
		label.Parent = surfaceGui
	end

	-- ═══ Fountain (center) ═══
	createPart("FountainBase", Vector3.new(16, 2, 16), Vector3.new(0, 1, 30),
		Color3.fromRGB(160, 160, 170), Enum.Material.Marble, map)
	createPart("FountainPillar", Vector3.new(4, 8, 4), Vector3.new(0, 6, 30),
		Color3.fromRGB(170, 170, 180), Enum.Material.Marble, map)
	createPart("FountainTop", Vector3.new(8, 1, 8), Vector3.new(0, 10.5, 30),
		Color3.fromRGB(170, 170, 180), Enum.Material.Marble, map)

	-- ═══ Spawn Point ═══
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = Vector3.new(0, 0.5, 50)
	spawn.Color = Color3.fromRGB(100, 80, 60)
	spawn.Material = Enum.Material.Cobblestone
	spawn.Anchored = true
	spawn.CanCollide = true
	spawn.Locked = true
	spawn.Neutral = true
	spawn.Parent = map

	-- ═══ Lighting ═══
	local lighting = game:GetService("Lighting")
	lighting.ClockTime = 14 -- afternoon sun
	lighting.Brightness = 1.5
	lighting.Ambient = Color3.fromRGB(80, 70, 60)
	lighting.OutdoorAmbient = Color3.fromRGB(120, 110, 100)
	lighting.GeographicLatitude = 40

	-- Warm atmosphere
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.3
	atmosphere.Offset = 0.25
	atmosphere.Color = Color3.fromRGB(200, 180, 150)
	atmosphere.Decay = Color3.fromRGB(120, 100, 80)
	atmosphere.Haze = 2
	atmosphere.Glare = 0.5
	atmosphere.Parent = lighting

	print("🏰 Castle courtyard built!")
end

return MapBuilder
