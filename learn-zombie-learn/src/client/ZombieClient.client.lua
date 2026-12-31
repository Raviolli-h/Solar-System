local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("ZombieShared"):WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("ZombieRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local playerAction = remotes:WaitForChild("PlayerAction")

local gui = Instance.new("ScreenGui")
gui.Name = "ZombieUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
-- Zooming far out would show the whole maze and give the goal away.
player.CameraMaxZoomDistance = 18
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)

local white = Color3.fromRGB(239, 247, 255)
local muted = Color3.fromRGB(163, 183, 205)
local green = Color3.fromRGB(140, 235, 110)
local darkGreen = Color3.fromRGB(46, 120, 70)
local gold = Color3.fromRGB(255, 213, 106)
local red = Color3.fromRGB(255, 100, 110)
local panelColor = Color3.fromRGB(16, 24, 30)
local buttonColor = Color3.fromRGB(34, 52, 62)

local function make(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function panel(className, properties, parent)
	properties.BackgroundColor3 = properties.BackgroundColor3 or panelColor
	properties.BorderSizePixel = 0
	local object = make(className, properties, parent)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, object)
	return object
end

local function label(parent, size, position, color, textSize)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Size = size,
		Position = position,
		Text = "",
		TextColor3 = color,
		TextSize = textSize,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}, parent)
end

local musicTracks = {
	lobby = "rbxassetid://9043989807",
	level = "rbxassetid://1837780120",
}
local soundDefinitions = {
	punch = { "rbxassetid://9120696702", 0.22 },
	swing = { "rbxassetid://7118966662", 0.22 },
	shoot = { "rbxassetid://9119772752", 0.18 },
	hit = { "rbxassetid://9119060951", 0.23 },
	hurt = { "rbxassetid://9119060951", 0.16, 0.8 },
	question = { "rbxassetid://9118777856", 0.15 },
	correct = { "rbxassetid://9125644065", 0.2 },
	wrong = { "rbxassetid://9118777856", 0.18, 0.65 },
	ability = { "rbxassetid://9119900977", 0.18 },
	heal = { "rbxassetid://9125644065", 0.15 },
	clear = { "rbxassetid://89481514209130", 0.2 },
	defeat = { "rbxassetid://9114130729", 0.12 },
}
local music = make("Sound", { Name = "FocusMusic", Looped = true, Volume = 0 }, SoundService)
local sounds = {}
for name, definition in pairs(soundDefinitions) do
	sounds[name] = make("Sound", {
		Name = "ZombieSFX_" .. name,
		SoundId = definition[1],
		Volume = definition[2],
		PlaybackSpeed = definition[3] or 1,
	}, SoundService)
end
local musicEnabled, effectsEnabled, readingQuestion = true, true, false
local currentTrack, musicTween = nil, nil
local function updateMusicVolume()
	if musicTween then
		musicTween:Cancel()
	end
	local volume = musicEnabled and (readingQuestion and 0.035 or 0.12) or 0
	musicTween = TweenService:Create(music, TweenInfo.new(0.5), { Volume = volume })
	musicTween:Play()
end
local function playMusic(track)
	if currentTrack == track then
		return
	end
	currentTrack = track
	music:Stop()
	music.Volume = 0
	music.SoundId = musicTracks[track]
	music:Play()
	updateMusicVolume()
end
local function playEffect(name)
	local sound = sounds[name]
	if effectsEnabled and sound then
		sound:Stop()
		sound:Play()
	end
end

