-- Builds the street maze: houses, hedges and brick walls around asphalt streets.
local Maze = require(script.Parent.Maze)
local Posters = require(script.Parent.Posters)

local Town = {}

local CELL = 26
local THICKNESS = 6
local HEIGHT = 11
Town.CELL = CELL

local rgb = Color3.fromRGB
local HOUSE_COLORS = { rgb(214, 126, 98), rgb(122, 162, 196), rgb(226, 204, 150), rgb(150, 180, 140), rgb(188, 156, 196), rgb(220, 220, 214) }
local ROOF_COLORS = { rgb(112, 52, 46), rgb(58, 66, 84), rgb(92, 70, 52) }

local function part(parent, name, size, cframe, color, material)
	local object = Instance.new("Part")
	object.Name = name
	object.Size = size
	object.CFrame = cframe
	object.Color = color
	object.Material = material or Enum.Material.SmoothPlastic
	object.Anchored = true
	object.TopSurface = Enum.SurfaceType.Smooth
	object.BottomSurface = Enum.SurfaceType.Smooth
	object.Parent = parent
	return object
end

local function decoration(parent, name, size, cframe, color, material)
	local object = part(parent, name, size, cframe, color, material)
	object.CanCollide = false
	object.CanQuery = false
	object.CanTouch = false
	return object
end

function Town.center(size, index, height)
	local x, y = Maze.coordinates(size, index)
	return Vector3.new((x - 0.5) * CELL, height or 0, (y - 0.5) * CELL)
end

function Town.cellAt(size, position)
	local x = math.clamp(math.floor(position.X / CELL) + 1, 1, size)
	local y = math.clamp(math.floor(position.Z / CELL) + 1, 1, size)
	return Maze.index(size, x, y)
end

