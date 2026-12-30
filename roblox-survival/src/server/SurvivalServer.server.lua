local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local questions = require(ServerScriptService.NetworkSurvival.Questions)
local MIN_PLAYERS = 1
local INTERMISSION = 10
local FIGHT_SECONDS = 45
local ANSWER_SECONDS = 8
local RESULT_SECONDS = 8
local ARENA_Y = 70
local LOBBY_POSITION = Vector3.new(0, 135, 0)

Players.RespawnTime = 3

local remotes = Instance.new("Folder")
remotes.Name = "SurvivalRemotes"
remotes.Parent = ReplicatedStorage

local event = Instance.new("RemoteEvent")
event.Name = "GameEvent"
event.Parent = remotes

local action = Instance.new("RemoteEvent")
action.Name = "PlayerAction"
action.Parent = remotes

local world = Instance.new("Folder")
world.Name = "NetworkSurvivalWorld"
world.Parent = workspace

local function part(name, size, position, color, material, parent)
	local object = Instance.new("Part")
	object.Name = name
	object.Size = size
	object.Position = position
	object.Anchored = true
	object.Color = color
	object.Material = material
	object.TopSurface = Enum.SurfaceType.Smooth
	object.BottomSurface = Enum.SurfaceType.Smooth
	object.Parent = parent or world
	return object
end

local function makeArena()
	Lighting.ClockTime = 20
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(90, 99, 145)
	Lighting.OutdoorAmbient = Color3.fromRGB(95, 106, 151)

	local floor = part("Arena", Vector3.new(150, 4, 150), Vector3.new(0, ARENA_Y, 0), Color3.fromRGB(29, 39, 68), Enum.Material.Slate)
	part("Lobby", Vector3.new(55, 3, 55), LOBBY_POSITION, Color3.fromRGB(26, 34, 57), Enum.Material.Slate)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "LobbySpawn"
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = LOBBY_POSITION + Vector3.new(0, 2, 0)
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Parent = world

	for _, position in ipairs({
		Vector3.new(0, ARENA_Y + 14, -76),
		Vector3.new(0, ARENA_Y + 14, 76),
	}) do
		local wall = part("Barrier", Vector3.new(154, 28, 2), position, Color3.fromRGB(91, 188, 234), Enum.Material.Glass)
		wall.Transparency = 0.65
	end
	for _, position in ipairs({
		Vector3.new(-76, ARENA_Y + 14, 0),
		Vector3.new(76, ARENA_Y + 14, 0),
	}) do
		local wall = part("Barrier", Vector3.new(2, 28, 154), position, Color3.fromRGB(91, 188, 234), Enum.Material.Glass)
		wall.Transparency = 0.65
	end
	for x = -1, 1 do
		for z = -1, 1 do
			if x ~= 0 or z ~= 0 then
				part("Cover", Vector3.new(9, 8, 9), Vector3.new(x * 35, ARENA_Y + 6, z * 35), Color3.fromRGB(51, 65, 98), Enum.Material.Metal)
			end
		end
	end
	for i = -3, 3 do
		local line = part("Circuit", Vector3.new(1, 0.15, 140), floor.Position + Vector3.new(i * 20, 2.08, 0), Color3.fromRGB(43, 149, 183), Enum.Material.Neon)
		line.CanCollide = false
		local cross = part("Circuit", Vector3.new(140, 0.15, 1), floor.Position + Vector3.new(0, 2.09, i * 20), Color3.fromRGB(43, 149, 183), Enum.Material.Neon)
		cross.CanCollide = false
	end
	for _, x in ipairs({ -69, 69 }) do
		for _, z in ipairs({ -69, 69 }) do
			part("Pillar", Vector3.new(5, 23, 5), Vector3.new(x, ARENA_Y + 13, z), Color3.fromRGB(37, 54, 84), Enum.Material.Metal)
			local light = part("Beacon", Vector3.new(6, 2, 6), Vector3.new(x, ARENA_Y + 25, z), Color3.fromRGB(99, 225, 238), Enum.Material.Neon)
			local glow = Instance.new("PointLight")
			glow.Color = light.Color
			glow.Range = 30
			glow.Brightness = 2
			glow.Parent = light
		end
	end
	return spawn
end

local lobbySpawn = makeArena()

