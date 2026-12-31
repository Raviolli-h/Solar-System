-- Hint posters for each topic: a drawn diagram and a fact, hung around the lobby and streets.
local Posters = {}

local rgb = Color3.fromRGB

local POSTERS = {
	networking = {
		{ title = "ROUTER", art = "LAN A ──┐\n        [R]── Internet\nLAN B ──┘", fact = "Routers forward IP packets between networks." },
		{ title = "SWITCH", art = "PC  PC  PC\n │   │   │\n[== SWITCH ==]", fact = "Switches forward frames using MAC addresses." },
		{ title = "OSI MODEL", art = "7 Application\n6 Presentation\n5 Session\n4 Transport\n3 Network\n2 Data link\n1 Physical", fact = "IP is layer 3. TCP and UDP are layer 4." },
		{ title = "TCP HANDSHAKE", art = "Client        Server\n  │── SYN ──────>│\n  │<─ SYN-ACK ───│\n  │── ACK ──────>│", fact = "TCP connects in three steps." },
		{ title = "PORTS", art = " 22  SSH\n 53  DNS\n 80  HTTP\n443  HTTPS", fact = "A port picks the service on a host." },
		{ title = "IPv4", art = "192.168.  1.  10\n└8┘ └8┘  └8┘ └8┘", fact = "Four octets make 32 bits." },
	},
	fpga = {
		{ title = "D FLIP-FLOP", art = "      ┌───────┐\n D ───┤D     Q├─── Q\n      │       │\nCLK ──┤>      │\n      └───────┘", fact = "Q takes the value of D on the clock edge." },
		{ title = "LOOK-UP TABLE", art = "A B │ Y\n0 0 │ 0\n0 1 │ 1\n1 0 │ 1\n1 1 │ 0", fact = "A LUT stores a truth table. This one is XOR." },
		{ title = "FPGA FABRIC", art = "[CLB]─┼─[CLB]─┼─[CLB]\n  ┼───┼───┼───┼───┼\n[CLB]─┼─[RAM]─┼─[DSP]", fact = "Logic blocks joined by programmable routing." },
		{ title = "VHDL REGISTER", art = "process(clk)\nbegin\n  if rising_edge(clk) then\n    q <= d;\n  end if;\nend process;", fact = "A clocked process makes flip-flops." },
		{ title = "ENTITY", art = "entity gate is\n  port (a, b : in  std_logic;\n        y    : out std_logic);\nend entity;", fact = "The entity lists the ports." },
		{ title = "TIMING", art = "CLK  ___/‾‾‾\\___/‾‾‾\nD    ==X=====X====\n      setup│hold", fact = "Keep data stable around the clock edge." },
		{ title = "STATE MACHINE", art = "(IDLE)──start──>(RUN)\n  ^               │\n  └──── done ─────┘", fact = "State changes are usually clocked." },
	},
	maths = {
		{ title = "FRACTIONS", art = "1/2 = 2/4 = 4/8\n\n3/4 of 20 = 15", fact = "Equivalent fractions represent the same amount." },
		{ title = "AREA & PERIMETER", art = "  8 cm\n┌────────┐\n│        │ 3 cm\n└────────┘", fact = "Area: 8 × 3 = 24 cm². Perimeter: 22 cm." },
		{ title = "PLACE VALUE", art = "THOUSANDS  HUNDREDS\n    7          3\n\n7,300", fact = "The position of a digit determines its value." },
		{ title = "PERCENTAGES", art = "100% = WHOLE\n 50% = HALF\n 25% = QUARTER", fact = "Percent means out of one hundred." },
	},
	english = {
		{ title = "WORD CLASSES", art = "NOUN   person or thing\nVERB   action or state\nADJECTIVE   describes", fact = "A quick fox runs: fox is the noun." },
		{ title = "PUNCTUATION", art = "Question?   Stop.\n\"Speech\"    Pause,\nPossession: dog's", fact = "Punctuation helps make meaning clear." },
		{ title = "INFERENCE", art = "CLUE + WHAT YOU KNOW\n       = INFERENCE", fact = "Use clues in the text to support your ideas." },
		{ title = "VOCABULARY", art = "huge = enormous\n\nmodern ≠ ancient", fact = "Synonyms have similar meanings; antonyms are opposites." },
	},
	geography = {
		{ title = "COMPASS", art = "       N\n       ↑\n   W ← + → E\n       ↓\n       S", fact = "North and south are opposite directions." },
		{ title = "OUR PLANET", art = "  NORTH\n ─ EQUATOR ─\n  SOUTH", fact = "The equator divides Earth into two hemispheres." },
		{ title = "SOLAR SYSTEM", art = "SUN → EARTH → MARS\n\nEarth spins once a day.", fact = "Earth rotates, creating day and night." },
		{ title = "HUMAN BODY", art = "HEART → BLOOD\nLUNGS → OXYGEN\nSKULL → BRAIN", fact = "The heart pumps blood around the body." },
	},
	science = {
		{ title = "PLANTS", art = "    LEAVES\n      │\n     STEM\n     ROOTS", fact = "Roots absorb water and minerals from soil." },
		{ title = "MAGNETS", art = "[ N | S ]\n\nN ↔ N    N →← S", fact = "Like poles repel; opposite poles attract." },
		{ title = "STATES OF MATTER", art = "SOLID → LIQUID → GAS\n       heating →", fact = "Melting and evaporation are changes of state." },
		{ title = "CIRCUITS", art = " ┌──( BULB )──┐\n │            │\n └── + | | - ─┘", fact = "A bulb needs a complete circuit." },
	},
	coding = {
		{ title = "SEQUENCES", art = "2 → 4 → 6 → 8 → ?\n\nADD 2", fact = "Look for a rule that repeats." },
		{ title = "ALGORITHMS", art = "START\n  ↓\nFOLLOW THE STEPS\n  ↓\nFINISH", fact = "An algorithm is a sequence of instructions." },
		{ title = "LOOPS", art = "REPEAT 3 TIMES:\n  MOVE FORWARD", fact = "A loop repeats instructions." },
		{ title = "STAY SAFE ONLINE", art = "PAUSE → CHECK → ASK\n\nKEEP DETAILS PRIVATE", fact = "Tell a trusted adult about suspicious messages." },
	},
	gcseMaths = {
		{ title = "ALGEBRA", art = "3x + 5 = 20\n3x = 15\nx = 5", fact = "Perform the same operation on both sides." },
		{ title = "PYTHAGORAS", art = "a² + b² = c²\n\n3² + 4² = 5²", fact = "c is the hypotenuse of a right-angled triangle." },
		{ title = "GRADIENT", art = "gradient = rise / run\n\ny = mx + c", fact = "In y = mx + c, m is the gradient." },
	},
	gcseScience = {
		{ title = "CELL BIOLOGY", art = "NUCLEUS → DNA\nMITOCHONDRIA → RESPIRATION", fact = "Mitochondria are the main site of aerobic respiration." },
		{ title = "ELECTRICITY", art = "V = I × R\n\nV: volts   I: amps\nR: ohms", fact = "Potential difference = current × resistance." },
		{ title = "ATOMIC STRUCTURE", art = "PROTON: +\nNEUTRON: 0\nELECTRON: -", fact = "Atomic number counts protons." },
	},
	gcseEnglish = {
		{ title = "LANGUAGE", art = "METAPHOR: IS\nSIMILE: LIKE / AS", fact = "A metaphor describes one thing as another." },
		{ title = "ANALYSIS", art = "POINT → EVIDENCE\n      → EXPLAIN", fact = "Support an interpretation with relevant evidence." },
		{ title = "INFERENCE", art = "TEXT CLUE + REASONING\n      = INFERENCE", fact = "Use details in the text to support a conclusion." },
	},
}

