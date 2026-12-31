
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>STICK FRIEND - Mac Edition</title>

<style>
* { box-sizing: border-box; }

body {
  margin: 0;
  overflow: hidden;
  font-family: Arial, sans-serif;
  background: #111722;
  color: white;
}

header {
  height: 48px;
  background: #172438;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 16px;
  border-bottom: 1px solid #45536a;
}

header h1 {
  color: #80c8ff;
  font-size: 18px;
  margin: 0;
}

#status {
  font-size: 12px;
  color: #b5c9df;
}

#stage {
  position: relative;
  height: calc(100vh - 94px);
  overflow: hidden;
  background:
    radial-gradient(circle at 70% 20%, #30415e, transparent 45%),
    linear-gradient(145deg, #172438, #111722);
}

#scene {
  display: block;
  width: 100%;
  height: 100%;
}

#speech {
  position: absolute;
  display: none;
  background: white;
  color: black;
  padding: 8px 12px;
  border: 1px solid #9aa6b5;
  border-radius: 12px;
  font-size: 13px;
  max-width: 230px;
  pointer-events: none;
  z-index: 4;
  box-shadow: 0 3px 12px #0005;
}

#characterName {
  position: absolute;
  pointer-events: none;
  font-size: 14px;
  font-weight: bold;
  color: white;
  text-shadow: 1px 2px 4px black;
  text-align: center;
  transform: translateX(-50%);
  z-index: 3;
}

#introCaption {
  position: absolute;
  top: 16px;
  left: 50%;
  transform: translateX(-50%);
  background: #07111dcc;
  border: 1px solid #536b8d;
  border-radius: 7px;
  padding: 9px 17px;
  font-size: 13px;
  color: #a9d6ff;
  pointer-events: none;
  text-align: center;
}

#contextMenu {
  display: none;
  position: absolute;
  z-index: 20;
  width: 280px;
  max-height: 85%;
  overflow-y: auto;
  padding: 10px;
  color: #172033;
  background: #f5f7fa;
  border: 1px solid #a9b4c4;
  border-radius: 8px;
  box-shadow: 0 8px 28px #0009;
}

#contextMenu.open {
  display: block;
}

#contextMenu h3 {
  font-size: 14px;
  margin: 4px 4px 10px;
}

.menuButton {
  display: block;
  width: 100%;
  text-align: left;
  padding: 8px;
  border: 0;
  background: transparent;
  color: #15223a;
  border-radius: 4px;
  cursor: pointer;
}

.menuButton:hover {
  background: #d8e9ff;
}

.menuSection {
  border-top: 1px solid #d4dbe5;
  margin-top: 8px;
  padding-top: 8px;
}

.menuLabel {
  display: block;
  font-size: 11px;
  color: #536174;
  margin: 6px 3px 4px;
}

#contextMenu select,
#contextMenu input[type=text] {
  width: 100%;
  padding: 7px;
  border: 1px solid #b6c2d2;
  border-radius: 5px;
  background: white;
  color: #172033;
}

#contextMenu input[type=color] {
  width: 100%;
  height: 34px;
}

#contextMenu label {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 7px 2px;
  font-size: 12px;
}

.powerGrid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 5px;
}

.powerButton {
  padding: 7px;
  border: 1px solid #aebacd;
  background: #e8edf5;
  color: #172033;
  border-radius: 5px;
  cursor: pointer;
}

.powerButton.active {
  background: #277bc0;
  color: white;
}

footer {
  height: 46px;
  background: #172438;
  border-top: 1px solid #45536a;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 9px;
  flex-wrap: wrap;
}

footer button {
  background: #293c56;
  color: white;
  border: 1px solid #60718b;
  border-radius: 5px;
  padding: 7px 12px;
  cursor: pointer;
}

footer button:hover {
  background: #365477;
}

#speechToggle.active {
  background: #247d4c;
}

@media(max-width:500px) {
  header h1 { font-size: 15px; }
  #contextMenu { width: 255px; }
  footer button { padding: 6px 8px; font-size: 11px; }
}
</style>
</head>

<body>

<header>
  <h1>✳ STICK FRIEND — MAC EDITION</h1>
  <span id="status">Starting Victim...</span>
</header>

