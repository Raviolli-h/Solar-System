local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.ZombieShared.Config)
local Maze = require(script.Parent.Maze)
local Town = require(script.Parent.Town)
local Weapons = require(script.Parent.Weapons)
local Zombies = require(script.Parent.Zombies)
local questions = require(script.Parent.Questions)
local fpgaQuestions = require(script.Parent.FpgaQuestions)
local schoolQuestions = require(script.Parent.SchoolQuestions)
local gcseQuestions = require(script.Parent.GCSEQuestions)
local Lobby = require(script.Parent.Lobby)
local banks = {
	networking = questions, fpga = fpgaQuestions,
	maths = schoolQuestions.maths, english = schoolQuestions.english, geography = schoolQuestions.geography,
	science = schoolQuestions.science, coding = schoolQuestions.coding,
	gcseMaths = gcseQuestions.gcseMaths, gcseScience = gcseQuestions.gcseScience, gcseEnglish = gcseQuestions.gcseEnglish,
}

local remotes = Instance.new("Folder")
remotes.Name = "ZombieRemotes"
remotes.Parent = ReplicatedStorage
local event = Instance.new("RemoteEvent")
event.Name = "GameEvent"
event.Parent = remotes
local action = Instance.new("RemoteEvent")
action.Name = "PlayerAction"
action.Parent = remotes

Players.RespawnTime = 3
Lighting.ClockTime = 17.8
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(110, 110, 130)
Lighting.OutdoorAmbient = Color3.fromRGB(130, 130, 150)

local hero = nil
local weapons = {}
local powers = {}
local medkits = 0
local phase = "loading"
local levelNumber = 1
local level = nil
local walls = nil
local maze = nil
local activeQuestion = nil
local questionId = 0
local deck = {}
local correctAnswers = 0
local nextAttack = 0
local readyAt = {}
local hiddenUntil = 0
local hiddenParts = {}
-- The chosen topic, or nil while the player is in the lobby.
local topic = nil
local wantsLobby = false

local function has(power)
	return table.find(powers, power) ~= nil
end

local function body()
	local character = hero and hero.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and character.Parent and humanoid and root and humanoid.Health > 0 then
		return character, humanoid, root
	end
	return nil
end

local function send(kind, data)
	if hero and hero.Parent == Players then
		event:FireClient(hero, kind, data)
	end
end

local function progress()
	local goal = string.lower(Config.levels[levelNumber].goal)
	local needed = Config.levels[levelNumber].correct
	if correctAnswers >= needed then
		return "The " .. goal .. " is unlocked! Explore the streets to find it"
	end
	return string.format("Correct answers: %d/%d to unlock the %s. Find question crates!", correctAnswers, needed, goal)
end

local function status(message, objective)
	send("status", {
		level = levelNumber,
		name = Config.levels[levelNumber].name,
		message = message,
		objective = objective or progress(),
		zombies = Zombies.count(),
	})
end

local function sendInventory()
	send("inventory", { weapons = weapons, powers = powers, medkits = medkits })
end

local function definitionFor(name)
	for _, weapon in ipairs(Config.weapons) do
		if weapon.name == name then
			return weapon
		end
	end
	return nil
end

local function applyPowers()
	local _, humanoid = body()
	if not humanoid then
		return
	end
	humanoid.WalkSpeed = has("speed") and 27 or 16
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = has("superJump") and 15 or 7.2
	local maxHealth = has("vitality") and 175 or 100
	if humanoid.MaxHealth ~= maxHealth then
		local gained = math.max(0, maxHealth - humanoid.MaxHealth)
		humanoid.MaxHealth = maxHealth
		humanoid.Health = humanoid.Health + gained
	end
end

local function giveTools()
	local character = body()
	local backpack = hero and hero:FindFirstChildOfClass("Backpack")
	if not backpack or not character then
		return
	end
	for slot, name in ipairs(weapons) do
		if not backpack:FindFirstChild(name) and not character:FindFirstChild(name) then
			Weapons.create(definitionFor(name), slot).Parent = backpack
		end
	end
