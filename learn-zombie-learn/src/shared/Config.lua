-- Game data shared by the server and client. Plain Luau so it can be tested outside Roblox.
local Config = {}

-- cone is how directly the player must face a target (1 = dead ahead).
Config.fists = { name = "Fists", damage = 10, range = 7, cooldown = 0.5, cone = 0.2, knockback = 15, style = "punch" }

Config.weapons = {
	{ name = "Baseball Bat", damage = 22, range = 9, cooldown = 0.65, cone = 0.2, knockback = 45, style = "swing" },
	{ name = "Sword", damage = 30, range = 9.5, cooldown = 0.6, cone = 0.2, knockback = 20, style = "swing" },
	{ name = "Battle Axe", damage = 48, range = 9, cooldown = 0.95, cone = 0.2, knockback = 30, style = "swing", cleave = true },
	{ name = "Spear", damage = 28, range = 14, cooldown = 0.7, cone = 0.55, knockback = 25, style = "thrust" },
	{ name = "War Hammer", damage = 60, range = 9, cooldown = 1.3, cone = 0, knockback = 70, style = "swing", cleave = true },
	{ name = "Katana", damage = 26, range = 10, cooldown = 0.35, cone = 0.2, knockback = 12, style = "swing" },
	{ name = "Scythe", damage = 36, range = 12, cooldown = 0.85, cone = -0.2, knockback = 20, style = "swing", cleave = true },
	{ name = "Laser Saber", damage = 55, range = 11, cooldown = 0.5, cone = 0.1, knockback = 20, style = "swing", cleave = true },
	{ name = "Blaster", damage = 24, range = 70, cooldown = 0.45, cone = 0.93, knockback = 10, style = "shoot" },
}

Config.powers = {
	{ id = "doubleJump", name = "Double Jump", info = "Jump again in mid-air" },
	{ id = "speed", name = "Super Speed", info = "Run much faster" },
	{ id = "superJump", name = "Super Jump", info = "Leap twice as high" },
	{ id = "shield", name = "Shield", info = "Take half damage" },
	{ id = "regen", name = "Regeneration", info = "Heal over time" },
	{ id = "strength", name = "Super Strength", info = "Deal 50% more damage" },
	{ id = "frost", name = "Frost Touch", info = "Hits slow zombies" },
	{ id = "shockwave", name = "Shockwave", info = "Press E to blast nearby zombies" },
	{ id = "vitality", name = "Vitality", info = "+75 maximum health" },
	{ id = "dash", name = "Dash", info = "Press R to burst forward" },
	{ id = "invisibility", name = "Invisibility", info = "Press F to vanish from zombies for 5 seconds" },
	{ id = "teleport", name = "Teleport", info = "Press T to jump up to two streets ahead, through walls" },
}

-- correct is the number of right answers needed to unlock the trophy or button.
-- toughness, haste and power multiply every zombie's health, speed and damage.
Config.levels = {
	{ name = "Maple Street", size = 7, walkers = 6, runners = 0, brutes = 0, goal = "Trophy", correct = 3, toughness = 1, haste = 1, power = 1 },
	{ name = "Market Row", size = 8, walkers = 8, runners = 3, brutes = 0, goal = "Button", correct = 4, toughness = 1.25, haste = 1.04, power = 1.2 },
	{ name = "Graveyard Lane", size = 9, walkers = 10, runners = 4, brutes = 2, goal = "Trophy", correct = 5, toughness = 1.5, haste = 1.08, power = 1.4 },
	{ name = "Harbour District", size = 10, walkers = 13, runners = 6, brutes = 3, goal = "Button", correct = 6, toughness = 1.8, haste = 1.11, power = 1.65 },
	{ name = "Downtown", size = 11, walkers = 16, runners = 8, brutes = 5, goal = "Trophy", correct = 7, toughness = 2.2, haste = 1.14, power = 1.9 },
}

Config.zombies = {
	walker = { health = 60, speed = 8, damage = 8, scale = 1, color = { 106, 158, 92 } },
	runner = { health = 40, speed = 14, damage = 6, scale = 0.9, color = { 184, 190, 76 } },
	brute = { health = 180, speed = 6.5, damage = 18, scale = 1.4, color = { 78, 104, 116 } },
}

Config.ANSWER_SECONDS = 16
Config.cooldowns = { shockwave = 8, dash = 3, invisibility = 15, teleport = 10 }
Config.INVISIBLE_SECONDS = 5
Config.TELEPORT_DISTANCE = 45
Config.MEDKIT_HEAL = 60
-- In blocks walked along the streets: a zombie this close locks on, and keeps
-- following until the player is further away than CHASE_GIVE_UP.
Config.CHASE_NOTICE = 3
Config.CHASE_GIVE_UP = 5
-- Time between replacements while zombies are below the level's numbers.
Config.RESPAWN_SECONDS = 2
Config.MAX_WEAPONS = 2
Config.MAX_POWERS = 1

-- How long a correct answer scares the zombies; shorter on later levels.
function Config.frightenSeconds(levelNumber)
	return math.max(3, 8 - levelNumber)
end

-- Adds item, dropping the oldest entries beyond limit. Returns the last one dropped.
function Config.addLimited(list, item, limit)
	table.insert(list, item)
	local dropped = nil
	while #list > limit do
		dropped = table.remove(list, 1)
	end
	return dropped
end

function Config.zombieStats(kind, levelNumber)
	local base = Config.zombies[kind]
	local settings = Config.levels[levelNumber]
	return {
		health = math.floor(base.health * settings.toughness + 0.5),
		speed = base.speed * settings.haste,
		damage = math.floor(base.damage * settings.power + 0.5),
		scale = base.scale,
		color = base.color,
	}
end

function Config.shuffle(list, random)
	for i = #list, 2, -1 do
		local j = random(i)
		list[i], list[j] = list[j], list[i]
	end
	return list
end

-- Copy of a question with its choices in a random order.
function Config.shuffleChoices(question, random)
	local choices = Config.shuffle(table.clone(question.choices), random)
	return {
		question = question.question,
		choices = choices,
		answer = table.find(choices, question.choices[question.answer]),
		explanation = question.explanation,
		reasons = question.reasons,
	}
end

-- Picks a new weapon or power. Falls back to the other kind, then to a full heal.
function Config.pickReward(kind, ownedWeapons, ownedPowers, random)
	local function unowned(list, owned, key)
		local available = {}
		for _, item in ipairs(list) do
			if not table.find(owned, item[key]) then
				table.insert(available, item)
			end
		end
		return available
	end
	local weapons = unowned(Config.weapons, ownedWeapons, "name")
	local powers = unowned(Config.powers, ownedPowers, "id")
	if kind == "weapon" and #weapons == 0 then
		kind = "power"
	elseif kind == "power" and #powers == 0 then
		kind = "weapon"
	end
	local pool = kind == "weapon" and weapons or powers
	if #pool == 0 then
		return "heal", nil
	end
	return kind, pool[random(#pool)]
end

return Config