<main id="stage">

  <canvas id="scene"></canvas>

  <div id="introCaption">A new Stick Friend is being created...</div>

  <div id="speech"></div>
  <div id="characterName">Victim</div>

  <!-- RIGHT CLICK SETTINGS -->

  <div id="contextMenu">

    <h3 id="menuTitle">STICK FRIEND — Victim</h3>

    <button class="menuButton" id="inspectButton">
      🔍 Inspect / Settings
    </button>

    <button class="menuButton" id="renameButton">
      ✏️ Rename Symbol
    </button>

    <button class="menuButton" id="chatButton">
      💬 Text / Speech with it
    </button>

    <div class="menuSection">
      <label class="menuLabel">BRAIN SETTINGS</label>
      <select id="brainSelect">
        <option value="none">No Brain</option>
        <option value="regular" selected>Regular</option>
        <option value="smart">Brain 3 — Smart (Local)</option>
      </select>

      <label class="menuLabel">PERSONALITY</label>
      <select id="personalitySelect">
        <option value="friendly">Friendly</option>
        <option value="evil">Evil (Playful Rival)</option>
      </select>

      <label class="menuLabel">TEXT CAPITALIZATION</label>
      <select id="textSelect">
        <option value="sentence">Sentence case</option>
        <option value="title">Every Word Capitalized</option>
        <option value="upper">ALL CAPS</option>
        <option value="lower">lowercase</option>
      </select>

      <label>
        <input type="checkbox" id="voiceCheck">
        Enable Text to Speech
      </label>
    </div>

    <div class="menuSection">
      <label class="menuLabel">RGB CHARACTER COLOR</label>
      <input type="color" id="mainColor" value="#000000">

      <label class="menuLabel">POWER MAIN COLOR</label>
      <input type="color" id="powerColor" value="#ff9500">

      <label class="menuLabel">POWER OUTLINE COLOR</label>
      <input type="color" id="outlineColor" value="#ff0000">
    </div>

    <div class="menuSection">
      <label class="menuLabel">POWER SETTINGS</label>
      <div class="powerGrid">
        <button class="powerButton" data-power="Speed">Speed</button>
        <button class="powerButton" data-power="Jump">Jump</button>
        <button class="powerButton" data-power="Glow">Glow</button>
        <button class="powerButton" data-power="Shield">Shield</button>
        <button class="powerButton" data-power="Sparkles">Sparkles</button>
        <button class="powerButton" data-power="Wave">Wave</button>
      </div>
    </div>

    <div class="menuSection">
      <button class="menuButton" id="symbolButton">
        Convert to Symbol
      </button>

      <button class="menuButton" id="pauseButton">
        Pause Walking
      </button>

      <button class="menuButton" id="resetButton">
        Restart Introduction
      </button>

      <button class="menuButton" id="closeMenu">
        Close Menu
      </button>
    </div>

  </div>
</main>

<footer>
  <button id="speechToggle">Enable Voice</button>
  <button id="centerButton">Bring Victim Back</button>
  <button id="restartButton">Replay Introduction</button>
</footer>

<script>
"use strict";

// ========================================
// STICK FRIEND — FIREFOX MAC EDITION
// ========================================

const canvas = document.getElementById("scene");
const ctx = canvas.getContext("2d");
const stage = document.getElementById("stage");

const menu = document.getElementById("contextMenu");
const speechBox = document.getElementById("speech");
const caption = document.getElementById("introCaption");

const nameElement = document.getElementById("characterName");
const statusElement = document.getElementById("status");

// ========================================
// DEFAULT CHARACTER
// ========================================

const saved = (() => {
  try {
    return JSON.parse(
      localStorage.getItem("stickFriendSettings") || "null"
    );
  } catch {
    return null;
  }
})();

const buddy = {
  name: saved?.name || "Victim",
  color: saved?.color || "#000000",
  powerColor: saved?.powerColor || "#ff9500",
  outlineColor: saved?.outlineColor || "#ff0000",

  brain: saved?.brain || "regular",
  personality: saved?.personality || "friendly",
  textStyle: saved?.textStyle || "sentence",

  voice: saved?.voice === true,
  powers: new Set(saved?.powers || []),

  paused: false,
  facingLeft: false,

  x: 0,
  y: 0,

  velocity: 65,
  phase: 0,

  pointerX: -1000,
  pointerY: -1000,

  introStart: performance.now(),
  introComplete: false,

  bubble: "",
  bubbleUntil: 0
};

