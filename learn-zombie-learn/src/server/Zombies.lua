-- Zombie spawning, maze-following movement and attacks.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")

local Maze = require(script.Parent.Maze)
local Town = require(script.Parent.Town)

local Zombies = {}

local AGGRO_CELLS = 3
local REACH = 4.5
local template = nil
local walkAnimation = nil
local alive = {}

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

local function paint(model, color)
	local skin = Color3.fromRGB(color[1], color[2], color[3])
	local shirt = skin:Lerp(Color3.new(0, 0, 0), 0.45)
	for _, child in ipairs(model:GetDescendants()) do
		if child:IsA("BasePart") then
			local clothed = child.Name:find("Torso") or child.Name:find("Leg") or child.Name:find("Foot")
			child.Color = clothed and shirt or skin
		end
	end
	local head = model:FindFirstChild("Head")
	if head then
		for _, x in ipairs({ -0.25, 0.25 }) do
			local eye = Instance.new("Part")
			eye.Name = "Eye"
			eye.Size = Vector3.new(0.2, 0.2, 0.15)
			eye.Color = Color3.fromRGB(255, 50, 40)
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

function Zombies.spawn(parent, name, stats, position)
	local model = createTemplate():Clone()
	model.Name = name
	paint(model, stats.color)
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

function Zombies.all()
	return alive
end

function Zombies.count()
	local count = 0
	for _ in pairs(alive) do
		count = count + 1
	end
	return count
end

function Zombies.killAll()
	local dying = alive
	alive = {}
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

function Zombies.freeze()
	for zombie in pairs(alive) do
		zombie.humanoid.WalkSpeed = 0
		zombie.humanoid:MoveTo(zombie.root.Position)
		setWalking(zombie, false)
	end
end

-- Moves every zombie one AI step. damagePlayer(amount) is called for each bite.
function Zombies.update(maze, playerPosition, damagePlayer, playerHidden)
	-- Zombies lose track of an invisible player and stand still.
	if playerHidden then
		Zombies.freeze()
		return
	end
	local playerCell = Town.cellAt(maze.size, playerPosition)
	local distance, nextStep = Maze.field(maze, playerCell)
	local now = os.clock()
	for zombie in pairs(alive) do
		local position = zombie.root.Position
		local cell = Town.cellAt(maze.size, position)
		if distance[cell] <= AGGRO_CELLS or zombie.humanoid.Health < zombie.humanoid.MaxHealth then
			zombie.chasing = true
		end
		local speed = zombie.stats.speed * (now < zombie.slowUntil and 0.4 or 1)
		zombie.humanoid.WalkSpeed = now < zombie.stunUntil and 0 or speed
		if zombie.chasing and now >= zombie.stunUntil then
			local target = playerPosition
			if cell ~= playerCell then
				target = Town.center(maze.size, nextStep[cell], position.Y)
			end
			zombie.humanoid:MoveTo(target)
			setWalking(zombie, true)
			local close = (playerPosition - position).Magnitude <= REACH * zombie.stats.scale
			if close and distance[cell] <= 1 and now >= zombie.nextAttack then
				zombie.nextAttack = now + 1.2
				damagePlayer(zombie.stats.damage)
			end
		else
			setWalking(zombie, false)
		end
	end
end

return Zombies
