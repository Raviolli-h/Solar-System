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
local Targeting = require(script.Parent.Targeting)
local Lobby = require(script.Parent.Lobby)
local school = require(script.Parent.SchoolQuestions)
local gcse = require(script.Parent.GCSEQuestions)
local banks = {
	networking = require(script.Parent.Questions), fpga = require(script.Parent.FpgaQuestions),
	maths = school.maths, english = school.english, geography = school.geography,
	science = school.science, coding = school.coding,
	gcseMaths = gcse.gcseMaths, gcseScience = gcse.gcseScience, gcseEnglish = gcse.gcseEnglish,
}
local topics = { "networking", "fpga", "maths", "english", "geography", "science", "coding", "gcseMaths", "gcseScience", "gcseEnglish" }
local origins = {}
for index, topic in ipairs(topics) do
	origins[topic] = Vector3.new(index * 1000, 0, 1000)
end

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

local states, rooms = {}, {}

local function send(state, kind, data)
	if state.player.Parent == Players then
		event:FireClient(state.player, kind, data)
	end
end

local function body(state)
	local character = state.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and character.Parent and humanoid and root and humanoid.Health > 0 then
		return character, humanoid, root
	end
	return nil
end

local function has(state, power)
	return table.find(state.powers, power) ~= nil
end

local function sendInventory(state)
	send(state, "inventory", { weapons = state.weapons, powers = state.powers, medkits = state.medkits })
end

local function progress(room)
	local goal = string.lower(Config.levels[room.levelNumber].goal)
	local needed = Config.levels[room.levelNumber].correct
	if room.correct >= needed then
		return "The " .. goal .. " is unlocked! Explore the streets to find it"
	end
	return string.format("Team answers: %d/%d to unlock the %s. Find question crates!", room.correct, needed, goal)
end

local function status(state, message, objective)
	local room = state.room
	if room then
		send(state, "status", {
			level = room.levelNumber, name = Config.levels[room.levelNumber].name,
			message = message, objective = objective or progress(room), zombies = room.zombies.count(),
		})
	end
end

local function definitionFor(name)
	for _, weapon in ipairs(Config.weapons) do
		if weapon.name == name then
			return weapon
		end
	end
	return nil
end

local function applyPowers(state)
	local _, humanoid = body(state)
	if not humanoid then
		return
	end
	humanoid.WalkSpeed = has(state, "speed") and 27 or 16
	humanoid.UseJumpPower = false
	humanoid.JumpHeight = has(state, "superJump") and 15 or 7.2
	local maximum = has(state, "vitality") and 175 or 100
	if humanoid.MaxHealth ~= maximum then
		local gained = math.max(0, maximum - humanoid.MaxHealth)
		humanoid.MaxHealth = maximum
		humanoid.Health = math.min(maximum, humanoid.Health + gained)
	end
end

local function removeTools(state)
	local character = state.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local equipped = character and character:FindFirstChildOfClass("Tool")
	if humanoid and equipped and equipped:GetAttribute("BrainQuestWeapon") then
		humanoid:UnequipTools()
	end
	for _, container in pairs({ character, state.player:FindFirstChildOfClass("Backpack") }) do
		for _, tool in ipairs(container:GetChildren()) do
			if tool:IsA("Tool") and tool:GetAttribute("BrainQuestWeapon") then
				tool:Destroy()
			end
		end
	end
end

local function giveTools(state)
	local character = body(state)
	local backpack = state.player:FindFirstChildOfClass("Backpack")
	if not backpack or not character then
		return
	end
	for slot, name in ipairs(state.weapons) do
		if not backpack:FindFirstChild(name) and not character:FindFirstChild(name) then
			Weapons.create(definitionFor(name), slot).Parent = backpack
		end
	end
end

local function equip(state, name)
	local _, humanoid = body(state)
	local backpack = state.player:FindFirstChildOfClass("Backpack")
	local tool = backpack and backpack:FindFirstChild(name)
	if humanoid and tool then
		humanoid:EquipTool(tool)
	end
