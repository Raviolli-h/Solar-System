-- The office lobby: one door per topic.
local Posters = require(script.Parent.Posters)
local Debris = game:GetService("Debris")

local Lobby = {}

local WIDTH, DEPTH, HEIGHT = 160, 72, 20
local DOOR_REACH = 4.5
local rgb = Color3.fromRGB

local function part(parent, name, size, cframe, color, material, solid)
	local object = Instance.new("Part")
	object.Name = name
	object.Size = size
	object.CFrame = cframe
	object.Color = color
	object.Material = material or Enum.Material.SmoothPlastic
	object.Anchored = true
	object.CanCollide = solid ~= false
	object.CanTouch = false
	object.TopSurface = Enum.SurfaceType.Smooth
	object.BottomSurface = Enum.SurfaceType.Smooth
	object.Parent = parent
	return object
end

local function decoration(parent, name, size, cframe, color, material)
	return part(parent, name, size, cframe, color, material, false)
end

local function seat(parent, size, cframe, color)
	local object = Instance.new("Seat")
	object.Name = "Seat"
	object.Size = size
	object.CFrame = cframe
	object.Color = color
	object.Material = Enum.Material.Fabric
	object.Anchored = true
	object.Parent = parent
	return object
end

local function glow(parent, position, color, range)
	local anchor = decoration(parent, "Light", Vector3.new(0.2, 0.2, 0.2), CFrame.new(position), color)
	anchor.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range
	light.Brightness = 0.5
	light.Parent = anchor
end

-- Text on the face of a board that looks along the board's look direction.
local function sign(parent, size, cframe, content, color, background)
	local board = decoration(parent, "Sign", size, cframe, background or rgb(20, 24, 34))
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.LightInfluence = 0
	surface.Parent = board
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 1, -12)
	label.Position = UDim2.fromOffset(10, 6)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color
	label.Text = content
	label.Parent = surface
end

local function desk(folder, base)
	part(folder, "Desk", Vector3.new(9, 0.5, 4.5), base * CFrame.new(0, 3, 0), rgb(196, 160, 120), Enum.Material.Wood)
	for _, x in ipairs({ -4, 4 }) do
		part(folder, "Leg", Vector3.new(0.5, 3, 4), base * CFrame.new(x, 1.5, 0), rgb(40, 42, 50), Enum.Material.Metal)
	end
	for _, x in ipairs({ -2, 2 }) do
		decoration(folder, "Monitor", Vector3.new(3.4, 2.2, 0.25), base * CFrame.new(x, 4.9, 1), rgb(24, 26, 32))
		decoration(folder, "Screen", Vector3.new(3, 1.8, 0.1), base * CFrame.new(x, 4.9, 0.85), rgb(90, 170, 220), Enum.Material.Neon)
		decoration(folder, "Stand", Vector3.new(0.4, 0.8, 0.4), base * CFrame.new(x, 3.6, 1), rgb(40, 42, 50), Enum.Material.Metal)
		decoration(folder, "Keyboard", Vector3.new(2.4, 0.15, 0.9), base * CFrame.new(x, 3.35, -0.6), rgb(50, 52, 60))
	end
	seat(folder, Vector3.new(2.6, 0.5, 2.6), base * CFrame.new(0, 2, -4) * CFrame.Angles(0, math.pi, 0), rgb(46, 52, 70))
	part(folder, "Back", Vector3.new(2.6, 3, 0.5), base * CFrame.new(0, 3.5, -5.1), rgb(46, 52, 70), Enum.Material.Fabric)
	decoration(folder, "Post", Vector3.new(0.5, 1.8, 0.5), base * CFrame.new(0, 0.9, -4), rgb(40, 42, 50), Enum.Material.Metal)
end

