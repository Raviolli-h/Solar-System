(() => {
  const canvas = document.querySelector("#arena");
  const ctx = canvas.getContext("2d");
  const input = document.querySelector("#typing-input");
  const overlay = document.querySelector("#overlay");
  const scoreEl = document.querySelector("#score");
  const streakEl = document.querySelector("#streak");
  const waveEl = document.querySelector("#wave");
  const timeEl = document.querySelector("#time");
  const livesEl = document.querySelector("#lives");
  const statusEl = document.querySelector("#typing-status");
  const pauseButton = document.querySelector("#pause-button");
  const startButton = document.querySelector("#start-button");
  const factCard = document.querySelector("#fact-card");
  const factText = document.querySelector("#fact-text");
  const factKicker = document.querySelector("#fact-kicker");
  const factContinue = document.querySelector("#fact-continue");
  const overlayCard = document.querySelector(".overlay-card");
  const quizPanel = document.querySelector("#quiz-panel");
  const quizProgress = document.querySelector("#quiz-progress");
  const quizQuestionEl = document.querySelector("#quiz-question");
  const quizOptions = document.querySelector("#quiz-options");
  const quizFeedback = document.querySelector("#quiz-feedback");
  const quizNext = document.querySelector("#quiz-next");
  const soundToggle = document.querySelector("#sound-toggle");
  const soundLabel = document.querySelector("#sound-label");
  const topicSubtitle = document.querySelector("#topic-subtitle");
  const titleLead = document.querySelector("#title-lead");
  const titleAccent = document.querySelector("#title-accent");
  const trainingLabel = document.querySelector("#training-label");
  const missionName = document.querySelector("#mission-name");
  const arenaName = document.querySelector("#arena-name");
  const arenaSector = document.querySelector("#arena-sector");
  const arenaSymbol = document.querySelector("#arena-symbol");
  const lifeLabel = document.querySelector("#life-label");
  const footerLeft = document.querySelector("#footer-left");
  const footerRight = document.querySelector("#footer-right");
  const missionStamp = document.querySelector(".mission-stamp");
  const topicButtons = [...document.querySelectorAll(".topic-tab")];

  const solarWords = [
    { word: "mercury", fact: "Mercury is the smallest planet—and it races around the Sun in just 88 Earth days.", quiz: { question: "Which planet orbits the Sun in about 88 Earth days?", choices: ["Mercury", "Venus", "Mars"], answer: "Mercury" } },
    { word: "venus", fact: "Venus is the hottest planet. Its thick atmosphere traps heat in a runaway greenhouse effect.", quiz: { question: "Which planet is the hottest because its thick atmosphere traps heat?", choices: ["Earth", "Venus", "Mercury"], answer: "Venus" } },
    { word: "earth", fact: "Earth is the only world we know of with liquid water oceans on its surface and life.", quiz: { question: "Which world is known to have surface oceans of liquid water and life?", choices: ["Europa", "Mars", "Earth"], answer: "Earth" } },
    { word: "mars", fact: "Mars has the tallest volcano in the solar system: Olympus Mons, about 22 km high.", quiz: { question: "On which planet is the giant volcano Olympus Mons?", choices: ["Venus", "Mars", "Mercury"], answer: "Mars" } },
    { word: "jupiter", fact: "Jupiter is so large that more than 1,300 Earths could fit inside it.", quiz: { question: "Which planet could fit more than 1,300 Earths inside it?", choices: ["Saturn", "Jupiter", "Neptune"], answer: "Jupiter" } },
    { word: "saturn", fact: "Saturn's rings are made mostly of countless pieces of water ice, from dust-sized to house-sized.", quiz: { question: "Which planet's rings are made mostly of water ice?", choices: ["Saturn", "Uranus", "Jupiter"], answer: "Saturn" } },
    { word: "uranus", fact: "Uranus spins on its side, probably because a giant collision tipped it over long ago.", quiz: { question: "Which planet rotates dramatically tilted on its side?", choices: ["Neptune", "Uranus", "Saturn"], answer: "Uranus" } },
    { word: "neptune", fact: "Neptune has supersonic winds that can blow faster than 2,000 kilometers per hour.", quiz: { question: "Which planet has winds faster than 2,000 kilometers per hour?", choices: ["Jupiter", "Neptune", "Mars"], answer: "Neptune" } },
    { word: "asteroid", fact: "Most asteroids orbit the Sun in the main asteroid belt between Mars and Jupiter.", quiz: { question: "Where is the main asteroid belt?", choices: ["Between Earth and Mars", "Beyond Neptune", "Between Mars and Jupiter"], answer: "Between Mars and Jupiter" } },
    { word: "comet", fact: "A comet's glowing tail points away from the Sun, pushed by sunlight and the solar wind.", quiz: { question: "Which way does a comet's tail point?", choices: ["Away from the Sun", "Toward Earth", "Toward the Sun"], answer: "Away from the Sun" } },
    { word: "orbit", fact: "An orbit is the curved path an object follows around another because of gravity.", quiz: { question: "What do we call the curved path an object follows around another body?", choices: ["Crater", "Orbit", "Rotation"], answer: "Orbit" } },
    { word: "gravity", fact: "The falling-apple story is linked to Newton. Einstein later described gravity as curved spacetime.", quiz: { question: "What keeps planets moving around the Sun?", choices: ["Sunlight", "Gravity", "Magnetism"], answer: "Gravity" } },
    { word: "meteor", fact: "A meteor is the streak of light made when a small space rock burns in a planet's atmosphere.", quiz: { question: "What is the streak of light from a space rock burning in an atmosphere?", choices: ["Meteor", "Comet", "Asteroid"], answer: "Meteor" } },
    { word: "moon", fact: "Our Moon drifts about 3.8 centimeters farther from Earth every year.", quiz: { question: "About how much farther from Earth does our Moon drift each year?", choices: ["3.8 centimeters", "3.8 meters", "38 centimeters"], answer: "3.8 centimeters" } },
    { word: "crater", fact: "Impact craters help scientists uncover the history of collisions across the solar system.", quiz: { question: "What can an impact crater help scientists study?", choices: ["The history of collisions", "A planet's wind speed", "A star's age"], answer: "The history of collisions" } },
    { word: "eclipse", fact: "A solar eclipse happens when the Moon passes between Earth and the Sun.", quiz: { question: "During a solar eclipse, what passes between Earth and the Sun?", choices: ["Mars", "The Moon", "Venus"], answer: "The Moon" } },
    { word: "kuiper", fact: "The Kuiper Belt is a distant ring of icy bodies beyond Neptune; Pluto lives there.", quiz: { question: "Where is the Kuiper Belt?", choices: ["Between Mars and Jupiter", "Beyond Neptune", "Between Earth and Mars"], answer: "Beyond Neptune" } },
    { word: "rotation", fact: "A planet's rotation is its spin. Earth's rotation gives us day and night.", quiz: { question: "What motion of Earth gives us day and night?", choices: ["Its rotation", "Its orbit", "Its tilt alone"], answer: "Its rotation" } },
    { word: "titan", fact: "Saturn's moon Titan has lakes and seas—but they are filled with liquid methane and ethane.", quiz: { question: "What fills the lakes and seas on Saturn's moon Titan?", choices: ["Liquid water", "Liquid methane and ethane", "Molten rock"], answer: "Liquid methane and ethane" } },
    { word: "europa", fact: "Jupiter's moon Europa hides a global ocean beneath its bright, fractured icy crust.", quiz: { question: "What is thought to lie beneath Europa's icy crust?", choices: ["A global ocean", "A forest", "A ring system"], answer: "A global ocean" } },
    { word: "pluto", fact: "Dwarf planet Pluto has a heart-shaped glacier made mostly of nitrogen ice.", quiz: { question: "What is Pluto's heart-shaped region made mostly of?", choices: ["Nitrogen ice", "Liquid water", "Iron"], answer: "Nitrogen ice" } },
    { word: "sunlight", fact: "Sunlight takes about eight minutes and twenty seconds to travel from the Sun to Earth.", quiz: { question: "How long does sunlight take to reach Earth from the Sun?", choices: ["About 8 minutes 20 seconds", "About 8 seconds", "About 8 hours"], answer: "About 8 minutes 20 seconds" } }
  ];

  const fpgaWords = [
    { word: "fpga", fact: "FPGA means field-programmable gate array: a chip whose digital logic can be configured after manufacturing.", quiz: { question: "What is the key idea behind an FPGA?", choices: ["Its digital logic is reconfigurable", "It can only run one fixed program", "It is a type of battery"], answer: "Its digital logic is reconfigurable" } },
    { word: "lut", fact: "A lookup table (LUT) stores output values for input combinations to implement combinational logic.", quiz: { question: "What does a LUT commonly implement inside an FPGA?", choices: ["Combinational logic", "A clock crystal", "External memory"], answer: "Combinational logic" } },
    { word: "flip-flop", fact: "A flip-flop stores one bit of state and usually captures data on a clock edge.", quiz: { question: "What does a flip-flop store?", choices: ["One bit of state", "A whole program", "An analog voltage"], answer: "One bit of state" } },
    { word: "rtl", fact: "Register-transfer level (RTL) describes how data moves between registers and what logic operates on it each clock cycle.", quiz: { question: "What does RTL describe?", choices: ["Data movement and operations between registers", "The printed circuit board shape", "The chip's manufacturing recipe"], answer: "Data movement and operations between registers" } },
    { word: "hdl", fact: "Hardware description languages such as Verilog and VHDL describe digital circuits.", quiz: { question: "What are Verilog and VHDL used to describe?", choices: ["Digital hardware", "Web page layouts", "Battery chemistry"], answer: "Digital hardware" } },
    { word: "bitstream", fact: "A bitstream is configuration data that sets up an FPGA's logic and programmable connections.", quiz: { question: "What configures an FPGA's logic and connections?", choices: ["A bitstream", "A spreadsheet", "A boot logo"], answer: "A bitstream" } },
    { word: "synthesis", fact: "Synthesis translates HDL into a logic network that can be mapped to FPGA resources.", quiz: { question: "What does synthesis turn HDL into?", choices: ["A mapped logic network", "A timing waveform only", "A physical chip package"], answer: "A mapped logic network" } },
    { word: "place-and-route", fact: "Place-and-route assigns logic to chip locations and connects it through programmable routing.", quiz: { question: "What happens during place-and-route?", choices: ["Logic is placed and connected on the chip", "Source code is converted to a web page", "The FPGA is physically manufactured"], answer: "Logic is placed and connected on the chip" } },
    { word: "clb", fact: "Configurable logic blocks (CLBs) combine resources such as LUTs and flip-flops to build digital circuits.", quiz: { question: "Which resources are commonly found in a CLB?", choices: ["LUTs and flip-flops", "Fans and batteries", "Only analog amplifiers"], answer: "LUTs and flip-flops" } },
    { word: "routing", fact: "Programmable routing connects signals between logic blocks across the FPGA fabric.", quiz: { question: "What connects signals between FPGA logic blocks?", choices: ["Programmable routing", "The bitstream file name", "A heat sink"], answer: "Programmable routing" } },
    { word: "clock", fact: "A clock provides a repeating timing reference that lets synchronous logic update in steps.", quiz: { question: "What provides the repeating timing reference for synchronous logic?", choices: ["A clock", "A LUT", "A testbench"], answer: "A clock" } },
    { word: "timing", fact: "Timing analysis checks whether signal paths meet clock and input/output timing requirements.", quiz: { question: "What does timing analysis check?", choices: ["Whether signal delays meet requirements", "How much source code was written", "The board's color"], answer: "Whether signal delays meet requirements" } },
    { word: "setuptime", fact: "Setup time is how long data must be stable before the clock edge that captures it.", quiz: { question: "When must data be stable to meet setup time?", choices: ["Before the capturing clock edge", "Only after the clock edge", "Only while power is off"], answer: "Before the capturing clock edge" } },
    { word: "holdtime", fact: "Hold time is how long data must remain stable after the clock edge that captures it.", quiz: { question: "When must data remain stable to meet hold time?", choices: ["After the capturing clock edge", "Only before the clock edge", "Only during reset"], answer: "After the capturing clock edge" } },
    { word: "bram", fact: "Block RAM (BRAM) is dedicated on-chip memory available inside many FPGAs.", quiz: { question: "What is BRAM?", choices: ["Dedicated on-chip memory", "A clock constraint", "A routing switch"], answer: "Dedicated on-chip memory" } },
    { word: "dsp", fact: "Dedicated DSP blocks efficiently perform arithmetic such as multiply-and-accumulate operations.", quiz: { question: "What are FPGA DSP blocks especially useful for?", choices: ["Fast arithmetic operations", "Storing configuration files", "Connecting external cables"], answer: "Fast arithmetic operations" } },
    { word: "constraint", fact: "Constraints tell implementation tools about clocks, timing goals, and external I/O requirements.", quiz: { question: "What can FPGA design constraints specify?", choices: ["Clock and I/O timing requirements", "The color of logic blocks", "The HDL language's spelling"], answer: "Clock and I/O timing requirements" } },
    { word: "jtag", fact: "JTAG is a standard interface often used to program, test, and debug chips and boards.", quiz: { question: "What is JTAG commonly used for?", choices: ["Programming, testing, and debugging hardware", "Describing combinational logic", "Measuring transistor temperature"], answer: "Programming, testing, and debugging hardware" } },
    { word: "reconfigure", fact: "An FPGA can often be reconfigured with a new bitstream without changing the silicon.", quiz: { question: "What does FPGA reconfiguration let you do?", choices: ["Load a different hardware design", "Change the chip's physical silicon", "Increase its supply voltage automatically"], answer: "Load a different hardware design" } },
    { word: "parallel", fact: "Independent FPGA logic blocks can operate at the same time, enabling parallel hardware work.", quiz: { question: "What is a key benefit of implementing independent logic in hardware?", choices: ["Operations can run in parallel", "All operations must wait for one CPU core", "The clock is no longer needed"], answer: "Operations can run in parallel" } },
    { word: "testbench", fact: "A testbench simulates a design by applying inputs and checking expected outputs; it is not hardware itself.", quiz: { question: "What does a testbench do?", choices: ["Drives test inputs and checks outputs in simulation", "Routes signals on the physical FPGA", "Stores the final bitstream"], answer: "Drives test inputs and checks outputs in simulation" } },
    { word: "iopins", fact: "I/O pins connect signals in the FPGA fabric to external components on a board.", quiz: { question: "What connects FPGA signals to external board components?", choices: ["I/O pins", "LUT contents", "Setup time"], answer: "I/O pins" } },
    { word: "pipeline", fact: "Pipelining adds registers between logic stages to shorten each stage's delay and improve throughput, at the cost of extra latency.", quiz: { question: "Why add pipeline registers between logic stages?", choices: ["To shorten stage delays and improve throughput", "To remove all latency", "To replace the clock"], answer: "To shorten stage delays and improve throughput" } },
    { word: "cdc", fact: "Clock-domain crossing (CDC) transfers signals between unrelated clocks; synchronizers or asynchronous FIFOs help do it safely.", quiz: { question: "What is a clock-domain crossing?", choices: ["Transferring signals between unrelated clocks", "Routing a clock through a LUT", "Changing a clock's name"], answer: "Transferring signals between unrelated clocks" } },
    { word: "metastability", fact: "A flip-flop can become temporarily metastable when sampling an asynchronous signal; synchronizer chains reduce the risk of that state spreading.", quiz: { question: "Why use a synchronizer when sampling an asynchronous signal?", choices: ["To reduce the risk of metastability spreading", "To increase the FPGA's supply voltage", "To make a LUT store more entries"], answer: "To reduce the risk of metastability spreading" } }
  ];

  const networkWords = [
    { word: "router", fact: "A router forwards IP packets between networks by consulting its routing table.", quiz: { question: "What does a router mainly use to forward packets between IP networks?", choices: ["A routing table", "A MAC address table only", "A DNS zone file"], answer: "A routing table" } },
    { word: "switch", fact: "A Layer 2 switch learns source MAC addresses and uses that table to forward frames within a LAN.", quiz: { question: "Which addresses does a Layer 2 switch learn for frame forwarding?", choices: ["MAC addresses", "DNS names", "TCP port numbers"], answer: "MAC addresses" } },
    { word: "vlan", fact: "A VLAN divides a switched network into separate logical broadcast domains.", quiz: { question: "What does a VLAN create on a switched network?", choices: ["A separate logical broadcast domain", "A new physical cable type", "An encrypted WAN tunnel"], answer: "A separate logical broadcast domain" } },
    { word: "trunk", fact: "A switch trunk carries traffic for multiple VLANs over one link, commonly using 802.1Q tags.", quiz: { question: "Why configure a switch link as a trunk?", choices: ["To carry multiple VLANs across one link", "To assign a host its IP address", "To encrypt every Ethernet frame"], answer: "To carry multiple VLANs across one link" } },
    { word: "subnet", fact: "Subnetting divides an IP network into smaller networks using a prefix length or subnet mask.", quiz: { question: "What does an IPv4 subnet mask help identify?", choices: ["The network and host portions of an address", "The device's MAC vendor only", "The TCP application name"], answer: "The network and host portions of an address" } },
    { word: "ipv4", fact: "IPv4 addresses are 32 bits long and are commonly written as four decimal octets.", quiz: { question: "How many bits are in an IPv4 address?", choices: ["32", "48", "128"], answer: "32" } },
    { word: "ipv6", fact: "IPv6 uses 128-bit addresses, providing a vastly larger address space than IPv4.", quiz: { question: "How many bits are in an IPv6 address?", choices: ["128", "32", "64"], answer: "128" } },
    { word: "arp", fact: "On an IPv4 LAN, ARP helps discover the MAC address associated with a local next-hop IP address.", quiz: { question: "On an IPv4 LAN, what does ARP help a host discover?", choices: ["A next-hop MAC address", "A remote server's DNS name", "A router's OSPF cost"], answer: "A next-hop MAC address" } },
    { word: "ospf", fact: "OSPF is a link-state routing protocol that shares topology information and calculates routes within an autonomous system.", quiz: { question: "What kind of routing protocol is OSPF?", choices: ["Link-state interior gateway protocol", "Layer 2 encryption protocol", "Dynamic host configuration protocol"], answer: "Link-state interior gateway protocol" } },
    { word: "staticroute", fact: "A static route is entered by an administrator instead of being learned through a dynamic routing protocol.", quiz: { question: "How is a static route added to a router?", choices: ["An administrator configures it manually", "A DNS server advertises it", "A switch learns it from a MAC address"], answer: "An administrator configures it manually" } },
    { word: "defaultgateway", fact: "A host sends traffic for destinations outside its local subnet to its configured default gateway.", quiz: { question: "Where does a host send traffic destined for another IP network?", choices: ["To its default gateway", "To its DHCP client identifier", "To its local DNS cache only"], answer: "To its default gateway" } },
    { word: "stp", fact: "Spanning Tree Protocol prevents Layer 2 switching loops by blocking redundant paths when needed.", quiz: { question: "What problem does Spanning Tree Protocol prevent?", choices: ["Layer 2 switching loops", "IPv4 address exhaustion", "DNS lookup delays"], answer: "Layer 2 switching loops" } },
    { word: "dhcp", fact: "DHCP can automatically provide hosts with an IP address, subnet mask, default gateway, and DNS server.", quiz: { question: "Which service can automatically assign a host its network settings?", choices: ["DHCP", "ARP", "STP"], answer: "DHCP" } },
    { word: "dns", fact: "DNS resolves human-readable domain names to records such as IP addresses.", quiz: { question: "What does DNS commonly resolve for a client?", choices: ["A domain name to an IP address", "A MAC address to a switch port", "A VLAN number to a subnet mask"], answer: "A domain name to an IP address" } },
    { word: "nat", fact: "Network Address Translation changes IP address information as traffic crosses a network boundary.", quiz: { question: "What does NAT modify as traffic crosses a network boundary?", choices: ["IP address information", "The Ethernet cable type", "The DNS record's meaning"], answer: "IP address information" } },
    { word: "acl", fact: "An access control list evaluates configured rules to permit or deny matching network traffic.", quiz: { question: "What is a basic purpose of an IP access control list?", choices: ["Permit or deny traffic using rules", "Assign IP addresses automatically", "Resolve names to addresses"], answer: "Permit or deny traffic using rules" } },
    { word: "ssh", fact: "SSH provides encrypted remote command-line access to network devices; Telnet does not encrypt the session.", quiz: { question: "Why is SSH preferred over Telnet for remote device management?", choices: ["SSH encrypts the session", "SSH replaces IP routing", "SSH assigns VLANs automatically"], answer: "SSH encrypts the session" } },
    { word: "qos", fact: "Quality of service classifies and prioritizes selected traffic, especially when links are congested.", quiz: { question: "When is QoS most useful for managing traffic?", choices: ["When a link is congested", "When a cable is unplugged", "When a host needs a MAC address"], answer: "When a link is congested" } },
    { word: "ethernet", fact: "Ethernet is a widely used technology for wired local area networks and their link-layer frames.", quiz: { question: "Which technology commonly carries frames on a wired LAN?", choices: ["Ethernet", "DNS", "OSPF"], answer: "Ethernet" } },
    { word: "tcp", fact: "TCP provides a connection-oriented byte stream with reliable, ordered delivery between endpoints.", quiz: { question: "Which transport protocol provides reliable, ordered delivery?", choices: ["TCP", "UDP", "ARP"], answer: "TCP" } },
    { word: "udp", fact: "UDP sends connectionless datagrams without guaranteeing delivery or ordering.", quiz: { question: "Which statement describes UDP?", choices: ["It sends connectionless datagrams without delivery guarantees", "It guarantees ordered delivery with retransmissions", "It maps IPv4 addresses to MAC addresses"], answer: "It sends connectionless datagrams without delivery guarantees" } },
    { word: "restapi", fact: "A REST API lets software interact with resources using web conventions such as HTTP methods.", quiz: { question: "What is a common role of a REST API in network automation?", choices: ["Let software query or change network resources", "Carry Ethernet frames between switches", "Assign a host's default gateway by itself"], answer: "Let software query or change network resources" } },
    { word: "json", fact: "JSON is a text format for structured data that commonly uses objects, arrays, keys, and values.", quiz: { question: "What is JSON commonly used to represent?", choices: ["Structured data exchanged by software", "A physical network cable standard", "A Layer 2 loop-prevention state"], answer: "Structured data exchanged by software" } },
    { word: "ssid", fact: "An SSID is the name that identifies a wireless local area network to users and devices.", quiz: { question: "What does an SSID identify?", choices: ["A wireless network name", "A router's public IP address", "A TCP connection state"], answer: "A wireless network name" } },
    { word: "hsrp", fact: "HSRP lets multiple routers present a shared virtual gateway so hosts can keep a gateway available if one router fails.", quiz: { question: "What is a key purpose of HSRP?", choices: ["Provide a resilient virtual default gateway", "Encrypt wireless frames", "Resolve domain names"], answer: "Provide a resilient virtual default gateway" } },
    { word: "portsecurity", fact: "Switch port security can limit which MAC addresses are allowed on a Layer 2 switch port.", quiz: { question: "What can switch port security restrict on an access port?", choices: ["The MAC addresses allowed on that port", "The number of IPv6 address bits", "The OSPF area identifier"], answer: "The MAC addresses allowed on that port" } },
    { word: "ntp", fact: "Network Time Protocol synchronizes clocks on networked systems, helping logs and events share a consistent time reference.", quiz: { question: "What does NTP synchronize across networked systems?", choices: ["Their clocks", "Their VLAN tags", "Their MAC address tables"], answer: "Their clocks" } }
  ];

  const topics = {
    solar: {
      words: solarWords,
      label: "Solar System",
      titleLead: "Save the",
      titleAccent: "solar system.",
      subtitle: "Race through the waves, then take a five-question solar system quiz. Correct answers earn the biggest score bonus.",
      training: "SOLAR SYSTEM TRAINING",
      mission: "PLANETARY\nDEFENSE",
      arena: "INNER SOLAR SYSTEM",
      sector: "SECTOR 03 / 08",
      symbol: "◎",
      lifeLabel: "EARTH SHIELDS",
      lifeUnit: "shields",
      quiz: "SOLAR SYSTEM",
      factKicker: "COSMIC FACT",
      footerLeft: "ONE WORD AT A TIME. ONE PLANET AT A TIME.",
      footerRight: "A LITTLE PRACTICE. A LOT OF SPACE.",
      startTitle: "Ready, space cadet?",
      startCopy: "Start with 60 seconds; each cleared asteroid adds one. Then answer five questions for +250 points per correct answer."
    },
    fpga: {
      words: fpgaWords,
      label: "FPGA Basics",
      titleLead: "Learn the",
      titleAccent: "FPGA essentials.",
      subtitle: "Learn the high-value FPGA ideas and keywords, then test what stuck. Correct answers earn the biggest score bonus.",
      training: "FPGA FUNDAMENTALS",
      mission: "DIGITAL\nLOGIC",
      arena: "FPGA LOGIC FABRIC",
      sector: "CORE 01 / 06",
      symbol: "◈",
      lifeLabel: "CORE HEALTH",
      lifeUnit: "cores",
      quiz: "FPGA BASICS",
      factKicker: "FPGA FACT",
      footerLeft: "ONE KEYWORD AT A TIME. BUILD THE BIG PICTURE.",
      footerRight: "SMALL LOGIC BLOCKS. BIG IDEAS.",
      startTitle: "Ready to build?",
      startCopy: "Race through essential FPGA terms: LUTs, RTL, clocks, timing, memory, and more. Clear targets, then take five questions for +250 points per correct answer."
    },
    network: {
      words: networkWords,
      label: "Networking",
      titleLead: "Build your",
      titleAccent: "networking skills.",
      subtitle: "Practice CCNA fundamentals across addressing, switching, routing, services, security, and automation.",
      training: "CCNA NETWORKING",
      mission: "NETWORK\nOPERATIONS",
      arena: "ROUTED NETWORK",
      sector: "DOMAINS 01 / 06",
      symbol: "⌘",
      lifeLabel: "NETWORK LINKS",
      lifeUnit: "links",
      quiz: "NETWORKING",
      factKicker: "NETWORK FACT",
      footerLeft: "ONE KEYWORD AT A TIME. BUILD THE CONNECTIONS.",
      footerRight: "ROUTE SMART. KEEP LEARNING.",
      startTitle: "Ready to connect?",
      startCopy: "Race through core CCNA networking terms, then take five original questions across network fundamentals, access, IP connectivity, services, security, and automation. Each correct answer earns +250 points."
    }
  };

  let currentTopicId = "solar";
  let words = topics[currentTopicId].words;
  let width = 0, height = 0, dpr = 1;
  let asteroids = [], rockets = [], stars = [], particles = [];
  let wordDeck = [], lastSpawnedWord = "";
  let active = false, paused = false, factPaused = false, gameOver = false;
  let score = 0, streak = 0, lives = 3, wave = 1, targetsCleared = 0;
  let timeLeft = 60, quizQuestions = [], quizIndex = 0, quizCorrect = 0, quizBonus = 0;
  let quizAnswered = false, quizResults = false;
  let studiedWords = new Set();
  let elapsed = 0, spawnTimer = 0, lastTime = 0;
  let focusedId = null, lockedTargetId = null, audioOn = true, audioContext = null, nextId = 0;
  let lastFact = "";

  const rand = (min, max) => min + Math.random() * (max - min);

  function shuffled(items) {
    const result = [...items];
    for (let i = result.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [result[i], result[j]] = [result[j], result[i]];
    }
    return result;
  }

  function updateTimer() {
    const seconds = Math.max(0, Math.ceil(timeLeft));
    timeEl.textContent = `${String(Math.floor(seconds / 60)).padStart(2, "0")}:${String(seconds % 60).padStart(2, "0")}`;
    timeEl.classList.toggle("urgent", seconds > 0 && seconds <= 10);
  }

  function resize() {
    const box = canvas.getBoundingClientRect();
    dpr = Math.min(window.devicePixelRatio || 1, 2);
    width = box.width;
    height = box.height;
    canvas.width = Math.round(width * dpr);
    canvas.height = Math.round(height * dpr);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    stars = Array.from({ length: Math.floor(width * height / 4200) }, () => ({
      x: Math.random() * width, y: Math.random() * height, r: rand(.4, 1.45), a: rand(.22, .82), phase: rand(0, 7)
    }));
  }

  function playTone(freq, duration = .12, type = "sine", volume = .045) {
    if (!audioOn) return;
    try {
      audioContext ||= new (window.AudioContext || window.webkitAudioContext)();
      if (audioContext.state === "suspended") audioContext.resume();
      const osc = audioContext.createOscillator();
      const gain = audioContext.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(freq, audioContext.currentTime);
      gain.gain.setValueAtTime(volume, audioContext.currentTime);
      gain.gain.exponentialRampToValueAtTime(.001, audioContext.currentTime + duration);
      osc.connect(gain).connect(audioContext.destination);
      osc.start();
      osc.stop(audioContext.currentTime + duration);
    } catch (error) {
      console.warn("Audio could not be played.", error);
    }
  }

  function updateHud() {
    scoreEl.textContent = String(score).padStart(4, "0");
    streakEl.textContent = String(streak);
    waveEl.textContent = String(wave).padStart(2, "0");
    updateTimer();
    livesEl.innerHTML = Array.from({ length: 3 }, (_, i) => `<span class="${i >= lives ? "lost" : ""}">◆</span>`).join(" ");
    const unit = topics[currentTopicId].lifeUnit;
    livesEl.setAttribute("aria-label", `${lives} ${lives === 1 ? unit.slice(0, -1) : unit}`);
  }

  function showOverlay(kicker, title, copy, buttonText, icon = "✦") {
    document.querySelector("#overlay-kicker").textContent = kicker;
    document.querySelector("#overlay-title").textContent = title;
    document.querySelector("#overlay-copy").textContent = copy;
    document.querySelector("#overlay-icon").textContent = icon;
    startButton.querySelector("span:first-child").textContent = buttonText;
    overlay.classList.remove("hidden");
  }

  function updateTopicButtons() {
    const locked = (active && !paused) || (gameOver && !quizResults);
    for (const button of topicButtons) button.disabled = locked;
  }

  function selectTopic(topicId) {
    if ((active && !paused) || (gameOver && !quizResults)) return;
    const topic = topics[topicId];
    if (!topic) return;

    currentTopicId = topicId;
    words = topic.words;
    document.title = `${topic.label} — Orbit Typist`;
    active = false;
    paused = false;
    factPaused = false;
    gameOver = false;
    score = 0; streak = 0; lives = 3; wave = 1; targetsCleared = 0;
    timeLeft = 60; quizQuestions = []; quizIndex = 0; quizCorrect = 0; quizBonus = 0;
    quizAnswered = false; quizResults = false; studiedWords = new Set();
    asteroids = []; rockets = []; particles = []; wordDeck = []; lastSpawnedWord = "";
    focusedId = null; lockedTargetId = null; lastFact = "";
    input.disabled = true;
    input.value = "";
    pauseButton.disabled = true;
    pauseButton.innerHTML = '<span aria-hidden="true">Ⅱ</span> PAUSE';
    factCard.classList.remove("visible");
    overlayCard.classList.remove("quiz-mode");
    quizPanel.hidden = true;
    quizOptions.hidden = false;

    titleLead.textContent = topic.titleLead;
    titleAccent.textContent = topic.titleAccent;
    topicSubtitle.textContent = topic.subtitle;
    trainingLabel.textContent = topic.training;
    missionName.textContent = topic.mission;
    arenaName.textContent = topic.arena;
    arenaSector.textContent = topic.sector;
    arenaSymbol.textContent = topic.symbol;
    missionStamp.setAttribute("aria-label", `Mission 01: ${topic.mission.replace("\n", " ")}`);
    lifeLabel.textContent = topic.lifeLabel;
    factKicker.textContent = `${topic.factKicker} · PRESS ENTER TO CONTINUE`;
    footerLeft.textContent = topic.footerLeft;
    footerRight.textContent = topic.footerRight;
    document.querySelector(".game-shell").setAttribute("aria-label", `${topic.label} typing game`);
    canvas.setAttribute("aria-label", `${topic.label} learning targets approaching`);
    for (const button of topicButtons) {
      const selected = button.dataset.topic === topicId;
      button.classList.toggle("selected", selected);
      button.setAttribute("aria-selected", String(selected));
    }

    statusEl.textContent = "AWAITING MISSION";
    statusEl.classList.remove("locked");
    updateHud();
    updateTopicButtons();
    showOverlay("MISSION CONTROL", topic.startTitle, topic.startCopy, "START MISSION");
  }

  function begin() {
    active = true;
    paused = false;
    factPaused = false;
    gameOver = false;
    score = 0; streak = 0; lives = 3; wave = 1; targetsCleared = 0;
    timeLeft = 60; quizQuestions = []; quizIndex = 0; quizCorrect = 0; quizBonus = 0;
    quizAnswered = false; quizResults = false; studiedWords = new Set();
    elapsed = 0; spawnTimer = 1; asteroids = []; rockets = []; particles = [];
    wordDeck = []; lastSpawnedWord = "";
    focusedId = null; lockedTargetId = null;
    lastFact = "";
    overlayCard.classList.remove("quiz-mode");
    quizPanel.hidden = true;
    quizOptions.hidden = false;
    factPaused = false;
    updateHud();
    overlay.classList.add("hidden");
    input.disabled = false;
    input.value = "";
    input.focus();
    statusEl.textContent = "0 TARGETS IN RANGE";
    statusEl.classList.remove("locked");
    pauseButton.disabled = false;
    pauseButton.innerHTML = '<span aria-hidden="true">Ⅱ</span> PAUSE';
    factCard.classList.remove("visible");
    updateTopicButtons();
    lastTime = performance.now();
    playTone(440, .12);
  }

  function pause() {
    if (!active || gameOver) return;
    paused = !paused;
    if (paused) {
      showOverlay("MISSION ON HOLD", "Take a breather.", "Resume this run, or choose another topic above to leave it and start fresh.", "RESUME MISSION", "Ⅱ");
      pauseButton.innerHTML = '<span aria-hidden="true">▶</span> RESUME';
      input.blur();
    } else {
      overlay.classList.add("hidden");
      pauseButton.innerHTML = '<span aria-hidden="true">Ⅱ</span> PAUSE';
      input.focus();
      lastTime = performance.now();
    }
    updateTopicButtons();
  }

  function finish() {
    active = false;
    factPaused = false;
    gameOver = true;
    input.disabled = true;
    factCard.classList.remove("visible");
    rockets = [];
    pauseButton.disabled = true;
    statusEl.textContent = "QUIZ TIME";
    statusEl.classList.remove("locked");
    updateTopicButtons();
    startQuiz();
    playTone(175, .45, "triangle", .035);
  }

  function startQuiz() {
    const learned = shuffled(words.filter(item => studiedWords.has(item.word))).slice(0, 5);
    const unstudied = shuffled(words.filter(item => !studiedWords.has(item.word)));
    quizQuestions = [...learned, ...unstudied.slice(0, 5 - learned.length)].map(item => ({
      ...item.quiz,
      fact: item.fact,
      choices: shuffled(item.quiz.choices)
    }));
    quizIndex = 0;
    quizCorrect = 0;
    quizBonus = 0;
    quizAnswered = false;
    quizResults = false;
    overlayCard.classList.add("quiz-mode");
    quizPanel.hidden = false;
    overlay.classList.remove("hidden");
    showQuizQuestion();
  }

  function showQuizQuestion() {
    const question = quizQuestions[quizIndex];
    quizProgress.textContent = `${topics[currentTopicId].quiz} QUIZ · ${quizIndex + 1} / ${quizQuestions.length}`;
    quizQuestionEl.textContent = question.question;
    quizOptions.replaceChildren();
    quizOptions.hidden = false;
    quizFeedback.textContent = "";
    quizFeedback.className = "quiz-feedback";
    quizAnswered = false;
    quizNext.disabled = true;
    quizNext.innerHTML = 'CHOOSE AN ANSWER <span aria-hidden="true">↗</span>';
    question.choices.forEach((choice, index) => {
      const option = document.createElement("button");
      option.type = "button";
      option.className = "quiz-option";
      option.dataset.answer = choice;
      option.textContent = `${index + 1}. ${choice}`;
      option.addEventListener("click", () => answerQuiz(choice));
      quizOptions.append(option);
    });
    quizOptions.querySelector("button")?.focus();
  }

  function answerQuiz(choice) {
    if (quizAnswered) return;
    quizAnswered = true;
    const question = quizQuestions[quizIndex];
    const correct = choice === question.answer;
    for (const option of quizOptions.querySelectorAll(".quiz-option")) {
      option.disabled = true;
      if (option.dataset.answer === question.answer) option.classList.add("correct");
      else if (option.dataset.answer === choice) option.classList.add("incorrect");
    }
    if (correct) {
      quizCorrect += 1;
      quizBonus += 250;
      score += 250;
      updateHud();
      quizFeedback.textContent = `Correct! +250 points. ${question.fact}`;
      quizFeedback.classList.add("correct");
    } else {
      quizFeedback.textContent = `Not quite—the answer is ${question.answer}. ${question.fact}`;
      quizFeedback.classList.add("incorrect");
    }
    quizNext.disabled = false;
    quizNext.innerHTML = quizIndex === quizQuestions.length - 1
      ? 'SEE FINAL SCORE <span aria-hidden="true">↗</span>'
      : 'NEXT QUESTION <span aria-hidden="true">↗</span>';
    quizNext.focus();
  }

  function advanceQuiz() {
    if (!quizAnswered) return;
    if (quizResults) {
      begin();
      return;
    }
    if (quizIndex < quizQuestions.length - 1) {
      quizIndex += 1;
      showQuizQuestion();
      return;
    }
    quizResults = true;
    updateTopicButtons();
    quizProgress.textContent = "QUIZ COMPLETE";
    quizQuestionEl.textContent = `You got ${quizCorrect} of ${quizQuestions.length} right!`;
    quizOptions.hidden = true;
    quizFeedback.className = "quiz-feedback correct";
    quizFeedback.textContent = `Quiz bonus: ${quizBonus} points · Game score: ${score - quizBonus} points · Final score: ${score} points.`;
    quizNext.disabled = false;
    quizNext.innerHTML = 'PLAY AGAIN <span aria-hidden="true">↗</span>';
    quizNext.focus();
  }

  function spawnAsteroid() {
    if (!wordDeck.length) {
      wordDeck = shuffled(words);
      if (wordDeck.length > 1 && wordDeck[wordDeck.length - 1].word === lastSpawnedWord) {
        const swapIndex = Math.floor(Math.random() * (wordDeck.length - 1));
        [wordDeck[swapIndex], wordDeck[wordDeck.length - 1]] = [wordDeck[wordDeck.length - 1], wordDeck[swapIndex]];
      }
    }
    const entry = wordDeck.pop();
    lastSpawnedWord = entry.word;
    const size = rand(21, 29);
    const startY = rand(52, height - 48);
    const targetX = 83;
    const targetY = height * .54;
    const dx = targetX - (width + size);
    const dy = targetY - startY;
    const distance = Math.hypot(dx, dy);
    const speed = 17 + Math.min(wave * 1.05, 12) + rand(0, 4);
    asteroids.push({
      id: nextId++, ...entry, x: width + size, y: startY,
      vx: dx / distance * speed, vy: dy / distance * speed,
      size, spin: rand(-.45, .45), angle: rand(0, 6), seed: rand(0, 1000),
      hue: rand(185, 225), wobble: rand(0, 2), rocketsLaunched: 0, rocketHits: 0
    });
    if (!input.value) {
      statusEl.textContent = `${asteroids.length} TARGET${asteroids.length === 1 ? "" : "S"} IN RANGE`;
    }
  }

  function explode(asteroid, success = true) {
    const count = success ? 18 : 8;
    for (let i = 0; i < count; i++) {
      const angle = Math.random() * Math.PI * 2;
      const speed = rand(28, success ? 115 : 60);
      particles.push({
        x: asteroid.x, y: asteroid.y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed,
        life: rand(.3, .7), maxLife: .7, size: rand(1.4, 3.8),
        color: success ? (Math.random() > .45 ? "#8af1e4" : "#ffd384") : "#ff8194"
      });
    }
  }

  function targetFor(value) {
    const lower = value.trim().toLowerCase();
    if (!lower) return null;
    return asteroids.filter(a => a.word.startsWith(lower)).sort((a, b) => a.x - b.x)[0] || null;
  }

  function launchRocket(asteroid) {
    rockets.push({ x: 101, y: height * .54, targetId: asteroid.id, speed: 520, angle: 0 });
    playTone(520 + Math.min(asteroid.rocketsLaunched, 5) * 24, .07, "triangle", .025);
  }

  function handleTyping() {
    const typed = input.value.toLowerCase();
    if (!typed) {
      lockedTargetId = null;
      focusedId = null;
      statusEl.textContent = `${asteroids.length} TARGET${asteroids.length === 1 ? "" : "S"} IN RANGE`;
      statusEl.classList.remove("locked");
      return;
    }

    let target = asteroids.find(asteroid => asteroid.id === lockedTargetId);
    if (!target) {
      lockedTargetId = null;
      target = targetFor(typed);
    }
    if (!target || !target.word.startsWith(typed)) {
      focusedId = target?.id ?? null;
      statusEl.textContent = "NO MATCH — TRY ANOTHER WORD";
      statusEl.classList.remove("locked");
      return;
    }

    lockedTargetId = target.id;
    focusedId = target.id;
    statusEl.classList.add("locked");
    while (target.rocketsLaunched < typed.length) {
      target.rocketsLaunched += 1;
      launchRocket(target);
    }
    statusEl.textContent = typed === target.word
      ? "ALL LETTERS SENT — ROCKETS IN FLIGHT"
      : `ROCKETS AWAY: ${target.rocketsLaunched}/${target.word.length}`;
  }

  function hitAsteroid(asteroid) {
    asteroid.rocketHits += 1;
    for (let i = 0; i < 5; i++) {
      const angle = Math.random() * Math.PI * 2;
      const speed = rand(15, 55);
      particles.push({
        x: asteroid.x, y: asteroid.y, vx: Math.cos(angle) * speed, vy: Math.sin(angle) * speed,
        life: .28, maxLife: .28, size: rand(1.3, 2.8), color: "#8af1e4"
      });
    }
    playTone(790, .08, "sine", .025);
    if (asteroid.rocketHits >= asteroid.word.length) destroyAsteroid(asteroid);
  }

  function destroyAsteroid(asteroid) {
    const index = asteroids.findIndex(item => item.id === asteroid.id);
    if (index === -1) return;
    const [destroyed] = asteroids.splice(index, 1);
    explode(destroyed);
    streak += 1;
    targetsCleared += 1;
    studiedWords.add(destroyed.word);
    timeLeft = Math.min(90, timeLeft + 1);
    score += 25 + Math.min((streak - 1) * 5, 50);
    const nextWave = Math.floor(targetsCleared / 3) + 1;
    if (nextWave > wave) {
      wave = nextWave;
      playTone(660, .25, "triangle", .06);
    } else playTone(680 + Math.min(streak, 8) * 35, .1, "sine", .04);
    showFact(destroyed);
    updateHud();
    input.value = "";
    focusedId = null;
    lockedTargetId = null;
    statusEl.textContent = `${asteroids.length} TARGET${asteroids.length === 1 ? "" : "S"} IN RANGE`;
    statusEl.classList.remove("locked");
  }

  function showFact(asteroid) {
    const fact = asteroid.fact === lastFact ? `Another orbit cleared! ${asteroid.fact}` : asteroid.fact;
    lastFact = asteroid.fact;
    factText.textContent = fact;
    factPaused = true;
    pauseButton.disabled = true;
    input.blur();
    factCard.classList.add("visible");
    factContinue.focus();
  }

  function continueAfterFact() {
    factCard.classList.remove("visible");
    factPaused = false;
    if (active && !paused && !gameOver) {
      pauseButton.disabled = false;
      input.focus();
      lastTime = performance.now();
    }
  }

  function handleEnter() {
    if (factPaused) {
      continueAfterFact();
      return true;
    }
    return false;
  }

  function drawBackground(now) {
    ctx.clearRect(0, 0, width, height);
    const bg = ctx.createLinearGradient(0, 0, width, height);
    bg.addColorStop(0, "#0b142c");
    bg.addColorStop(.55, "#080e20");
    bg.addColorStop(1, "#10152a");
    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, width, height);
    for (const star of stars) {
      const alpha = star.a * (.7 + Math.sin(now * .001 + star.phase) * .3);
      ctx.globalAlpha = alpha;
      ctx.fillStyle = "#d8e6ff";
      ctx.beginPath();
      ctx.arc(star.x, star.y, star.r, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;
    const nebula = ctx.createRadialGradient(width * .67, height * .32, 0, width * .67, height * .32, width * .38);
    nebula.addColorStop(0, "rgba(54,73,137,.12)");
    nebula.addColorStop(1, "rgba(54,73,137,0)");
    ctx.fillStyle = nebula;
    ctx.fillRect(0, 0, width, height);
    if (currentTopicId === "solar") {
      drawOrbit(now);
      drawEarth(now);
    } else if (currentTopicId === "fpga") {
      drawCircuitBoard(now);
      drawChipOrigin(now);
    } else {
      drawNetworkMap(now);
      drawNetworkOrigin(now);
    }
  }

  function drawCircuitBoard(now) {
    ctx.save();
    ctx.strokeStyle = "rgba(90,214,220,.1)";
    ctx.lineWidth = 1;
    for (let row = 0; row < 5; row++) {
      const y = height * (.2 + row * .15);
      const offset = (now * .012 + row * 37) % 70;
      ctx.beginPath();
      ctx.moveTo(132, y);
      ctx.lineTo(220 + offset, y);
      ctx.lineTo(238 + offset, y + 15);
      ctx.lineTo(width, y + 15);
      ctx.stroke();
      ctx.fillStyle = "rgba(102,230,237,.45)";
      ctx.beginPath();
      ctx.arc(220 + offset, y, 2, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }

  function drawChipOrigin(now) {
    const x = 78, y = height * .54, size = 25;
    ctx.save();
    const glow = ctx.createRadialGradient(x, y, size * .5, x, y, size * 2.8);
    glow.addColorStop(0, "rgba(80,224,220,.26)");
    glow.addColorStop(1, "rgba(80,224,220,0)");
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(x, y, size * 2.8, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(102,230,237,.48)";
    ctx.lineWidth = 1;
    for (let i = -1; i <= 1; i++) {
      const pin = i * 10;
      ctx.beginPath();
      ctx.moveTo(x + size * .55, y + pin);
      ctx.lineTo(x + size + 22 + Math.sin(now * .002 + i) * 3, y + pin);
      ctx.stroke();
    }
    ctx.fillStyle = "#14283b";
    ctx.strokeStyle = "#68e5e2";
    ctx.lineWidth = 1.5;
    roundedRect(ctx, x - size * .65, y - size * .65, size * 1.3, size * 1.3, 5);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#b5fff2";
    ctx.font = "7px 'DM Mono', monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("FPGA", x, y);
    ctx.restore();
    ctx.fillStyle = "#7186aa";
    ctx.font = "8px 'DM Mono', monospace";
    ctx.textAlign = "center";
    ctx.fillText("LOGIC FABRIC", x, y + 40);
  }

  function drawNetworkMap(now) {
    ctx.save();
    ctx.strokeStyle = "rgba(92,202,230,.12)";
    ctx.lineWidth = 1;
    const centerY = height * .54;
    for (let row = 0; row < 5; row++) {
      const y = height * (.18 + row * .16);
      const branchX = width * (.34 + (row % 2) * .1);
      ctx.beginPath();
      ctx.moveTo(112, centerY);
      ctx.lineTo(branchX, centerY);
      ctx.lineTo(branchX, y);
      ctx.lineTo(width, y);
      ctx.stroke();
      ctx.fillStyle = "rgba(111,224,242,.5)";
      ctx.beginPath();
      ctx.arc(branchX, y, 2.2, 0, Math.PI * 2);
      ctx.fill();
      const pulseX = branchX + ((now * .035 + row * 37) % Math.max(1, width - branchX));
      ctx.fillStyle = "rgba(140,238,255,.72)";
      ctx.beginPath();
      ctx.arc(pulseX, y, 1.7, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }

  function drawNetworkOrigin(now) {
    const x = 78, y = height * .54;
    ctx.save();
    const glow = ctx.createRadialGradient(x, y, 8, x, y, 76);
    glow.addColorStop(0, "rgba(74,204,238,.3)");
    glow.addColorStop(1, "rgba(74,204,238,0)");
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(x, y, 76, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(117,224,245,.56)";
    ctx.lineWidth = 1;
    for (let port = -1; port <= 1; port++) {
      ctx.beginPath();
      ctx.moveTo(x + 24, y + port * 8);
      ctx.lineTo(x + 40 + Math.sin(now * .002 + port) * 2, y + port * 8);
      ctx.stroke();
    }
    ctx.fillStyle = "#14283b";
    ctx.strokeStyle = "#69d7ed";
    ctx.lineWidth = 1.5;
    roundedRect(ctx, x - 25, y - 17, 50, 34, 6);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = "#b8f5ff";
    for (let port = 0; port < 3; port++) {
      ctx.beginPath();
      ctx.arc(x - 13 + port * 10, y + 8, 1.7, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.font = "7px 'DM Mono', monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("ROUTER", x, y - 3);
    ctx.restore();
    ctx.fillStyle = "#7186aa";
    ctx.font = "8px 'DM Mono', monospace";
    ctx.textAlign = "center";
    ctx.fillText("NETWORK CORE", x, y + 38);
  }

  function drawOrbit(now) {
    ctx.save();
    ctx.translate(78, height * .54);
    ctx.strokeStyle = "rgba(114,159,224,.13)";
    ctx.lineWidth = 1;
    [35, 65, 103].forEach((radius, i) => {
      ctx.beginPath();
      ctx.ellipse(0, 0, radius, radius * .55, -.3, 0, Math.PI * 2);
      ctx.stroke();
      if (i > 0) {
        const angle = now * .00012 * (i % 2 ? 1 : -1) + i * 2;
        const x = Math.cos(angle) * radius;
        const y = Math.sin(angle) * radius * .55;
        ctx.fillStyle = i === 1 ? "#c4a8ff" : "#ffca76";
        ctx.shadowColor = ctx.fillStyle;
        ctx.shadowBlur = 8;
        ctx.beginPath();
        ctx.arc(x, y, i === 1 ? 2 : 2.8, 0, Math.PI * 2);
        ctx.fill();
        ctx.shadowBlur = 0;
      }
    });
    ctx.restore();
  }

  function drawEarth(now) {
    const x = 78, y = height * .54, r = 23;
    ctx.save();
    const glow = ctx.createRadialGradient(x, y, r * .8, x, y, r * 2.6);
    glow.addColorStop(0, "rgba(67,164,255,.25)");
    glow.addColorStop(1, "rgba(67,164,255,0)");
    ctx.fillStyle = glow;
    ctx.beginPath();
    ctx.arc(x, y, r * 2.6, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(121,204,255,.32)";
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.ellipse(x, y, 35, 12, -.3, 0, Math.PI * 2);
    ctx.stroke();
    const earth = ctx.createRadialGradient(x - 9, y - 10, 3, x + 3, y + 3, r);
    earth.addColorStop(0, "#9feaff");
    earth.addColorStop(.38, "#428edb");
    earth.addColorStop(1, "#172f78");
    ctx.fillStyle = earth;
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();
    ctx.save();
    ctx.beginPath();
    ctx.arc(x, y, r - 1, 0, Math.PI * 2);
    ctx.clip();
    ctx.fillStyle = "rgba(119,205,147,.85)";
    ctx.beginPath();
    ctx.ellipse(x - 7, y - 3, 8, 4, -.7 + Math.sin(now * .0002) * .06, 0, Math.PI * 2);
    ctx.fill();
    ctx.beginPath();
    ctx.ellipse(x + 9, y + 8, 7, 3, .4, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
    ctx.restore();
    ctx.fillStyle = "#7186aa";
    ctx.font = "8px 'DM Mono', monospace";
    ctx.textAlign = "center";
    ctx.fillText("EARTH", x, y + 40);
  }

  function drawAsteroid(a, now) {
    const selected = a.id === focusedId;
    const radius = a.size * (1 + Math.sin(now * .004 + a.seed) * .025);
    if (!drawIllustration(a, radius, selected, now)) {
      ctx.save();
      ctx.translate(a.x, a.y);
      ctx.rotate(a.angle);
      ctx.shadowColor = selected ? "#83f2e7" : `hsla(${a.hue}, 70%, 60%, .35)`;
      ctx.shadowBlur = selected ? 20 : 10;
      const points = 10;
      ctx.beginPath();
      for (let i = 0; i < points; i++) {
        const angle = i / points * Math.PI * 2;
        const mod = .78 + .22 * Math.sin(i * 16.3 + a.seed);
        const px = Math.cos(angle) * radius * mod;
        const py = Math.sin(angle) * radius * mod;
        if (!i) ctx.moveTo(px, py); else ctx.lineTo(px, py);
      }
      ctx.closePath();
      const rock = ctx.createRadialGradient(-radius * .35, -radius * .4, 2, 0, 0, radius * 1.3);
      rock.addColorStop(0, selected ? "#416c78" : "#364965");
      rock.addColorStop(1, "#19243a");
      ctx.fillStyle = rock;
      ctx.fill();
      ctx.shadowBlur = 0;
      ctx.strokeStyle = selected ? "rgba(126,242,231,.95)" : "rgba(152,178,214,.55)";
      ctx.lineWidth = selected ? 1.5 : 1;
      ctx.stroke();
      ctx.fillStyle = "rgba(135,157,187,.36)";
      ctx.beginPath();
      ctx.arc(-radius * .22, -radius * .1, radius * .14, 0, Math.PI * 2);
      ctx.arc(radius * .3, radius * .22, radius * .1, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    }

    ctx.font = `${selected ? "600 " : "500 "}12px 'DM Mono', monospace`;
    const textWidth = ctx.measureText(a.word).width;
    const padX = 9, labelHeight = 24;
    const lx = a.x - textWidth / 2 - padX, ly = a.y + radius + 7;
    ctx.fillStyle = selected ? "rgba(26,59,68,.95)" : "rgba(16,25,44,.94)";
    ctx.strokeStyle = selected ? "rgba(113,233,221,.8)" : "rgba(146,169,205,.36)";
    roundedRect(ctx, lx, ly, textWidth + padX * 2, labelHeight, 4);
    ctx.fill();
    ctx.stroke();
    ctx.fillStyle = selected ? "#a3f8e9" : "#d9e2f5";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText(a.word, a.x, ly + labelHeight / 2);
    if (a.rocketHits > 0) {
      const characterWidth = ctx.measureText("M").width;
      const firstCharacterX = a.x - textWidth / 2 + characterWidth / 2;
      ctx.fillStyle = "#8af1e4";
      for (let i = 0; i < a.rocketHits; i++) {
        ctx.fillText(a.word[i], firstCharacterX + i * characterWidth, ly + labelHeight / 2);
      }
    }
    ctx.textBaseline = "alphabetic";
  }

  function drawIllustration(asteroid, radius, selected, now) {
    if (currentTopicId === "fpga") {
      drawFpgaBlock(asteroid, radius, selected);
      return true;
    }
    if (currentTopicId === "network") {
      drawNetworkNode(asteroid, radius, selected);
      return true;
    }
    if (asteroid.word === "saturn") drawSaturn(asteroid, radius, selected);
    else if (asteroid.word === "eclipse") drawEclipse(asteroid, radius, selected, now);
    else if (asteroid.word === "pluto") drawPluto(asteroid, radius, selected);
    else if (asteroid.word === "gravity") drawGravity(asteroid, radius, selected);
    else return false;
    return true;
  }

  function drawFpgaBlock(asteroid, radius, selected) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.rotate(asteroid.angle * .12);
    ctx.strokeStyle = selected ? "rgba(131,242,231,.9)" : "rgba(99,191,212,.62)";
    ctx.lineWidth = 1.5;
    for (let i = -1; i <= 1; i++) {
      const pin = i * radius * .32;
      ctx.beginPath();
      ctx.moveTo(-radius, pin);
      ctx.lineTo(-radius * .72, pin);
      ctx.moveTo(radius * .72, pin);
      ctx.lineTo(radius, pin);
      ctx.moveTo(pin, -radius);
      ctx.lineTo(pin, -radius * .72);
      ctx.moveTo(pin, radius * .72);
      ctx.lineTo(pin, radius);
      ctx.stroke();
    }
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(72,217,222,.46)";
    ctx.shadowBlur = selected ? 18 : 10;
    const chip = ctx.createLinearGradient(-radius, -radius, radius, radius);
    chip.addColorStop(0, "#294c63");
    chip.addColorStop(1, "#12243b");
    ctx.fillStyle = chip;
    ctx.strokeStyle = selected ? "#98fff0" : "#57cbd1";
    roundedRect(ctx, -radius * .72, -radius * .72, radius * 1.44, radius * 1.44, 5);
    ctx.fill();
    ctx.stroke();
    ctx.shadowBlur = 0;
    ctx.strokeStyle = "rgba(123,234,225,.8)";
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(-radius * .34, radius * .3);
    ctx.lineTo(-radius * .34, -radius * .22);
    ctx.lineTo(0, -radius * .22);
    ctx.lineTo(0, radius * .3);
    ctx.moveTo(0, 0);
    ctx.lineTo(radius * .34, 0);
    ctx.lineTo(radius * .34, radius * .3);
    ctx.stroke();
    ctx.fillStyle = "#a9fff0";
    for (const [px, py] of [[-radius * .34, -radius * .22], [0, radius * .3], [radius * .34, radius * .3]]) {
      ctx.beginPath();
      ctx.arc(px, py, 2, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.restore();
  }

  function drawNetworkNode(asteroid, radius, selected) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.rotate(asteroid.angle * .08);
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(87,206,237,.48)";
    ctx.shadowBlur = selected ? 18 : 10;
    const device = ctx.createLinearGradient(-radius, -radius, radius, radius);
    device.addColorStop(0, "#24485e");
    device.addColorStop(1, "#12243b");
    ctx.fillStyle = device;
    ctx.strokeStyle = selected ? "#a5f5ff" : "#62cfe7";
    ctx.lineWidth = 1.5;
    roundedRect(ctx, -radius * .72, -radius * .62, radius * 1.44, radius * 1.24, 6);
    ctx.fill();
    ctx.stroke();
    ctx.shadowBlur = 0;
    ctx.strokeStyle = "rgba(139,234,247,.8)";
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(-radius * .36, 0);
    ctx.lineTo(0, -radius * .28);
    ctx.lineTo(radius * .36, 0);
    ctx.lineTo(0, radius * .28);
    ctx.closePath();
    ctx.stroke();
    ctx.fillStyle = "#b9f5ff";
    for (const [px, py] of [[-radius * .36, 0], [0, -radius * .28], [radius * .36, 0], [0, radius * .28]]) {
      ctx.beginPath();
      ctx.arc(px, py, 2, 0, Math.PI * 2);
      ctx.fill();
    }
    for (let port = -1; port <= 1; port++) {
      ctx.beginPath();
      ctx.moveTo(-radius * .72, port * radius * .3);
      ctx.lineTo(-radius * .9, port * radius * .3);
      ctx.moveTo(radius * .72, port * radius * .3);
      ctx.lineTo(radius * .9, port * radius * .3);
      ctx.stroke();
    }
    ctx.restore();
  }

  function drawSaturn(asteroid, radius, selected) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.rotate(-.28);
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(255,208,139,.55)";
    ctx.shadowBlur = selected ? 18 : 10;
    ctx.strokeStyle = selected ? "rgba(255,226,169,.95)" : "rgba(219,180,120,.8)";
    ctx.lineWidth = radius * .36;
    ctx.beginPath();
    ctx.ellipse(0, 0, radius * 1.62, radius * .58, 0, 0, Math.PI * 2);
    ctx.stroke();
    const planet = ctx.createRadialGradient(-radius * .35, -radius * .42, 2, radius * .12, radius * .1, radius);
    planet.addColorStop(0, "#ffe8b5");
    planet.addColorStop(.55, "#d5a96f");
    planet.addColorStop(1, "#8c5c45");
    ctx.fillStyle = planet;
    ctx.beginPath();
    ctx.arc(0, 0, radius * .82, 0, Math.PI * 2);
    ctx.fill();
    ctx.shadowBlur = 0;
    ctx.strokeStyle = "rgba(123,79,57,.48)";
    ctx.lineWidth = 2;
    for (const offset of [-.24, .12, .38]) {
      ctx.beginPath();
      ctx.ellipse(0, radius * offset, radius * .72, radius * .13, 0, .1, Math.PI - .1);
      ctx.stroke();
    }
    ctx.restore();
  }

  function drawEclipse(asteroid, radius, selected, now) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(255,224,151,.75)";
    ctx.shadowBlur = selected ? 22 : 14;
    const corona = ctx.createRadialGradient(0, 0, radius * .68, 0, 0, radius * 1.5);
    corona.addColorStop(0, "rgba(255,232,174,.95)");
    corona.addColorStop(.72, "rgba(255,196,104,.48)");
    corona.addColorStop(1, "rgba(255,196,104,0)");
    ctx.fillStyle = corona;
    ctx.beginPath();
    ctx.arc(0, 0, radius * 1.5, 0, Math.PI * 2);
    ctx.fill();
    ctx.shadowBlur = 0;
    ctx.strokeStyle = "rgba(255,224,162,.78)";
    ctx.lineWidth = 1.3;
    for (let i = 0; i < 16; i++) {
      const angle = i * Math.PI / 8 + now * .00012;
      const inner = radius * 1.02;
      const outer = radius * (1.2 + (i % 3) * .12);
      ctx.beginPath();
      ctx.moveTo(Math.cos(angle) * inner, Math.sin(angle) * inner);
      ctx.lineTo(Math.cos(angle) * outer, Math.sin(angle) * outer);
      ctx.stroke();
    }
    ctx.fillStyle = "#03050c";
    ctx.strokeStyle = "rgba(33,39,58,.95)";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.arc(0, 0, radius * .82, 0, Math.PI * 2);
    ctx.fill();
    ctx.stroke();
    ctx.restore();
  }

  function drawPluto(asteroid, radius, selected) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(255,190,149,.5)";
    ctx.shadowBlur = selected ? 18 : 10;
    const planet = ctx.createRadialGradient(-radius * .4, -radius * .45, 2, radius * .18, radius * .2, radius);
    planet.addColorStop(0, "#f2c9a7");
    planet.addColorStop(.52, "#bd8068");
    planet.addColorStop(1, "#674653");
    ctx.fillStyle = planet;
    ctx.beginPath();
    ctx.arc(0, 0, radius * .9, 0, Math.PI * 2);
    ctx.fill();
    ctx.shadowBlur = 0;
    ctx.save();
    ctx.beginPath();
    ctx.arc(0, 0, radius * .89, 0, Math.PI * 2);
    ctx.clip();
    ctx.fillStyle = "rgba(255,230,190,.88)";
    ctx.beginPath();
    ctx.moveTo(-radius * .2, -radius * .05);
    ctx.bezierCurveTo(-radius * .65, -radius * .55, -radius * .95, radius * .2, -radius * .35, radius * .38);
    ctx.bezierCurveTo(-radius * .05, radius * .48, radius * .15, radius * .35, radius * .46, radius * .42);
    ctx.bezierCurveTo(radius * .95, radius * .12, radius * .48, -radius * .5, radius * .12, -radius * .15);
    ctx.bezierCurveTo(-radius * .02, -radius * .4, -radius * .13, -radius * .36, -radius * .2, -radius * .05);
    ctx.fill();
    ctx.fillStyle = "rgba(97,61,65,.48)";
    ctx.beginPath();
    ctx.arc(radius * .52, -radius * .43, radius * .09, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
    ctx.restore();
  }

  function drawGravity(asteroid, radius, selected) {
    ctx.save();
    ctx.translate(asteroid.x, asteroid.y);
    ctx.strokeStyle = selected ? "rgba(131,242,231,.55)" : "rgba(144,177,221,.32)";
    ctx.lineWidth = 1;
    for (let i = -1; i <= 1; i++) {
      ctx.beginPath();
      ctx.moveTo(-radius * 1.25, radius * i * .58);
      ctx.quadraticCurveTo(0, radius * i * .15, radius * 1.25, radius * i * .58);
      ctx.stroke();
    }
    ctx.shadowColor = selected ? "#83f2e7" : "rgba(245,103,87,.55)";
    ctx.shadowBlur = selected ? 18 : 9;
    const apple = ctx.createRadialGradient(-radius * .35, -radius * .38, 2, 0, 0, radius);
    apple.addColorStop(0, "#ffb08c");
    apple.addColorStop(.55, "#ed594d");
    apple.addColorStop(1, "#8b293c");
    ctx.fillStyle = apple;
    ctx.beginPath();
    ctx.moveTo(0, -radius * .48);
    ctx.bezierCurveTo(-radius * .35, -radius * .78, -radius * 1.02, -radius * .52, -radius * .84, radius * .12);
    ctx.bezierCurveTo(-radius * .7, radius * .72, -radius * .3, radius * .92, 0, radius * .76);
    ctx.bezierCurveTo(radius * .3, radius * .92, radius * .7, radius * .72, radius * .84, radius * .12);
    ctx.bezierCurveTo(radius * 1.02, -radius * .52, radius * .35, -radius * .78, 0, -radius * .48);
    ctx.fill();
    ctx.shadowBlur = 0;
    ctx.strokeStyle = "#7e5138";
    ctx.lineWidth = 2.5;
    ctx.beginPath();
    ctx.moveTo(0, -radius * .48);
    ctx.quadraticCurveTo(radius * .02, -radius * .8, radius * .22, -radius * .92);
    ctx.stroke();
    ctx.fillStyle = "#77bd78";
    ctx.beginPath();
    ctx.ellipse(radius * .32, -radius * .78, radius * .22, radius * .1, -.4, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  function roundedRect(context, x, y, w, h, r) {
    context.beginPath();
    context.roundRect(x, y, w, h, r);
  }

  function drawParticles(dt) {
    particles = particles.filter(p => p.life > 0);
    for (const p of particles) {
      p.life -= dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vx *= .98;
      p.vy *= .98;
      ctx.globalAlpha = Math.max(0, p.life / p.maxLife);
      ctx.fillStyle = p.color;
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;
  }

  function update(dt, now) {
    if (active && !paused && !factPaused) {
      const oldSeconds = Math.ceil(timeLeft);
      timeLeft = Math.max(0, timeLeft - dt);
      if (Math.ceil(timeLeft) !== oldSeconds) updateTimer();
      if (timeLeft <= 0) finish();
      if (active) {
        elapsed += dt;
        wave = Math.max(wave, Math.floor(targetsCleared / 3) + 1);
        spawnTimer -= dt;
        const interval = Math.max(1.7, 3 - wave * .12);
        const maxAsteroids = Math.min(5 + Math.floor((wave - 1) / 2), 8);
        if (spawnTimer <= 0 && asteroids.length < maxAsteroids) {
          spawnAsteroid();
          spawnTimer = interval;
        }
        for (let i = asteroids.length - 1; i >= 0; i--) {
          const a = asteroids[i];
          a.x += a.vx * dt;
          a.y += a.vy * dt + Math.sin(now * .002 + a.wobble) * 5 * dt;
          a.angle += a.spin * dt;
          if (a.x < 99) {
            explode(a, false);
            asteroids.splice(i, 1);
            rockets = rockets.filter(rocket => rocket.targetId !== a.id);
            if (lockedTargetId === a.id) {
              input.value = "";
              lockedTargetId = null;
              focusedId = null;
              statusEl.classList.remove("locked");
            }
            statusEl.textContent = `${asteroids.length} TARGET${asteroids.length === 1 ? "" : "S"} IN RANGE`;
            lives -= 1;
            streak = 0;
            updateHud();
            playTone(105, .22, "sawtooth", .04);
            if (lives <= 0) {
              finish();
              break;
            }
          }
        }
        if (active) {
          const remainingRockets = [];
          for (const rocket of rockets) {
            const target = asteroids.find(asteroid => asteroid.id === rocket.targetId);
            if (!target) continue;
            const dx = target.x - rocket.x;
            const dy = target.y - rocket.y;
            const distance = Math.hypot(dx, dy);
            const travel = rocket.speed * dt;
            rocket.angle = Math.atan2(dy, dx);
            if (distance <= travel + target.size * .5) {
              hitAsteroid(target);
            } else {
              rocket.x += dx / distance * travel;
              rocket.y += dy / distance * travel;
              remainingRockets.push(rocket);
            }
          }
          rockets = remainingRockets;
        }
      }
    }
    drawBackground(now);
    asteroids.forEach(a => drawAsteroid(a, now));
    drawRockets();
    drawParticles(dt);
    requestAnimationFrame(frame);
  }

  function drawRockets() {
    for (const rocket of rockets) {
      ctx.save();
      ctx.translate(rocket.x, rocket.y);
      ctx.rotate(rocket.angle);
      ctx.shadowColor = "#8af1e4";
      ctx.shadowBlur = 12;
      ctx.strokeStyle = "#ffc96f";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.moveTo(-15, 0);
      ctx.lineTo(-3, 0);
      ctx.stroke();
      ctx.fillStyle = "#b9fff0";
      ctx.beginPath();
      ctx.moveTo(5, 0);
      ctx.lineTo(-2, -3);
      ctx.lineTo(-2, 3);
      ctx.closePath();
      ctx.fill();
      ctx.restore();
    }
  }

  function frame(now) {
    const dt = Math.min((now - lastTime) / 1000, .05);
    lastTime = now;
    update(dt, now);
  }

  input.addEventListener("input", handleTyping);
  input.addEventListener("keydown", event => {
    if (event.key === "Escape") {
      event.preventDefault();
      pause();
    }
  });
  document.addEventListener("keydown", event => {
    if (event.key === "Enter" && handleEnter()) event.preventDefault();
  });
  startButton.addEventListener("click", () => {
    if (paused && !gameOver) {
      paused = false;
      overlay.classList.add("hidden");
      pauseButton.innerHTML = '<span aria-hidden="true">Ⅱ</span> PAUSE';
      input.focus();
      lastTime = performance.now();
    } else begin();
  });
  pauseButton.addEventListener("click", pause);
  quizNext.addEventListener("click", advanceQuiz);
  for (const button of topicButtons) {
    button.addEventListener("click", () => selectTopic(button.dataset.topic));
  }
  soundToggle.addEventListener("click", () => {
    audioOn = !audioOn;
    soundLabel.textContent = audioOn ? "SOUND ON" : "SOUND OFF";
    soundToggle.setAttribute("aria-label", audioOn ? "Turn sound off" : "Turn sound on");
    if (audioOn) playTone(440, .1);
  });
  factContinue.addEventListener("click", continueAfterFact);
  canvas.addEventListener("pointerdown", () => { if (active && !paused) input.focus(); });
  new ResizeObserver(resize).observe(canvas);
  resize();
  selectTopic(currentTopicId);
  updateHud();
  lastTime = performance.now();
  requestAnimationFrame(frame);
})();