end

local function reveal(state)
	state.hiddenUntil = 0
	for object, transparency in pairs(state.hiddenParts) do
		if object.Parent then
			object.Transparency = transparency
		end
	end
	state.hiddenParts = {}
end

local function cancelQuestion(state)
	state.question = nil
	local character = state.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		root.Anchored = false
	end
	send(state, "questionEnd")
end

local function resetInventory(state)
	reveal(state)
	removeTools(state)
	state.weapons, state.powers, state.medkits = {}, {}, 0
	state.readyAt, state.nextAttack, state.protectedUntil = {}, 0, 0
	send(state, "resetCooldowns")
	sendInventory(state)
end

local function blocked(room, from, to)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { room.walls }
	return workspace:Raycast(from, to - from, params) ~= nil
end

local function effect(room, size, cframe, color, lifetime)
	local object = Instance.new("Part")
	object.Size = size
	object.CFrame = cframe
	object.Color = color
	object.Material = Enum.Material.Neon
	object.Anchored = true
	object.CanCollide = false
	object.CanQuery = false
	object.CanTouch = false
	object.Parent = room.level
	Debris:AddItem(object, lifetime)
	return object
end

local function hurt(state, zombie, amount, from, knockback)
	if has(state, "strength") then
		amount = math.floor(amount * 1.5)
	end
	if has(state, "frost") then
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

local function attack(state)
	local room = state.room
	local character, _, root = body(state)
	if not room or room.phase ~= "playing" or state.question or not character or os.clock() < state.nextAttack then
		return
	end
	local definition = Config.fists
	local tool = character:FindFirstChildOfClass("Tool")
	if tool and tool:GetAttribute("BrainQuestWeapon") and table.find(state.weapons, tool.Name) then
		definition = definitionFor(tool.Name)
	end
	state.nextAttack = os.clock() + definition.cooldown
	local targets = {}
	for zombie in pairs(room.zombies.all()) do
		local offset = zombie.root.Position - root.Position
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local dot = flat.Magnitude > 0 and root.CFrame.LookVector:Dot(flat.Unit) or 1
		if Targeting.inRange(definition, zombie.stats.scale, flat.Magnitude, offset.Y, dot)
			and not blocked(room, root.Position, zombie.root.Position)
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
		if length > 0 then
			effect(room, Vector3.new(0.25, 0.25, length), CFrame.lookAt(start, finish) * CFrame.new(0, 0, -length / 2), Color3.fromRGB(120, 255, 120), 0.08)
		end
	end
	for index, target in ipairs(targets) do
		if index > 1 and not definition.cleave then
			break
		end
		hurt(state, target.zombie, definition.damage, root.Position, definition.knockback)
	end
	if #targets > 0 then
		send(state, "sound", "hit")
	end
end

local function canUse(state, power)
	return state.room and state.room.phase == "playing" and not state.question
		and body(state) ~= nil and has(state, power) and os.clock() >= (state.readyAt[power] or 0)
end

local function startCooldown(state, power)
	state.readyAt[power] = os.clock() + Config.cooldowns[power]
	send(state, "cooldown", { id = power, seconds = Config.cooldowns[power] })
end

local function vanish(state)
	if not canUse(state, "invisibility") then
		return
	end
	startCooldown(state, "invisibility")
	local character = body(state)
	for _, object in ipairs(character:GetDescendants()) do
		if (object:IsA("BasePart") or object:IsA("Decal")) and object.Transparency < 1 then
			state.hiddenParts[object] = object.Transparency
			object.Transparency = 0.8
		end
	end
	local ends = os.clock() + Config.INVISIBLE_SECONDS
	state.hiddenUntil = ends
	task.delay(Config.INVISIBLE_SECONDS, function()
		if state.hiddenUntil == ends then
			reveal(state)
		end
	end)
end

