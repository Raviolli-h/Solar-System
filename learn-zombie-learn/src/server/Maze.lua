-- Grid maze generation and pathfinding. Cells are numbered 1..size*size.
local Maze = {}

local OFFSETS = { N = { 0, -1 }, E = { 1, 0 }, S = { 0, 1 }, W = { -1, 0 } }
local OPPOSITE = { N = "S", E = "W", S = "N", W = "E" }
local SIDES = { "N", "E", "S", "W" }

function Maze.index(size, x, y)
	return (y - 1) * size + x
end

function Maze.coordinates(size, index)
	return (index - 1) % size + 1, math.floor((index - 1) / size) + 1
end

function Maze.neighbor(size, index, side)
	local x, y = Maze.coordinates(size, index)
	x = x + OFFSETS[side][1]
	y = y + OFFSETS[side][2]
	if x < 1 or y < 1 or x > size or y > size then
		return nil
	end
	return Maze.index(size, x, y)
end

local function open(maze, index, side, other)
	maze.cells[index][side] = true
	maze.cells[other][OPPOSITE[side]] = true
end

-- random(n) must return an integer from 1 to n. loopChance adds extra openings.
function Maze.generate(size, random, loopChance)
	local maze = { size = size, cells = {} }
	for index = 1, size * size do
		maze.cells[index] = {}
	end
	local visited = { [1] = true }
	local stack = { 1 }
	while #stack > 0 do
		local current = stack[#stack]
		local choices = {}
		for _, side in ipairs(SIDES) do
			local other = Maze.neighbor(size, current, side)
			if other and not visited[other] then
				table.insert(choices, { side = side, index = other })
			end
		end
		if #choices == 0 then
			table.remove(stack)
		else
			local choice = choices[random(#choices)]
			open(maze, current, choice.side, choice.index)
			visited[choice.index] = true
			table.insert(stack, choice.index)
		end
	end
	for index = 1, size * size do
		for _, side in ipairs({ "E", "S" }) do
			local other = Maze.neighbor(size, index, side)
			if other and not maze.cells[index][side] and random(100) <= (loopChance or 0) then
				open(maze, index, side, other)
			end
		end
	end
	return maze
end

-- Breadth-first search from target. next[cell] is the first step from that cell toward target.
function Maze.field(maze, target)
	local distance = { [target] = 0 }
	local nextStep = {}
	local queue = { target }
	local head = 1
	while head <= #queue do
		local current = queue[head]
		head = head + 1
		for _, side in ipairs(SIDES) do
			if maze.cells[current][side] then
				local other = Maze.neighbor(maze.size, current, side)
				if other and not distance[other] then
					distance[other] = distance[current] + 1
					nextStep[other] = current
					table.insert(queue, other)
				end
			end
		end
	end
	return distance, nextStep
end

-- A random cell not in excluded, at least minDistance (default 2) steps from avoid when possible.
function Maze.randomCell(maze, avoid, excluded, random, minDistance)
	local distance = Maze.field(maze, avoid)
	local far, any = {}, {}
	for index = 1, maze.size * maze.size do
		if not excluded[index] and index ~= avoid then
			table.insert(any, index)
			if distance[index] >= (minDistance or 2) then
				table.insert(far, index)
			end
		end
	end
	local pool = #far > 0 and far or any
	return #pool > 0 and pool[random(#pool)] or nil
end

-- A random cell that is a long walk from the start, so its position cannot be guessed.
function Maze.hiddenGoal(maze, from, random)
	local distance = Maze.field(maze, from)
	local longest = 0
	for index = 1, maze.size * maze.size do
		longest = math.max(longest, distance[index])
	end
	local pool = {}
	for index = 1, maze.size * maze.size do
		if distance[index] >= longest * 0.6 then
			table.insert(pool, index)
		end
	end
	return pool[random(#pool)], distance
end

-- Chase behaviour modelled on the four Pac-Man ghosts.
Maze.PERSONALITIES = { "chaser", "ambusher", "flanker", "shy" }
Maze.SCATTER_SECONDS = 7
Maze.CHASE_SECONDS = 20

-- Zombies take turns between heading to their own corners and hunting.
function Maze.mode(elapsed)
	return elapsed % (Maze.SCATTER_SECONDS + Maze.CHASE_SECONDS) < Maze.SCATTER_SECONDS and "scatter" or "chase"
end

function Maze.corner(size, personality)
	local corners = {
		chaser = Maze.index(size, size, 1),
		ambusher = Maze.index(size, 1, 1),
		flanker = Maze.index(size, size, size),
		shy = Maze.index(size, 1, size),
	}
	return corners[personality]
end

-- The cell a hunting zombie heads for. context has player and cell (the zombie's),
-- facingX and facingY (the player's direction) and chaser (a chaser's cell, if any).
function Maze.target(maze, personality, context)
	local size = maze.size
	local x, y = Maze.coordinates(size, context.player)
	local function clamped(cellX, cellY)
		return Maze.index(size, math.max(1, math.min(size, cellX)), math.max(1, math.min(size, cellY)))
	end
	if personality == "ambusher" then
		-- Cuts the player off by aiming ahead of them.
		return clamped(x + context.facingX * 2, y + context.facingY * 2)
	elseif personality == "flanker" then
		-- Mirrors a chaser through the point just ahead of the player, closing a pincer.
		local aheadX, aheadY = x + context.facingX, y + context.facingY
		local chaserX, chaserY = Maze.coordinates(size, context.chaser or context.cell)
		return clamped(aheadX * 2 - chaserX, aheadY * 2 - chaserY)
	elseif personality == "shy" and Maze.field(maze, context.player)[context.cell] < 3 then
		return Maze.corner(size, personality)
	end
	return context.player
end

-- The next street to walk to. Like a ghost, never turns back except at a dead end.
-- With no target (frightened) the turn is random.
function Maze.nextCell(maze, cell, previous, target, random)
	local options = {}
	for _, side in ipairs(SIDES) do
		if maze.cells[cell][side] then
			local other = Maze.neighbor(maze.size, cell, side)
			if other ~= previous then
				table.insert(options, other)
			end
		end
	end
	if #options == 0 then
		return previous or cell
	end
	if not target then
		return options[random(#options)]
	end
	-- Distance along the streets, so dead ends cannot trap a zombie in a loop.
	local distance = Maze.field(maze, target)
	local best = options[1]
	for _, other in ipairs(options) do
		if distance[other] < distance[best] then
			best = other
		end
	end
	return best
end

-- Choose a neighboring street that increases the walking distance from a threat.
function Maze.fleeCell(maze, cell, threat, random)
	local distance = Maze.field(maze, threat)
	local best, choices = -1, {}
	for _, side in ipairs(SIDES) do
		local neighbor = maze.cells[cell][side] and Maze.neighbor(maze.size, cell, side)
		if neighbor and distance[neighbor] > best then
			best, choices = distance[neighbor], { neighbor }
		elseif neighbor and distance[neighbor] == best then
			table.insert(choices, neighbor)
		end
	end
	return #choices > 0 and choices[random(#choices)] or cell
end

return Maze
