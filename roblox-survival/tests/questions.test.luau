local questions = require("../src/server/Questions")
local seen = {}

assert(#questions >= 3, "A match needs at least three different questions")
for index, question in ipairs(questions) do
	assert(type(question.question) == "string" and #question.question > 0, "Missing question at " .. index)
	assert(type(question.explanation) == "string" and #question.explanation > 0, "Missing explanation at " .. index)
	assert(not seen[question.question], "Duplicate question: " .. question.question)
	seen[question.question] = true
	assert(#question.choices == 3, "Each question must have three choices")
	assert(type(question.answer) == "number" and question.answer % 1 == 0 and question.answer >= 1 and question.answer <= 3,
		"Answer must identify one of the three choices")
	local choices = {}
	for _, choice in ipairs(question.choices) do
		assert(type(choice) == "string" and #choice > 0 and not choices[choice], "Choices must be nonempty and distinct")
		choices[choice] = true
	end
end

print("Question bank validation passed (" .. #questions .. " questions)")
