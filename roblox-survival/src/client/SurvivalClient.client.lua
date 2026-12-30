local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("SurvivalRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local playerAction = remotes:WaitForChild("PlayerAction")

local gui = Instance.new("ScreenGui")
gui.Name = "NetworkSurvivalUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)

local function make(className, properties, parent)
	local object = Instance.new(className)
	for key, value in pairs(properties) do
		object[key] = value
	end
	object.Parent = parent
	return object
end

local function round(object, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
end

local function label(parent, text, size, position, color, fontSize)
	return make("TextLabel", {
		BackgroundTransparency = 1,
		Size = size,
		Position = position,
		Text = text,
		TextColor3 = color,
		TextSize = fontSize,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextWrapped = true,
	}, parent)
end

local white = Color3.fromRGB(239, 247, 255)
local muted = Color3.fromRGB(163, 183, 205)
local cyan = Color3.fromRGB(90, 229, 239)
local gold = Color3.fromRGB(255, 213, 106)

local header = make("Frame", {
	Size = UDim2.new(1, -24, 0, 68),
	Position = UDim2.new(0.5, 0, 0, 12),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
}, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(760, 68) }, header)
round(header, 10)
make("UIStroke", { Color = Color3.fromRGB(57, 91, 124), Thickness = 1 }, header)

local title = label(header, "NETWORK SURVIVAL", UDim2.new(0.5, 0, 0, 18), UDim2.new(0, 16, 0, 8), cyan, 12)
local status = label(header, "CONNECTING...", UDim2.new(1, -105, 0, 25), UDim2.new(0, 16, 0, 29), white, 15)
local timer = label(header, "", UDim2.new(0, 80, 0, 30), UDim2.new(1, -94, 0, 20), gold, 22)
timer.TextXAlignment = Enum.TextXAlignment.Right

local healthPanel = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 86),
	Size = UDim2.new(1, -24, 0, 43),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BackgroundTransparency = 0.08,
	BorderSizePixel = 0,
}, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(320, 43) }, healthPanel)
round(healthPanel, 7)
label(healthPanel, "HEALTH", UDim2.new(0.5, 0, 0, 16), UDim2.fromOffset(10, 4), muted, 10)
local healthText = label(healthPanel, "-- / --", UDim2.new(0.5, -10, 0, 16), UDim2.new(0.5, 0, 0, 4), white, 10)
healthText.Name = "HealthText"
healthText.TextXAlignment = Enum.TextXAlignment.Right
local healthTrack = make("Frame", {
	Size = UDim2.new(1, -20, 0, 9),
	Position = UDim2.fromOffset(10, 25),
	BackgroundColor3 = Color3.fromRGB(44, 54, 72),
	BorderSizePixel = 0,
}, healthPanel)
round(healthTrack, 4)
local healthFill = make("Frame", {
	Name = "HealthFill",
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = cyan,
	BorderSizePixel = 0,
}, healthTrack)
round(healthFill, 4)