function saveBuddy() {
  try {
    localStorage.setItem(
      "stickFriendSettings",
      JSON.stringify({
        name: buddy.name,
        color: buddy.color,
        powerColor: buddy.powerColor,
        outlineColor: buddy.outlineColor,
        brain: buddy.brain,
        personality: buddy.personality,
        textStyle: buddy.textStyle,
        voice: buddy.voice,
        powers: [...buddy.powers]
      })
    );
  } catch (error) {
    console.warn("Settings could not be saved.", error);
  }
}

// ========================================
// CANVAS SIZE
// ========================================

let width = 0;
let height = 0;

function resizeCanvas() {
  const rect = stage.getBoundingClientRect();
  const dpr = Math.min(window.devicePixelRatio || 1, 2);

  width = rect.width;
  height = rect.height;

  canvas.width = Math.round(width * dpr);
  canvas.height = Math.round(height * dpr);

  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);

  if (buddy.x === 0) {
    buddy.x = width / 2;
  }

  buddy.y = height - 36;
}

window.addEventListener("resize", resizeCanvas);
resizeCanvas();

// ========================================
// INTRODUCTION DRAWING HELPERS
// ========================================

function clamp(value, min = 0, max = 1) {
  return Math.max(min, Math.min(max, value));
}

function ease(value) {
  const p = clamp(value);
  return p * p * (3 - 2 * p);
}

function progress(time, start, duration) {
  return ease((time - start) / duration);
}

function line(x1, y1, x2, y2, amount, color, thickness) {
  const p = clamp(amount);

  ctx.beginPath();
  ctx.moveTo(x1, y1);
  ctx.lineTo(
    x1 + (x2 - x1) * p,
    y1 + (y2 - y1) * p
  );

  ctx.strokeStyle = color;
  ctx.lineWidth = thickness;
  ctx.lineCap = "round";
  ctx.stroke();
}

// ========================================
// CHARACTER INTRODUCTION
// ========================================

function drawCharacter(time) {
  const cx = buddy.x;
  const baseY = buddy.y;

  const color = buddy.color;
  const jump = buddy.powers.has("Jump")
    ? Math.sin(buddy.phase * 2) * 5
    : 0;

  const headX = cx;
  const headY = baseY - 175;
  const radius = 18;

  // INTRO STAGES

  const headProgress = progress(time, 0, 1.1);
  const bodyProgress = progress(time, 1.1, 0.9);
  const armProgress = progress(time, 2.0, 1.2);
  const legProgress = progress(time, 3.2, 1.4);

  // ======================================
  // POWER EFFECTS
  // ======================================

  if (time >= 4.6 && buddy.powers.has("Glow")) {
    ctx.beginPath();
    ctx.arc(cx, baseY - 100, 65, 0, Math.PI * 2);
    ctx.fillStyle = buddy.powerColor + "40";
    ctx.fill();
  }

  if (time >= 4.6 && buddy.powers.has("Shield")) {
    ctx.beginPath();
    ctx.ellipse(cx, baseY - 110, 58, 86, 0, 0, Math.PI * 2);
    ctx.strokeStyle = buddy.outlineColor;
    ctx.lineWidth = 3;
    ctx.stroke();
  }

  // ======================================
  // 1. HEAD — HOLLOW CIRCLE
  // ======================================

  if (headProgress > 0) {
    ctx.beginPath();
    ctx.arc(
      headX,
      headY - jump,
      radius,
      -Math.PI / 2,
      -Math.PI / 2 + Math.PI * 2 * headProgress
    );

    ctx.strokeStyle = color;
    ctx.lineWidth = 6;
    ctx.lineCap = "round";
    ctx.stroke();
  }

  // ======================================
  // 2. TORSO — NO NECK
  // ======================================

  if (bodyProgress > 0) {
    // Starts directly at the bottom of the head.
    line(
      cx,
      headY + radius - jump,
      cx,
      baseY - 70 - jump,
      bodyProgress,
      color,
      7
    );
  }

  // ======================================
  // 3. ARMS — STRAIGHTENING
  // ======================================

  if (armProgress > 0) {
    const shoulderY = baseY - 125 - jump;

    const leftEnd = {
      x: cx - 34,
      y: baseY - 98 - jump
    };

    const rightEnd = {
      x: cx + 34,
      y: baseY - 98 - jump
    };

    const straighten = ease(armProgress);

    [-1, 1].forEach(side => {
      const end = side < 0 ? leftEnd : rightEnd;

      const elbow = {
        x: cx + side * (8 + 9 * straighten),
        y: shoulderY + 8 + 10 * (1 - straighten)
      };

      line(
        cx,
        shoulderY,
        elbow.x,
        elbow.y,
        armProgress,
        color,
        6
      );

      line(
        elbow.x,
        elbow.y,
        end.x,
        end.y,
        armProgress,
        color,
        6
      );
    });
  }

  // ======================================
  // 4. LEGS — STRAIGHTENING
  // ======================================

  if (legProgress > 0) {
    const hipY = baseY - 70 - jump;
    const straighten = ease(legProgress);

    [-1, 1].forEach(side => {
      const footX = cx + side * (30 + Math.sin(buddy.phase) * 5);
      const footY = baseY - jump;

      const knee = {
        x: cx + side * (13 + 4 * straighten),
        y: hipY + 25 + 5 * (1 - straighten)
      };

      line(
        cx,
        hipY,
        knee.x,
        knee.y,
        legProgress,
        color,
        6
      );

      line(
        knee.x,
        knee.y,
        footX,
        footY,
        legProgress,
        color,
        6
      );
    });
  }

  // ======================================
  // 5. EYES
  // ======================================

  if (headProgress >= 0.99) {
    [-7, 7].forEach(eye => {
      ctx.beginPath();
      ctx.arc(
        headX + eye + buddy.lookX,
        headY - jump,
        2,
        0,
        Math.PI * 2
      );

      ctx.fillStyle = color;
      ctx.fill();
    });
  }

  // ======================================
  // 6. SPARKLES AND WAVE
  // ======================================

  if (time >= 4.6 && buddy.powers.has("Sparkles")) {
    ctx.font = "23px Arial";
    ctx.fillStyle = buddy.powerColor;
    ctx.fillText("✦", cx + 43, baseY - 140);
    ctx.fillText("✧", cx - 48, baseY - 105);
  }

  if (time >= 4.6 && buddy.powers.has("Wave")) {
    ctx.font = "17px Arial";
    ctx.fillStyle = buddy.powerColor;
    ctx.fillText("✋", cx + 37, baseY - 112);
  }

  // ======================================
  // 7. CHARACTER NAME
  // ======================================

  if (time >= 6.9) {
    ctx.font = "bold 14px Arial";
    ctx.textAlign = "center";
    ctx.fillStyle = color;
    ctx.fillText(buddy.name, cx, baseY + 21);
  }
}

