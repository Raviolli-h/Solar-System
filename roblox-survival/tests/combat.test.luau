local now = 0
local os = { clock = function() return now end }
local vectorMeta = {}
vectorMeta.__index = function(self, key)
	if key == "Magnitude" then return math.sqrt(self.x * self.x + self.y * self.y + self.z * self.z) end
	if key == "Unit" then
		local magnitude = self.Magnitude
		return setmetatable({ x = self.x / magnitude, y = self.y / magnitude, z = self.z / magnitude }, vectorMeta)
	end
	if key == "Dot" then return function(a, b) return a.x * b.x + a.y * b.y + a.z * b.z end end
end
vectorMeta.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, vectorMeta) end
local function vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, vectorMeta) end
local function signal()
	local result = {}
	function result:Connect(callback) self.callback = callback end
	return result
end
local function character(position)
	local humanoid = { Health = 100, Died = signal() }
	function humanoid:TakeDamage(amount)
		self.Health = math.max(0, self.Health - amount)
		if self.Health == 0 and self.Died.callback then self.Died.callback() end
	end
	local root = { Position = position, CFrame = { LookVector = vec(1, 0, 0) } }
	local object = { humanoid = humanoid, root = root }
	function object:FindFirstChildOfClass(name) return name == "Humanoid" and self.humanoid or self.tool end
	function object:FindFirstChild(name) if name == "HumanoidRootPart" then return self.root end end
	return object
end
local Players = {}
local attacker = { Parent = Players, Character = character(vec(0, 0, 0)) }
local target = { Parent = Players, Character = character(vec(5, 0, 0)) }
local eliminated = false
target.Character.humanoid.Died:Connect(function() eliminated = true end)
local spear = { name = "Spear", range = 12, damage = 18, cooldown = 0.8 }
local fists = { name = "Fists", range = 7, damage = 12, cooldown = 0.6 }
local participants = { [attacker] = { alive = true, weapons = { spear } }, [target] = { alive = true, weapons = {} } }
local phase = "fight"
local lastAttack = {}
local activeQuestion = nil
local blocked = false
local workspace = { Raycast = function()
	if blocked then return { Instance = { IsDescendantOf = function() return false end } } end
	return nil
end }
local RaycastParams = { new = function() return {} end }
local Enum = { RaycastFilterType = { Exclude = 1 } }
local Instance = { new = function() return {} end }
local Color3 = { fromRGB = function() return {} end }
local Debris = { AddItem = function() end }
local swings = 0
local event = { FireAllClients = function(_, kind, player)
	assert(kind == "swing" and player == attacker)
	swings = swings + 1
end }
local action = { OnServerEvent = signal() }
local dummy = nil
local function showDamage() end
local function isHere(player) return player.Parent == Players end
-- ATTACK_CODE
-- ROUTER_CODE

local function send(kind) action.OnServerEvent.callback(attacker, kind) end
send("attack")
assert(target.Character.humanoid.Health == 88 and swings == 1, "Q must punch without equipping a tool")
send("attack")
assert(target.Character.humanoid.Health == 88 and swings == 1, "Attack cooldown must be enforced")

now = 1
attacker.Character.tool = { Name = "Spear", GetAttribute = function() return true end }
send("attack")
assert(target.Character.humanoid.Health == 70, "Q must swing the equipped weapon with its damage")

now = 3
target.Character.root.Position = vec(20, 0, 0)
send("attack")
assert(target.Character.humanoid.Health == 70, "Attacks must not hit out-of-range players")
now = 4
target.Character.root.Position = vec(-5, 0, 0)
send("attack")
assert(target.Character.humanoid.Health == 70, "Attacks must not hit behind the attacker")
now = 5
target.Character.root.Position = vec(5, 0, 0)
blocked = true
send("attack")
assert(target.Character.humanoid.Health == 70, "Attacks must not hit through a wall")
blocked = false
phase = "waiting"
now = 6
send("attack")
assert(target.Character.humanoid.Health == 70, "Attacks must be blocked outside a match")
phase = "fight"
attacker.Character.tool.Name = "Unowned"
send("attack")
assert(target.Character.humanoid.Health == 70, "Unowned weapons must not deal damage")

attacker.Character.tool = nil
participants[target] = nil
dummy = character(vec(5, 0, 0))
now = 7
send("attack")
assert(dummy.humanoid.Health == 88, "The practice dummy must take damage")
dummy = nil
participants[target] = { alive = true, weapons = {} }

now = 8
target.Character.humanoid.Health = 12
send("attack")
assert(target.Character.humanoid.Health == 0 and eliminated, "Lethal damage must cause death")
print("Server attack, cooldown, weapons, dummy, hit validation, and lethal damage passed")
