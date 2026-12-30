local Config = require("../src/shared/Config")
local Maze = require("../src/server/Maze")
local questions = require("../src/server/Questions")

local function random(n)
	return math.random(n)
end

-- Every maze must be solvable: each cell reachable, and each path step a real opening.
for seed = 1, 200 do
	math.randomseed(seed)
	local size = Config.levels[(seed % #Config.levels) + 1].size
	local maze = Maze.generate(size, random, 18)
	local goal, distance = Maze.farthest(maze, 1)
	local _, nextStep = Maze.field(maze, goal)
	assert(distance[goal] >= 3, "Goal is too close to the start")
	for index = 1, size * size do
		assert(distance[index], "Unreachable cell")
		if index ~= goal then
			local joined = false
			for _, side in ipairs({ "N", "E", "S", "W" }) do
				joined = joined or (maze.cells[index][side] == true and Maze.neighbor(size, index, side) == nextStep[index])
			end
			assert(joined, "Path goes through a wall")
		end
	end
end

-- Correct answers always give something new until everything is owned.
local weapons, powers = {}, {}
for turn = 1, #Config.weapons + #Config.powers do
	local kind, reward = Config.pickReward(turn % 2 == 0 and "power" or "weapon", weapons, powers, random)
	local list, key = kind == "weapon" and weapons or powers, kind == "weapon" and "name" or "id"
	assert(reward and not table.find(list, reward[key]), "Duplicate or missing reward")
	table.insert(list, reward[key])
end
assert(Config.pickReward("weapon", weapons, powers, random) == "heal", "Owning everything should heal")

for _, weapon in ipairs(Config.weapons) do
	assert(weapon.damage > Config.fists.damage, weapon.name .. " must beat fists")
end

for index, question in ipairs(questions) do
	assert(#question.choices == 3 and question.choices[question.answer], "Bad answer for question " .. index)
	assert(#question.explanation > 0, "Missing explanation for question " .. index)
end

print("Maze, reward, weapon and question checks passed")