local audioControls = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 164), Size = UDim2.fromOffset(184, 26), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, audioControls)
local musicButton = panel("TextButton", { LayoutOrder = 1, Size = UDim2.fromOffset(90, 26), BackgroundTransparency = 0.25, Text = "MUSIC: ON", TextColor3 = white, TextSize = 11, Font = Enum.Font.GothamBold }, audioControls)
local effectsButton = panel("TextButton", { LayoutOrder = 2, Size = UDim2.fromOffset(90, 26), BackgroundTransparency = 0.25, Text = "SFX: ON", TextColor3 = white, TextSize = 11, Font = Enum.Font.GothamBold }, audioControls)
musicButton.Activated:Connect(function()
	musicEnabled = not musicEnabled
	musicButton.Text = musicEnabled and "MUSIC: ON" or "MUSIC: OFF"
	updateMusicVolume()
end)
effectsButton.Activated:Connect(function()
	effectsEnabled = not effectsEnabled
	effectsButton.Text = effectsEnabled and "SFX: ON" or "SFX: OFF"
	if not effectsEnabled then
		for _, sound in pairs(sounds) do
			sound:Stop()
		end
	end
end)
playMusic("lobby")

-- A small see-through readout in the top-right corner keeps the view of the town clear.
local hud = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 6), Size = UDim2.fromOffset(230, 128), BackgroundTransparency = 1 }, gui)
local function hudLabel(y, height, color, textSize)
	local object = label(hud, UDim2.new(1, 0, 0, height), UDim2.fromOffset(0, y), color, textSize)
	object.TextXAlignment = Enum.TextXAlignment.Right
	object.TextStrokeTransparency = 0.3
	return object
end
local title = hudLabel(0, 14, green, 11)
title.Text = "BRAIN QUEST: ZOMBIE ESCAPE"
local message = hudLabel(16, 34, white, 14)
message.Text = "Loading the town..."
local objective = hudLabel(52, 40, muted, 11)
local zombieCount = hudLabel(94, 14, red, 11)

local healthTrack = panel("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 112), Size = UDim2.fromOffset(160, 14) }, hud)
local healthFill = panel("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = green }, healthTrack)
local healthText = label(healthTrack, UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), white, 10)
healthText.TextXAlignment = Enum.TextXAlignment.Center
healthText.TextStrokeTransparency = 0.4
healthText.ZIndex = 2

local inventoryText = label(gui, UDim2.new(1, -24, 0, 34), UDim2.new(0, 12, 1, -142), gold, 13)
inventoryText.TextXAlignment = Enum.TextXAlignment.Center
inventoryText.TextYAlignment = Enum.TextYAlignment.Bottom
inventoryText.TextStrokeTransparency = 0.2
inventoryText.Text = "INVENTORY: answer correctly to get weapons and powers"

local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = red, BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)

local hotbar = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(1, -16, 0, 54), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, hotbar)

local function hotButton(order, color)
	local button = panel("TextButton", { LayoutOrder = order, Size = UDim2.new(1 / 12, -4, 1, 0), BackgroundColor3 = color or buttonColor, TextColor3 = white, TextSize = 11, TextWrapped = true, Font = Enum.Font.GothamBold }, hotbar)
	make("UISizeConstraint", { MaxSize = Vector2.new(84, 54) }, button)
	return button
end

local slotButtons = {}
for slot = 0, Config.MAX_WEAPONS do
	slotButtons[slot] = hotButton(slot)
	slotButtons[slot].Visible = slot == 0
end
slotButtons[0].Text = "0\nFISTS"
local attackButton = hotButton(20, Color3.fromRGB(150, 60, 60))
attackButton.Text = "Q\nATTACK"

local abilityBar = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -66), Size = UDim2.new(1, -16, 0, 40), BackgroundTransparency = 1 }, gui)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, abilityBar)

local abilities = {
	{ id = "shockwave", key = Enum.KeyCode.E, name = "SHOCK" },
	{ id = "dash", key = Enum.KeyCode.R, name = "DASH" },
	{ id = "invisibility", key = Enum.KeyCode.F, name = "INVISIBLE" },
	{ id = "teleport", key = Enum.KeyCode.T, name = "TELEPORT" },
	{ id = "medkit", key = Enum.KeyCode.H, name = "MEDKIT" },
}
for order, ability in ipairs(abilities) do
	local button = panel("TextButton", { LayoutOrder = order, Visible = false, Size = UDim2.new(1 / 5, -4, 1, 0), BackgroundColor3 = Color3.fromRGB(60, 100, 170), TextColor3 = white, TextSize = 11, Font = Enum.Font.GothamBold }, abilityBar)
	make("UISizeConstraint", { MaxSize = Vector2.new(96, 40) }, button)
	ability.button = button
	ability.label = ability.key.Name .. "\n" .. ability.name
	ability.readyAt = 0