end

local function removeTools()
	local character, humanoid = body()
	if character then
		humanoid:UnequipTools()
	end
	local backpack = hero and hero:FindFirstChildOfClass("Backpack")
	if backpack then
		backpack:ClearAllChildren()
	end
end

local function equip(name)
	local _, humanoid = body()
	local backpack = hero and hero:FindFirstChildOfClass("Backpack")
	local tool = backpack and backpack:FindFirstChild(name)
	if humanoid and tool then
		humanoid:EquipTool(tool)
	end
end

local function blocked(from, to)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { walls }
	return workspace:Raycast(from, to - from, params) ~= nil
end

local function effect(size, cframe, color, lifetime)
	local object = Instance.new("Part")
	object.Size = size
	object.CFrame = cframe
	object.Color = color
	object.Material = Enum.Material.Neon
	object.Anchored = true
	object.CanCollide = false
	object.CanQuery = false
	object.CanTouch = false
	object.Parent = level
	Debris:AddItem(object, lifetime)
	return object
end

local function hurt(zombie, amount, from, knockback)
	if has("strength") then
		amount = math.floor(amount * 1.5)
	end
	if has("frost") then
		zombie.slowUntil = os.clock() + 2.5
	end
	local direction = zombie.root.Position - from
	direction = Vector3.new(direction.X, 0, direction.Z)
	if direction.Magnitude > 0 then
		zombie.stunUntil = os.clock() + 0.25
		zombie.root:ApplyImpulse((direction.Unit * knockback + Vector3.new(0, knockback * 0.3, 0)) * zombie.root.AssemblyMass)
	end
	local head = zombie.model:FindFirstChild("Head")
	if head then
		local billboard = Instance.new("BillboardGui")
		billboard.Size = UDim2.fromOffset(90, 36)
		billboard.StudsOffset = Vector3.new(math.random(-10, 10) / 10, 2.5, 0)
		billboard.AlwaysOnTop = true
		billboard.Adornee = head
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundTransparency = 1
		text.Font = Enum.Font.GothamBlack
		text.TextSize = 26
		text.TextColor3 = Color3.fromRGB(255, 225, 90)
		text.TextStrokeTransparency = 0
		text.Text = "-" .. amount
		text.Parent = billboard
		billboard.Parent = head
		Debris:AddItem(billboard, 0.7)
	end
	zombie.humanoid:TakeDamage(amount)
end

local function attack()
	local character, _, root = body()
	if phase ~= "playing" or not character or os.clock() < nextAttack then
		return
	end
	local definition = Config.fists
	local tool = character:FindFirstChildOfClass("Tool")
	if tool and table.find(weapons, tool.Name) then
		definition = definitionFor(tool.Name)
	end
	nextAttack = os.clock() + definition.cooldown

	local targets = {}
	for zombie in pairs(Zombies.all()) do
		local offset = zombie.root.Position - root.Position
		local flat = Vector3.new(offset.X, 0, offset.Z)
		-- Bigger zombies are easier to reach.
		local reach = definition.range + (zombie.stats.scale - 1) * 3
		if flat.Magnitude <= reach and math.abs(offset.Y) < 10
			and (flat.Magnitude < 2.5 or root.CFrame.LookVector:Dot(flat.Unit) > definition.cone)
			and not blocked(root.Position, zombie.root.Position)
		then
			table.insert(targets, { zombie = zombie, distance = flat.Magnitude })
		end
	end
	table.sort(targets, function(a, b)
		return a.distance < b.distance
	end)

	if definition.style == "shoot" then
		local start = root.Position + root.CFrame.LookVector * 3 + Vector3.new(0, 0.8, 0)
		local finish = targets[1] and targets[1].zombie.root.Position or start + root.CFrame.LookVector * 40
		local length = (finish - start).Magnitude
		effect(Vector3.new(0.25, 0.25, length), CFrame.lookAt(start, finish) * CFrame.new(0, 0, -length / 2), Color3.fromRGB(120, 255, 120), 0.08)
	end
	for index, target in ipairs(targets) do
		if index > 1 and not definition.cleave then
			break
		end
		hurt(target.zombie, definition.damage, root.Position, definition.knockback)
	end
	if #targets > 0 then
		send("sound", "hit")
	end
