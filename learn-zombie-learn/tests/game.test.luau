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
	local goal, distance = Maze.hiddenGoal(maze, 1, random)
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

assert(#questions == 100, "Expected 100 questions, got " .. #questions)
local seen = {}
for index, question in ipairs(questions) do
	assert(#question.choices == 3 and question.choices[question.answer], "Bad answer for question " .. index)
	assert(#question.explanation > 0, "Missing explanation for question " .. index)
	assert(not seen[question.question], "Duplicate question " .. index)
	seen[question.question] = true
	local shuffled = Config.shuffleChoices(question, random)
	assert(shuffled.choices[shuffled.answer] == question.choices[question.answer], "Shuffle lost the answer " .. index)
end

-- Replacement crates avoid the player's cell and occupied cells.
local maze = Maze.generate(4, random, 18)
local excluded = { [2] = true, [16] = true }
for _ = 1, 200 do
	local cell = Maze.randomCell(maze, 1, excluded, random)
	assert(cell and cell ~= 1 and not excluded[cell], "Bad crate cell")
end

-- Weapons and powers are limited, with the oldest making way for the newest.
local carried = {}
assert(Config.addLimited(carried, "a", 3) == nil and Config.addLimited(carried, "b", 3) == nil and Config.addLimited(carried, "c", 3) == nil)
assert(Config.addLimited(carried, "d", 3) == "a" and table.concat(carried) == "bcd", "Oldest item should be replaced")

-- Each level asks for more answers and has tougher zombies than the one before.
for number = 2, #Config.levels do
	assert(Config.levels[number].correct > Config.levels[number - 1].correct, "Level " .. number .. " needs more answers")
	for kind in pairs(Config.zombies) do
		local now, before = Config.zombieStats(kind, number), Config.zombieStats(kind, number - 1)
		assert(now.health > before.health and now.speed > before.speed and now.damage > before.damage, kind .. " must get tougher")
	end
end

print("Maze, reward, weapon, level and question checks passed")