local function teleport(state)
	if not canUse(state, "teleport") then
		return
	end
	local room = state.room
	local character, _, root = body(state)
	local look = root.CFrame.LookVector
	local ahead = root.Position + Vector3.new(look.X, 0, look.Z) * Config.TELEPORT_DISTANCE
	local cell = Town.cellAt(room.maze.size, ahead, room.origin)
	if cell == Town.cellAt(room.maze.size, root.Position, room.origin) then
		return
	end
	startCooldown(state, "teleport")
	local destination = Town.center(room.maze.size, cell, 4, room.origin)
	effect(room, Vector3.new(3, 12, 3), CFrame.new(root.Position), Color3.fromRGB(190, 120, 255), 0.35)
	character:PivotTo(CFrame.lookAt(destination, destination + Vector3.new(look.X, 0, look.Z)))
	effect(room, Vector3.new(3, 12, 3), CFrame.new(destination), Color3.fromRGB(190, 120, 255), 0.35)
end

local function useMedkit(state)
	local _, humanoid = body(state)
	if not state.room or state.room.phase ~= "playing" or state.question or not humanoid or state.medkits == 0 or humanoid.Health >= humanoid.MaxHealth then
		return
	end
	state.medkits = state.medkits - 1
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + Config.MEDKIT_HEAL)
	sendInventory(state)
	send(state, "sound", "heal")
end

local function shockwave(state)
	if not canUse(state, "shockwave") then
		return
	end
	local room = state.room
	startCooldown(state, "shockwave")
	local _, _, root = body(state)
	local ring = effect(room, Vector3.new(4, 4, 4), root.CFrame, Color3.fromRGB(150, 210, 255), 0.45)
	ring.Shape = Enum.PartType.Ball
	ring.Transparency = 0.5
	TweenService:Create(ring, TweenInfo.new(0.4), { Size = Vector3.new(34, 34, 34), Transparency = 1 }):Play()
	local nearby = {}
	for zombie in pairs(room.zombies.all()) do
		if (zombie.root.Position - root.Position).Magnitude <= 17 and not blocked(room, root.Position, zombie.root.Position) then
			table.insert(nearby, zombie)
		end
	end
	for _, zombie in ipairs(nearby) do
		hurt(state, zombie, 35, root.Position, 80)
	end
end

local function damagePlayer(state, amount)
	local _, humanoid = body(state)
	if not humanoid or state.question or os.clock() < state.protectedUntil then
		return
	end
	humanoid:TakeDamage(has(state, "shield") and amount / 2 or amount)
	send(state, "hurt")
end

local function grant(state, kind)
	if kind == "medkit" then
		state.medkits = state.medkits + 1
		return "You got a medkit!"
	end
	local rewardKind, reward = Config.pickReward(kind, state.weapons, state.powers, math.random)
	if rewardKind == "weapon" then
		local oldest = Config.addLimited(state.weapons, reward.name, Config.MAX_WEAPONS)
		if oldest then
			removeTools(state)
		end
		giveTools(state)
		equip(state, reward.name)
		return "Weapon: " .. reward.name
	elseif rewardKind == "power" then
		local previous = Config.addLimited(state.powers, reward.id, Config.MAX_POWERS)
		if previous == "invisibility" then
			reveal(state)
		end
		applyPowers(state)
		return reward.name .. " is now active!" .. (previous and " It replaced your last power." or "")
	end
	local _, humanoid = body(state)
	if humanoid then
		humanoid.Health = humanoid.MaxHealth
	end
	return "You own everything - health restored!"
end