// ========================================
// SIMULATED ANIMATOR INTRO
// ========================================

function drawFakeCursor(time) {
  if (time < 4.6 || time > 7) return;

  const p = ease((time - 4.6) / 0.9);

  const x = width * 0.75 - p * width * 0.28;
  const y = height * 0.65 - p * height * 0.15;

  ctx.save();
  ctx.translate(x, y);

  ctx.beginPath();
  ctx.moveTo(0, 0);
  ctx.lineTo(1, 24);
  ctx.lineTo(8, 18);
  ctx.lineTo(14, 29);
  ctx.lineTo(18, 27);
  ctx.lineTo(12, 16);
  ctx.lineTo(21, 14);
  ctx.closePath();

  ctx.fillStyle = "white";
  ctx.strokeStyle = "black";
  ctx.lineWidth = 2;

  ctx.fill();
  ctx.stroke();

  ctx.restore();
}

function drawFakeMenu(time) {
  if (time < 5.2 || time > 7.1) return;

  const x = width * 0.67;
  const y = height * 0.44;

  ctx.fillStyle = "#f5f7fa";
  ctx.strokeStyle = "#9ca9b8";
  ctx.lineWidth = 1;

  ctx.fillRect(x, y, 165, 77);
  ctx.strokeRect(x, y, 165, 77);

  ctx.font = "12px Arial";
  ctx.textAlign = "left";

  ctx.fillStyle = "#263447";
  ctx.fillText("Inspect / Settings", x + 10, y + 20);

  if (time >= 5.9) {
    ctx.fillStyle = "#277dc6";
    ctx.fillRect(x + 4, y + 28, 157, 25);
    ctx.fillStyle = "white";
  } else {
    ctx.fillStyle = "#263447";
  }

  ctx.fillText("Rename Symbol", x + 10, y + 45);

  ctx.fillStyle = "#263447";
  ctx.fillText("Text / Speech", x + 10, y + 68);
}

// ========================================
// SPEECH BUBBLE
// ========================================