local footer = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.new(1, -24, 0, 58),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
}, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(760, 58) }, footer)
round(footer, 7)
make("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, footer)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, footer)
local slotButtons = {}
for slot = 0, 3 do
	local button = make("TextButton", {
		Name = "WeaponSlot" .. slot,
		LayoutOrder = slot,
		Size = UDim2.new(0.2, -4, 1, 0),
		BackgroundColor3 = Color3.fromRGB(28, 43, 66),
		BorderSizePixel = 0,
		Text = slot == 0 and "FISTS" or (slot .. "  EMPTY"),
		TextColor3 = muted,
		TextSize = 11,
		TextWrapped = true,
		Font = Enum.Font.GothamBold,
	}, footer)
	round(button, 6)
	slotButtons[slot] = button
end
local punchButton = make("TextButton", {
	Name = "PunchButton",
	LayoutOrder = 4,
	Size = UDim2.new(0.2, -4, 1, 0),
	BackgroundColor3 = Color3.fromRGB(28, 90, 106),
	BorderSizePixel = 0,
	Text = "Q\nATTACK",
	TextColor3 = white,
	TextSize = 12,
	Font = Enum.Font.GothamBold,
}, footer)
round(punchButton, 6)

local card = make("Frame", {
	Name = "QuestionCard",
	Visible = false,
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.48),
	Size = UDim2.new(1, -32, 0, 315),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BackgroundTransparency = 0.03,
	BorderSizePixel = 0,
}, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(560, 315) }, card)
round(card, 12)
make("UIStroke", { Color = Color3.fromRGB(84, 175, 193), Thickness = 2 }, card)
local kicker = label(card, "QUESTION 1 / 3", UDim2.new(1, -145, 0, 22), UDim2.fromOffset(18, 12), cyan, 12)
local questionTimer = label(card, "", UDim2.fromOffset(120, 22), UDim2.new(1, -138, 0, 12), gold, 12)
questionTimer.Name = "QuestionCountdown"
questionTimer.TextXAlignment = Enum.TextXAlignment.Right
local questionText = label(card, "", UDim2.new(1, -36, 0, 58), UDim2.fromOffset(18, 37), white, 19)
questionText.Name = "QuestionText"
local feedback = label(card, "", UDim2.new(1, -36, 0, 25), UDim2.fromOffset(18, 276), gold, 12)
local explanation = label(card, "", UDim2.new(1, -36, 0, 125), UDim2.fromOffset(18, 105), muted, 15)
explanation.Name = "AnswerExplanation"
explanation.TextYAlignment = Enum.TextYAlignment.Top
explanation.Visible = false
local continueButton = make("TextButton", {
	Name = "ContinueAfterExplanation",
	Visible = false,
	Size = UDim2.new(1, -36, 0, 45),
	Position = UDim2.fromOffset(18, 247),
	BackgroundColor3 = Color3.fromRGB(28, 90, 106),
	BorderSizePixel = 0,
	Text = "CONTINUE",
	TextColor3 = white,
	TextSize = 14,
	Font = Enum.Font.GothamBold,
}, card)
round(continueButton, 7)
local reviewHint = label(card, "FIGHT CONTINUES  •  CLOSES AFTER 10 SECONDS", UDim2.new(1, -36, 0, 16), UDim2.fromOffset(18, 296), muted, 10)
reviewHint.TextXAlignment = Enum.TextXAlignment.Center
reviewHint.Visible = false
local buttons = {}
for index = 1, 3 do
	local button = make("TextButton", {
		Size = UDim2.new(1, -36, 0, 49),
		Position = UDim2.fromOffset(18, 104 + (index - 1) * 55),
		BackgroundColor3 = Color3.fromRGB(28, 43, 66),
		BorderSizePixel = 0,
		TextColor3 = white,
		TextSize = 14,
		Font = Enum.Font.GothamMedium,
		TextWrapped = true,
		AutoButtonColor = true,
	}, card)
	round(button, 7)
	make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }, button)
	table.insert(buttons, button)
end

local toast = label(gui, "", UDim2.new(1, -40, 0, 42), UDim2.new(0.5, 0, 0.18, 0), white, 18)
toast.AnchorPoint = Vector2.new(0.5, 0)
toast.TextXAlignment = Enum.TextXAlignment.Center
toast.Visible = false
local toastSerial = 0
local function notify(text)
	toastSerial = toastSerial + 1
	local serial = toastSerial
	toast.Text = text
	toast.TextTransparency = 0
	toast.Visible = true
	task.delay(3, function()
		if toastSerial == serial then
			local tween = TweenService:Create(toast, TweenInfo.new(0.3), { TextTransparency = 1 })
			tween:Play()
			task.wait(0.3)
			if toastSerial == serial then
				toast.Visible = false
			end
		end
	end)
end

local currentQuestion = nil
local submitted = false
local showingExplanation = false
local reviewGeneration = 0

local function closeExplanation()
	if showingExplanation then
		showingExplanation = false
		reviewGeneration = reviewGeneration + 1
		card.Visible = false
	end
end

continueButton.Activated:Connect(closeExplanation)

for index, button in ipairs(buttons) do
	button.Activated:Connect(function()
		if currentQuestion and not submitted then
			submitted = true
			feedback.Text = "ANSWER SUBMITTED"
			for _, option in ipairs(buttons) do
				option.AutoButtonColor = false
			end
			playerAction:FireServer("answer", currentQuestion, index)
		end
	end)