local weaponTypes = {
	{ name = "Pulse Blade", damage = 23, range = 9, cooldown = 0.7, color = Color3.fromRGB(92, 231, 245) },
	{ name = "Circuit Spear", damage = 18, range = 12, cooldown = 0.8, color = Color3.fromRGB(255, 213, 106) },
	{ name = "Volt Hammer", damage = 32, range = 8, cooldown = 1.1, color = Color3.fromRGB(255, 112, 145) },
}
local fists = { name = "Fists", damage = 12, range = 7, cooldown = 0.6 }
local phase = "waiting"
local participants = {}
local activeQuestion = nil
local questionId = 0
local lastAttack = {}
local practiceMode = false
local dummy = nil
local dummyGeneration = 0
local PRACTICE_PLAYER_POSITION = Vector3.new(0, ARENA_Y + 6, 8)
local DUMMY_POSITION = Vector3.new(0, ARENA_Y + 5, -2)

local function isHere(player)
	return player.Parent == Players
end

local function dummyAlive()
	if not dummy then
		return false
	end
	local humanoid = dummy:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function removeDummy()
	dummyGeneration = dummyGeneration + 1
	if dummy then
		dummy:Destroy()
		dummy = nil
	end
end

local function spawnDummy()
	removeDummy()
	local generation = dummyGeneration
	local ok, model = pcall(function()
		local description = Instance.new("HumanoidDescription")
		local orange = Color3.fromRGB(255, 150, 66)
		description.HeadColor = orange
		description.TorsoColor = orange
		description.LeftArmColor = orange
		description.RightArmColor = orange
		description.LeftLegColor = orange
		description.RightLegColor = orange
		return Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
	end)
	if not ok then
		warn("Could not create the practice dummy: " .. tostring(model))
		return
	end
	if generation ~= dummyGeneration then
		model:Destroy()
		return
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local root = model:FindFirstChild("HumanoidRootPart")
	model.Name = "Practice Dummy"
	humanoid.DisplayName = "Practice Dummy"
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
	humanoid.HealthDisplayDistance = 100
	root.Anchored = true
	model:PivotTo(CFrame.lookAt(DUMMY_POSITION, Vector3.new(PRACTICE_PLAYER_POSITION.X, DUMMY_POSITION.Y, PRACTICE_PLAYER_POSITION.Z)))
	model.Parent = world
	dummy = model
	humanoid.Died:Connect(function()
		task.delay(3, function()
			if generation == dummyGeneration and (phase == "quiz" or phase == "fight") then
				spawnDummy()
			end
		end)
	end)
end

local function aliveCount()
	local count = 0
	for player, state in pairs(participants) do
		if isHere(player) and state.alive then
			count = count + 1
		end
	end
	return count
end

local function broadcast(message, seconds, questionNumber)
	event:FireAllClients("status", {
		message = message,
		seconds = seconds,
		questionNumber = questionNumber or 0,
		alive = aliveCount() + (dummyAlive() and 1 or 0),
		phase = phase,
	})
end

local function arenaPosition(player)
	if practiceMode then
		return PRACTICE_PLAYER_POSITION
	end
	local index = 0
	for _, other in ipairs(Players:GetPlayers()) do
		if participants[other] then
			if other == player then
				break
			end
			index = index + 1
		end
	end
	local angle = index * 2.399963
	local radius = 20 + (index % 3) * 9
	return Vector3.new(math.cos(angle) * radius, ARENA_Y + 6, math.sin(angle) * radius)
end

local function clearTools(container)
	if not container then
		return
	end
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("Tool") and child:GetAttribute("SurvivalTool") then
			child:Destroy()
		end
	end
end

local function createTool(definition, slot)
	local tool = Instance.new("Tool")
	tool.Name = definition.name
	tool.ToolTip = "Press Q, click or tap to attack"
	tool.CanBeDropped = false
	tool.RequiresHandle = definition ~= fists
	tool:SetAttribute("SurvivalTool", true)
	tool:SetAttribute("WeaponSlot", slot)
	tool:SetAttribute("Cooldown", definition.cooldown)
	if definition ~= fists then
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.45, definition.range == 12 and 5 or 3.5, 0.55)
		-- Hold the weapon near its bottom end so it sticks out of the hand.
		tool.Grip = CFrame.new(0, 0.5 - handle.Size.Y / 2, 0)
		handle.Color = definition.color
		handle.Material = Enum.Material.Neon
		handle.CanCollide = false
		handle.Massless = true
		handle.Parent = tool
	end
	return tool
end

local function giveLoadout(player)
	local state = participants[player]
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not state or not state.alive or not character or not backpack or phase == "waiting" or phase == "results" then
		return
	end
	clearTools(backpack)
	clearTools(character)
	createTool(fists, 0).Parent = backpack
	for slot, weapon in ipairs(state.weapons) do
		createTool(weapon, slot).Parent = backpack
	end
end

