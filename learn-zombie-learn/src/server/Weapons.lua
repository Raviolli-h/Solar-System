-- Builds a distinct model for every weapon. Parts are positioned relative to the handle,
-- which runs along Y (up when held); negative Z points away from the player.
local Weapons = {}

local rgb = Color3.fromRGB
local M = Enum.Material
local wood, dark, steel = rgb(150, 102, 62), rgb(42, 38, 40), rgb(206, 214, 224)
local brass = rgb(232, 188, 70)

local function box(size, offset, color, material, shape)
	return { size = size, offset = offset, color = color, material = material, shape = shape }
end

local function up(y, z)
	return CFrame.new(0, y, z or 0)
end

-- Cylinders point along X by default, so turn them upright or forward.
local upright = CFrame.Angles(0, 0, math.pi / 2)
local forward = CFrame.Angles(0, math.pi / 2, 0)

local function rod(length, width, offset, color, material)
	return box(Vector3.new(length, width, width), offset * upright, color, material, Enum.PartType.Cylinder)
end

-- The first entry is the handle; grip is the height on it where the hand holds.
local designs = {
	["Baseball Bat"] = { grip = -0.7, parts = {
		box(Vector3.new(0.4, 2, 0.4), up(0), dark, M.Fabric),
		rod(1.2, 0.6, up(1.6), wood, M.Wood),
		rod(1.8, 0.9, up(3), wood, M.Wood),
		box(Vector3.new(0.7, 0.3, 0.7), up(-1.1), wood, M.Wood),
	} },
	["Sword"] = { grip = 0, parts = {
		box(Vector3.new(0.35, 1.3, 0.35), up(0), dark, M.Fabric),
		box(Vector3.new(0.35, 0.3, 2), up(0.8), brass, M.Metal),
		box(Vector3.new(0.18, 3.6, 0.75), up(2.7), steel, M.Metal),
		box(Vector3.new(0.18, 0.55, 0.55), up(4.5) * CFrame.Angles(math.pi / 4, 0, 0), steel, M.Metal),
		box(Vector3.new(0.55, 0.55, 0.55), up(-0.85), brass, M.Metal, Enum.PartType.Ball),
	} },
	["Battle Axe"] = { grip = -1.4, parts = {
		box(Vector3.new(0.45, 4.6, 0.45), up(0), wood, M.Wood),
		box(Vector3.new(0.35, 1.3, 1.1), up(1.7, -0.7), rgb(120, 126, 136), M.DiamondPlate),
		box(Vector3.new(0.3, 2.3, 0.6), up(1.7, -1.5), steel, M.Metal),
		box(Vector3.new(0.3, 0.8, 0.8), up(1.7, 0.55), rgb(120, 126, 136), M.Metal),
	} },
	["Spear"] = { grip = -1, parts = {
		box(Vector3.new(0.3, 6.5, 0.3), up(0), wood, M.Wood),
		box(Vector3.new(0.55, 0.3, 0.55), up(3.1), rgb(190, 50, 50), M.Fabric),
		box(Vector3.new(0.15, 0.9, 0.9), up(3.8) * CFrame.Angles(math.pi / 4, 0, 0), steel, M.Metal),
		box(Vector3.new(0.15, 0.5, 0.5), up(4.5) * CFrame.Angles(math.pi / 4, 0, 0), steel, M.Metal),
	} },
	["War Hammer"] = { grip = -1.3, parts = {
		box(Vector3.new(0.5, 4.2, 0.5), up(0), dark, M.Wood),
		box(Vector3.new(1.7, 1.7, 3), up(2.6), rgb(100, 104, 112), M.Metal),
		box(Vector3.new(2, 2, 0.4), up(2.6, -1.6), brass, M.Metal),
		box(Vector3.new(2, 2, 0.4), up(2.6, 1.6), brass, M.Metal),
	} },
	["Katana"] = { grip = -0.2, parts = {
		box(Vector3.new(0.3, 1.8, 0.4), up(0), rgb(150, 30, 40), M.Fabric),
		rod(0.2, 1, up(1), dark, M.Metal),
		box(Vector3.new(0.1, 2.4, 0.38), up(2.3), rgb(240, 244, 250), M.Metal),
		box(Vector3.new(0.1, 2.1, 0.34), up(4.4, 0.13) * CFrame.Angles(math.rad(7), 0, 0), rgb(240, 244, 250), M.Metal),
	} },
	["Scythe"] = { grip = -1, parts = {
		box(Vector3.new(0.35, 6, 0.35), up(0), dark, M.Wood),
		box(Vector3.new(0.18, 0.75, 1.8), up(2.8, -0.9), steel, M.Metal),
		box(Vector3.new(0.18, 0.55, 1.5), up(2.45, -2.3) * CFrame.Angles(math.rad(-28), 0, 0), steel, M.Metal),
		box(Vector3.new(0.18, 0.3, 1), up(1.8, -3.3) * CFrame.Angles(math.rad(-48), 0, 0), steel, M.Metal),
	} },
	["Laser Saber"] = { grip = 0, parts = {
		box(Vector3.new(0.45, 1.4, 0.45), up(0), rgb(70, 74, 84), M.Metal),
		rod(0.25, 0.7, up(0.8), steel, M.Metal),
		rod(4.6, 0.4, up(3.2), rgb(70, 240, 255), M.Neon),
	} },
	["Blaster"] = { grip = 0, parts = {
		box(Vector3.new(0.5, 1.3, 0.6), up(0), dark, M.Metal),
		box(Vector3.new(0.8, 0.9, 2.4), up(0.85, -0.7), rgb(80, 90, 120), M.Metal),
		box(Vector3.new(1.4, 0.45, 0.45), up(0.95, -2.4) * forward, steel, M.Metal, Enum.PartType.Cylinder),
		box(Vector3.new(0.9, 0.25, 1.2), up(1.3, -0.6), rgb(120, 255, 120), M.Neon),
	} },
}

function Weapons.create(definition, slot)
	local tool = Instance.new("Tool")
	tool.Name = definition.name
	tool.CanBeDropped = false
	tool:SetAttribute("BrainQuestWeapon", true)
	tool:SetAttribute("Slot", slot)
	tool:SetAttribute("Cooldown", definition.cooldown)
	tool:SetAttribute("Style", definition.style)

	local design = designs[definition.name]
	tool.Grip = CFrame.new(0, design.grip, 0)
	local handle
	for index, piece in ipairs(design.parts) do
		local object = Instance.new("Part")
		object.Name = index == 1 and "Handle" or "Piece"
		if piece.shape then
			object.Shape = piece.shape
		end
		object.Size = piece.size
		object.Color = piece.color
		object.Material = piece.material
		object.CanCollide = false
		object.CanQuery = false
		object.Massless = true
		if index == 1 then
			handle = object
		else
			local weld = Instance.new("Weld")
			weld.Part0 = handle
			weld.Part1 = object
			weld.C0 = piece.offset
			weld.Parent = object
		end
		object.Parent = tool
	end
	return tool
end

return Weapons