function say(text) {
  switch (buddy.textStyle) {
    case "sentence":
      text = text.toLowerCase();
      text = text.charAt(0).toUpperCase() + text.slice(1);
      break;

    case "title":
      text = text.toLowerCase().replace(/\b\w/g, c => c.toUpperCase());
      break;

    case "upper":
      text = text.toUpperCase();
      break;

    case "lower":
      text = text.toLowerCase();
      break;
  }

  speechBox.textContent = text;
  speechBox.style.display = "block";

  buddy.bubble = text;
  buddy.bubbleUntil = performance.now() + 6000;

  positionBubble();

  if (buddy.voice && buddy.brain !== "none" &&
      "speechSynthesis" in window) {

    const message = new SpeechSynthesisUtterance(text);
    window.speechSynthesis.speak(message);
  }
}

function positionBubble() {
  speechBox.style.left =
    Math.max(4, Math.min(width - 235, buddy.x - 110)) + "px";

  speechBox.style.top =
    Math.max(4, buddy.y - 225) + "px";

  nameElement.style.left = buddy.x + "px";
  nameElement.style.top = (buddy.y + 18) + "px";
}

// ========================================
// BRAIN RESPONSES
// ========================================

function respond(input) {
  const text = input.toLowerCase();

  if (buddy.brain === "none") {
    return ["blorp", "qwep", "hmmq", "brrrp", "aaaaz"]
      [Math.floor(Math.random() * 5)];
  }

  if (text.includes("hello") || text.includes("hi")) {
    return "Hello! I'm " + buddy.name + ".";
  }

  if (text.includes("name")) {
    return "My name is " + buddy.name + ".";
  }

  if (text.includes("power")) {
    return buddy.powers.size
      ? "My powers are " + [...buddy.powers].join(", ") + "."
      : "I don't have powers yet.";
  }

  if (text.includes("dodge") && buddy.brain === "smart") {
    return "Watch me dodge the pointer!";
  }

  if (buddy.brain === "smart") {
    return "I heard you. Let's explore together.";
  }

  return "Okay! I'm ready to explore.";
}

// ========================================
// MAIN DRAW LOOP
// ========================================

let lastFrame = performance.now();

function render(now) {
  const delta = Math.min((now - lastFrame) / 1000, 0.05);
  lastFrame = now;

  const elapsed = (now - buddy.introStart) / 1000;

  ctx.clearRect(0, 0, width, height);

  const introDone = elapsed >= 7.2;

  if (!introDone) {
    buddy.x = width / 2;
    buddy.phase = elapsed * 2;

    if (elapsed < 1.1) {
      caption.textContent = "Drawing Victim's hollow head...";
    } else if (elapsed < 2) {
      caption.textContent = "Drawing the torso — no neck!";
    } else if (elapsed < 3.2) {
      caption.textContent = "Drawing and straightening the arms...";
    } else if (elapsed < 4.6) {
      caption.textContent = "Drawing and straightening the legs...";
    } else if (elapsed < 5.2) {
      caption.textContent = "The Animator is right-clicking...";
    } else if (elapsed < 6.9) {
      caption.textContent = "Selecting Rename Symbol...";
    } else {
      caption.textContent = "Meet Victim!";
    }

    drawCharacter(elapsed);
    drawFakeCursor(elapsed);
    drawFakeMenu(elapsed);

    if (elapsed < 5.2) {
      statusElement.textContent = "Character creation...";
    } else {
      statusElement.textContent = "Introduction sequence...";
    }

  } else {

    caption.style.display = "none";

    buddy.introComplete = true;
    statusElement.textContent = "Victim is alive! Right-click to inspect.";

    if (!buddy.paused) {
      moveBuddy(delta);
      buddy.phase += delta * 8;
    }

    drawCharacter(8);

    // Extra character decorations are drawn
    // after the initial introduction.
    if (buddy.powers.has("Glow")) {
      ctx.beginPath();
      ctx.arc(buddy.x, buddy.y - 115, 58, 0, Math.PI * 2);
      ctx.strokeStyle = buddy.powerColor + "88";
      ctx.lineWidth = 3;
      ctx.stroke();
    }
  }

  if (now < buddy.bubbleUntil && buddy.bubble) {
    positionBubble();
  } else {
    speechBox.style.display = "none";
  }

  requestAnimationFrame(render);
}

// ========================================
// MOVEMENT
// ========================================