local function askQuestion(state, kind)
	local room = state.room
	local _, _, root = body(state)
	if not room or room.phase ~= "playing" or state.question or not root then
		return
	end
	if #room.deck == 0 then
		room.deck = Config.shuffle(table.clone(banks[room.topic]), math.random)
	end
	local question = Config.shuffleChoices(table.remove(room.deck), math.random)
	state.questionId = state.questionId + 1
	local current = { id = state.questionId }
	state.question = current
	root.Anchored = true
	send(state, "question", {
		id = current.id, reward = kind, question = question.question,
		choices = question.choices, seconds = Config.ANSWER_SECONDS,
	})
	local function stillAsking()
		local _, _, currentRoot = body(state)
		return state.room == room and room.phase == "playing" and state.question == current and currentRoot == root
	end
	local deadline = os.clock() + Config.ANSWER_SECONDS
	while stillAsking() and not current.choice and os.clock() < deadline do
		task.wait(0.1)
	end
	if not stillAsking() then
		return
	end
	current.closed = true
	local correct = current.choice == question.answer
	local result = {
		correct = correct, timedOut = current.choice == nil,
		correctAnswer = question.choices[question.answer], explanation = question.explanation,
	}
	local scare = Config.frightenSeconds(room.levelNumber)
	if correct then
		room.correct = room.correct + 1
		result.message = grant(state, kind) .. "\n" .. progress(room)
			.. "\nZombies will flee from you for " .. scare .. " seconds!"
	end
	send(state, "answer", result)
	sendInventory(state)
	while stillAsking() and not current.continued do
		task.wait(0.1)
	end
	if not stillAsking() then
		return
	end
	state.question = nil
	root.Anchored = false
	if correct then
		state.protectedUntil = os.clock() + scare
	end
	send(state, "questionEnd")
end

local groups = {
	{ kind = "walker", name = "Zombie", count = "walkers" },
	{ kind = "runner", name = "Runner", count = "runners" },
	{ kind = "brute", name = "Brute", count = "brutes" },
}

local function spawnZombie(room, group, playerCell)
	local cell = Maze.randomCell(room.maze, playerCell, {}, math.random, 3)
	local offset = Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))
	local zombie = room.zombies.spawn(room.level, group.name, Config.zombieStats(group.kind, room.levelNumber), Town.center(room.maze.size, cell, nil, room.origin) + offset)
	if zombie then
		zombie.kind = group.kind
	end
end