end

local function canUse(power)
	return phase == "playing" and body() ~= nil and has(power) and os.clock() >= (readyAt[power] or 0)
end

local function startCooldown(power)
	readyAt[power] = os.clock() + Config.cooldowns[power]
	send("cooldown", { id = power, seconds = Config.cooldowns[power] })
end

local function reveal()
	hiddenUntil = 0
	for object, transparency in pairs(hiddenParts) do
		object.Transparency = transparency
	end
	hiddenParts = {}
end

local function vanish()
	if not canUse("invisibility") then
		return
	end
	startCooldown("invisibility")
	local character = body()
	for _, object in ipairs(character:GetDescendants()) do
		if (object:IsA("BasePart") or object:IsA("Decal")) and object.Transparency < 1 then
			hiddenParts[object] = object.Transparency
			object.Transparency = 0.8
		end
	end
	local ends = os.clock() + Config.INVISIBLE_SECONDS
	hiddenUntil = ends
	task.delay(Config.INVISIBLE_SECONDS, function()
		if hiddenUntil == ends then
			reveal()
		end
	end)
end

local function teleport()
	if not canUse("teleport") then
		return
	end
	local character, _, root = body()
	local look = root.CFrame.LookVector
	local ahead = root.Position + Vector3.new(look.X, 0, look.Z) * Config.TELEPORT_DISTANCE
	-- Landing on a street centre keeps the player inside the town and out of walls.
	local cell = Town.cellAt(maze.size, ahead)
	if cell == Town.cellAt(maze.size, root.Position) then
		return
	end
	startCooldown("teleport")
	local destination = Town.center(maze.size, cell, 4)
	effect(Vector3.new(3, 12, 3), CFrame.new(root.Position), Color3.fromRGB(190, 120, 255), 0.35)
	character:PivotTo(CFrame.lookAt(destination, destination + Vector3.new(look.X, 0, look.Z)))
	effect(Vector3.new(3, 12, 3), CFrame.new(destination), Color3.fromRGB(190, 120, 255), 0.35)
end

local function useMedkit()
	local _, humanoid = body()
	if phase ~= "playing" or not humanoid or medkits == 0 or humanoid.Health >= humanoid.MaxHealth then
		return
	end
	medkits = medkits - 1
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + Config.MEDKIT_HEAL)
	sendInventory()
	send("sound", "heal")
end

local function shockwave()
	if not canUse("shockwave") then
		return
	end
	startCooldown("shockwave")
	local _, _, root = body()
	local ring = effect(Vector3.new(4, 4, 4), root.CFrame, Color3.fromRGB(150, 210, 255), 0.45)
	ring.Shape = Enum.PartType.Ball
	ring.Transparency = 0.5
	TweenService:Create(ring, TweenInfo.new(0.4), { Size = Vector3.new(34, 34, 34), Transparency = 1 }):Play()
	-- Copy first: hurting can remove zombies from the live set.
	for _, zombie in ipairs((function()
		local nearby = {}
		for zombie in pairs(Zombies.all()) do
			if (zombie.root.Position - root.Position).Magnitude <= 17 and not blocked(root.Position, zombie.root.Position) then
				table.insert(nearby, zombie)
			end
		end
		return nearby
	end)()) do
		hurt(zombie, 35, root.Position, 80)
	end
end

local function damageHero(amount)
	local character, humanoid = body()
	if not character then
		return
	end
	if has("shield") then
		amount = amount / 2
	end
	humanoid:TakeDamage(amount)
	send("hurt")
end

local function drawQuestion()
	-- No question repeats until every one has been asked.
	if #deck == 0 then
		deck = Config.shuffle(table.clone(banks[topic]), math.random)
	end
	return Config.shuffleChoices(table.remove(deck), math.random)