function moveBuddy(delta) {
  const rect = stage.getBoundingClientRect();

  const dx = buddy.pointerX - buddy.x;
  const dy = buddy.pointerY - buddy.y;
  const distance = Math.hypot(dx, dy);

  const speed = buddy.powers.has("Speed") ? 170 : 85;

  // Brain 3 reacts to the pointer only inside Firefox.
  if (buddy.brain === "smart" && distance < 170) {
    const direction = dx >= 0 ? 1 : -1;

    if (buddy.personality === "friendly") {
      buddy.velocity = -direction * speed;
    } else if (distance > 100) {
      buddy.velocity = direction * speed;
    } else {
      buddy.velocity = -direction * speed;
    }
  }

  if (Math.abs(buddy.velocity) < 10) {
    buddy.velocity = 65;
  }

  buddy.x += buddy.velocity * delta;

  const margin = 60;

  if (buddy.x < margin) {
    buddy.x = margin;
    buddy.velocity = Math.abs(speed);
  }

  if (buddy.x > rect.width - margin) {
    buddy.x = rect.width - margin;
    buddy.velocity = -Math.abs(speed);
  }

  buddy.facingLeft = buddy.velocity < 0;
}

stage.addEventListener("pointermove", event => {
  const rect = stage.getBoundingClientRect();

  buddy.pointerX = event.clientX - rect.left;
  buddy.pointerY = event.clientY - rect.top;

  const difference = buddy.pointerX - buddy.x;
  buddy.lookX = Math.max(-3, Math.min(3, difference / 35));
});

buddy.lookX = 0;

// ========================================
// RIGHT-CLICK MENU
// ========================================

function openContextMenu(event) {
  event.preventDefault();

  const rect = stage.getBoundingClientRect();

  const x = event.clientX - rect.left;
  const y = event.clientY - rect.top;

  menu.classList.add("open");

  const menuWidth = menu.offsetWidth;
  const menuHeight = menu.offsetHeight;

  menu.style.left = Math.max(
    4,
    Math.min(x, width - menuWidth - 4)
  ) + "px";

  menu.style.top = Math.max(
    4,
    Math.min(y, height - menuHeight - 4)
  ) + "px";
}

stage.addEventListener("contextmenu", openContextMenu);

document.getElementById("closeMenu").onclick = () => {
  menu.classList.remove("open");
};

stage.addEventListener("pointerdown", event => {
  if (!menu.contains(event.target) &&
      event.button === 0) {
    menu.classList.remove("open");
  }
});

// ========================================
// INSPECT
// ========================================

document.getElementById("inspectButton").onclick = () => {
  alert(
    "STICK FRIEND\n\n" +
    "Name: " + buddy.name + "\n" +
    "Brain: " + buddy.brain + "\n" +
    "Personality: " + buddy.personality + "\n" +
    "Main color: " + buddy.color + "\n" +
    "Powers: " + [...buddy.powers].join(", ") + "\n" +
    "Voice: " + (buddy.voice ? "Enabled" : "Disabled")
  );
};

// ========================================
// RENAME SYMBOL
// ========================================

document.getElementById("renameButton").onclick = renameCharacter;

function renameCharacter() {
  const result = prompt(
    "Rename your Stick Friend:",
    buddy.name
  );

  if (result !== null && result.trim()) {
    buddy.name = result.trim().slice(0, 30);
    saveBuddy();

    nameElement.textContent = buddy.name;
    document.getElementById("menuTitle").textContent =
      "STICK FRIEND — " + buddy.name;

    say("My name is " + buddy.name + ".");
  }

  menu.classList.remove("open");
}

// ========================================
// CHAT
// ========================================

document.getElementById("chatButton").onclick = () => {
  const message = prompt(
    "Text / Speech with " + buddy.name + ":"
  );

  if (message && message.trim()) {
    say(respond(message));
  }

  menu.classList.remove("open");
};

// ========================================
// BRAINS
// ========================================

document.getElementById("brainSelect").value = buddy.brain;

document.getElementById("brainSelect").onchange = event => {
  buddy.brain = event.target.value;
  saveBuddy();

  say(
    buddy.brain === "none"
      ? "blorp hmmq"
      : buddy.brain === "smart"
        ? "Smart local brain enabled."
        : "Regular brain enabled."
  );
};

// ========================================
// PERSONALITY
// ========================================

document.getElementById("personalitySelect").value =
  buddy.personality;

