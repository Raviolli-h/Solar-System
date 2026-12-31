local Config = require("../src/shared/Config")
local Maze = require("../src/server/Maze")
local questions = require("../src/server/Questions")
local Targeting = require("../src/server/Targeting")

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
local axe = Config.weapons[3]
assert(Targeting.inRange(axe, 1, 5, 0, -1), "Close zombies should be targetable behind the player")
assert(Targeting.inRange(axe, 1, 8, 0, 0), "Melee should allow a wider swing")
assert(not Targeting.inRange(axe, 1, 10, 0, 1), "Attacks must not exceed their reach")
assert(not Targeting.inRange(axe, 1, 5, 10, 1), "Attacks must not hit a different floor")
local blaster = Config.weapons[9]
assert(Targeting.inRange(blaster, 1, 30, 0, 0.8), "Ranged aim should have assistance")
assert(not Targeting.inRange(blaster, 1, 30, 0, 0), "Ranged aim must not hit sideways")
local protected = { distance = 0, range = 2, protected = true }
local vulnerable = { distance = 1, range = 4, protected = false }
assert(Targeting.zombieTarget({ protected, vulnerable }, 4.5) == vulnerable, "A nearby teammate must not inherit another player's protection")
vulnerable.range = 12
assert(Targeting.zombieTarget({ protected, vulnerable }, 4.5) == protected, "Zombies should flee from a nearby protected player")
assert(Targeting.zombieTarget({}, 4.5) == nil, "Zombies must be able to roam without a target")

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
for cell = 2, 16 do
	local distances = Maze.field(maze, 1)
	local nextCell = Maze.fleeCell(maze, cell, 1, random)
	local best = 0
	for _, side in ipairs({ "N", "E", "S", "W" }) do
		if maze.cells[cell][side] then
			best = math.max(best, distances[Maze.neighbor(4, cell, side)])
		end
	end
	assert(distances[nextCell] == best, "Fleeing should choose a neighbor furthest from the protected player")
end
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

-- The VHDL bank is complete, distinct, and explains every wrong choice.
local fpga = require("../src/server/FpgaQuestions")
assert(#fpga >= 50, "Expected at least 50 FPGA questions, got " .. #fpga)
for index, question in ipairs(fpga) do
	assert(#question.choices == 3 and #question.explanation > 0 and not seen[question.question], "Bad FPGA question " .. index)
	seen[question.question] = true
	local shuffled = Config.shuffleChoices(question, random)
	assert(shuffled.choices[shuffled.answer] == question.choices[1], "Shuffle lost the answer " .. index)
	for choice = 2, 3 do
		assert(question.choices[choice] ~= question.choices[1] and shuffled.reasons[question.choices[choice]], "Missing reason in FPGA question " .. index)
	end
	assert(question.choices[2] ~= question.choices[3], "Repeated choice in FPGA question " .. index)
end

local school = require("../src/server/SchoolQuestions")
local gcse = require("../src/server/GCSEQuestions")
for topic, minimum in pairs({ maths = 25, english = 25, geography = 25, science = 25, coding = 18, gcseMaths = 20, gcseScience = 20, gcseEnglish = 20 }) do
	local bank = school[topic] or gcse[topic]
	assert(bank and #bank >= minimum, "Missing questions for " .. topic)
	local topicSeen = {}
	for index, question in ipairs(bank) do
		assert(not topicSeen[question.question], "Repeated " .. topic .. " question " .. index)
		topicSeen[question.question] = true
		assert(#question.choices == 3 and question.choices[question.answer], "Invalid answer in " .. topic .. " question " .. index)
		assert(question.choices[1] ~= question.choices[2] and question.choices[1] ~= question.choices[3]
			and question.choices[2] ~= question.choices[3], "Repeated choice in " .. topic .. " question " .. index)
		assert(#question.explanation > 0, "Missing explanation in " .. topic .. " question " .. index)
		for _ = 1, 5 do
			local shuffled = Config.shuffleChoices(question, random)
			assert(shuffled.choices[shuffled.answer] == question.choices[question.answer], "Wrong shuffled answer in " .. topic)
		end
	end
end

local function answerFor(bank, prompt)
	for _, question in ipairs(bank) do
		if question.question == prompt then
			return question.choices[question.answer]
		end
	end
	error("Missing question: " .. prompt)
end
assert(answerFor(gcse.gcseMaths, "Solve 3x + 5 = 20.") == "x = 5")
assert(answerFor(gcse.gcseScience, "What is the unit of electric current?") == "Ampere")
assert(answerFor(gcse.gcseEnglish, "What is a simile?") == "A comparison using like or as")

-- Every wrong choice can be explained.
local reasons = require("../src/server/Reasons")
for _, question in ipairs(questions) do
	for index, choice in ipairs(question.choices) do
		assert(index == question.answer or reasons[choice], "No reason why this is wrong: " .. choice)
	end
end

-- A ghost never turns back unless it is at a dead end, and hunting always reaches a still player,
-- even in a maze with no loops.
for seed = 1, 200 do
	math.randomseed(seed)
	local hunt = Maze.generate(8, random, 0)
	local target = random(64)
	local cell, previous = random(64), nil
	for step = 1, 400 do
		if cell == target then
			break
		end
		local following = Maze.nextCell(hunt, cell, previous, target, random)
		local exits = 0
		for _ in pairs(hunt.cells[cell]) do
			exits = exits + 1
		end
		assert(following ~= previous or exits == 1, "Turned back away from a dead end")
		cell, previous = following, cell
		assert(step < 400, "Never reached the player, seed " .. seed)
	end
end

-- Each behaviour aims somewhere different.
local open = Maze.generate(8, random, 100)
local context = { player = Maze.index(8, 4, 4), cell = Maze.index(8, 8, 8), facingX = 1, facingY = 0, chaser = Maze.index(8, 3, 4) }
assert(Maze.target(open, "chaser", context) == context.player, "Chaser heads for the player")
assert(Maze.target(open, "ambusher", context) == Maze.index(8, 6, 4), "Ambusher aims ahead")
assert(Maze.target(open, "flanker", context) == Maze.index(8, 7, 4), "Flanker mirrors the chaser")
assert(Maze.target(open, "shy", context) == context.player, "Shy zombie hunts from afar")
context.cell = context.chaser
assert(Maze.target(open, "shy", context) == Maze.corner(8, "shy"), "Shy zombie retreats when close")
assert(Maze.mode(0) == "scatter" and Maze.mode(10) == "chase" and Maze.mode(28) == "scatter", "Modes alternate")

print("Maze, chase, reward, weapon, level and question checks passed")