end

local activeSwings = {}
local function playSwing(character)
	-- R15 keeps the shoulder joint in the arm, R6 in the torso; newer avatars use AnimationConstraint.
	local shoulder = character and (character:FindFirstChild("RightShoulder", true) or character:FindFirstChild("Right Shoulder", true))
	if not shoulder or not (shoulder:IsA("Motor6D") or shoulder:IsA("AnimationConstraint")) then
		return
	end
	local isR6 = shoulder.Name == "Right Shoulder"
	local tool = character:FindFirstChildOfClass("Tool")
	local swingingWeapon = tool ~= nil and tool.Name ~= "Fists"
	if activeSwings[shoulder] then
		activeSwings[shoulder]:Disconnect()
	end
	local duration = swingingWeapon and 0.4 or 0.3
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
			return
		end
		-- Weapons chop from overhead downwards; punches jab straight forward and back.
		local angle = math.rad(swingingWeapon and (175 - 145 * progress) or (100 * math.sin(progress * math.pi)))
		shoulder.Transform = isR6 and CFrame.Angles(0, 0, angle) or CFrame.Angles(angle, 0, 0)
	end)
	activeSwings[shoulder] = connection
end

local lastSwing = -math.huge
local function attack()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local tool = character:FindFirstChildOfClass("Tool")
	-- Slightly longer than the server cooldown so network jitter does not drop hits.
	local cooldown = (tool and tool:GetAttribute("Cooldown") or 0.6) + 0.05
	if os.clock() - lastSwing < cooldown then
		return
	end
	lastSwing = os.clock()
	playSwing(character)
	playerAction:FireServer("attack")
end

gameEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "status" then
		status.Text = data.message
		timer.Text = data.seconds and string.format("%02d", data.seconds) or ""
		if data.phase == "quiz" and currentQuestion and not showingExplanation then
			questionTimer.Text = string.format("TIME LEFT: %02d", data.seconds)
		end
		if data.phase == "waiting" then
			title.Text = "NETWORK SURVIVAL  •  LOBBY"
		else
			title.Text = string.format("NETWORK SURVIVAL  •  %d ALIVE  •  Q%d/3", data.alive, data.questionNumber)
		end
	elseif kind == "question" then
		currentQuestion = data.id
		submitted = false
		showingExplanation = false
		reviewGeneration = reviewGeneration + 1
		card.Visible = true
		kicker.Text = string.format("QUESTION %d / 3", data.number)
		questionTimer.Text = string.format("TIME LEFT: %02d", data.seconds)
		questionTimer.Visible = true
		questionText.Text = data.question
		questionText.TextSize = 19
		feedback.Text = "ANSWER CORRECTLY TO EARN A WEAPON"
		feedback.Visible = true
		explanation.Visible = false
		continueButton.Visible = false
		reviewHint.Visible = false
		for index, button in ipairs(buttons) do
			button.Visible = true
			button.Text = string.format("%d. %s", index, data.choices[index])
			button.BackgroundColor3 = Color3.fromRGB(28, 43, 66)
			button.AutoButtonColor = true
		end
	elseif kind == "answer" then
		if data.correct then
			feedback.TextColor3 = cyan
			feedback.Text = "CORRECT! " .. string.upper(data.reward) .. " ADDED TO YOUR BACKPACK"
		else
			showingExplanation = true
			reviewGeneration = reviewGeneration + 1
			local generation = reviewGeneration
			kicker.Text = "YOU GOT IT WRONG"
			questionTimer.Visible = false
			questionText.Text = "Correct answer: " .. data.correctAnswer
			questionText.TextSize = 16
			feedback.Visible = false
			explanation.Text = "Why: " .. data.explanation
			explanation.Visible = true
			continueButton.Visible = true
			reviewHint.Visible = true
			for _, button in ipairs(buttons) do
				button.Visible = false
			end
			task.delay(10, function()
				if reviewGeneration == generation then
					closeExplanation()
				end
			end)
		end
	elseif kind == "questionEnd" then
		if currentQuestion and not submitted then
			notify("TIME'S UP")
		end
		currentQuestion = nil
		if not showingExplanation then
			card.Visible = false
		end
		feedback.TextColor3 = gold
	elseif kind == "eliminated" then
		notify("ELIMINATED — YOU WILL RETURN NEXT MATCH")
	elseif kind == "swing" then
		if data ~= player then
			playSwing(data.Character)
		end
	end
