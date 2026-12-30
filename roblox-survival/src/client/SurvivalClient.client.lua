local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("SurvivalRemotes")
local gameEvent = remotes:WaitForChild("GameEvent")
local playerAction = remotes:WaitForChild("PlayerAction")

local gui = Instance.new("ScreenGui")
gui.Name = "NetworkSurvivalUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = player:WaitForChild("PlayerGui")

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

local footer = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -86),
	Size = UDim2.new(1, -24, 0, 32),
	BackgroundColor3 = Color3.fromRGB(12, 21, 39),
	BackgroundTransparency = 0.12,
	BorderSizePixel = 0,
}, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(600, 32) }, footer)
round(footer, 7)
local hint = label(footer, "EQUIP FISTS OR A WEAPON  •  CLICK / TAP TO ATTACK", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), muted, 11)
hint.TextXAlignment = Enum.TextXAlignment.Center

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
	end
end)

local connectedTools = setmetatable({}, { __mode = "k" })
local function connectTool(tool)
	if not tool:IsA("Tool") or not tool:GetAttribute("SurvivalTool") or connectedTools[tool] then
		return
	end
	connectedTools[tool] = true
	tool.Activated:Connect(function()
		playerAction:FireServer("attack")
	end)
end

local function watchCharacter(character)
	character.ChildAdded:Connect(connectTool)
	for _, child in ipairs(character:GetChildren()) do
		connectTool(child)
	end
end

player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end