local function respawnZombies(room, playerCell)
	if os.clock() < room.nextSpawn then
		return
	end
	local alive, missing = {}, {}
	for zombie in pairs(room.zombies.all()) do
		alive[zombie.kind] = (alive[zombie.kind] or 0) + 1
	end
	for _, group in ipairs(groups) do
		if (alive[group.kind] or 0) < Config.levels[room.levelNumber][group.count] then
			table.insert(missing, group)
		end
	end
	if #missing > 0 then
		room.nextSpawn = os.clock() + Config.RESPAWN_SECONDS
		spawnZombie(room, missing[math.random(#missing)], playerCell)
	end
end

local function addCrate(room, kind, avoid)
	local excluded = { [room.goal] = true }
	for _, crate in ipairs(room.crates) do
		excluded[crate.cell] = true
	end
	local cell = Maze.randomCell(room.maze, avoid, excluded, math.random)
	assert(cell, "No free street for a question crate")
	local position = Town.center(room.maze.size, cell, nil, room.origin)
	table.insert(room.crates, { kind = kind, cell = cell, position = position, part = Town.crate(room.level, position, kind) })
end

local function preparePlayer(room, state)
	local character, humanoid, root = body(state)
	if not character or not state.player:FindFirstChildOfClass("Backpack") then
		return
	end
	state.placed = character
	root.Anchored = false
	room.spawnCount = (room.spawnCount or 0) + 1
	local index = room.spawnCount - 1
	local offset = Vector3.new((index % 3 - 1) * 3, 0, (math.floor(index / 3) % 3 - 1) * 3)
	character:PivotTo(room.start + offset)
	applyPowers(state)
	humanoid.Health = humanoid.MaxHealth
	giveTools(state)
	if #state.weapons > 0 then
		equip(state, state.weapons[#state.weapons])
	end
	sendInventory(state)
	if room.phase == "playing" then
		task.spawn(askQuestion, state, "weapon")
	end
end

local function closeRoom(room)
	room.active = false
	room.phase = "closed"
	room.zombies.killAll()
	if room.level then
		room.level:Destroy()
		room.level = nil
	end
	if rooms[room.topic] == room then
		rooms[room.topic] = nil
	end
end

local function leaveRoom(state)
	local room = state.room
	if not room then
		return
	end
	cancelQuestion(state)
	resetInventory(state)
	room.members[state.player] = nil
	state.room = nil
	state.placed = nil
	state.player:SetAttribute("BrainQuestTopic", nil)
	if not next(room.members) then
		closeRoom(room)
	end
end

local function startLevel(room)
	if not room.active then
		return
	end
	room.phase = "loading"
	room.correct = 0
	room.zombies.killAll()
	if room.level then
		room.level:Destroy()
	end
	local settings = Config.levels[room.levelNumber]
	local size = room.topic == "coding" and settings.size - 1 or settings.size
	room.maze = Maze.generate(size, math.random, 8)
	room.goal = Maze.hiddenGoal(room.maze, 1, math.random)
	room.level, room.walls = Town.build(room.maze, room.topic, room.origin)
	room.goalPosition = Town.center(size, room.goal, nil, room.origin)
	Town.goal(room.level, room.goalPosition, settings.goal)
	local position = Town.center(size, 1, 4, room.origin)
	local facing = room.maze.cells[1].E and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1)
	room.start = CFrame.lookAt(position, position + facing)
	room.crates = {}
	room.nextSpawn = 0
	for _, group in ipairs(groups) do
		for _ = 1, settings[group.count] do
			if not room.active then
				return
			end
			spawnZombie(room, group, 1)
		end
	end
	if not room.active then
		return
	end
	for _, kind in ipairs({ "weapon", "power", math.random(2) == 1 and "weapon" or "power", "medkit" }) do
		addCrate(room, kind, 1)
	end
	for _, state in pairs(room.members) do
		cancelQuestion(state)
		resetInventory(state)
		state.placed = nil
		preparePlayer(room, state)
	end
	for seconds = 4, 1, -1 do
		if not room.active then
			return
		end
		for _, state in pairs(room.members) do
			status(state, "Get ready... " .. seconds)
		end
		task.wait(1)
	end
	if not room.active then
		return
	end
	room.phase = "playing"
	for _, state in pairs(room.members) do
		if state.placed == state.player.Character then
			task.spawn(askQuestion, state, "weapon")
		end
	end
end

local _lobby, doors, lobbyStart = Lobby.build(function(player)
	local state = states[player]
	if state and not state.room then
		send(state, "coffee")
	end
end)

local function joinRoom(state, topic)
	local room = rooms[topic]
	local created = not room
	if not room then
		room = {
			topic = topic, origin = origins[topic], zombies = Zombies.new(origins[topic]),
			members = {}, levelNumber = 1, deck = {}, active = true, phase = "loading",
		}
		rooms[topic] = room
	end
	state.room = room
	state.placed = nil
	state.player:SetAttribute("BrainQuestTopic", topic)
	room.members[state.player] = state
	if created then
		task.spawn(startLevel, room)
	elseif room.start then
		preparePlayer(room, state)
	end
end

local function clearLevel(room)
	if room.phase ~= "playing" then
		return
	end
	room.phase = "between"
	room.zombies.killAll()
	local final = room.levelNumber == #Config.levels
	for _, state in pairs(room.members) do
		cancelQuestion(state)
		resetInventory(state)
		local _, _, root = body(state)
		if root then
			root.Anchored = true
		end
		send(state, "sound", "clear")
	end
	for seconds = 6, 1, -1 do
		if not room.active then
			return
		end
		for _, state in pairs(room.members) do
			status(state, final and "YOU SAVED THE TOWN!" or "LEVEL CLEARED!",
				(final and "Back to the office in " or "Next level in ") .. seconds .. " - your items reset")
		end
		task.wait(1)
	end
	if not room.active then
		return
	end
	if final then
		local leaving = {}
		for _, state in pairs(room.members) do
			table.insert(leaving, state)
		end
		for _, state in ipairs(leaving) do
			leaveRoom(state)
		end
	else
		room.levelNumber = room.levelNumber + 1
		startLevel(room)
	end
end

action.OnServerEvent:Connect(function(player, kind, id, choice)
	local state = states[player]
	if not state then
		return
	end
	if kind == "attack" then
		attack(state)
	elseif kind == "shockwave" then
		shockwave(state)
	elseif kind == "invisibility" then
		vanish(state)
	elseif kind == "teleport" then
		teleport(state)
	elseif kind == "medkit" then
		useMedkit(state)
	elseif kind == "lobby" then
		leaveRoom(state)
	elseif kind == "ready" then
		sendInventory(state)
		if not state.room then
			send(state, "lobby")
		end
	elseif state.question and id == state.question.id then
		if kind == "continue" and state.question.closed then
			state.question.continued = true
		elseif kind == "answer" and not state.question.closed and not state.question.choice
			and (choice == 1 or choice == 2 or choice == 3)
		then
			state.question.choice = choice
		end
	end
end)

local function addPlayer(player)
	states[player] = {
		player = player, weapons = {}, powers = {}, medkits = 0, readyAt = {}, nextAttack = 0,
		hiddenUntil = 0, hiddenParts = {}, protectedUntil = 0, questionId = 0, nextRegen = 0,
	}
end
Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(player)
	local state = states[player]
	if state then
		leaveRoom(state)
		states[player] = nil
	end
end)
for _, player in ipairs(Players:GetPlayers()) do
	addPlayer(player)
end

while true do
	for _, state in pairs(states) do
		if not state.room then
			local character, humanoid, root = body(state)
			if character and state.placed ~= character then
				state.placed = character
				root.Anchored = false
				character:PivotTo(lobbyStart)
				applyPowers(state)
				humanoid.Health = humanoid.MaxHealth
				sendInventory(state)
				send(state, "lobby")
			elseif character then
				local topic = Lobby.doorAt(doors, root.Position)
				if topic then
					joinRoom(state, topic)
				end
			end
		end
	end
	for _, room in pairs(rooms) do
		if room.phase == "playing" then
			local targets, anyCell = {}, 1
			for _, state in pairs(room.members) do
				local character, humanoid, root = body(state)
				if not character then
					if state.placed then
						cancelQuestion(state)
						resetInventory(state)
						state.placed = nil
						send(state, "sound", "defeat")
					end
				elseif state.placed ~= character then
					resetInventory(state)
					preparePlayer(room, state)
				else
					local position = root.Position
					local offset = position - room.goalPosition
					local atGoal = Vector3.new(offset.X, 0, offset.Z).Magnitude < 6
					if atGoal and room.correct >= Config.levels[room.levelNumber].correct then
						task.spawn(clearLevel, room)
						break
					end
					if not state.question then
						for index, crate in ipairs(room.crates) do
							local difference = position - crate.position
							if Vector3.new(difference.X, 0, difference.Z).Magnitude < 4.5 then
								table.remove(room.crates, index)
								crate.part:Destroy()
								addCrate(room, crate.kind, Town.cellAt(room.maze.size, position, room.origin))
								task.spawn(askQuestion, state, crate.kind)
								break
							end
						end
					end
					anyCell = Town.cellAt(room.maze.size, position, room.origin)
					table.insert(targets, {
						position = position, facing = root.CFrame.LookVector,
						hidden = state.question ~= nil or os.clock() < state.hiddenUntil,
						protected = os.clock() < state.protectedUntil,
						damage = function(amount) damagePlayer(state, amount) end,
					})
					if has(state, "regen") and os.clock() >= state.nextRegen then
						state.nextRegen = os.clock() + 1
						humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 3)
					end
					status(state, atGoal and "LOCKED! Answer more questions"
						or os.clock() < state.protectedUntil and "Zombies are fleeing from you!"
						or "Survive!")
				end
			end
			if room.phase == "playing" then
				respawnZombies(room, anyCell)
				room.zombies.update(room.maze, targets)
			end
		end
	end
	task.wait(0.15)
end