local function text(parent, position, size, content, color, font, textSize)
	local object = Instance.new("TextLabel")
	object.BackgroundTransparency = 1
	object.Position = position
	object.Size = size
	object.Text = content
	object.TextColor3 = color
	object.Font = font
	object.TextSize = textSize
	object.TextWrapped = true
	object.Parent = parent
	return object
end

function Posters.count(topic)
	return #POSTERS[topic]
end

-- Hangs poster number index (wrapping round) with its readable side along cframe's look direction.
function Posters.hang(parent, topic, index, cframe)
	local data = POSTERS[topic][(index - 1) % #POSTERS[topic] + 1]
	local colors = {
		fpga = rgb(110, 255, 150), networking = rgb(100, 200, 255),
		maths = rgb(255, 185, 90), english = rgb(255, 155, 190),
		geography = rgb(110, 220, 245), science = rgb(155, 245, 120), coding = rgb(185, 150, 255),
		gcseMaths = rgb(255, 185, 90), gcseScience = rgb(155, 245, 120), gcseEnglish = rgb(255, 155, 190),
	}
	local accent = colors[topic]

	local board = Instance.new("Part")
	board.Name = "Poster"
	board.Size = Vector3.new(12, 8.4, 0.3)
	board.CFrame = cframe
	board.Color = rgb(14, 20, 28)
	board.Material = Enum.Material.SmoothPlastic
	board.Anchored = true
	board.CanCollide = false
	board.CanQuery = false
	board.CanTouch = false
	board.Parent = parent

	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 40
	surface.LightInfluence = 0.2
	surface.Parent = board

	local stroke = Instance.new("Frame")
	stroke.BackgroundTransparency = 1
	stroke.Position = UDim2.fromOffset(8, 8)
	stroke.Size = UDim2.new(1, -16, 1, -16)
	stroke.Parent = surface
	local outline = Instance.new("UIStroke")
	outline.Color = accent
	outline.Thickness = 4
	outline.Parent = stroke

	text(surface, UDim2.fromOffset(16, 18), UDim2.new(1, -32, 0, 34), data.title, accent, Enum.Font.GothamBlack, 30)
	text(surface, UDim2.fromOffset(16, 60), UDim2.new(1, -32, 0, 196), data.art, rgb(240, 245, 250), Enum.Font.Code, 24)
	text(surface, UDim2.fromOffset(16, 262), UDim2.new(1, -32, 0, 56), data.fact, rgb(255, 213, 106), Enum.Font.GothamBold, 20)
	return board
end

return Posters