document.getElementById("personalitySelect").onchange = event => {
  buddy.personality = event.target.value;
  saveBuddy();

  say(
    buddy.personality === "friendly"
      ? "Hello! Let's be friends."
      : "Catch me if you can!"
  );
};

// ========================================
// TEXT STYLE
// ========================================

document.getElementById("textSelect").value = buddy.textStyle;

document.getElementById("textSelect").onchange = event => {
  buddy.textStyle = event.target.value;
  saveBuddy();
  say("My text settings have changed.");
};

// ========================================
// VOICE
// ========================================

const voiceCheck = document.getElementById("voiceCheck");
const voiceToggle = document.getElementById("speechToggle");

voiceCheck.checked = buddy.voice;

function updateVoice(value) {
  buddy.voice = value;
  voiceCheck.checked = value;

  voiceToggle.textContent = value
    ? "Disable Voice"
    : "Enable Voice";

  voiceToggle.classList.toggle("active", value);

  saveBuddy();
}

voiceCheck.onchange = event => {
  updateVoice(event.target.checked);
  say(valueMessage(event.target.checked));
};

voiceToggle.onclick = () => {
  updateVoice(!buddy.voice);
  say(valueMessage(buddy.voice));
};

function valueMessage(enabled) {
  return enabled
    ? "Text to speech enabled."
    : "Voice disabled. Text bubbles still work.";
}

updateVoice(buddy.voice);

// ========================================
// RGB COLORS
// ========================================

function attachColor(id, property) {
  const input = document.getElementById(id);

  input.value = buddy[property];

  input.addEventListener("input", event => {
    buddy[property] = event.target.value;
    saveBuddy();
  });
}

attachColor("mainColor", "color");
attachColor("powerColor", "powerColor");
attachColor("outlineColor", "outlineColor");

// ========================================
// POWERS
// ========================================

document.querySelectorAll("[data-power]").forEach(button => {
  const power = button.dataset.power;

  function updateButton() {
    button.classList.toggle(
      "active",
      buddy.powers.has(power)
    );
  }

  updateButton();

  button.onclick = () => {
    if (buddy.powers.has(power)) {
      buddy.powers.delete(power);
      say(power + " disabled.");
    } else {
      buddy.powers.add(power);
      say(power + " enabled!");
    }

    updateButton();
    saveBuddy();
  };
});

// ========================================
// SYMBOL STORAGE
// ========================================

document.getElementById("symbolButton").onclick = () => {
  let symbols = [];

  try {
    symbols = JSON.parse(
      localStorage.getItem("stickFriendSymbols") || "[]"
    );
  } catch {
    symbols = [];
  }

  symbols.push({
    name: buddy.name,
    color: buddy.color,
    brain: buddy.brain,
    personality: buddy.personality,
    powers: [...buddy.powers]
  });

  localStorage.setItem(
    "stickFriendSymbols",
    JSON.stringify(symbols)
  );

  say("I was saved as a symbol!");
};

// ========================================
// PAUSE WALKING
// ========================================

document.getElementById("pauseButton").onclick = () => {
  buddy.paused = !buddy.paused;

  document.getElementById("pauseButton").textContent =
    buddy.paused ? "Resume Walking" : "Pause Walking";

  say(buddy.paused ? "I'm resting." : "Let's walk!");
};

function resetIntroduction() {
  menu.classList.remove("open");
  caption.style.display = "block";

  buddy.introStart = performance.now();
  buddy.introComplete = false;
  buddy.paused = false;
  buddy.name = "Victim";

  buddy.velocity = 65;
  buddy.x = width / 2;

  nameElement.textContent = "Victim";
  document.getElementById("menuTitle").textContent =
    "STICK FRIEND — Victim";

  saveBuddy();
}

document.getElementById("resetButton").onclick =
  resetIntroduction;

document.getElementById("restartButton").onclick =
  resetIntroduction;

// ========================================
// BRING VICTIM BACK
// ========================================

document.getElementById("centerButton").onclick = () => {
  buddy.x = width / 2;
  buddy.paused = false;
  buddy.velocity = 65;

  menu.classList.remove("open");
  say("I'm back!");
};

// ========================================
// INITIALIZE
// ========================================

buddy.x = width / 2;

requestAnimationFrame(render);

setTimeout(() => {
  if (buddy.introComplete) {
    say("Hi! I'm Victim.");
  }
}, 7300);

</script>

</body>
</html>