end

-- The world pauses while the player reads and answers.
local function setFrozen(frozen)
	local _, _, root = body()
	if root then
		root.Anchored = frozen
	end
	if frozen then
		Zombies.freeze()
	end
end

local function grant(kind)
	if kind == "medkit" then
		medkits = medkits + 1
		return "You got a medkit! Press H to restore " .. Config.MEDKIT_HEAL .. " health."
	end
	local rewardKind, reward = Config.pickReward(kind, weapons, powers, math.random)
	if rewardKind == "weapon" then
		local oldest = Config.addLimited(weapons, reward.name, Config.MAX_WEAPONS)
		if oldest then
			-- Slot numbers have shifted, so rebuild every tool.
			removeTools()
		end
		giveTools()
		equip(reward.name)
		return "Weapon: " .. reward.name
	elseif rewardKind == "power" then
		local previous = Config.addLimited(powers, reward.id, Config.MAX_POWERS)
		if previous == "invisibility" then
			reveal()
		end
		applyPowers()
		local swapped = previous and " It replaced your last power." or ""
		return reward.name .. " is now active! " .. reward.info .. "." .. swapped
	end
	local _, humanoid = body()
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
	return "You own everything - health restored!"
end

local function askQuestion(kind)
	if not body() then
		return
	end
	phase = "question"
	setFrozen(true)
	local question = drawQuestion()
	questionId = questionId + 1
	local current = { id = questionId }
	activeQuestion = current
	send("question", {
		id = questionId,
		reward = kind,
		question = question.question,
		choices = question.choices,
		seconds = Config.ANSWER_SECONDS,
	})
	local deadline = os.clock() + Config.ANSWER_SECONDS
	while not current.choice and os.clock() < deadline and body() do
		task.wait(0.1)
	end
	current.closed = true
	local result = {
		correct = current.choice == question.answer,
		timedOut = current.choice == nil,
		correctAnswer = question.choices[question.answer],
		explanation = question.explanation,
	}
	local scare = Config.frightenSeconds(levelNumber)
	if result.correct then
		correctAnswers = correctAnswers + 1
		result.message = grant(kind) .. "\n" .. progress()
			.. "\nThe zombies will be scared of you for " .. scare .. " seconds!"
	end
	send("answer", result)
	sendInventory()
	-- The explanation stays up for as long as the player wants to read it.
	while not current.continued and body() do
		task.wait(0.1)
	end
	activeQuestion = nil
	send("questionEnd")
	setFrozen(false)
	phase = "playing"
	if result.correct then
		Zombies.frighten(scare)
	end
end

action.OnServerEvent:Connect(function(player, kind, id, choice)
	if player ~= hero then
		return
	end
	if kind == "attack" then
		attack()
	elseif kind == "shockwave" then
		shockwave()
	elseif kind == "invisibility" then
		vanish()
	elseif kind == "teleport" then
		teleport()
	elseif kind == "medkit" then
		useMedkit()
	elseif kind == "lobby" then
		wantsLobby = topic ~= nil
	elseif activeQuestion and id == activeQuestion.id then
		if kind == "continue" and activeQuestion.closed then
			activeQuestion.continued = true
		elseif kind == "answer" and not activeQuestion.closed and not activeQuestion.choice
			and (choice == 1 or choice == 2 or choice == 3)
		then
			activeQuestion.choice = choice
		end
	end
end)

local nextSpawn = 0

local ZOMBIE_GROUPS = {
	{ kind = "walker", name = "Zombie", count = "walkers" },
	{ kind = "runner", name = "Runner", count = "runners" },
	{ kind = "brute", name = "Brute", count = "brutes" },
}

-- Spawns on a random street well away from the player's cell.
local function spawnZombie(group, playerCell)
	local cell = Maze.randomCell(maze, playerCell, {}, math.random, 3)
	local offset = Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))
	local zombie = Zombies.spawn(level, group.name, Config.zombieStats(group.kind, levelNumber), Town.center(maze.size, cell) + offset)
	zombie.kind = group.kind