local function sofa(folder, base)
	local upholstery = rgb(171, 101, 75)
	part(folder, "SofaBase", Vector3.new(14, 1.4, 5), base * CFrame.new(0, 0.7, 0), upholstery, Enum.Material.Fabric)
	for _, x in ipairs({ -4.5, 0, 4.5 }) do
		seat(folder, Vector3.new(4.2, 0.5, 4.2), base * CFrame.new(x, 1.65, 0.3), rgb(199, 130, 102))
		decoration(folder, "Cushion", Vector3.new(3, 2.5, 0.8), base * CFrame.new(x, 3.2, -2), rgb(222, 169, 137), Enum.Material.Fabric)
	end
	part(folder, "SofaBack", Vector3.new(14, 3.5, 1), base * CFrame.new(0, 2.7, -2.4), upholstery, Enum.Material.Fabric)
	for _, x in ipairs({ -7, 7 }) do
		part(folder, "SofaArm", Vector3.new(1, 2.2, 5), base * CFrame.new(x, 1.1, 0), upholstery, Enum.Material.Fabric)
	end
end

local function plant(folder, position)
	part(folder, "Pot", Vector3.new(2.4, 2.4, 2.4), CFrame.new(position + Vector3.new(0, 1.2, 0)), rgb(232, 232, 228), Enum.Material.Concrete)
	for _, leaf in ipairs({ { 0, 3.6, 0, 3 }, { 0.9, 4.8, 0.4, 2.2 }, { -0.8, 5.2, -0.5, 2 } }) do
		local ball = decoration(folder, "Leaves", Vector3.new(leaf[4], leaf[4], leaf[4]), CFrame.new(position + Vector3.new(leaf[1], leaf[2], leaf[3])), rgb(62, 140, 78), Enum.Material.Grass)
		ball.Shape = Enum.PartType.Ball
	end
end

local function door(folder, x, title, subtitle, color, frame)
	local base = frame or CFrame.new(x, 0, DEPTH / 2 - 0.8)
	decoration(folder, "DoorFrame", Vector3.new(11, 13, 0.6), base * CFrame.new(0, 6.5, 0), color, Enum.Material.Neon)
	decoration(folder, "Door", Vector3.new(9, 12, 0.8), base * CFrame.new(0, 6, -0.2), rgb(52, 40, 34), Enum.Material.Wood)
	decoration(folder, "Window", Vector3.new(5, 3, 0.3), base * CFrame.new(0, 9, -0.6), color, Enum.Material.Glass)
	decoration(folder, "Handle", Vector3.new(0.5, 1.6, 0.5), base * CFrame.new(-3.3, 5.5, -0.8), rgb(230, 190, 90), Enum.Material.Metal)
	decoration(folder, "Mat", Vector3.new(10, 0.15, 5), base * CFrame.new(0, 0.1, -3), color, Enum.Material.Fabric)
	sign(folder, Vector3.new(13, 3, 0.3), base * CFrame.new(0, 15, -0.3), title, color)
	sign(folder, Vector3.new(11, 1.6, 0.3), base * CFrame.new(0, 17.6, -0.3), subtitle, rgb(230, 236, 245))
	glow(folder, (base * CFrame.new(0, 9, -4)).Position, color, 20)
	return (base * CFrame.new(0, 0, -2)).Position
end

-- A server rack beside the networking door and a giant chip beside the FPGA door.
local function serverRack(folder, base)
	part(folder, "Rack", Vector3.new(5, 10, 3), base * CFrame.new(0, 5, 0), rgb(28, 30, 38), Enum.Material.Metal)
	for row = 1, 7 do
		decoration(folder, "Unit", Vector3.new(4.4, 0.9, 0.2), base * CFrame.new(0, row * 1.25, -1.55), rgb(60, 64, 76), Enum.Material.Metal)
		for light = 1, 3 do
			decoration(folder, "Led", Vector3.new(0.25, 0.25, 0.1), base * CFrame.new(-2 + light * 0.5, row * 1.25, -1.7),
				light == 1 and rgb(80, 255, 120) or rgb(90, 180, 255), Enum.Material.Neon)
		end
	end
end

local function giantChip(folder, base)
	part(folder, "Plinth", Vector3.new(6, 2, 6), base * CFrame.new(0, 1, 0), rgb(230, 230, 226), Enum.Material.Concrete)
	decoration(folder, "Package", Vector3.new(5, 5, 1), base * CFrame.new(0, 5, 0), rgb(24, 26, 30))
	for offset = -2, 2 do
		for _, side in ipairs({ -2.9, 2.9 }) do
			decoration(folder, "Pin", Vector3.new(0.8, 0.35, 0.3), base * CFrame.new(side, 5 + offset, 0), rgb(240, 200, 90), Enum.Material.Metal)
			decoration(folder, "Pin", Vector3.new(0.35, 0.8, 0.3), base * CFrame.new(offset, 5 + side, 0), rgb(240, 200, 90), Enum.Material.Metal)
		end
	end
	sign(folder, Vector3.new(3.6, 1.6, 0.1), base * CFrame.new(0, 5, -0.6), "FPGA", rgb(110, 255, 150), rgb(24, 26, 30))