-- A wall segment runs along the local X axis of base.
local function house(folder, base, length)
	local color = HOUSE_COLORS[math.random(#HOUSE_COLORS)]
	part(folder, "House", Vector3.new(length, HEIGHT, THICKNESS), base * CFrame.new(0, HEIGHT / 2, 0), color, Enum.Material.Brick)
	local roof = ROOF_COLORS[math.random(#ROOF_COLORS)]
	for _, side in ipairs({ -1, 1 }) do
		-- A wedge's thin edge faces its -Z side, so turn each half to slope away from the ridge.
		local slope = Instance.new("WedgePart")
		slope.Size = Vector3.new(length, 4, THICKNESS / 2 + 0.6)
		slope.CFrame = base * CFrame.new(0, HEIGHT + 2, side * slope.Size.Z / 2) * CFrame.Angles(0, side == 1 and math.pi or 0, 0)
		slope.Color = roof
		slope.Material = Enum.Material.Slate
		slope.Anchored = true
		slope.CanCollide = false
		slope.CanQuery = false
		slope.Parent = folder
		local face = side * (THICKNESS / 2 + 0.1)
		decoration(folder, "Door", Vector3.new(3.4, 6, 0.2), base * CFrame.new(0, 3, face), rgb(88, 56, 38), Enum.Material.Wood)
		decoration(folder, "Knob", Vector3.new(0.35, 0.35, 0.35), base * CFrame.new(1, 3, face + side * 0.2), rgb(240, 200, 80), Enum.Material.Metal)
		for _, x in ipairs({ -length * 0.3, length * 0.3 }) do
			local lit = math.random() < 0.55
			decoration(folder, "Frame", Vector3.new(4.4, 3.9, 0.15), base * CFrame.new(x, 6, face), rgb(245, 245, 240))
			decoration(folder, "Window", Vector3.new(3.8, 3.3, 0.25), base * CFrame.new(x, 6, face),
				lit and rgb(255, 214, 120) or rgb(48, 62, 88), lit and Enum.Material.Neon or Enum.Material.Glass)
		end
	end
end

local function hedge(folder, base, length)
	part(folder, "Hedge", Vector3.new(length, HEIGHT - 2, THICKNESS - 1), base * CFrame.new(0, (HEIGHT - 2) / 2, 0), rgb(56, 110, 60), Enum.Material.Grass)
	for x = -length / 2 + 2, length / 2 - 2, 4 do
		local bush = decoration(folder, "Bush", Vector3.new(4.5, 4.5, 4.5), base * CFrame.new(x, HEIGHT - 2, 0), rgb(66, 128, 68), Enum.Material.Grass)
		bush.Shape = Enum.PartType.Ball
	end
end

local function brickWall(folder, base, length)
	part(folder, "Wall", Vector3.new(length, HEIGHT - 1, THICKNESS - 2), base * CFrame.new(0, (HEIGHT - 1) / 2, 0), rgb(134, 78, 66), Enum.Material.Brick)
	decoration(folder, "Cap", Vector3.new(length, 0.8, THICKNESS - 1), base * CFrame.new(0, HEIGHT - 0.6, 0), rgb(170, 170, 166), Enum.Material.Concrete)
end

local function lamp(folder, position)
	decoration(folder, "LampPole", Vector3.new(0.6, 8, 0.6), CFrame.new(position + Vector3.new(0, HEIGHT + 4, 0)), rgb(40, 40, 46), Enum.Material.Metal)
	local bulb = decoration(folder, "Lamp", Vector3.new(2, 2, 2), CFrame.new(position + Vector3.new(0, HEIGHT + 8.5, 0)), rgb(255, 222, 150), Enum.Material.Neon)
	bulb.Shape = Enum.PartType.Ball
	local light = Instance.new("PointLight")
	light.Color = bulb.Color
	light.Range = 34
	light.Brightness = 1.6
	light.Parent = bulb
end

-- A plain wall carrying a hint poster on both sides.
local function posterWall(folder, base, length, topic, number)
	local accent = topic == "fpga" and rgb(36, 92, 62) or rgb(44, 66, 104)
	part(folder, "PosterWall", Vector3.new(length, HEIGHT, THICKNESS - 3), base * CFrame.new(0, HEIGHT / 2, 0), accent)
	local face = (THICKNESS - 3) / 2 + 0.2
	Posters.hang(folder, topic, number, base * CFrame.new(0, 5.4, -face))
	Posters.hang(folder, topic, number + 1, base * CFrame.new(0, 5.4, face) * CFrame.Angles(0, math.pi, 0))
end

-- A large flat microchip set into the ground of an FPGA street.
local function groundChip(folder, center)
	decoration(folder, "ChipBody", Vector3.new(8, 0.16, 8), CFrame.new(center + Vector3.new(0, 0.1, 0)), rgb(22, 24, 28))
	decoration(folder, "ChipDot", Vector3.new(1, 0.18, 1), CFrame.new(center + Vector3.new(-2.5, 0.12, -2.5)), rgb(200, 205, 210))
	for offset = -3, 3, 1.5 do
		for _, side in ipairs({ -4.8, 4.8 }) do
			decoration(folder, "ChipPin", Vector3.new(1.6, 0.18, 0.5), CFrame.new(center + Vector3.new(side, 0.1, offset)), rgb(232, 190, 90), Enum.Material.Metal)
			decoration(folder, "ChipPin", Vector3.new(0.5, 0.18, 1.6), CFrame.new(center + Vector3.new(offset, 0.1, side)), rgb(232, 190, 90), Enum.Material.Metal)
		end
	end
end

-- Returns the level folder and the folder holding solid walls, used to block attacks.
function Town.build(maze, topic)
	local size = maze.size
	local level = Instance.new("Folder")
	level.Name = "ZombieTown"
	local walls = Instance.new("Folder")
	walls.Name = "Walls"
	walls.Parent = level

	local span = size * CELL
	local circuit = topic == "fpga"
	part(level, "Ground", Vector3.new(span + 40, 2, span + 40), CFrame.new(span / 2, -1, span / 2), circuit and rgb(22, 66, 46) or rgb(70, 72, 78), circuit and Enum.Material.SmoothPlastic or Enum.Material.Asphalt)
	for index = 1, size * size do
		local center = Town.center(size, index, 0.06)
		for offset = -6, 6, 6 do
			-- Road paint, or copper traces on the circuit board.
			decoration(level, "RoadLine", Vector3.new(0.5, 0.1, circuit and 6 or 2.5), CFrame.new(center + Vector3.new(0, 0, offset)), rgb(232, 200, 90), circuit and Enum.Material.Metal or nil)
		end
		if circuit then
			for _, x in ipairs({ -7, 7 }) do
				decoration(level, "Trace", Vector3.new(0.3, 0.1, CELL), CFrame.new(center + Vector3.new(x, 0, 0)), rgb(184, 138, 70), Enum.Material.Metal)
			end
			if index % 3 == 2 then
				groundChip(level, center)
			end
		end
	end

	local segments = 0
	local posters = 0
	local corners = {}
	local cornerList = {}
	local function segment(x, z, vertical)
		local base = CFrame.new(x, 0, z) * CFrame.Angles(0, vertical and math.pi / 2 or 0, 0)
		local length = CELL - THICKNESS
		local style = math.random(10)
		segments = segments + 1
		-- Every fourth wall is a hint board, so each topic's posters all turn up.
		if segments % 4 == 0 then
			posterWall(walls, base, length, topic, posters * 2 + 1)
			posters = posters + 1
		elseif style <= 7 then
			house(walls, base, length)
		elseif style <= 8 then
			hedge(walls, base, length)
		else
			brickWall(walls, base, length)
		end
		-- Invisible blocker so super jumps cannot skip the maze.
		local blocker = part(walls, "Blocker", Vector3.new(CELL, 50, 1), base * CFrame.new(0, HEIGHT + 25, 0), rgb(255, 255, 255))
		blocker.Transparency = 1
		local half = vertical and Vector3.new(0, 0, CELL / 2) or Vector3.new(CELL / 2, 0, 0)
		for _, corner in ipairs({ Vector3.new(x, 0, z) - half, Vector3.new(x, 0, z) + half }) do
			local key = math.floor(corner.X + 0.5) .. "_" .. math.floor(corner.Z + 0.5)
			if not corners[key] then
				corners[key] = true
				table.insert(cornerList, corner)
			end
		end
	end

	for index = 1, size * size do
		local x, y = Maze.coordinates(size, index)
		local cell = maze.cells[index]
		if y == 1 then
			segment((x - 0.5) * CELL, 0, false)
		end
		if x == 1 then
			segment(0, (y - 0.5) * CELL, true)
		end
		if not cell.S then
			segment((x - 0.5) * CELL, y * CELL, false)
		end
		if not cell.E then
			segment(x * CELL, (y - 0.5) * CELL, true)
		end
	end

	for count, corner in ipairs(cornerList) do
		part(walls, "Corner", Vector3.new(THICKNESS, HEIGHT + 0.4, THICKNESS), CFrame.new(corner + Vector3.new(0, (HEIGHT + 0.4) / 2, 0)), rgb(96, 92, 98), Enum.Material.Cobblestone)
		if count % 4 == 0 then
			lamp(level, corner)
		end
	end
	level.Parent = workspace
	return level, walls
end

-- The level objective. It has no beacon, so the player has to explore to find it.
function Town.goal(level, position, kind)
	local gold = rgb(255, 204, 60)
	if kind == "Trophy" then
		decoration(level, "TrophyBase", Vector3.new(4, 2, 4), CFrame.new(position + Vector3.new(0, 1, 0)), rgb(70, 46, 34), Enum.Material.Wood)
		decoration(level, "TrophyStem", Vector3.new(0.8, 2, 0.8), CFrame.new(position + Vector3.new(0, 3, 0)), gold, Enum.Material.Metal)
		local cup = decoration(level, "TrophyCup", Vector3.new(3, 3, 3), CFrame.new(position + Vector3.new(0, 5.2, 0)) * CFrame.Angles(0, 0, math.pi / 2), gold, Enum.Material.Metal)
		cup.Shape = Enum.PartType.Cylinder
		for _, x in ipairs({ -2, 2 }) do
			decoration(level, "TrophyHandle", Vector3.new(0.5, 2, 0.5), CFrame.new(position + Vector3.new(x, 5.4, 0)), gold, Enum.Material.Metal)
		end
	else
		decoration(level, "ButtonStand", Vector3.new(6, 2, 6), CFrame.new(position + Vector3.new(0, 1, 0)), rgb(90, 92, 100), Enum.Material.Metal)
		local button = decoration(level, "BigButton", Vector3.new(2, 4.5, 4.5), CFrame.new(position + Vector3.new(0, 3, 0)) * CFrame.Angles(0, 0, math.pi / 2), rgb(235, 40, 50), Enum.Material.Neon)
		button.Shape = Enum.PartType.Cylinder
	end
end

local CRATES = {
	weapon = { color = rgb(255, 150, 50), text = "? WEAPON" },
	power = { color = rgb(170, 90, 255), text = "? POWER" },
	medkit = { color = rgb(255, 80, 80), text = "? MEDKIT" },
}

-- A question crate: orange gives a weapon, purple a superpower, white with a red cross a medkit.
function Town.crate(level, position, kind)
	local style = CRATES[kind]
	local medkit = kind == "medkit"
	local crate = decoration(level, "QuestionCrate", Vector3.new(3.5, 3.5, 3.5), CFrame.new(position + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, math.pi / 4, 0),
		medkit and rgb(245, 245, 245) or style.color, medkit and Enum.Material.SmoothPlastic or Enum.Material.Neon)
	crate.Transparency = medkit and 0 or 0.15
	if medkit then
		for _, side in ipairs({ CFrame.identity, CFrame.Angles(0, math.pi / 2, 0) }) do
			-- Each bar pokes through two opposite faces.
			decoration(crate, "Cross", Vector3.new(0.7, 2.4, 3.7), crate.CFrame * side, style.color, Enum.Material.Neon)
			decoration(crate, "Cross", Vector3.new(2.4, 0.7, 3.7), crate.CFrame * side, style.color, Enum.Material.Neon)
		end
	end
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(110, 34)
	billboard.StudsOffset = Vector3.new(0, 4, 0)
	billboard.Parent = crate
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBlack
	text.TextSize = 15
	text.TextColor3 = style.color
	text.TextStrokeTransparency = 0
	text.Text = style.text
	text.Parent = billboard
	return crate
end

return Town