local function placeCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not root then
		warn("Could not place character for " .. player.Name)
		return
	end
	task.wait(0.5)
	if player.Character ~= character or not isHere(player) then
		return
	end
	local state = participants[player]
	local playing = state and state.alive and phase ~= "waiting" and phase ~= "results"
	local position = playing and arenaPosition(player) or LOBBY_POSITION + Vector3.new(0, 5, 0)
	if playing and practiceMode then
		character:PivotTo(CFrame.lookAt(position, Vector3.new(DUMMY_POSITION.X, position.Y, DUMMY_POSITION.Z)))
	else
		character:PivotTo(CFrame.new(position))
	end
	if playing then
		if player:WaitForChild("Backpack", 10) and player.Character == character then
			giveLoadout(player)
		else
			warn("Could not give loadout to " .. player.Name)
		end
	else
		clearTools(player:FindFirstChildOfClass("Backpack"))
		clearTools(character)
	end
end

local function setupPlayer(player)
	player.RespawnLocation = lobbySpawn
	local function onCharacterAdded(character)
		local humanoid = character:WaitForChild("Humanoid", 10)
		if not humanoid then
			warn("Character has no humanoid: " .. player.Name)
			return
		end
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOn
		humanoid.HealthDisplayDistance = 100
		humanoid.Died:Connect(function()
			local state = participants[player]
			if state and state.alive and phase == "sudden" then
				state.alive = false
				event:FireClient(player, "eliminated")
			end
		end)
		placeCharacter(player, character)
	end
	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		task.spawn(onCharacterAdded, player.Character)
	end
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	setupPlayer(player)
end

local function showDamage(model, amount)
	local head = model:FindFirstChild("Head")
	if not head then
		return
	end
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.fromOffset(100, 40)
	billboard.StudsOffset = Vector3.new(math.random(-10, 10) / 10, 3, 0)
	billboard.AlwaysOnTop = true
	billboard.Adornee = head
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBlack
	text.TextSize = 30
	text.TextColor3 = Color3.fromRGB(255, 92, 92)
	text.TextStrokeTransparency = 0
	text.Text = "-" .. amount
	text.Parent = billboard
	billboard.Parent = head
	Debris:AddItem(billboard, 0.8)
end

local function attack(player)
	local state = participants[player]
	local character = player.Character
	if not state or not state.alive or not character or (phase ~= "quiz" and phase ~= "fight" and phase ~= "sudden") then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root then
		return
	end
	local definition = fists
	local tool = character:FindFirstChildOfClass("Tool")
	if tool and tool:GetAttribute("SurvivalTool") and tool.Name ~= fists.name then
		definition = nil
		for _, weapon in ipairs(state.weapons) do
			if weapon.name == tool.Name then
				definition = weapon
				break
			end
		end
	end
	if not definition then
		return
	end
	local now = os.clock()
	if lastAttack[player] and now - lastAttack[player] < definition.cooldown then
		return
	end
	lastAttack[player] = now
	event:FireAllClients("swing", player)

	local targets = {}
	for target, targetState in pairs(participants) do
		if target ~= player and isHere(target) and targetState.alive and target.Character then
			table.insert(targets, target.Character)
		end
	end
	if dummy then
		table.insert(targets, dummy)
	end

	local closest, closestDistance = nil, definition.range
	for _, targetCharacter in ipairs(targets) do
		local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
		local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
		if targetRoot and targetHumanoid and targetHumanoid.Health > 0 then
			local offset = targetRoot.Position - root.Position
			local distance = offset.Magnitude
			if distance > 0 and distance <= closestDistance and root.CFrame.LookVector:Dot(offset.Unit) > 0.15 then
				local params = RaycastParams.new()
				params.FilterType = Enum.RaycastFilterType.Exclude
				params.FilterDescendantsInstances = { character }
				local hit = workspace:Raycast(root.Position, offset, params)
				if not hit or hit.Instance:IsDescendantOf(targetCharacter) then
					closest = targetHumanoid
					closestDistance = distance
				end
			end
		end
	end
	if closest then
		closest:TakeDamage(definition.damage)
		showDamage(closest.Parent, definition.damage)
		local flash = Instance.new("Highlight")
		flash.FillColor = Color3.fromRGB(255, 230, 160)
		flash.FillTransparency = 0.25
		flash.OutlineTransparency = 1
		flash.Parent = closest.Parent
		Debris:AddItem(flash, 0.18)
	end
end