end)

local connectedTools = setmetatable({}, { __mode = "k" })
local function connectTool(tool)
	if not tool:IsA("Tool") or not tool:GetAttribute("SurvivalTool") or connectedTools[tool] then
		return
	end
	connectedTools[tool] = true
	tool.Activated:Connect(attack)
end

local function findSlot(slot)
	local containers = {}
	if player.Character then table.insert(containers, player.Character) end
	local backpack = player:FindFirstChildOfClass("Backpack")
	if backpack then table.insert(containers, backpack) end
	for _, container in ipairs(containers) do
		for _, child in ipairs(container:GetChildren()) do
			if child:IsA("Tool") and child:GetAttribute("SurvivalTool") and child:GetAttribute("WeaponSlot") == slot then
				return child
			end
		end
	end
	return nil
end

local function updateSlots()
	for slot = 0, 3 do
		local tool = findSlot(slot)
		local button = slotButtons[slot]
		button.Text = slot == 0 and "FISTS" or (slot .. "  " .. (tool and string.upper(tool.Name) or "EMPTY"))
		button.TextColor3 = tool and white or muted
		button.BackgroundColor3 = tool and tool.Parent == player.Character and Color3.fromRGB(28, 90, 106) or Color3.fromRGB(28, 43, 66)
	end
end

local function equipSlot(slot)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local tool = findSlot(slot)
	if not humanoid or humanoid.Health <= 0 or not tool then
		return
	end
	if tool.Parent == character then
		humanoid:UnequipTools()
	else
		humanoid:EquipTool(tool)
	end
end

for slot = 0, 3 do
	slotButtons[slot].Activated:Connect(function()
		equipSlot(slot)
	end)
end
punchButton.Activated:Connect(attack)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == Enum.KeyCode.Q then
		attack()
	elseif input.KeyCode == Enum.KeyCode.One then
		equipSlot(1)
	elseif input.KeyCode == Enum.KeyCode.Two then
		equipSlot(2)
	elseif input.KeyCode == Enum.KeyCode.Three then
		equipSlot(3)
	end
end)

local healthConnection
local maxHealthConnection
local function watchHealth(character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		warn("Could not display character health")
		return
	end
	if player.Character ~= character then
		return
	end
	if healthConnection then healthConnection:Disconnect() end
	if maxHealthConnection then maxHealthConnection:Disconnect() end
	local function updateHealth()
		local maxHealth = humanoid.MaxHealth
		local current = math.clamp(humanoid.Health, 0, maxHealth)
		local fraction = maxHealth > 0 and current / maxHealth or 0
		healthText.Text = string.format("%d / %d", math.ceil(current), math.ceil(maxHealth))
		healthFill.Size = UDim2.fromScale(fraction, 1)
		healthFill.BackgroundColor3 = fraction <= 0.3 and Color3.fromRGB(255, 112, 145) or cyan
	end
	healthConnection = humanoid.HealthChanged:Connect(updateHealth)
	maxHealthConnection = humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(updateHealth)
	updateHealth()
end

local function watchContainer(container)
	container.ChildAdded:Connect(function(child)
		connectTool(child)
		task.defer(updateSlots)
	end)
	container.ChildRemoved:Connect(function()
		task.defer(updateSlots)
	end)
	for _, child in ipairs(container:GetChildren()) do
		connectTool(child)
	end
	task.defer(updateSlots)
end

local function watchCharacter(character)
	watchContainer(character)
	task.spawn(watchHealth, character)
end

player.ChildAdded:Connect(function(child)
	if child:IsA("Backpack") then
		watchContainer(child)
	end
end)
local backpack = player:FindFirstChildOfClass("Backpack")
if backpack then
	watchContainer(backpack)
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end
updateSlots()