end

local card = panel("Frame", { Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -24, 1, -20), ZIndex = 5 }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(560, 400) }, card)
make("UIStroke", { Color = green, Thickness = 2 }, card)
local kicker = label(card, UDim2.new(1, -142, 0, 20), UDim2.fromOffset(12, 8), green, 13)
local countdown = label(card, UDim2.fromOffset(120, 20), UDim2.new(1, -132, 0, 8), gold, 13)
countdown.TextXAlignment = Enum.TextXAlignment.Right
local questionText = label(card, UDim2.new(1, -24, 0.2, 0), UDim2.new(0, 12, 0.09, 0), white, 18)
questionText.TextScaled = true
make("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 11 }, questionText)
local detailScroll = make("ScrollingFrame", {
	Position = UDim2.new(0, 12, 0.31, 0), Size = UDim2.new(1, -24, 0.53, 0),
	BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.fromOffset(0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 5, ZIndex = 6,
}, card)
local detail = label(detailScroll, UDim2.new(1, -8, 0, 0), UDim2.fromOffset(0, 0), white, 14)
detail.AutomaticSize = Enum.AutomaticSize.Y
detail.ZIndex = 7
detail.TextYAlignment = Enum.TextYAlignment.Top
local continueButton = panel("TextButton", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 12, 1, -8), Size = UDim2.new(1, -24, 0, 38), BackgroundColor3 = darkGreen, Text = "TAP OR PRESS A KEY TO CONTINUE", TextColor3 = white, TextSize = 14, Font = Enum.Font.GothamBold }, card)
local choiceButtons = {}
for index = 1, 3 do
	choiceButtons[index] = panel("TextButton", { Position = UDim2.new(0, 12, 0.3 + (index - 1) * 0.18, 0), Size = UDim2.new(1, -24, 0.16, 0), BackgroundColor3 = buttonColor, TextColor3 = white, TextScaled = true, TextWrapped = true, Font = Enum.Font.GothamMedium }, card)
	make("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 10 }, choiceButtons[index])
end
-- Card children must draw above the card itself.
for _, child in ipairs(card:GetChildren()) do
	if child:IsA("GuiObject") then
		child.ZIndex = 6
	end
end

local currentQuestion = nil
local answered = false
local countdownEnd = 0

local function setChoices(visible)
	for _, button in ipairs(choiceButtons) do
		button.Visible = visible
	end
end

local function choose(index)
	if currentQuestion and not answered then
		answered = true
		choiceButtons[index].BackgroundColor3 = darkGreen
		playerAction:FireServer("answer", currentQuestion, index)
	end
end

for index, button in ipairs(choiceButtons) do
	button.Activated:Connect(function()
		choose(index)
	end)
end

-- Set while an answer is on screen. Any key, click or tap dismisses it.
local reviewingSince = nil
local dismissInputs = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
	[Enum.UserInputType.Gamepad1] = true,
}
local function dismissReview()
	if reviewingSince and os.clock() - reviewingSince > 0.5 then
		reviewingSince = nil
		card.Visible = false
		playerAction:FireServer("continue", currentQuestion)
	end
end
continueButton.Activated:Connect(dismissReview)

local activeSwings = {}
local function findShoulder(character, side)
	-- R15 keeps shoulder joints in the arms; newer avatars use AnimationConstraint.
	local joint = character:FindFirstChild(side .. "Shoulder", true) or character:FindFirstChild(side .. " Shoulder", true)
	if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
		return joint
	end
	return nil