action.OnServerEvent:Connect(function(player, kind, id, choice)
	if kind == "attack" then
		attack(player)
		return
	end
	if kind ~= "answer" or not activeQuestion or id ~= activeQuestion.id then
		return
	end
	local state = participants[player]
	if not state or not state.alive or activeQuestion.answered[player] or os.clock() >= activeQuestion.deadline then
		return
	end
	if typeof(choice) ~= "number" or choice % 1 ~= 0 or choice < 1 or choice > 3 then
		return
	end
	activeQuestion.answered[player] = true
	local correct = choice == activeQuestion.answer
	local reward = nil
	if correct then
		local available = {}
		for _, weapon in ipairs(weaponTypes) do
			local owned = false
			for _, existing in ipairs(state.weapons) do
				if existing == weapon then
					owned = true
					break
				end
			end
			if not owned then
				table.insert(available, weapon)
			end
		end
		reward = available[math.random(1, #available)]
		table.insert(state.weapons, reward)
		giveLoadout(player)
	end
	local result = { correct = correct, reward = reward and reward.name }
	if not correct then
		result.correctAnswer = activeQuestion.correctAnswer
		result.explanation = activeQuestion.explanation
	end
	event:FireClient(player, "answer", result)
end)

Players.PlayerRemoving:Connect(function(player)
	participants[player] = nil
	lastAttack[player] = nil
	if activeQuestion then
		activeQuestion.answered[player] = nil
	end
end)

local function askQuestion(question, number)
	phase = "quiz"
	questionId = questionId + 1
	activeQuestion = {
		id = questionId,
		answer = question.answer,
		correctAnswer = question.choices[question.answer],
		explanation = question.explanation,
		answered = {},
		deadline = os.clock() + ANSWER_SECONDS,
	}
	for player, state in pairs(participants) do
		if isHere(player) and state.alive then
			event:FireClient(player, "question", {
				id = questionId,
				number = number,
				question = question.question,
				choices = question.choices,
				seconds = ANSWER_SECONDS,
			})
		end
	end
	while activeQuestion and os.clock() < activeQuestion.deadline and aliveCount() > 0 do
		local remaining = math.max(0, math.ceil(activeQuestion.deadline - os.clock()))
		broadcast("NETWORK CHALLENGE", remaining, number)
		task.wait(0.25)
	end
	activeQuestion = nil
	event:FireAllClients("questionEnd")
end

local function fightingPeriod(number)
	phase = "fight"
	local deadline = os.clock() + FIGHT_SECONDS
	while os.clock() < deadline and aliveCount() > 0 do
		broadcast("FIGHT! RESPAWNS ENABLED", math.max(0, math.ceil(deadline - os.clock())), number)
		task.wait(1)
	end
end

local function selectQuestions()
	local pool = table.clone(questions)
	for i = #pool, 2, -1 do
		local j = math.random(i)
		pool[i], pool[j] = pool[j], pool[i]
	end
	return { pool[1], pool[2], pool[3] }
end

while true do
	phase = "waiting"
	participants = {}
	while #Players:GetPlayers() < MIN_PLAYERS do
		broadcast("WAITING FOR A PLAYER", nil)
		task.wait(1)
	end

	local countdown = INTERMISSION
	while countdown > 0 and #Players:GetPlayers() >= MIN_PLAYERS do
		broadcast("MATCH STARTING", countdown)
		task.wait(1)
		countdown = countdown - 1
	end
	if #Players:GetPlayers() >= MIN_PLAYERS then
		phase = "starting"
		local startingPlayers = Players:GetPlayers()
		local soloPractice = #startingPlayers == 1
		practiceMode = soloPractice
		for _, player in ipairs(startingPlayers) do
			participants[player] = { alive = true, weapons = {} }
			if player.Character then
				local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health > 0 then
					humanoid.Health = humanoid.MaxHealth
					task.spawn(placeCharacter, player, player.Character)
				end
			end
		end
		if soloPractice then
			spawnDummy()
		end
		local selected = selectQuestions()
		for number = 1, 3 do
			if aliveCount() == 0 then
				break
			end
			askQuestion(selected[number], number)
			if number < 3 and aliveCount() > 0 then
				fightingPeriod(number)
			end
		end

		phase = "sudden"
		if soloPractice and aliveCount() > 0 and not dummyAlive() then
			spawnDummy()
		end
		while aliveCount() > 1 or (aliveCount() == 1 and dummyAlive()) do
			broadcast(soloPractice and "FINAL FIGHT - KNOCK OUT THE DUMMY" or "SUDDEN DEATH - LAST PLAYER WINS", nil, 3)
			task.wait(0.25)
		end
		phase = "results"
		local winner = nil
		for player, state in pairs(participants) do
			if isHere(player) and state.alive then
				winner = player
				break
			end
		end
		local result = winner and (soloPractice and "YOU WIN!" or (winner.DisplayName .. " WINS!")) or "NO SURVIVORS"
		removeDummy()
		practiceMode = false
		for remaining = RESULT_SECONDS, 1, -1 do
			broadcast(result, remaining, 3)
			task.wait(1)
		end
		participants = {}
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				task.spawn(placeCharacter, player, player.Character)
			end
		end
	end
end