end

-- Returns the lobby folder, the doors and where the player should stand.
function Lobby.build(onCoffee)
	local folder = Instance.new("Folder")
	folder.Name = "Lobby"

	part(folder, "Floor", Vector3.new(WIDTH, 2, DEPTH), CFrame.new(0, -1, 0), rgb(150, 112, 80), Enum.Material.WoodPlanks)
	part(folder, "Ceiling", Vector3.new(WIDTH, 1, DEPTH), CFrame.new(0, HEIGHT + 0.5, 0), rgb(238, 231, 218))
	decoration(folder, "Rug", Vector3.new(30, 0.12, 22), CFrame.new(0, 0.06, 4), rgb(38, 56, 90), Enum.Material.Fabric)

	local wallColor, trim = rgb(232, 230, 224), rgb(40, 48, 66)
	for _, wall in ipairs({
		{ Vector3.new(WIDTH, HEIGHT, 1), CFrame.new(0, HEIGHT / 2, DEPTH / 2) },
		{ Vector3.new(WIDTH, HEIGHT, 1), CFrame.new(0, HEIGHT / 2, -DEPTH / 2) },
		{ Vector3.new(1, HEIGHT, 28), CFrame.new(WIDTH / 2, HEIGHT / 2, -22) },
		{ Vector3.new(1, HEIGHT, 28), CFrame.new(WIDTH / 2, HEIGHT / 2, 22) },
		{ Vector3.new(1, HEIGHT, DEPTH), CFrame.new(-WIDTH / 2, HEIGHT / 2, 0) },
	}) do
		part(folder, "Wall", wall[1], wall[2], wallColor)
		decoration(folder, "Trim", Vector3.new(wall[1].X + 0.4, 1.2, wall[1].Z + 0.4), wall[2] * CFrame.new(0, -HEIGHT / 2 + 0.6, 0), trim)
		decoration(folder, "Cornice", Vector3.new(wall[1].X + 0.4, 0.6, wall[1].Z + 0.4), wall[2] * CFrame.new(0, HEIGHT / 2, 0), trim)
	end

	-- Evening city windows along both side walls.
	for _, side in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -22, -4, 14 }) do
			if side == 1 and z == -4 then
				continue
			end
			local x = side * (WIDTH / 2 - 0.6)
			decoration(folder, "Sky", Vector3.new(0.3, 10, 14), CFrame.new(x, 10, z), rgb(70, 96, 160))
			for building = -2, 2 do
				local tall = 3 + (building * 7 + z) % 5
				decoration(folder, "Building", Vector3.new(0.4, tall, 2.4), CFrame.new(x, 5 + tall / 2, z + building * 2.7), rgb(30, 36, 58))
				decoration(folder, "Lit", Vector3.new(0.5, 0.5, 0.6), CFrame.new(x, 4 + tall, z + building * 2.7), rgb(255, 214, 120), Enum.Material.Neon)
			end
			for _, bar in ipairs({ -7, 0, 7 }) do
				decoration(folder, "Mullion", Vector3.new(0.7, 10.4, 0.4), CFrame.new(x, 10, z + bar), trim, Enum.Material.Metal)
			end
		end
	end

	for _, x in ipairs({ -60, -30, 0, 30, 60 }) do
		for _, z in ipairs({ -18, 14 }) do
			decoration(folder, "LightBar", Vector3.new(14, 0.3, 1.2), CFrame.new(x, HEIGHT - 1, z), rgb(255, 244, 220), Enum.Material.Neon)
			glow(folder, Vector3.new(x, HEIGHT - 3, z), rgb(255, 236, 205), 34)
		end
	end

	for _, x in ipairs({ -30, 30 }) do
		desk(folder, CFrame.new(x, 0, -6))
		desk(folder, CFrame.new(x, 0, -22))
	end
	for _, plantAt in ipairs({ Vector3.new(-75, 0, 31), Vector3.new(75, 0, 31), Vector3.new(-75, 0, -31), Vector3.new(75, 0, -31) }) do
		plant(folder, plantAt)
	end

	-- A lounge corner and coffee point on the back wall.
	sofa(folder, CFrame.new(-10, 0, -32))
	part(folder, "Table", Vector3.new(7, 1.4, 3.5), CFrame.new(-10, 0.7, -25.5), rgb(70, 46, 34), Enum.Material.Wood)
	part(folder, "Counter", Vector3.new(10, 3.4, 3.5), CFrame.new(12, 1.7, -33.5), rgb(52, 60, 80))
	local machine = decoration(folder, "CoffeeMachine", Vector3.new(2.6, 3, 2), CFrame.new(10, 4.9, -34), rgb(30, 30, 36), Enum.Material.Metal)
	decoration(folder, "Mug", Vector3.new(0.8, 0.9, 0.8), CFrame.new(14, 3.85, -33), rgb(240, 240, 236))
	decoration(folder, "BaristaApron", Vector3.new(2.5, 2.8, 1.2), CFrame.new(16, 5.3, -34), rgb(58, 97, 76), Enum.Material.Fabric)
	local baristaHead = decoration(folder, "BaristaHead", Vector3.new(1.8, 1.8, 1.8), CFrame.new(16, 7.6, -34), rgb(215, 164, 120))
	baristaHead.Shape = Enum.PartType.Ball
	decoration(folder, "BaristaHat", Vector3.new(2.2, 0.6, 2.2), CFrame.new(16, 8.7, -34), rgb(52, 48, 42), Enum.Material.Fabric)
	sign(folder, Vector3.new(10, 2, 0.3), CFrame.new(12, 9, -35) * CFrame.Angles(0, math.pi, 0), "BRAIN CAFE", rgb(255, 213, 150))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Drink coffee"
	prompt.ObjectText = "Coffee machine"
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = machine
	local lastCoffee = {}
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
		if not hand or not hand:IsA("BasePart") or os.clock() < (lastCoffee[player] or 0) then
			return
		end
		lastCoffee[player] = os.clock() + 4
		local cup = Instance.new("Part")
		cup.Name = "CoffeeCup"
		cup.Size = Vector3.new(0.7, 0.9, 0.7)
		cup.Color = rgb(245, 239, 220)
		cup.Material = Enum.Material.SmoothPlastic
		cup.CanCollide = false
		cup.CanTouch = false
		cup.CanQuery = false
		cup.Massless = true
		cup.CFrame = hand.CFrame * CFrame.new(0, -0.7, -0.4)
		cup.Parent = folder
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1 = hand, cup
		weld.Parent = cup
		Debris:AddItem(cup, 3)
		onCoffee(player)
	end)

	-- Facing into the room from the back wall means turning round (pi).
	sign(folder, Vector3.new(40, 4, 0.3), CFrame.new(0, 16, -DEPTH / 2 + 0.8) * CFrame.Angles(0, math.pi, 0), "BRAIN QUEST: ZOMBIE ESCAPE", rgb(140, 235, 110))
	local doors = {
		{ topic = "maths", position = door(folder, -60, "MATHS", "KS2 SATs practice", rgb(255, 185, 90)) },
		{ topic = "english", position = door(folder, -40, "ENGLISH", "Words and reading", rgb(255, 155, 190)) },
		{ topic = "geography", position = door(folder, -20, "OUR WORLD", "Geography and facts", rgb(110, 220, 245)) },
		{ topic = "science", position = door(folder, 0, "SCIENCE", "Plants to magnets", rgb(155, 245, 120)) },
		{ topic = "coding", position = door(folder, 20, "CODING", "Logic and online safety", rgb(185, 150, 255)) },
		{ topic = "networking", position = door(folder, 40, "NETWORKING", "Routers and protocols", rgb(90, 190, 255)) },
		{ topic = "fpga", position = door(folder, 60, "FPGA / VHDL", "Flip-flops and timing", rgb(100, 255, 140)) },
	}
	-- The east wall opens into a separate GCSE study lounge.
	local wingCenter = WIDTH / 2 + 32
	part(folder, "GCSEFloor", Vector3.new(64, 2, DEPTH), CFrame.new(wingCenter, -1, 0), rgb(140, 105, 78), Enum.Material.WoodPlanks)
	part(folder, "GCSECeiling", Vector3.new(64, 1, DEPTH), CFrame.new(wingCenter, HEIGHT + 0.5, 0), rgb(238, 231, 218))
	for _, wall in ipairs({
		{ Vector3.new(64, HEIGHT, 1), CFrame.new(wingCenter, HEIGHT / 2, -DEPTH / 2) },
		{ Vector3.new(64, HEIGHT, 1), CFrame.new(wingCenter, HEIGHT / 2, DEPTH / 2) },
		{ Vector3.new(1, HEIGHT, DEPTH), CFrame.new(WIDTH / 2 + 64, HEIGHT / 2, 0) },
	}) do
		part(folder, "GCSEWall", wall[1], wall[2], rgb(224, 222, 211))
	end
	decoration(folder, "GCSERug", Vector3.new(30, 0.12, 24), CFrame.new(wingCenter, 0.06, 0), rgb(52, 82, 83), Enum.Material.Fabric)
	sign(folder, Vector3.new(16, 3, 0.3), CFrame.new(WIDTH / 2 - 0.6, 16, 0) * CFrame.Angles(0, math.pi / 2, 0), "GCSEs CORE", rgb(255, 213, 150))
	sign(folder, Vector3.new(24, 3, 0.3), CFrame.new(wingCenter, 16, -DEPTH / 2 + 0.6) * CFrame.Angles(0, math.pi, 0), "GCSEs CORE", rgb(255, 213, 150))
	for _, x in ipairs({ wingCenter - 20, wingCenter, wingCenter + 20 }) do
		decoration(folder, "Pendant", Vector3.new(2.8, 0.6, 2.8), CFrame.new(x, HEIGHT - 2, 0), rgb(255, 229, 174), Enum.Material.Neon)
		glow(folder, Vector3.new(x, HEIGHT - 3, 0), rgb(255, 225, 175), 30)
	end
	sofa(folder, CFrame.new(wingCenter, 0, -31))
	part(folder, "CoffeeTable", Vector3.new(8, 1.4, 4), CFrame.new(wingCenter, 0.7, -24), rgb(86, 59, 45), Enum.Material.Wood)
	plant(folder, Vector3.new(84, 0, 30))
	plant(folder, Vector3.new(84, 0, -30))
	for _, entry in ipairs({
		{ topic = "gcseMaths", title = "GCSE MATHS", subtitle = "Algebra and geometry", z = -20, color = rgb(255, 185, 90) },
		{ topic = "gcseScience", title = "GCSE SCIENCE", subtitle = "Biology, chemistry, physics", z = 0, color = rgb(155, 245, 120) },
		{ topic = "gcseEnglish", title = "GCSE ENGLISH", subtitle = "Language and analysis", z = 20, color = rgb(255, 155, 190) },
	}) do
		local frame = CFrame.new(WIDTH / 2 + 63.2, 0, entry.z) * CFrame.Angles(0, math.pi / 2, 0)
		table.insert(doors, { topic = entry.topic, position = door(folder, 0, entry.title, entry.subtitle, entry.color, frame) })
	end
	serverRack(folder, CFrame.new(-70, 0, 31))
	giantChip(folder, CFrame.new(70, 0, 31))
	Posters.hang(folder, "networking", 1, CFrame.new(-WIDTH / 2 + 1, 8, 27) * CFrame.Angles(0, -math.pi / 2, 0))
	Posters.hang(folder, "fpga", 1, CFrame.new(WIDTH / 2 - 1, 8, 27) * CFrame.Angles(0, math.pi / 2, 0))

	folder.Parent = workspace
	return folder, doors, CFrame.lookAt(Vector3.new(0, 4, -14), Vector3.new(0, 4, DEPTH / 2))
end

-- The topic whose door the position is at, if any.
function Lobby.doorAt(doors, position)
	for _, entry in ipairs(doors) do
		local offset = position - entry.position
		if Vector3.new(offset.X, 0, offset.Z).Magnitude < DOOR_REACH then
			return entry.topic
		end
	end
	return nil
end

return Lobby