end

local function playSwing(character, style, weaponName)
	local shoulder = findShoulder(character, "Right")
	if not shoulder then
		return
	end
	if activeSwings[shoulder] then
		activeSwings[shoulder]:Disconnect()
	end
	local heavy = weaponName == "Battle Axe" or weaponName == "War Hammer"
	local duration = style == "drink" and 2.4 or heavy and 0.6 or style == "swing" and 0.42 or 0.3
	local waist = character:FindFirstChild("Waist", true)
	if waist and not (waist:IsA("Motor6D") or waist:IsA("AnimationConstraint")) then
		waist = nil
	end
	local started = os.clock()
	local connection
	connection = RunService.PreSimulation:Connect(function()
		local progress = (os.clock() - started) / duration
		if progress >= 1 or not shoulder.Parent then
			connection:Disconnect()
			activeSwings[shoulder] = nil
			if shoulder.Parent then
				shoulder.Transform = CFrame.identity
			end
			if waist and waist.Parent then
				waist.Transform = CFrame.identity
			end
			return
		end
		local wave = math.sin(progress * math.pi)
		local angle, side = 0, 0
		if style == "swing" then
			local windup = heavy and 165 or 135
			if progress < 0.3 then
				angle = windup * math.sin(progress / 0.3 * math.pi / 2)
				side = -25 * progress / 0.3
			elseif progress < 0.65 then
				local swing = (progress - 0.3) / 0.35
				angle = windup + (-35 - windup) * swing
				side = -25 + 65 * swing
			else
				local recover = 1 - (progress - 0.65) / 0.35
				angle = -35 * recover
				side = 40 * recover
			end
		elseif style == "thrust" then
			angle = 115 * wave
		elseif style == "shoot" then
			angle = 95 * wave
		elseif style == "drink" then
			angle = 110 * math.sin(math.min(progress / 0.2, 1, (1 - progress) / 0.2) * math.pi / 2)
		else
			angle = 120 * wave
		end
		shoulder.Transform = CFrame.Angles(math.rad(angle), math.rad(side), math.rad(side * 0.4))
		if waist and waist.Parent and style ~= "drink" then
			waist.Transform = CFrame.Angles(0, math.rad((heavy and -22 or -12) * wave), 0)
		end
	end)
	activeSwings[shoulder] = connection
end

local function weaponTrail(tool, duration)
	local handle = tool and tool:FindFirstChild("Handle")
	if not handle or not handle:IsA("BasePart") then
		return
	end
	local near = make("Attachment", { Position = Vector3.new(0, 0.3, 0) }, handle)
	local tip = make("Attachment", { Position = Vector3.new(0, 3, 0) }, handle)
	local trail = make("Trail", {
		Attachment0 = near, Attachment1 = tip, Lifetime = 0.12,
		Color = ColorSequence.new(Color3.fromRGB(255, 225, 160)),
		Transparency = NumberSequence.new(0.35, 1), FaceCamera = true,
	}, handle)
	task.delay(duration, function()
		if trail.Parent then
			trail.Enabled = false
		end
	end)
	Debris:AddItem(trail, duration + 0.2)
	Debris:AddItem(near, duration + 0.2)
	Debris:AddItem(tip, duration + 0.2)
end

local nextSwing = 0
local function attack()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if card.Visible or not humanoid or humanoid.Health <= 0 or os.clock() < nextSwing then
		return
	end
	local tool = character:FindFirstChildOfClass("Tool")
	nextSwing = os.clock() + (tool and tool:GetAttribute("Cooldown") or Config.fists.cooldown) + 0.05
	local style = tool and tool:GetAttribute("Style") or "punch"
	playSwing(character, style, tool and tool.Name)
	if tool and style ~= "shoot" then
		weaponTrail(tool, (tool.Name == "Battle Axe" or tool.Name == "War Hammer") and 0.6 or 0.42)
	end
	playEffect(style == "shoot" and "shoot" or style == "punch" and "punch" or "swing")
	playerAction:FireServer("attack")
