(() => {
  const canvas = document.querySelector("#arena");
  const ctx = canvas.getContext("2d");
  const p1HealthEl = document.querySelector("#p1Health");
  const p2HealthEl = document.querySelector("#p2Health");
  const p1WeaponEl = document.querySelector("#p1Weapon");
  const p2WeaponEl = document.querySelector("#p2Weapon");
  const challengeTimerEl = document.querySelector("#challengeTimer");
  const matchTimerEl = document.querySelector("#matchTimer");
  const roundLabelEl = document.querySelector("#roundLabel");
  const announcementEl = document.querySelector("#announcement");
  const quizModal = document.querySelector("#quizModal");
  const quizQuestion = document.querySelector("#quizQuestion");
  const quizChoices = document.querySelector("#quizChoices");
  const quizCountdown = document.querySelector("#quizCountdown");
  const startModal = document.querySelector("#startModal");
  const startButton = document.querySelector("#startButton");

  const questions = [
    ["Which device forwards IP packets between different networks?", ["Switch", "Router", "Repeater"], 1],
    ["How many bits are in an IPv4 address?", ["32", "64", "128"], 0],
    ["What does a subnet mask identify?", ["Network and host portions", "A MAC vendor", "A TCP process"], 0],
    ["Which protocol resolves an IPv4 address to a MAC address?", ["DNS", "ARP", "DHCP"], 1],
    ["What does a DNS server translate?", ["Names to IP addresses", "MAC to VLAN", "TCP to UDP"], 0],
    ["Which port does standard HTTP commonly use?", ["20", "80", "443"], 1],
    ["Which port does standard HTTPS commonly use?", ["22", "53", "443"], 2],
    ["What does TCP provide?", ["Unreliable broadcast", "Reliable ordered delivery", "Physical addressing"], 1],
    ["Which layer is IP associated with in the OSI model?", ["Layer 2", "Layer 3", "Layer 7"], 1],
    ["What is the purpose of a VLAN?", ["Separate broadcast domains", "Convert fiber to copper", "Encrypt DNS"], 0],
    ["What does DHCP assign to a host?", ["Network configuration", "Switch firmware", "Encryption keys only"], 0],
    ["Which cable standard can carry both data and electric power?", ["PoE", "ARP", "NAT"], 0],
    ["What does NAT change?", ["IP address information", "Light intensity", "Radio frequency"], 0],
    ["Which protocol is commonly used to transfer web pages securely?", ["HTTPS", "FTP", "TFTP"], 0],
    ["What is a default gateway?", ["Router for other networks", "Local DNS server", "Primary cable"], 0],
    ["Which service translates domain names?", ["DNS", "DHCP", "ARP"], 0],
    ["What does a switch mainly learn for forwarding frames?", ["MAC addresses", "Domain names", "User passwords"], 0],
    ["How many bits are in an IPv6 address?", ["32", "64", "128"], 2],
    ["Which protocol provides dynamic routing using link-state data?", ["OSPF", "FTP", "SMTP"], 0],
    ["What does a firewall primarily filter?", ["Network traffic", "DNS names only", "Hard disk data"], 0],
    ["Which protocol carries a ping command?", ["ICMP", "HTTP", "SMTP"], 0],
    ["What is a trunk link used for?", ["Carry multiple VLANs", "Supply PoE only", "Store routing tables"], 0]
  ];

  const keys = new Set();
  const weapons = {
    fists: { name: "FISTS", range: 74, damage: 6, heavyDamage: 12, knockback: 8, color: "#e7efff" },
    sword: { name: "SWORD", range: 118, damage: 9, heavyDamage: 16, knockback: 12, color: "#70ebff" },
    spear: { name: "SPEAR", range: 150, damage: 7, heavyDamage: 14, knockback: 10, color: "#ffd36a" },
    hammer: { name: "HAMMER", range: 105, damage: 12, heavyDamage: 21, knockback: 18, color: "#ff8c73" }
  };

  const ground = 528;
  const platformData = [
    { x: 0, y: ground, w: 1100, h: 92 },
    { x: 185, y: 410, w: 245, h: 18 },
    { x: 670, y: 410, w: 245, h: 18 },
    { x: 430, y: 300, w: 240, h: 18 }
  ];

  let running = false;
  let quizActive = false;
  let lastTime = 0;
  let challengeElapsed = 0;
  let matchElapsed = 0;
  let round = 1;
  let quizRemaining = 10;
  const matchDuration = 90;
  const questionMarks = [0, 30, 60];
  let questionIndex = 0;
  let announcementTimeout;
  let knockoutCount = 0;

  const p1 = createFighter(1, 270, 420, "#58d7ec", "#126b82");
  const p2 = createFighter(2, 830, 420, "#ff5d9e", "#8d315d");

  function createFighter(id, x, y, color, darkColor) {
    return {
      id, x, y, vx: 0, vy: 0, w: 54, h: 74,
      color, darkColor, health: 100, weapon: "fists",
      facing: id === 1 ? 1 : -1, grounded: false,
      attackCooldown: 0, heavyCooldown: 0, hitFlash: 0,
      winCount: 0
    };
  }

  function resetFighter(fighter) {
    fighter.x = fighter.id === 1 ? 270 : 830;
    fighter.y = 420;
    fighter.vx = 0;
    fighter.vy = 0;
    fighter.health = 100;
  }

  function formatTime(seconds) {
    const minutes = Math.floor(seconds / 60);
    const secs = Math.floor(seconds % 60);
    return `${String(minutes).padStart(2, "0")}:${String(secs).padStart(2, "0")}`;
  }

  function showAnnouncement(text, duration = 1400) {
    clearTimeout(announcementTimeout);
    announcementEl.textContent = text;
    announcementEl.hidden = false;
    announcementTimeout = setTimeout(() => { announcementEl.hidden = true; }, duration);
  }

  function updateHud() {
    p1HealthEl.style.width = `${Math.max(0, p1.health)}%`;
    p2HealthEl.style.width = `${Math.max(0, p2.health)}%`;
    p1WeaponEl.textContent = weapons[p1.weapon].name;
    p2WeaponEl.textContent = weapons[p2.weapon].name;
  }

  function rectOverlap(a, b) {
    return a.x < b.x + b.w && a.x + a.w > b.x && a.y < b.y + b.h && a.y + a.h > b.y;
  }

  function updateFighter(fighter, controls, dt) {
    if (fighter.attackCooldown > 0) fighter.attackCooldown -= dt;
    if (fighter.heavyCooldown > 0) fighter.heavyCooldown -= dt;
    if (fighter.hitFlash > 0) fighter.hitFlash -= dt;

    const left = keys.has(controls.left);
    const right = keys.has(controls.right);
    let direction = 0;
    if (left) direction -= 1;
    if (right) direction += 1;
    if (direction) {
      fighter.vx += direction * 1800 * dt;
      fighter.facing = direction;
    } else {
      fighter.vx *= Math.pow(0.0008, dt);
    }
    fighter.vx = Math.max(-290, Math.min(290, fighter.vx));

    if (keys.has(controls.jump) && fighter.grounded) {
      fighter.vy = -650;
      fighter.grounded = false;
      keys.delete(controls.jump);
    }

    fighter.vy += 1450 * dt;
    fighter.x += fighter.vx * dt;
    fighter.y += fighter.vy * dt;
    fighter.grounded = false;

    for (const platform of platformData) {
      if (fighter.vy >= 0 &&
          fighter.x + fighter.w > platform.x &&
          fighter.x < platform.x + platform.w &&
          fighter.y + fighter.h >= platform.y &&
          fighter.y + fighter.h - fighter.vy * dt <= platform.y + 8) {
        fighter.y = platform.y - fighter.h;
        fighter.vy = 0;
        fighter.grounded = true;
      }
    }

    if (fighter.x < -30) fighter.x = -30;
    if (fighter.x + fighter.w > canvas.width + 30) fighter.x = canvas.width + 30 - fighter.w;
  }

  function attack(attacker, target, heavy) {
    if (heavy && attacker.heavyCooldown > 0) return;
    if (!heavy && attacker.attackCooldown > 0) return;

    const weapon = weapons[attacker.weapon];
    if (heavy) attacker.heavyCooldown = 0.62;
    else attacker.attackCooldown = 0.34;

    const hitX = attacker.facing > 0 ? attacker.x + attacker.w : attacker.x - weapon.range;
    const hitWidth = weapon.range;
    const attackBox = {
      x: hitX,
      y: attacker.y + 10,
      w: hitWidth,
      h: attacker.h - 8
    };

    if (rectOverlap(attackBox, target)) {
      const damage = heavy ? weapon.heavyDamage : weapon.damage;
      target.health -= damage;
      target.hitFlash = 0.12;
      target.vx = attacker.facing * (heavy ? weapon.knockback * 34 : weapon.knockback * 24);
      target.vy = heavy ? -300 : -170;
      showAnnouncement(`${heavy ? "HEAVY" : "LIGHT"} HIT // ${damage} DAMAGE`, 550);
    }
  }

  function checkKnockouts() {
    for (const fighter of [p1, p2]) {
      const fell = fighter.y > canvas.height + 70 || fighter.health <= 0;
      if (!fell) continue;
      knockoutCount++;
      const winner = fighter.id === 1 ? p2 : p1;
      winner.winCount++;
      showAnnouncement(`PLAYER ${winner.id} WINS ROUND ${round}`, 2400);
      running = false;
      setTimeout(() => {
        round++;
        roundLabelEl.textContent = `ROUND ${round}`;
        resetFighter(p1);
        resetFighter(p2);
        p1.weapon = "fists";
        p2.weapon = "fists";
        challengeElapsed = 0;
        matchElapsed = 0;
        questionIndex = 0;
        challengeTimerEl.textContent = "00:30";
        matchTimerEl.textContent = "01:30";
        running = true;
        updateHud();
        openQuiz();
      }, 2500);
      break;
    }
  }

  function endTimedMatch() {
    running = false;
    const winner = p1.health === p2.health ? null : p1.health > p2.health ? p1 : p2;
    if (winner) showAnnouncement(`PLAYER ${winner.id} WINS THE MATCH`, 5000);
    else showAnnouncement("MATCH DRAW", 5000);
  }

  function openQuiz() {
    if (!running || quizActive) return;
    quizActive = true;
    questionIndex++;
    quizRemaining = 10;
    challengeElapsed = 0;
    quizCountdown.textContent = "10";
    const [question, choices, answer] = questions[Math.floor(Math.random() * questions.length)];
    quizQuestion.textContent = question;
    quizChoices.replaceChildren();

    choices.forEach((choice, index) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "quiz-choice";
      button.textContent = `${index + 1}. ${choice}`;
      button.addEventListener("click", () => {
        quizAnswerHandler?.finishAnswer(1, index);
      });
      quizChoices.append(button);
    });

    quizModal.hidden = false;
    const answered = { 1: false, 2: false };
    let closing = false;

    const closeQuiz = () => {
      if (closing) return;
      closing = true;
      setTimeout(() => {
        quizModal.hidden = true;
        quizActive = false;
        challengeElapsed = 0;
        quizAnswerHandler = null;
        if (matchElapsed >= matchDuration) endTimedMatch();
      }, 900);
    };

    const finishAnswer = (player, choiceIndex) => {
      if (closing || answered[player]) return;
      answered[player] = true;
      const buttons = [...quizChoices.querySelectorAll(".quiz-choice")];
      if (choiceIndex === answer) buttons[choiceIndex].classList.add("correct");
      else buttons[choiceIndex].classList.add("incorrect");
      if (choiceIndex !== answer) buttons[answer].classList.add("correct");

      const correct = choiceIndex === answer;
      const fighter = player === 1 ? p1 : p2;
      if (correct) {
        const earned = ["sword", "spear", "hammer"][Math.floor(Math.random() * 3)];
        fighter.weapon = earned;
        showAnnouncement(`P${player} CORRECT // ${weapons[earned].name} EARNED`, 1400);
      } else {
        fighter.weapon = "fists";
        showAnnouncement(`P${player} WRONG // WEAPON LOST`, 1400);
      }
      updateHud();
      if (answered[1] && answered[2]) closeQuiz();
    };

    quizAnswerHandler = { finishAnswer, closeQuiz, answered };
  }

  let quizAnswerHandler = null;

  function drawBackground() {
    ctx.clearRect(0, 0, canvas.width, canvas.height);
    const gradient = ctx.createLinearGradient(0, 0, 0, canvas.height);
    gradient.addColorStop(0, "#111a35");
    gradient.addColorStop(0.62, "#0b1428");
    gradient.addColorStop(1, "#080d18");
    ctx.fillStyle = gradient;
    ctx.fillRect(0, 0, canvas.width, canvas.height);

    ctx.fillStyle = "rgba(109, 155, 226, .12)";
    for (let i = 0; i < 55; i++) {
      const x = (i * 83 + 31) % canvas.width;
      const y = (i * 47 + 19) % 400;
      ctx.fillRect(x, y, i % 3 === 0 ? 2 : 1, i % 3 === 0 ? 2 : 1);
    }

    ctx.strokeStyle = "rgba(99, 133, 192, .09)";
    ctx.lineWidth = 1;
    for (let x = 0; x < canvas.width; x += 55) {
      ctx.beginPath(); ctx.moveTo(x, 0); ctx.lineTo(x, canvas.height); ctx.stroke();
    }
    for (let y = 0; y < canvas.height; y += 55) {
      ctx.beginPath(); ctx.moveTo(0, y); ctx.lineTo(canvas.width, y); ctx.stroke();
    }

    platformData.forEach((platform, index) => {
      ctx.fillStyle = index === 0 ? "#1a2742" : "#18243b";
      ctx.fillRect(platform.x, platform.y, platform.w, platform.h);
      ctx.fillStyle = index === 0 ? "#536783" : "#6681a7";
      ctx.fillRect(platform.x, platform.y, platform.w, 4);
      ctx.fillStyle = "rgba(82, 112, 157, .18)";
      ctx.fillRect(platform.x, platform.y + 7, platform.w, 4);
    });

    ctx.strokeStyle = "rgba(88, 215, 236, .08)";
    ctx.beginPath();
    ctx.moveTo(550, 160);
    ctx.lineTo(550, 300);
    ctx.stroke();
  }

  function drawFighter(fighter) {
    ctx.save();
    ctx.translate(fighter.x + fighter.w / 2, fighter.y + fighter.h / 2);
    ctx.scale(fighter.facing, 1);
    ctx.shadowColor = fighter.color;
    ctx.shadowBlur = fighter.hitFlash > 0 ? 28 : 12;

    ctx.fillStyle = fighter.hitFlash > 0 ? "#ffffff" : fighter.darkColor;
    ctx.fillRect(-22, -35, 44, 70);
    ctx.fillStyle = fighter.color;
    ctx.fillRect(-18, -31, 36, 28);
    ctx.fillStyle = "#eef6ff";
    ctx.fillRect(-12, -25, 24, 5);

    ctx.strokeStyle = fighter.color;
    ctx.lineWidth = 7;
    ctx.beginPath();
    ctx.moveTo(-12, 30);
    ctx.lineTo(-16, 42);
    ctx.moveTo(12, 30);
    ctx.lineTo(16, 42);
    ctx.stroke();

    const weapon = weapons[fighter.weapon];
    ctx.strokeStyle = weapon.color;
    ctx.lineWidth = fighter.weapon === "hammer" ? 8 : 5;
    ctx.beginPath();
    ctx.moveTo(14, 0);
    ctx.lineTo(fighter.weapon === "fists" ? 34 : 54, -8);
    ctx.stroke();
    if (fighter.weapon === "hammer") {
      ctx.fillStyle = weapon.color;
      ctx.fillRect(45, -23, 22, 28);
    } else if (fighter.weapon === "spear") {
      ctx.fillStyle = "#f4f7ff";
      ctx.beginPath();
      ctx.moveTo(58, -11);
      ctx.lineTo(72, -8);
      ctx.lineTo(58, -5);
      ctx.fill();
    } else if (fighter.weapon === "sword") {
      ctx.fillStyle = weapon.color;
      ctx.fillRect(48, -11, 28, 5);
    }

    ctx.restore();
  }

  function draw() {
    drawBackground();
    drawFighter(p1);
    drawFighter(p2);
  }

  function loop(timestamp) {
    const dt = Math.min((timestamp - lastTime) / 1000 || 0, 0.033);
    lastTime = timestamp;

    if (running && quizActive) {
      quizRemaining -= dt;
      quizCountdown.textContent = quizRemaining > 0 ? String(Math.ceil(quizRemaining)).padStart(2, "0") : "00";
      if (quizRemaining <= 0 && quizAnswerHandler) {
        for (const player of [1, 2]) {
          if (!quizAnswerHandler.answered[player]) {
            const fighter = player === 1 ? p1 : p2;
            fighter.weapon = "fists";
            showAnnouncement(`P${player} TIMEOUT // WEAPON LOST`, 1400);
          }
        }
        updateHud();
        quizAnswerHandler.closeQuiz();
      }
      matchTimerEl.textContent = formatTime(Math.max(0, matchDuration - matchElapsed));
    } else if (running && !quizActive) {
      matchElapsed = Math.min(matchDuration, matchElapsed + dt);
      challengeElapsed += dt;
      const remainingMatch = Math.max(0, matchDuration - matchElapsed);
      matchTimerEl.textContent = formatTime(remainingMatch);

      if (matchElapsed >= matchDuration) {
        endTimedMatch();
        draw();
        requestAnimationFrame(loop);
        return;
      }

      const nextQuestionAt = questionMarks[questionIndex];
      if (nextQuestionAt !== undefined) {
        const untilChallenge = Math.max(0, nextQuestionAt - matchElapsed);
        challengeTimerEl.textContent = formatTime(untilChallenge);
        if (matchElapsed >= nextQuestionAt) {
          openQuiz();
          draw();
          requestAnimationFrame(loop);
          return;
        }
      } else {
        challengeTimerEl.textContent = "DONE";
      }

      updateFighter(p1, { left: "KeyA", right: "KeyD", jump: "KeyW" }, dt);
      updateFighter(p2, { left: "ArrowLeft", right: "ArrowRight", jump: "ArrowUp" }, dt);

      if (keys.has("KeyF")) attack(p1, p2, false);
      if (keys.has("KeyG")) attack(p1, p2, true);
      if (keys.has("KeyK")) attack(p2, p1, false);
      if (keys.has("KeyL")) attack(p2, p1, true);

      checkKnockouts();
      updateHud();
    }

    draw();
    requestAnimationFrame(loop);
  }

  window.addEventListener("keydown", (event) => {
    if (quizActive && quizAnswerHandler) {
      const p1Keys = { KeyZ: 0, KeyX: 1, KeyC: 2 };
      const p2Keys = { Digit1: 0, Digit2: 1, Digit3: 2 };
      if (p1Keys[event.code] !== undefined) quizAnswerHandler.finishAnswer(1, p1Keys[event.code]);
      if (p2Keys[event.code] !== undefined) quizAnswerHandler.finishAnswer(2, p2Keys[event.code]);
      return;
    }
    if (["KeyA", "KeyD", "KeyW", "KeyF", "KeyG", "KeyK", "KeyL", "ArrowLeft", "ArrowRight", "ArrowUp"].includes(event.code)) {
      event.preventDefault();
    }
    keys.add(event.code);
  });

  window.addEventListener("keyup", (event) => keys.delete(event.code));

  startButton.addEventListener("click", () => {
    startModal.hidden = true;
    running = true;
    lastTime = performance.now();
    openQuiz();
  });

  updateHud();
  requestAnimationFrame(loop);
})();
