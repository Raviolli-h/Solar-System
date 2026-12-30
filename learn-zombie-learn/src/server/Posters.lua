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
	local accent = topic == "fpga" and rgb(110, 255, 150) or rgb(100, 200, 255)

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