end

-- The client owns its character's movement, so dashing happens here. Walls still stop it.
local function dash(ability)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not humanoid or humanoid.Health <= 0 or root.Anchored then
		return
	end
	ability.readyAt = os.clock() + Config.cooldowns.dash
	playEffect("ability")
	local direction = humanoid.MoveDirection.Magnitude > 0.1 and humanoid.MoveDirection or root.CFrame.LookVector
	direction = Vector3.new(direction.X, 0, direction.Z).Unit
	local ends = os.clock() + 0.2
	local connection
	connection = RunService.PreSimulation:Connect(function()
		if os.clock() >= ends or not root.Parent or root.Anchored then
			connection:Disconnect()
			return
		end
		root.AssemblyLinearVelocity = direction * 100 + Vector3.new(0, root.AssemblyLinearVelocity.Y, 0)
	end)
end

local function useAbility(ability)
	if not ability.button.Visible or card.Visible or os.clock() < ability.readyAt then
		return
	end
	if ability.id == "dash" then
		dash(ability)
	else
		playerAction:FireServer(ability.id)
	end
end

local function findTool(slot)
	local containers = { player.Character, player:FindFirstChildOfClass("Backpack") }
	for _, container in pairs(containers) do
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") and child:GetAttribute("Slot") == slot then
				return child
			end
		end
	end
	return nil
end

local function equip(slot)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if card.Visible or not humanoid or humanoid.Health <= 0 then
		return
	end
	if slot == 0 then
		humanoid:UnequipTools()
		return
	end
	local tool = findTool(slot)
	if tool and tool.Parent ~= character then
		humanoid:EquipTool(tool)
	end
end

for slot = 0, Config.MAX_WEAPONS do
	slotButtons[slot].Activated:Connect(function()
		equip(slot)
	end)
end
attackButton.Activated:Connect(attack)

local heldWeapons = {}
local mobile = nil
if UserInputService.TouchEnabled then
	hotbar.Visible = false
	abilityBar.Visible = false
	local function touchButton(name, right, bottom, size, color, text)
		local button = make("TextButton", {
			Name = name, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -right, 1, -bottom),
			Size = UDim2.fromOffset(size, size), BackgroundColor3 = color, BackgroundTransparency = 0.18,
			BorderSizePixel = 0, TextColor3 = white, Text = text, TextScaled = true,
			TextWrapped = true, Font = Enum.Font.GothamBold,
		}, gui)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, button)
		make("UIStroke", { Color = white, Transparency = 0.45, Thickness = 1.5 }, button)
		make("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, button)
		make("UITextSizeConstraint", { MaxTextSize = 12, MinTextSize = 8 }, button)
		return button
	end
	local hit = touchButton("TouchAttack", 14, 108, 68, Color3.fromRGB(150, 60, 60), "ATTACK")
	hit.Activated:Connect(attack)
	local power = touchButton("TouchPower", 88, 110, 60, buttonColor, "ABILITY\nNONE")
	local swap = touchButton("TouchSwitch", 154, 112, 56, buttonColor, "SWITCH\nFISTS")
	local medkit = touchButton("TouchMedkit", 214, 116, 48, buttonColor, "MEDKIT\n0")
	mobile = { switch = swap, power = power, medkit = medkit, ability = nil, powerLabel = "ABILITY\nNONE" }
	swap.Activated:Connect(function()
		if card.Visible then
			return
		end
		local character = player.Character
		local tool = character and character:FindFirstChildOfClass("Tool")
		local current = tool and table.find(heldWeapons, tool.Name) or 0
		for offset = 1, Config.MAX_WEAPONS + 1 do
			local slot = (current + offset) % (Config.MAX_WEAPONS + 1)
			if slot == 0 or heldWeapons[slot] then
				equip(slot)
				break
			end
		end
	end)
	power.Activated:Connect(function()
		if mobile.ability then
			useAbility(mobile.ability)
		end
	end)
	medkit.Activated:Connect(function()
		for _, ability in ipairs(abilities) do
			if ability.id == "medkit" then
				useAbility(ability)
				break
			end
		end
	end)
end

-- Leaving a level loses its progress, so it takes two presses.
local officeLabel = "L  •  BACK TO OFFICE"
local officeButton = panel("TextButton", { Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 132), Size = UDim2.fromOffset(170, 20), BackgroundTransparency = 0.35, Text = officeLabel, TextColor3 = white, TextSize = 10, Font = Enum.Font.GothamBold }, hud)
if UserInputService.TouchEnabled then
	inventoryText.Visible = false
	officeButton.Size = UDim2.fromOffset(170, 30)
	audioControls.AnchorPoint = Vector2.new(0, 1)
	audioControls.Position = UDim2.new(0, 12, 1, -150)
