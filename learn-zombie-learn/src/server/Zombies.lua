-- Zombie spawning, maze-following movement and attacks.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.ZombieShared.Config)
local Maze = require(script.Parent.Maze)
local Town = require(script.Parent.Town)
local Targeting = require(script.Parent.Targeting)

local Zombies = {}

local REACH = 4.5
-- Eye colours show which ghost behaviour a zombie follows.
local EYES = {
	chaser = Color3.fromRGB(255, 50, 40),
	ambusher = Color3.fromRGB(255, 130, 220),
	flanker = Color3.fromRGB(60, 230, 255),
	shy = Color3.fromRGB(255, 170, 40),
}
local SCARED = { 50, 70, 230 }
local template = nil
local walkAnimation = nil

local function createTemplate()
	if template then
		return template
	end
	local model = Players:CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	local animate = model:FindFirstChild("Animate")
	if animate then
		local walk = animate:FindFirstChild("walk")
		local animation = walk and walk:FindFirstChildOfClass("Animation")
		walkAnimation = animation and animation:Clone()
		animate:Destroy()
	end
	if not walkAnimation then
		walkAnimation = Instance.new("Animation")
		walkAnimation.AnimationId = "rbxassetid://507777826" -- Roblox's default R15 walk
	end
	template = model
	return template
end

local function recolor(model, color)
	local skin = Color3.fromRGB(color[1], color[2], color[3])
	local shirt = skin:Lerp(Color3.new(0, 0, 0), 0.45)
	for _, child in ipairs(model:GetDescendants()) do
		if child:IsA("BasePart") and child.Name ~= "Eye" then
			local clothed = child.Name:find("Torso") or child.Name:find("Leg") or child.Name:find("Foot")
			child.Color = clothed and shirt or skin
		end
	end
end

local function paint(model, color, eyeColor)
	recolor(model, color)
	local head = model:FindFirstChild("Head")
	if head then
		for _, x in ipairs({ -0.25, 0.25 }) do
			local eye = Instance.new("Part")
			eye.Name = "Eye"
			eye.Size = Vector3.new(0.2, 0.2, 0.15)
			eye.Color = eyeColor
			eye.Material = Enum.Material.Neon
			eye.CanCollide = false
			eye.CanQuery = false
			eye.Massless = true
			local offset = CFrame.new(x * head.Size.X, 0.15 * head.Size.Y, -head.Size.Z / 2)
			eye.CFrame = head.CFrame * offset
			local weld = Instance.new("Weld")
			weld.Part0 = head
			weld.Part1 = eye
			weld.C0 = offset
			weld.Parent = eye
			eye.Parent = model
		end
	end
end

-- The behaviour with the fewest living zombies, to keep all four in play.
local function nextPersonality(alive)
	local counts = {}
	for zombie in pairs(alive) do
		counts[zombie.personality] = (counts[zombie.personality] or 0) + 1
	end
	local best = Maze.PERSONALITIES[1]
	for _, personality in ipairs(Maze.PERSONALITIES) do
		if (counts[personality] or 0) < (counts[best] or 0) then
			best = personality
		end
	end
	return best
end