end

local function missingZombies()
	local alive = {}
	for zombie in pairs(Zombies.all()) do
		alive[zombie.kind] = (alive[zombie.kind] or 0) + 1
	end
	local missing = {}
	for _, group in ipairs(ZOMBIE_GROUPS) do
		if (alive[group.kind] or 0) < Config.levels[levelNumber][group.count] then
			table.insert(missing, group)
		end
	end
	return missing
end

-- Replaces fallen zombies one at a time so their numbers stay steady.
local function respawnZombies(playerCell)
	if os.clock() < nextSpawn then
		return
	end
	local missing = missingZombies()
	if #missing > 0 then
		nextSpawn = os.clock() + Config.RESPAWN_SECONDS
		spawnZombie(missing[math.random(#missing)], playerCell)
	end
end

local function spawnZombies(start)
	for _, group in ipairs(ZOMBIE_GROUPS) do
		for _ = 1, Config.levels[levelNumber][group.count] do
			spawnZombie(group, start)
		end
	end
end

local function addCrate(maze, crates, kind, avoid, goal)
	local excluded = { [goal] = true }
	for _, crate in ipairs(crates) do
		excluded[crate.cell] = true
	end
	local cell = Maze.randomCell(maze, avoid, excluded, math.random)
	assert(cell, "No free street for a question crate")
	local position = Town.center(maze.size, cell)
	table.insert(crates, { kind = kind, cell = cell, position = position, part = Town.crate(level, position, kind) })
end

local function waitForBody()
	while true do
		local character, humanoid, root = body()
		if character and hero:FindFirstChildOfClass("Backpack") then
			return character, humanoid, root
		end
		task.wait(0.2)
	end
end

-- Returns "cleared", "defeated" or "lobby".
local function playLevel()
	local settings = Config.levels[levelNumber]
	phase = "loading"
	wantsLobby = false
	correctAnswers = 0
	Zombies.killAll()
	if level then
		level:Destroy()
	end
	-- Few extra openings keep the streets maze-like, with dead ends to explore.
	local mazeSize = topic == "coding" and settings.size - 1 or settings.size
	maze = Maze.generate(mazeSize, math.random, 8)
	reveal()
	readyAt = {}
	send("resetCooldowns")
	local start = 1
	local goal = Maze.hiddenGoal(maze, start, math.random)
	level, walls = Town.build(maze, topic)
	local goalPosition = Town.center(maze.size, goal)
	Town.goal(level, goalPosition, settings.goal)

	local character, humanoid, root = waitForBody()
	-- Give a freshly loaded character a moment to settle before moving it.
	task.wait(0.5)
	local startPosition = Town.center(maze.size, start, 4)
	local facing = maze.cells[start].E and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1)
	character:PivotTo(CFrame.lookAt(startPosition, startPosition + facing))
	root.Anchored = true
	applyPowers()
	humanoid.Health = humanoid.MaxHealth
	giveTools()
	if #weapons > 0 then
		equip(weapons[#weapons])
	end
	sendInventory()
	spawnZombies(start)
	local crates = {}
	-- One medkit and three weapon or power crates; a used crate is replaced by the same kind.
	for _, kind in ipairs({ "weapon", "power", math.random(2) == 1 and "weapon" or "power", "medkit" }) do
		addCrate(maze, crates, kind, start, goal)
	end

	for seconds = 4, 1, -1 do
		status("Get ready... " .. seconds)
		task.wait(1)
	end
	sendInventory()
	if not wantsLobby then
		askQuestion("weapon")
	end

	local nextRegen = os.clock()
	while true do
		task.wait(0.15)
		if wantsLobby then
			return "lobby"
		end
		local _, currentHumanoid, currentRoot = body()
		if not currentRoot or currentHumanoid ~= humanoid then
			return "defeated"
		end
		local position = currentRoot.Position
		local toGoal = position - goalPosition
		local atGoal = Vector3.new(toGoal.X, 0, toGoal.Z).Magnitude < 6
		if atGoal and correctAnswers >= settings.correct then
			return "cleared"
		end
		for index, crate in ipairs(crates) do
			local offset = position - crate.position
			if Vector3.new(offset.X, 0, offset.Z).Magnitude < 4.5 then
				table.remove(crates, index)
				crate.part:Destroy()
				-- Replace the same kind before asking, keeping both reward types available.
				addCrate(maze, crates, crate.kind, Town.cellAt(maze.size, position), goal)
				askQuestion(crate.kind)
				break
			end
		end
		respawnZombies(Town.cellAt(maze.size, currentRoot.Position))
		Zombies.update(maze, currentRoot.Position, currentRoot.CFrame.LookVector, damageHero, os.clock() < hiddenUntil)
		if has("regen") and os.clock() >= nextRegen then
			nextRegen = os.clock() + 1
			currentHumanoid.Health = math.min(currentHumanoid.MaxHealth, currentHumanoid.Health + 3)
		end
		status(atGoal and "LOCKED! Answer more questions"
			or Zombies.frightened() and "The zombies are scared - get them!"
			or "Survive!")
	end
end

local function setupHero(player)
	if not hero then
		hero = player
	end
end

Players.PlayerAdded:Connect(setupHero)
Players.PlayerRemoving:Connect(function(player)
	if player == hero then
		hero = nil
		for _, other in ipairs(Players:GetPlayers()) do
			if other ~= player then
				setupHero(other)
				break
			end
		end
	end
end)
for _, player in ipairs(Players:GetPlayers()) do
	setupHero(player)
end

local function resetInventory()
	weapons = {}
	powers = {}
	medkits = 0
	reveal()
	removeTools()
end

-- Waits in the office until the player walks up to a topic's door.
local function enterLobby()
	phase = "lobby"
	Zombies.killAll()
	if level then
		level:Destroy()
	end
	local doors, start
	level, doors, start = Lobby.build(function(player)
		if player == hero and phase == "lobby" then
			send("coffee")
		end
	end)
	resetInventory()
	send("resetCooldowns")
	local placed = nil
	while true do
		local character, humanoid, root = body()
		if character and placed ~= character then
			task.wait(0.5)
			placed = character
			root.Anchored = false
			character:PivotTo(start)
			applyPowers()
			humanoid.Health = humanoid.MaxHealth
			sendInventory()
			send("lobby")
		elseif character then
			local chosen = Lobby.doorAt(doors, root.Position)
			if chosen then
				return chosen
			end
		end
		task.wait(0.15)
	end
end

while true do
	while not hero do
		task.wait(0.5)
	end
	if not topic then
		topic = enterLobby()
		levelNumber = 1
		deck = {}
	end
	local outcome = playLevel()
	phase = "between"
	if outcome == "lobby" then
		topic = nil
	elseif outcome == "cleared" then
		send("sound", "clear")
		local _, _, root = body()
		if root then
			root.Anchored = true
		end
		Zombies.killAll()
		local final = levelNumber == #Config.levels
		-- Every level starts from scratch.
		resetInventory()
		sendInventory()
		for seconds = 6, 1, -1 do
			status(final and "YOU SAVED THE TOWN!" or "LEVEL CLEARED!",
				"All the zombies are down. " .. (final and "Back to the office in " or "Next in ") .. seconds .. " - your items reset")
			task.wait(1)
		end
		if final then
			topic = nil
		else
			levelNumber = levelNumber + 1
		end
	else
		send("sound", "defeat")
		Zombies.freeze()
		local previous = hero and hero.Character
		status("THE ZOMBIES GOT YOU!", "Your weapons, powers and medkits are gone. Restarting...")
		resetInventory()
		sendInventory()
		-- Wait for the respawned character before rebuilding the level.
		while hero and (hero.Character == previous or not body()) do
			task.wait(0.2)
		end
	end
end