end
local confirmUntil = 0
local function leaveLevel()
	if not officeButton.Visible or card.Visible then
		return
	end
	if os.clock() < confirmUntil then
		confirmUntil = 0
		officeButton.Text = officeLabel
		playerAction:FireServer("lobby")
		return
	end
	local deadline = os.clock() + 3
	confirmUntil = deadline
	officeButton.Text = "PRESS AGAIN TO LEAVE"
	task.delay(3, function()
		if confirmUntil == deadline then
			officeButton.Text = officeLabel
		end
	end)
end
officeButton.Activated:Connect(leaveLevel)

for _, ability in ipairs(abilities) do
	ability.button.Activated:Connect(function()
		useAbility(ability)
	end)
end

local numberKeys = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three }
local keypadKeys = { Enum.KeyCode.KeypadOne, Enum.KeyCode.KeypadTwo, Enum.KeyCode.KeypadThree }
UserInputService.InputBegan:Connect(function(input, processed)
	if reviewingSince then
		-- The short delay stops a click made while answering from skipping the explanation.
		local pointer = input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
		local position, size = detailScroll.AbsolutePosition, detailScroll.AbsoluteSize
		local inDetails = pointer and input.Position.X >= position.X and input.Position.X <= position.X + size.X
			and input.Position.Y >= position.Y and input.Position.Y <= position.Y + size.Y
		if dismissInputs[input.UserInputType] and not inDetails then
			dismissReview()
		end
		return
	end
	if UserInputService:GetFocusedTextBox() then
		return
	end
	-- While a question is up, the number keys pick an answer instead of a weapon.
	if currentQuestion then
		local index = table.find(numberKeys, input.KeyCode) or table.find(keypadKeys, input.KeyCode)
		if index then
			choose(index)
		end
		return
	end
	if processed then
		return
	end
	-- Clicking the world attacks, with or without a weapon.
	if input.KeyCode == Enum.KeyCode.Q or input.UserInputType == Enum.UserInputType.MouseButton1 then
		attack()
	elseif input.KeyCode == Enum.KeyCode.Zero then
		equip(0)
	elseif input.KeyCode == Enum.KeyCode.L then
		leaveLevel()
	else
		local slot = table.find(numberKeys, input.KeyCode)
		if slot then
			equip(slot)
		end
		for _, ability in ipairs(abilities) do
			if input.KeyCode == ability.key then
				useAbility(ability)
			end
		end
	end
end)