function Zombies.new(origin)
	local self = {}
	local alive = {}
	local clock = 0
	local lastUpdate = os.clock()
	local lastMode = "scatter"

	function self.spawn(parent, name, stats, position)
		local model = createTemplate():Clone()
		if not parent.Parent then
			model:Destroy()
			return nil
		end
		local personality = nextPersonality(alive)
		model.Name = name
		paint(model, stats.color, EYES[personality])
		if stats.scale ~= 1 then
			model:ScaleTo(stats.scale)
		end
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart")
		humanoid.DisplayName = name
		humanoid.MaxHealth = stats.health
		humanoid.Health = stats.health
		humanoid.WalkSpeed = stats.speed
		humanoid.NameDisplayDistance = 0
		humanoid.HealthDisplayDistance = 60
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.DisplayWhenDamaged
		model:SetAttribute("Zombie", true)
		model:PivotTo(CFrame.new(position + Vector3.new(0, 3.5 * stats.scale, 0)))
		model.Parent = parent
		root:SetNetworkOwner(nil)

		local zombie = { model = model, humanoid = humanoid, root = root, stats = stats, nextAttack = 0, slowUntil = 0, stunUntil = 0 }
		zombie.personality = personality
		-- Each keeps its own line down the street so they do not merge into one.
		zombie.lane = Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))
		if walkAnimation then
			local animator = humanoid:FindFirstChildOfClass("Animator")
			if not animator then
				animator = Instance.new("Animator")
				animator.Parent = humanoid
			end
			zombie.walk = animator:LoadAnimation(walkAnimation)
			zombie.walk.Looped = true
		end
		alive[zombie] = true
		humanoid.Died:Connect(function()
			alive[zombie] = nil
			Debris:AddItem(model, 2)
		end)
		return zombie
	end

	function self.all()
		return alive
	end

	function self.count()
		local count = 0
		for _ in pairs(alive) do
			count = count + 1
		end
		return count
	end

	function self.killAll()
		local dying = alive
		alive = {}
		clock, lastUpdate, lastMode = 0, os.clock(), "scatter"
		for zombie in pairs(dying) do
			zombie.humanoid.Health = 0
		end
	end

	local function setWalking(zombie, walking)
		if not zombie.walk then
			return
		end
		if walking and not zombie.walk.IsPlaying then
			zombie.walk:Play()
		elseif not walking and zombie.walk.IsPlaying then
			zombie.walk:Stop()
		end
	end

	local function turnAround(zombie)
		if zombie.previousCell then
			zombie.nextCell, zombie.previousCell = zombie.previousCell, zombie.nextCell
		end
	end

	-- Each zombie follows the nearest visible player, or flees if that player is protected.
	function self.update(maze, players)
		local now = os.clock()
		clock = clock + math.min(now - lastUpdate, 0.3)
		lastUpdate = now
		local mode = Maze.mode(clock)
		local switched = mode ~= lastMode
		lastMode = mode
		local targets = {}
		for _, player in ipairs(players) do
			if not player.hidden then
				local cell = Town.cellAt(maze.size, player.position, origin)
				table.insert(targets, { player = player, cell = cell, distance = Maze.field(maze, cell) })
			end
		end
		local chaserCell
		for zombie in pairs(alive) do
			if zombie.personality == "chaser" then
				chaserCell = Town.cellAt(maze.size, zombie.root.Position, origin)
				break
			end
		end

		for zombie in pairs(alive) do
			local position = zombie.root.Position
			local cell = Town.cellAt(maze.size, position, origin)
			local candidates = {}
			for _, candidate in ipairs(targets) do
				table.insert(candidates, {
					distance = candidate.distance[cell], range = (candidate.player.position - position).Magnitude,
					protected = candidate.player.protected, target = candidate,
				})
			end
			local selected = Targeting.zombieTarget(candidates, REACH * zombie.stats.scale)
			local target = selected and selected.target
			local scared = target and target.player.protected and target.distance[cell] <= Config.CHASE_NOTICE or false
			if scared ~= (zombie.scared or false) then
				zombie.scared = scared
				recolor(zombie.model, scared and SCARED or zombie.stats.color)
				if scared then
					turnAround(zombie)
				end
			end
			-- Start afresh when new, or when knocked off the street being walked.
			if cell ~= zombie.nextCell and cell ~= zombie.previousCell then
				zombie.nextCell, zombie.previousCell = cell, nil
			end
			local hunting = target and not target.player.protected
			local distance = target and target.distance
			local radius = zombie.lockedOn and Config.CHASE_GIVE_UP or Config.CHASE_NOTICE
			zombie.lockedOn = hunting and distance[cell] <= radius or false
			if zombie.lockedOn then
				-- Locked on, it follows the player alone and may turn back to do so.
				if zombie.previousCell and distance[zombie.previousCell] < distance[zombie.nextCell] then
					turnAround(zombie)
				end
			elseif scared and zombie.previousCell and distance[zombie.previousCell] > distance[zombie.nextCell] then
				turnAround(zombie)
			elseif switched and not scared then
				-- Ghosts reverse whenever they switch between scattering and hunting.
				turnAround(zombie)
			end

			local waypoint = Town.center(maze.size, zombie.nextCell, position.Y, origin) + zombie.lane
			if Vector3.new(waypoint.X - position.X, 0, waypoint.Z - position.Z).Magnitude < 3.5 then
				local previous = zombie.previousCell
				local destination
				if scared then
					destination = Maze.fleeCell(maze, zombie.nextCell, target.cell, math.random)
				else
					local goal = Maze.corner(maze.size, zombie.personality)
					if zombie.lockedOn then
						previous, goal = nil, target.cell
					elseif target and hunting and mode ~= "scatter" then
						local facing = target.player.facing
						local alongX = math.abs(facing.X) >= math.abs(facing.Z)
						goal = Maze.target(maze, zombie.personality, {
							player = target.cell, cell = zombie.nextCell, chaser = chaserCell,
							facingX = alongX and (facing.X >= 0 and 1 or -1) or 0,
							facingY = not alongX and (facing.Z >= 0 and 1 or -1) or 0,
						})
					end
					destination = Maze.nextCell(maze, zombie.nextCell, previous, goal, math.random)
				end
				if zombie.lockedOn and zombie.nextCell == target.cell then
					waypoint = target.player.position
				else
					zombie.previousCell, zombie.nextCell = zombie.nextCell, destination
					waypoint = Town.center(maze.size, destination, position.Y, origin) + zombie.lane
				end
			end

			if hunting and cell == target.cell then
				waypoint = target.player.position
			end

			local speed = zombie.stats.speed * (now < zombie.slowUntil and 0.4 or 1) * (zombie.scared and 0.6 or 1)
			local stunned = now < zombie.stunUntil
			zombie.humanoid.WalkSpeed = stunned and 0 or speed
			if not stunned then
				zombie.humanoid:MoveTo(waypoint)
			end
			setWalking(zombie, not stunned)

			local close = target and (target.player.position - position).Magnitude <= REACH * zombie.stats.scale
			if hunting and not stunned and close and distance[cell] <= 1 and now >= zombie.nextAttack then
				zombie.nextAttack = now + 1.2
				target.player.damage(zombie.stats.damage)
			end
		end
	end

	return self
end

return Zombies