local doubleJumpOwned = false
local jumpedInAir = false
local airborneSince = math.huge
UserInputService.JumpRequest:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not doubleJumpOwned or not humanoid or jumpedInAir then
		return
	end
	local state = humanoid:GetState()
	if (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
		and os.clock() - airborneSince > 0.2
	then
		jumpedInAir = true
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

local function watchCharacter(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end
	jumpedInAir = false
	humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Landed or state == Enum.HumanoidStateType.Running then
			jumpedInAir = false
		elseif state == Enum.HumanoidStateType.Jumping and not jumpedInAir then
			airborneSince = os.clock()
		end
	end)
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	task.spawn(watchCharacter, player.Character)
end

RunService.RenderStepped:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		healthFill.Size = UDim2.fromScale(math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1), 1)
		healthFill.BackgroundColor3 = humanoid.Health <= humanoid.MaxHealth * 0.3 and red or darkGreen
		healthText.Text = string.format("HEALTH %d / %d", math.ceil(humanoid.Health), math.ceil(humanoid.MaxHealth))
	end
	local tool = character and character:FindFirstChildOfClass("Tool")
	for slot = 0, Config.MAX_WEAPONS do
		local held
		if slot == 0 then
			held = tool == nil
		else
			held = tool ~= nil and tool.Name == heldWeapons[slot]
		end
		slotButtons[slot].BackgroundColor3 = held and darkGreen or buttonColor
	end
	for _, ability in ipairs(abilities) do
		local wait = math.ceil(ability.readyAt - os.clock())
		ability.button.Text = wait > 0 and (ability.name .. "\n" .. wait .. "s") or ability.label
	end
	if mobile then
		local ability = mobile.ability
		local wait = ability and math.ceil(ability.readyAt - os.clock()) or 0
		mobile.power.Text = wait > 0 and ("ABILITY\n" .. ability.name .. " " .. wait .. "s") or mobile.powerLabel
		mobile.switch.Text = "SWITCH\n" .. string.upper(tool and table.find(heldWeapons, tool.Name) and tool.Name or "FISTS")
	end
	if card.Visible and countdown.Visible then
		countdown.Text = string.format("TIME LEFT: %02d", math.max(0, math.ceil(countdownEnd - os.clock())))
	end
end)

-- Zombies hold their arms out in front of them.
RunService.PreSimulation:Connect(function()
	local topic = player:GetAttribute("BrainQuestTopic")
	local town = topic and workspace:FindFirstChild("ZombieTown_" .. topic)
	if not town then
		return
	end
	for _, model in ipairs(town:GetChildren()) do
		if model:GetAttribute("Zombie") then
			local humanoid = model:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				for _, side in ipairs({ "Left", "Right" }) do
					local shoulder = findShoulder(model, side)
					if shoulder then
						shoulder.Transform = CFrame.Angles(math.rad(88), 0, 0)
					end
				end
			end
		end
	end
end)

gameEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "status" then
		if data.level then
			playMusic("level")
		end
		title.Text = data.level and string.format("LEVEL %d: %s", data.level, string.upper(data.name)) or data.name
		message.Text = data.message
		objective.Text = data.objective
		zombieCount.Text = data.zombies and ("ZOMBIES: " .. data.zombies) or ""
		officeButton.Visible = data.level ~= nil
	elseif kind == "lobby" then
		readingQuestion = false
		playMusic("lobby")
		updateMusicVolume()
		-- Look from behind the player towards the doors.
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root then
			workspace.CurrentCamera.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 7, -16), root.Position + Vector3.new(0, 2, 10))
		end
		title.Text = "THE OFFICE"
		message.Text = "Pick a topic"
		objective.Text = "Walk up to a topic door to begin"
		zombieCount.Text = ""
		officeButton.Visible = false
	elseif kind == "inventory" then
		heldWeapons = data.weapons
		for slot = 1, Config.MAX_WEAPONS do
			local name = data.weapons[slot]
			slotButtons[slot].Visible = name ~= nil
			slotButtons[slot].Text = name and (slot .. "\n" .. string.upper(name)) or ""
		end
		local names = {}
		for _, power in ipairs(Config.powers) do
			if table.find(data.powers, power.id) then
				table.insert(names, "★ " .. power.name)
			end
		end
		for _, ability in ipairs(abilities) do
			if ability.id == "medkit" then
				ability.button.Visible = data.medkits > 0
				ability.label = "H\nMEDKIT x" .. data.medkits
			else
				ability.button.Visible = table.find(data.powers, ability.id) ~= nil
			end
		end
		if mobile then
			mobile.ability = nil
			mobile.powerLabel = "ABILITY\nNONE"
			local powerId = data.powers[1]
			for _, definition in ipairs(Config.powers) do
				if definition.id == powerId then
					mobile.powerLabel = "ABILITY\n" .. (powerId == "doubleJump" and "JUMP TWICE" or ("AUTO: " .. string.upper(definition.name)))
					break
				end
			end
			for _, ability in ipairs(abilities) do
				if ability.id == powerId then
					mobile.ability = ability
					mobile.powerLabel = "ABILITY\nUSE " .. ability.name
					break
				end
			end
			mobile.power.BackgroundColor3 = mobile.ability and Color3.fromRGB(60, 100, 170) or buttonColor
			mobile.medkit.Text = "MEDKIT\n" .. data.medkits
			mobile.medkit.BackgroundColor3 = data.medkits > 0 and Color3.fromRGB(60, 100, 170) or buttonColor
		end
		if #names > 0 then
			inventoryText.Text = "MY POWER:  " .. table.concat(names, "   ")
		elseif #data.weapons > 0 then
			inventoryText.Text = "MY WEAPONS"
		else
			inventoryText.Text = "INVENTORY: answer correctly to get weapons and powers"
		end
		doubleJumpOwned = table.find(data.powers, "doubleJump") ~= nil
	elseif kind == "cooldown" or kind == "resetCooldowns" then
		if kind == "cooldown" then
			playEffect("ability")
		end
		for _, ability in ipairs(abilities) do
			if kind == "resetCooldowns" then
				ability.readyAt = 0
			elseif ability.id == data.id then
				ability.readyAt = os.clock() + data.seconds
			end
		end
	elseif kind == "question" then
		readingQuestion = true
		updateMusicVolume()
		playEffect("question")
		reviewingSince = nil
		currentQuestion = data.id
		answered = false
		countdownEnd = os.clock() + data.seconds
		local prize = data.reward == "power" and "SUPERPOWER" or string.upper(data.reward)
		kicker.Text = "ANSWER TO WIN A " .. prize
		countdown.Visible = true
		questionText.Text = data.question
		detail.Visible = false
		detailScroll.Visible = false
		continueButton.Visible = false
		for index, button in ipairs(choiceButtons) do
			button.Text = index .. ".  " .. data.choices[index]
			button.BackgroundColor3 = buttonColor
		end
		setChoices(true)
		card.Visible = true
	elseif kind == "answer" then
		playEffect(data.correct and "correct" or "wrong")
		setChoices(false)
		countdown.Visible = false
		detail.Visible = true
		detailScroll.Visible = true
		detailScroll.CanvasPosition = Vector2.zero
		detail.Text = "Correct answer: " .. data.correctAnswer .. "\nWhy it is right: " .. data.explanation
		if data.correct then
			kicker.Text = "CORRECT!"
			detail.Text = detail.Text .. "\n\n" .. data.message
		else
			kicker.Text = data.timedOut and "TIME'S UP" or "YOU GOT IT WRONG"
		end
		continueButton.Visible = true
		reviewingSince = os.clock()
	elseif kind == "questionEnd" then
		readingQuestion = false
		updateMusicVolume()
		reviewingSince = nil
		currentQuestion = nil
		card.Visible = false
	elseif kind == "hurt" then
		playEffect("hurt")
		flash.BackgroundTransparency = 0.65
		task.delay(0.15, function()
			flash.BackgroundTransparency = 1
		end)
	elseif kind == "sound" then
		playEffect(data)
	elseif kind == "coffee" then
		if player.Character then
			playSwing(player.Character, "drink")
		end
	end
end)
playerAction:FireServer("ready")
