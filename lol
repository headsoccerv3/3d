<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8" />
<meta name="viewport" content="width=device-width,initial-scale=1,user-scalable=no,viewport-fit=cover" />
<meta name="theme-color" content="#05080d" />
<title>Arcade 3D</title>
<style>
  * { margin: 0; padding: 0; box-sizing: border-box; }
  html, body {
    width: 100%; height: 100%; overflow: hidden; background: #05080d;
    font-family: ui-monospace, "SF Mono", Menlo, Consolas, monospace;
    -webkit-user-select: none; user-select: none;
    -webkit-tap-highlight-color: transparent;
    overscroll-behavior: none;
  }
  canvas { display: block; }
  #app { position: fixed; inset: 0; }

  #menu {
    position: fixed; inset: 0; z-index: 100;
    display: flex; flex-direction: column;
    align-items: center; justify-content: center;
    gap: 28px; padding: 24px; overflow-y: auto;
    color: #e8f6ff;
    background:
      radial-gradient(ellipse at 50% 0%, rgba(20, 80, 120, .35), transparent 60%),
      radial-gradient(ellipse at 50% 100%, rgba(80, 20, 120, .25), transparent 60%),
      #03060a;
  }
  #menu.hidden { display: none; }
  #menu h1 {
    font-size: clamp(30px, 7vw, 62px);
    letter-spacing: .22em; text-transform: uppercase;
    text-shadow: 0 0 30px rgba(0, 200, 255, .7);
    text-align: center;
  }
  #menu .tagline { font-size: 11px; letter-spacing: .3em; text-transform: uppercase; opacity: .45; margin-top: -14px; }
  .cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 18px; width: min(1200px, 100%); margin-top: 6px; }
  .card {
    position: relative; padding: 26px 22px 22px; border-radius: 16px; cursor: pointer;
    overflow: hidden;
    background: linear-gradient(160deg, rgba(18, 42, 62, .92), rgba(8, 16, 26, .96));
    border: 1px solid rgba(120, 220, 255, .16);
    transition: transform .18s ease, border-color .18s, box-shadow .18s;
  }
  .card::before {
    content: ""; position: absolute; inset: -1px; border-radius: 16px; padding: 1px;
    background: linear-gradient(140deg, rgba(110, 220, 255, .55), transparent 40%, transparent 60%, rgba(180, 110, 255, .45));
    -webkit-mask: linear-gradient(#000 0 0) content-box, linear-gradient(#000 0 0);
    -webkit-mask-composite: xor; mask-composite: exclude; opacity: 0; transition: opacity .18s;
    pointer-events: none;
  }
  .card:hover { transform: translateY(-6px); box-shadow: 0 22px 50px rgba(0, 160, 255, .22); }
  .card:hover::before { opacity: 1; }
  .card .icon { font-size: 44px; line-height: 1; margin-bottom: 14px; filter: drop-shadow(0 0 14px rgba(0, 200, 255, .5)); transition: transform .25s; }
  .card:hover .icon { transform: scale(1.12) rotate(-4deg); }
  .card h2 { font-size: 17px; letter-spacing: .16em; text-transform: uppercase; margin-bottom: 8px; font-weight: 600; }
  .card p { font-size: 12px; line-height: 1.65; opacity: .62; letter-spacing: .04em; }
  .card .tag { display: inline-block; margin-top: 12px; font-size: 9px; letter-spacing: .18em; text-transform: uppercase; padding: 4px 9px; border-radius: 20px; color: #8fe8ff; background: rgba(60, 180, 230, .14); border: 1px solid rgba(120, 220, 255, .22); }

  #hud { position: fixed; inset: 0; pointer-events: none; color: #dff3ff; z-index: 4; font-size: 13px; letter-spacing: .12em; text-transform: uppercase; }
  #hud .hud-item { position: absolute; text-shadow: 0 0 12px rgba(0, 220, 255, .55); }
  #hud .tl { top: 18px; left: 22px; }
  #hud .tr { top: 18px; right: 22px; text-align: right; }
  #hud .tc { top: 14px; left: 50%; transform: translateX(-50%); text-align: center; }
  #hud .bc { bottom: 18px; left: 50%; transform: translateX(-50%); opacity: .55; font-size: 11px; letter-spacing: .14em; text-align: center; }
  #hud .big { font-size: 26px; font-weight: 700; }
  #hud .low { color: #ff5a5a !important; text-shadow: 0 0 18px rgba(255, 60, 60, .9) !important; }
  #hud .gold { color: #ffd45a; text-shadow: 0 0 16px rgba(255, 200, 60, .8); }

  .mc-crosshair {
    position: absolute; top: 50%; left: 50%;
    width: 16px; height: 16px; margin: -8px 0 0 -8px;
    pointer-events: none;
  }
  .mc-crosshair::before, .mc-crosshair::after { content: ""; position: absolute; background: rgba(255, 255, 255, 0.9); }
  .mc-crosshair::before { left: 7px; top: 0; width: 2px; height: 16px; }
  .mc-crosshair::after { top: 7px; left: 0; height: 2px; width: 16px; }

  .mc-hotbar {
    position: fixed; bottom: 16px; left: 50%; transform: translateX(-50%);
    display: flex; gap: 3px; padding: 4px;
    background: rgba(0, 0, 0, 0.55);
    border: 1px solid rgba(255, 255, 255, 0.25);
    border-radius: 4px;
    z-index: 60;
  }
  .mc-slot {
    width: 44px; height: 44px;
    border: 2px solid rgba(100, 100, 100, 0.6);
    background: rgba(50, 50, 50, 0.5);
    position: relative;
    display: flex; align-items: center; justify-content: center;
  }
  .mc-slot.selected { border-color: #fff; box-shadow: 0 0 12px rgba(255,255,255,.6); }
  .mc-slot .num { position: absolute; top: 1px; left: 3px; font-size: 9px; color: #fff; text-shadow: 1px 1px 0 #000; }
  .mc-slot .count { position: absolute; bottom: 2px; right: 4px; font-size: 11px; color: #fff; text-shadow: 1px 1px 0 #000; font-weight: bold; }
  .mc-slot .dur {
    position: absolute; bottom: 2px; left: 4px; right: 4px; height: 3px;
    background: rgba(0,0,0,0.7); border-radius: 1px; overflow: hidden;
  }
  .mc-slot .dur > i { display: block; height: 100%; background: #4caf50; }
  .mc-slot canvas { width: 32px; height: 32px; image-rendering: pixelated; }
  .mc-slot .emoji { font-size: 22px; }

  .mc-mining {
    position: fixed; bottom: 76px; left: 50%; transform: translateX(-50%);
    width: 120px; height: 6px; background: rgba(0,0,0,.6);
    border: 1px solid rgba(255,255,255,.3); border-radius: 3px;
    z-index: 60; overflow: hidden;
  }
  .mc-mining > i { display: block; height: 100%; width: 0%; background: linear-gradient(90deg, #c8a566, #fff); }

  .mc-stats {
    position: fixed; bottom: 68px; left: 50%; transform: translateX(-50%);
    display: flex; flex-direction: column; gap: 3px; align-items: center;
    z-index: 60; pointer-events: none;
  }
  .mc-bar { display: flex; gap: 1px; }
  .mc-bar .pip {
    width: 10px; height: 10px; border: 1px solid rgba(0,0,0,0.6);
    display: flex; align-items: center; justify-content: center; font-size: 9px;
  }
  .mc-bar .pip.heart { background: #c00; }
  .mc-bar .pip.heart.empty { background: rgba(60,60,60,0.7); }
  .mc-bar .pip.hunger { background: #b06a2c; }
  .mc-bar .pip.hunger.empty { background: rgba(60,60,60,0.7); }
  .mc-xp { width: 200px; height: 5px; background: rgba(0,0,0,0.6); border: 1px solid rgba(255,255,255,0.3); border-radius: 2px; overflow: hidden; }
  .mc-xp > i { display: block; height: 100%; background: linear-gradient(90deg, #80ff80, #40c040); }
  .mc-level { font-size: 11px; color: #80ff80; text-shadow: 0 0 4px #000, 1px 1px 0 #000; font-weight: bold; }

  .mc-inventory {
    position: fixed; inset: 0; z-index: 70;
    display: flex; align-items: center; justify-content: center;
    background: rgba(0, 0, 0, 0.7);
  }
  .mc-inventory.hidden { display: none; }
  .mc-inv-panel {
    background: #c6c6c6;
    border: 4px solid #555;
    border-top-color: #fff;
    border-left-color: #fff;
    border-radius: 4px;
    padding: 12px;
    box-shadow: 0 0 40px rgba(0,0,0,0.8);
  }
  .mc-inv-title {
    font-size: 14px; font-weight: bold; color: #404040;
    margin-bottom: 8px; text-transform: uppercase; letter-spacing: 0.05em;
  }
  .mc-inv-grid { display: grid; grid-template-columns: repeat(9, 40px); gap: 2px; }
  .mc-inv-slot {
    width: 40px; height: 40px;
    background: #8b8b8b;
    border: 2px solid #373737;
    border-top-color: #a0a0a0;
    border-left-color: #a0a0a0;
    position: relative; cursor: pointer;
    display: flex; align-items: center; justify-content: center;
  }
  .mc-inv-slot:hover { background: #9a9a9a; }
  .mc-inv-slot .count { position: absolute; bottom: 2px; right: 4px; font-size: 11px; color: #fff; text-shadow: 1px 1px 0 #000; font-weight: bold; }
  .mc-inv-slot canvas { width: 28px; height: 28px; image-rendering: pixelated; }
  .mc-inv-slot .emoji { font-size: 20px; }
  .mc-inv-slot .dur { position: absolute; bottom: 2px; left: 4px; right: 4px; height: 3px; background: rgba(0,0,0,0.7); border-radius: 1px; overflow: hidden; }
  .mc-inv-slot .dur > i { display: block; height: 100%; background: #4caf50; }

  .mc-crafting {
    position: fixed; inset: 0; z-index: 70;
    display: flex; align-items: center; justify-content: center;
    background: rgba(0, 0, 0, 0.7);
  }
  .mc-crafting.hidden { display: none; }
  .mc-craft-panel {
    background: #c6c6c6;
    border: 4px solid #555;
    border-top-color: #fff;
    border-left-color: #fff;
    border-radius: 4px;
    padding: 16px;
    min-width: 340px;
    max-height: 80vh; overflow-y: auto;
    box-shadow: 0 0 40px rgba(0,0,0,0.8);
  }
  .mc-craft-title { font-size: 16px; font-weight: bold; color: #404040; margin-bottom: 12px; text-transform: uppercase; }
  .mc-craft-list { display: grid; grid-template-columns: 1fr; gap: 4px; }
  .mc-craft-item {
    display: flex; align-items: center; gap: 8px;
    padding: 6px 8px; background: #8b8b8b;
    border: 2px solid #373737; border-top-color: #a0a0a0; border-left-color: #a0a0a0;
    cursor: pointer;
  }
  .mc-craft-item:hover { background: #9a9a9a; }
  .mc-craft-item.unavailable { opacity: 0.5; cursor: not-allowed; }
  .mc-craft-item canvas { width: 28px; height: 28px; image-rendering: pixelated; }
  .mc-craft-item .emoji { font-size: 20px; }
  .mc-craft-item .info { flex: 1; }
  .mc-craft-item .name { font-size: 12px; font-weight: bold; color: #fff; text-shadow: 1px 1px 0 #000; }
  .mc-craft-item .ing { font-size: 10px; color: #ddd; }

  .mc-chat {
    position: fixed; bottom: 120px; left: 50%; transform: translateX(-50%);
    width: 500px; z-index: 80;
  }
  .mc-chat.hidden { display: none; }
  .mc-chat-input {
    width: 100%; padding: 8px 12px;
    background: rgba(0,0,0,0.8); color: #fff;
    border: 1px solid rgba(255,255,255,0.3);
    font: inherit; font-size: 13px; outline: none;
  }
  .mc-chat-log {
    position: absolute; bottom: 100%; left: 0; right: 0;
    max-height: 150px; overflow-y: auto;
    margin-bottom: 4px; pointer-events: none;
  }
  .mc-chat-msg {
    padding: 4px 10px; background: rgba(0,0,0,0.7); color: #fff;
    font-size: 12px; margin-bottom: 2px; border-radius: 2px;
  }

  .mc-achievement {
    position: fixed; top: 20px; right: 20px; z-index: 9999;
    background: rgba(0,0,0,0.9); color: #fff;
    border: 2px solid #ffcc00; border-radius: 6px;
    padding: 10px 16px; font-family: monospace;
    display: flex; align-items: center; gap: 10px;
    box-shadow: 0 0 20px rgba(255,200,0,0.5);
    animation: mcSlide 0.4s ease;
  }
  @keyframes mcSlide { from { transform: translateX(100%); opacity: 0; } to { transform: translateX(0); opacity: 1; } }
  .mc-achievement .icon { font-size: 28px; }
  .mc-achievement .t1 { font-size: 10px; color: #ffcc00; text-transform: uppercase; letter-spacing: 0.1em; }
  .mc-achievement .t2 { font-size: 14px; font-weight: bold; }
  .mc-achievement .t3 { font-size: 11px; opacity: 0.75; }

  .mc-mode-banner {
    position: fixed; top: 50%; left: 50%; transform: translate(-50%, -50%);
    padding: 12px 24px; background: rgba(0,0,0,0.85); color: #fff;
    border: 2px solid #fff; border-radius: 8px;
    font-size: 20px; letter-spacing: 0.2em; text-transform: uppercase;
    z-index: 80; pointer-events: none; opacity: 0; transition: opacity 0.3s;
  }
  .mc-mode-banner.show { opacity: 1; }

  #overlay {
    position: fixed; inset: 0; z-index: 20;
    display: flex; align-items: center; justify-content: center;
    padding: 20px;
    background: radial-gradient(circle at 50% 45%, rgba(10, 30, 50, .94), rgba(3, 6, 10, .99));
    backdrop-filter: blur(5px);
    color: #e8f6ff; overflow-y: auto;
  }
  #overlay.hidden { display: none; }
  .overlay-card { text-align: center; max-width: 900px; display: flex; flex-direction: column; align-items: center; gap: 14px; width: 100%; }
  .overlay-card h1 { font-size: clamp(24px, 5.5vw, 44px); letter-spacing: .16em; text-transform: uppercase; text-shadow: 0 0 26px rgba(0, 200, 255, .65); }
  .overlay-card p { line-height: 1.75; font-size: 14px; opacity: .85; white-space: pre-line; }
  .overlay-card .keys { opacity: .5; font-size: 11px; letter-spacing: .08em; line-height: 1.9; }
  .btnrow { display: flex; gap: 12px; flex-wrap: wrap; justify-content: center; }
  #overlay button {
    pointer-events: auto; cursor: pointer;
    padding: 13px 30px; font: inherit; font-size: 12px;
    letter-spacing: .18em; text-transform: uppercase;
    color: #02121a; border: none; border-radius: 5px;
    background: linear-gradient(180deg, #7ff0ff, #2ec8e8);
    box-shadow: 0 0 26px rgba(0, 200, 255, .5);
    transition: transform .12s, box-shadow .12s;
  }
  #overlay button:hover { transform: translateY(-2px); box-shadow: 0 0 40px rgba(0, 200, 255, .85); }
  #overlay button.ghost { color: #a9e4ff; background: rgba(20, 55, 80, .5); border: 1px solid rgba(120, 220, 255, .35); box-shadow: none; }

  .country-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(112px, 1fr)); gap: 6px; width: 100%; max-width: 760px; max-height: 55vh; overflow-y: auto; padding: 6px; border-radius: 8px; border: 1px solid rgba(120, 220, 255, .12); background: rgba(6, 14, 22, .5); }
  .country-btn { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 8px 4px; border-radius: 7px; cursor: pointer; color: #dff3ff; background: linear-gradient(160deg, rgba(20, 42, 62, .9), rgba(10, 18, 28, .95)); border: 1px solid rgba(120, 220, 255, .18); transition: transform .1s, border-color .12s, background .12s; font: inherit; }
  .country-btn:hover { transform: translateY(-2px); border-color: rgba(120, 220, 255, .6); background: linear-gradient(160deg, rgba(30, 62, 92, .95), rgba(14, 26, 40, .98)); }
  .country-btn .flag { font-size: 26px; line-height: 1; filter: drop-shadow(0 0 8px rgba(0, 200, 255, .35)); }
  .country-btn .name { font-size: 10px; letter-spacing: .06em; text-align: center; text-transform: uppercase; opacity: .92; }
  .country-btn .stripes { display: flex; width: 44px; height: 3px; border-radius: 2px; overflow: hidden; }
  .country-btn .stripes > i { display: block; flex: 1; }

  .group-table { width: 100%; max-width: 520px; border-collapse: collapse; font-size: 12px; margin: 8px auto; }
  .group-table th { font-size: 9px; letter-spacing: .12em; text-transform: uppercase; opacity: .55; padding: 6px 8px; border-bottom: 1px solid rgba(120, 220, 255, .15); text-align: left; }
  .group-table td { padding: 8px; border-bottom: 1px solid rgba(120, 220, 255, .06); text-align: left; }
  .group-table th:not(:first-child), .group-table td:not(:first-child) { text-align: center; }
  .group-table tr.user { color: #ffd45a; background: rgba(255, 220, 60, .08); }
  .group-table tr.qualified td:first-child { color: #7ff0ff; }
  .group-table tr.eliminated td:first-child { opacity: .5; }

  .bracket { display: flex; gap: 8px; overflow-x: auto; padding: 8px 0; width: 100%; max-width: 100%; }
  .bracket-round { display: flex; flex-direction: column; gap: 4px; flex: 1; min-width: 138px; }
  .bracket-round h4 { text-align: center; font-size: 9px; letter-spacing: .18em; text-transform: uppercase; opacity: .55; margin-bottom: 4px; }
  .bracket-match { padding: 5px 8px; border-radius: 4px; background: rgba(15, 35, 52, .85); border: 1px solid rgba(120, 220, 255, .14); font-size: 10px; min-height: 38px; display: flex; flex-direction: column; justify-content: center; gap: 2px; }
  .bracket-match.user { border-color: rgba(255, 220, 60, .55); background: rgba(40, 50, 20, .5); }
  .bracket-match .team { display: flex; justify-content: space-between; gap: 6px; }
  .bracket-match .team.winner { color: #7ff0ff; font-weight: 600; }
  .bracket-match .team.user-team { color: #ffd45a; }
  .bracket-match .empty { opacity: .3; font-style: italic; }

  #menuBtn {
    position: fixed; top: 14px; left: 14px; z-index: 60;
    pointer-events: auto; cursor: pointer;
    width: 44px; height: 44px; border-radius: 8px;
    font: inherit; font-size: 16px; color: #bde9ff;
    background: rgba(20, 50, 72, .55);
    border: 1px solid rgba(120, 220, 255, .3);
    backdrop-filter: blur(4px);
    transition: background .15s;
  }
  #menuBtn:hover { background: rgba(35, 85, 120, .75); }
  #menuBtn.hidden { display: none; }

  #flash { position: fixed; inset: 0; pointer-events: none; opacity: 0; z-index: 5; background: radial-gradient(circle, transparent 25%, rgba(255, 40, 40, .55)); transition: opacity .4s; }
  #flash.on { opacity: 1; transition: opacity .05s; }

  #goalBanner { position: fixed; top: 45%; left: 50%; transform: translate(-50%, -50%); font-size: 52px; font-weight: 700; letter-spacing: .2em; color: #ffd45a; text-shadow: 0 0 50px rgba(255, 200, 60, 1); opacity: 0; transition: opacity .25s; pointer-events: none; z-index: 30; font-family: inherit; }
  #goalBanner.show { opacity: 1; }
</style>
</head>
<body>
<div id="app"></div>
<div id="menu">
  <h1>Arcade 3D</h1>
  <div class="tagline">Pick your poison</div>
  <div class="cards">
    <div class="card" data-game="orb">
      <div class="icon">⚡</div>
      <h2>Orb Runner</h2>
      <p>Collect orbs. Chain combos. Dash past hunters. Golden orbs are worth double.</p>
      <div class="tag">WASD · F dash · MOUSE look</div>
    </div>
    <div class="card" data-game="flight">
      <div class="icon">✈️</div>
      <h2>Dent Sim</h2>
      <p>Fly through rings. Every crash physically dents your plane — watch it warp, darken and accumulate damage.</p>
      <div class="tag">ARROWS · W/S throttle · SPACE boost</div>
    </div>
    <div class="card" data-game="soccer">
      <div class="icon">⚽</div>
      <h2>World Cup 26</h2>
      <p>Qualifiers, group table, bracket. Pick your nation. Win 7 matches. Lift the trophy.</p>
      <div class="tag">COUNTRY SELECT · FULL TOURNAMENT</div>
    </div>
    <div class="card" data-game="minecraft">
      <div class="icon">⛏️</div>
      <h2>Block World</h2>
      <p>Survival Minecraft clone. Mining with tools, item drops, inventory, mobs, crafting, achievements, day/night, commands.</p>
      <div class="tag">SURVIVAL · CREATIVE · COMMANDS</div>
    </div>
  </div>
</div>
<div id="hud"></div>
<div id="flash"></div>
<div id="goalBanner">GOAL!</div>
<button id="menuBtn" class="hidden" title="Back to menu">☰</button>
<div id="overlay" class="hidden"></div>

<script type="importmap">
{ "imports": { "three": "https://unpkg.com/three@0.160.0/build/three.module.js" } }
</script>

<script type="module">
import * as THREE from 'three';

/* ============================================================
   SHARED SETUP
   ============================================================ */
const appEl = document.getElementById('app');
const menuEl = document.getElementById('menu');
const hudEl = document.getElementById('hud');
const overlayEl = document.getElementById('overlay');
const menuBtn = document.getElementById('menuBtn');
const flashEl = document.getElementById('flash');
const goalBannerEl = document.getElementById('goalBanner');

const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.setSize(innerWidth, innerHeight);
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.05;
appEl.appendChild(renderer.domElement);

let currentGame = null;
let currentGameId = null;

window.addEventListener('resize', () => {
  renderer.setSize(innerWidth, innerHeight);
  if (currentGame && currentGame.onResize) currentGame.onResize();
});
window.addEventListener('keydown', (e) => { if (currentGame && currentGame.onKeyDown) currentGame.onKeyDown(e); });
window.addEventListener('keyup', (e) => { if (currentGame && currentGame.onKeyUp) currentGame.onKeyUp(e); });
renderer.domElement.addEventListener('pointerdown', (e) => { if (currentGame && currentGame.onPointerDown) currentGame.onPointerDown(e); });
window.addEventListener('pointermove', (e) => { if (currentGame && currentGame.onPointerMove) currentGame.onPointerMove(e); });
window.addEventListener('pointerup', (e) => { if (currentGame && currentGame.onPointerUp) currentGame.onPointerUp(e); });

function disposeScene(scene) {
  scene.traverse(obj => {
    if (obj.geometry) obj.geometry.dispose();
    if (obj.material) {
      const mats = Array.isArray(obj.material) ? obj.material : [obj.material];
      for (const m of mats) {
        for (const key in m) { if (m[key] && m[key].isTexture) m[key].dispose(); }
        m.dispose();
      }
    }
  });
}

function flashScreen(color = 'rgba(255,40,40,.55)') {
  flashEl.style.background = `radial-gradient(circle, transparent 25%, ${color})`;
  flashEl.classList.add('on');
  setTimeout(() => flashEl.classList.remove('on'), 60);
}

function showGoalBanner(text) {
  goalBannerEl.textContent = text;
  goalBannerEl.classList.add('show');
  setTimeout(() => goalBannerEl.classList.remove('show'), 1200);
}

function showOverlay(title, text, buttons, keysHTML) {
  hudEl.style.display = 'none';
  overlayEl.innerHTML = `<div class="overlay-card"><h1>${title}</h1><p>${text}</p>${keysHTML ? `<div class="keys">${keysHTML}</div>` : ''}<div class="btnrow">${buttons.map((b, i) => `<button data-i="${i}" class="${b.ghost ? 'ghost' : ''}">${b.label}</button>`).join('')}</div></div>`;
  overlayEl.classList.remove('hidden');
  overlayEl.querySelectorAll('button').forEach(btn => {
    btn.addEventListener('click', () => buttons[parseInt(btn.dataset.i, 10)].action());
  });
}

function showCustomOverlay(html, onMount) {
  hudEl.style.display = 'none';
  overlayEl.innerHTML = html;
  overlayEl.classList.remove('hidden');
  if (onMount) onMount(overlayEl);
}

function hideOverlay() {
  hudEl.style.display = '';
  overlayEl.classList.add('hidden');
  overlayEl.innerHTML = '';
}

function stopGame() {
  if (currentGame) { if (currentGame.dispose) currentGame.dispose(); currentGame = null; }
  currentGameId = null;
  if (document.pointerLockElement) document.exitPointerLock();
  hudEl.style.display = '';
  hudEl.innerHTML = '';
  hideOverlay();
  flashEl.classList.remove('on');
  goalBannerEl.classList.remove('show');
  document.querySelectorAll('.mc-hotbar, .mc-mining, .mc-stats, .mc-inventory, .mc-crafting, .mc-chat, .mc-achievement, .mc-mode-banner').forEach(el => el.remove());
}

function showMenu() {
  stopGame();
  menuEl.classList.remove('hidden');
  menuBtn.classList.add('hidden');
}

function startGame(id) {
  stopGame();
  currentGameId = id;
  menuEl.classList.add('hidden');
  menuBtn.classList.remove('hidden');
  if (id === 'orb') currentGame = createOrbRunner();
  if (id === 'flight') currentGame = createFlightSim();
  if (id === 'soccer') currentGame = createSoccer();
  if (id === 'minecraft') currentGame = createMinecraft();
  if (currentGame && currentGame.init) currentGame.init();
}

menuEl.addEventListener('click', (e) => { const card = e.target.closest('.card'); if (card) startGame(card.dataset.game); });
menuBtn.addEventListener('click', () => { if (document.pointerLockElement) document.exitPointerLock(); showMenu(); });

/* ============================================================
   STUB OTHER GAMES
   ============================================================ */
function createOrbRunner() {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x070c14);
  const camera = new THREE.PerspectiveCamera(78, innerWidth / innerHeight, 0.08, 600);
  scene.add(new THREE.HemisphereLight(0x77aaff, 0x0a1420, 1.15));
  const pos = new THREE.Vector3(0, 1.5, 10);
  let yaw = 0, pitch = 0;
  const keys = new Set();
  const plc = () => { if (!document.pointerLockElement) { showOverlay('Paused','Click to resume',[{label:'Resume',action:()=>{hideOverlay();renderer.domElement.requestPointerLock();}}]); } };
  document.addEventListener('pointerlockchange', plc);
  return {
    init() { showOverlay('Orb Runner','Full game is in the earlier version.','',[{label:'Start Run',action:()=>{hideOverlay();renderer.domElement.requestPointerLock();}}]); },
    update() {},
    render() { camera.position.copy(pos); camera.rotation.set(pitch, yaw, 0, 'YXZ'); renderer.render(scene, camera); },
    onKeyDown(e) { keys.add(e.code); if (e.code === 'KeyW') pos.z -= 0.5; if (e.code === 'KeyS') pos.z += 0.5; if (e.code === 'KeyA') pos.x -= 0.5; if (e.code === 'KeyD') pos.x += 0.5; },
    onKeyUp(e) { keys.delete(e.code); },
    onPointerMove(e) { if (document.pointerLockElement !== renderer.domElement) return; yaw -= e.movementX * 0.0022; pitch -= e.movementY * 0.0022; },
    onResize() { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); },
    dispose() { document.removeEventListener('pointerlockchange', plc); disposeScene(scene); },
  };
}
function createFlightSim() {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x0a1a2a);
  const camera = new THREE.PerspectiveCamera(72, innerWidth / innerHeight, 0.1, 1000);
  scene.add(new THREE.HemisphereLight(0x88bbff, 0x223344, 1.25));
  return {
    init() { showOverlay('Dent Sim','Full game is in the earlier version.','',[{label:'Take Off',action:()=>hideOverlay()}]); },
    update() {}, render() { renderer.render(scene, camera); },
    onKeyDown() {}, onKeyUp() {},
    onResize() { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); },
    dispose() { disposeScene(scene); },
  };
}
function createSoccer() {
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x0a1420);
  const camera = new THREE.PerspectiveCamera(60, innerWidth / innerHeight, 0.1, 400);
  camera.position.set(0, 32, 22); camera.lookAt(0,0,0);
  scene.add(new THREE.HemisphereLight(0x88bbff, 0x223344, 1.3));
  return {
    init() { showOverlay('World Cup 26','Full game is in the earlier version.','',[{label:'Kick Off',action:()=>hideOverlay()}]); },
    update() {}, render() { renderer.render(scene, camera); },
    onKeyDown() {}, onKeyUp() {},
    onResize() { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); },
    dispose() { disposeScene(scene); },
  };
}

/* ============================================================
   GAME 4 — BLOCK WORLD (comprehensive Minecraft clone)
   ============================================================ */
function createMinecraft() {
  /* ========== SCENE ========== */
  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x87ceeb);
  scene.fog = new THREE.Fog(0x87ceeb, 55, 110);
  const camera = new THREE.PerspectiveCamera(75, innerWidth / innerHeight, 0.1, 300);
  camera.rotation.order = 'YXZ';

  const hemiLight = new THREE.HemisphereLight(0xffffff, 0x88aaff, 1.0);
  scene.add(hemiLight);
  const sunLight = new THREE.DirectionalLight(0xffffff, 1.2);
  sunLight.position.set(30, 80, 40);
  scene.add(sunLight);

  // Sun + Moon meshes
  const sunMesh = new THREE.Mesh(new THREE.SphereGeometry(8, 12, 8), new THREE.MeshBasicMaterial({ color: 0xffffaa, fog: false }));
  scene.add(sunMesh);
  const moonMesh = new THREE.Mesh(new THREE.SphereGeometry(5, 12, 8), new THREE.MeshBasicMaterial({ color: 0xddeeff, fog: false }));
  scene.add(moonMesh);

  /* ========== WORLD CONSTANTS ========== */
  const W = 96, H = 56, D = 96, CS = 16;
  const CHUNKS_X = W / CS, CHUNKS_Z = D / CS;
  const worldData = new Uint8Array(W * H * D);

  const B = {
    AIR: 0, GRASS: 1, DIRT: 2, STONE: 3, COBBLE: 4, SAND: 5, LOG: 6, LEAVES: 7,
    PLANKS: 8, WATER: 9, GLASS: 10, BEDROCK: 11,
    COAL_ORE: 12, IRON_ORE: 13, GOLD_ORE: 14, DIAMOND_ORE: 15,
    CRAFTING: 16, FURNACE: 17, WOOL: 19, IRON_BLOCK: 20, DIAMOND_BLOCK: 21, SNOW: 22,
  };

  const BLOCK_HARDNESS = {
    1: 0.6, 2: 0.5, 3: 1.5, 4: 2.0, 5: 0.5, 6: 2.0, 7: 0.3, 8: 2.0,
    9: 999, 10: 0.3, 11: 999, 12: 3.0, 13: 3.5, 14: 4.0, 15: 4.5,
    16: 2.5, 17: 3.5, 19: 0.8, 20: 5.0, 21: 5.0, 22: 0.2,
  };

  const BLOCK_TOOL = {
    3: 'pickaxe', 4: 'pickaxe', 12: 'pickaxe', 13: 'pickaxe', 14: 'pickaxe',
    15: 'pickaxe', 20: 'pickaxe', 21: 'pickaxe', 17: 'pickaxe',
    6: 'axe', 8: 'axe', 16: 'axe',
    1: 'shovel', 2: 'shovel', 5: 'shovel', 22: 'shovel',
  };

  /* ========== TEXTURES ========== */
  const T = 16, N = 16;
  const atlasCanvas = document.createElement('canvas');
  atlasCanvas.width = atlasCanvas.height = T * N;
  const actx = atlasCanvas.getContext('2d');
  const cl = (v) => Math.max(0, Math.min(255, Math.round(v)));

  function fillTile(idx, r, g, b, v) {
    const tx = (idx % N) * T, ty = Math.floor(idx / N) * T;
    for (let y = 0; y < T; y++) for (let x = 0; x < T; x++) {
      const n = (Math.random() - 0.5) * v;
      actx.fillStyle = `rgb(${cl(r+n)},${cl(g+n)},${cl(b+n)})`;
      actx.fillRect(tx + x, ty + y, 1, 1);
    }
  }
  // Tile 0: grass top
  fillTile(0, 100, 170, 80, 30);
  // Tile 1: grass side
  fillTile(1, 100, 170, 80, 30);
  { const tx = T, ty = 0;
    for (let y = 4; y < T; y++) for (let x = 0; x < T; x++) {
      const n = (Math.random() - 0.5) * 25;
      actx.fillStyle = `rgb(${cl(134+n)},${cl(96+n)},${cl(60+n)})`;
      actx.fillRect(tx + x, ty + y, 1, 1);
    }
  }
  // Tile 2: dirt
  fillTile(2, 134, 96, 60, 25);
  // Tile 3: stone
  fillTile(3, 128, 128, 128, 30);
  // Tile 4: cobblestone
  fillTile(4, 110, 110, 110, 20);
  { actx.fillStyle = 'rgba(0,0,0,0.35)';
    for (let i = 0; i < 18; i++) {
      const x = Math.floor(Math.random() * T), y = Math.floor(Math.random() * T);
      actx.fillRect(4 * T + x, y, 2, 2);
    }
  }
  // Tile 5: sand
  fillTile(5, 220, 200, 140, 20);
  // Tile 6: log side
  { const tx = 6 * T, ty = 0;
    for (let y = 0; y < T; y++) for (let x = 0; x < T; x++) {
      const n = (Math.random() - 0.5) * 15;
      actx.fillStyle = `rgb(${cl(100+n)},${cl(70+n)},${cl(40+n)})`;
      actx.fillRect(tx + x, ty + y, 1, 1);
    }
    actx.fillStyle = 'rgba(0,0,0,0.4)';
    for (let y = 0; y < T; y++) { actx.fillRect(tx + 2, y, 1, 1); actx.fillRect(tx + 8, y, 1, 1); actx.fillRect(tx + 14, y, 1, 1); }
  }
  // Tile 7: log top
  { const tx = 7 * T, ty = 0;
    for (let y = 0; y < T; y++) for (let x = 0; x < T; x++) {
      const dx = x - 8, dy = y - 8, d = Math.sqrt(dx * dx + dy * dy);
      const ring = Math.sin(d * 1.5);
      const n = (Math.random() - 0.5) * 10;
      actx.fillStyle = `rgb(${cl(100+ring*30+n)},${cl(70+ring*20+n)},${cl(40+ring*10+n)})`;
      actx.fillRect(tx + x, ty + y, 1, 1);
    }
  }
  // Tile 8: leaves
  { const tx = 8 * T, ty = 0;
    for (let y = 0; y < T; y++) for (let x = 0; x < T; x++) {
      if (Math.random() < 0.15) { actx.fillStyle = 'rgba(0,0,0,0)'; actx.fillRect(tx+x, ty+y, 1, 1); }
      else { const n = (Math.random() - 0.5) * 30; actx.fillStyle = `rgb(${cl(60+n)},${cl(140+n)},${cl(50+n)})`; actx.fillRect(tx+x, ty+y, 1, 1); }
    }
  }
  // Tile 9: planks
  { const tx = 9 * T, ty = 0;
    for (let y = 0; y < T; y++) for (let x = 0; x < T; x++) {
      const n = (Math.random() - 0.5) * 15;
      actx.fillStyle = `rgb(${cl(180+n)},${cl(140+n)},${cl(80+n)})`;
      actx.fillRect(tx + x, ty + y, 1, 1);
    }
    actx.fillStyle = 'rgba(0,0,0,0.25)';
    for (let y = 3; y < T; y += 4) actx.fillRect(tx, ty + y, T, 1);
  }
  // Tile 10: water
  fillTile(10, 60, 100, 200, 20);
  // Tile 11: glass
  { const tx = 11 * T, ty = 0; actx.fillStyle = 'rgba(180,220,255,0.85)'; actx.fillRect(tx, ty, T, T);
    actx.fillStyle = 'rgba(255,255,255,0.9)';
    actx.fillRect(tx, ty, T, 1); actx.fillRect(tx, ty, 1, T);
    actx.fillRect(tx + T - 1, ty, 1, T); actx.fillRect(tx, ty + T - 1, T, 1);
  }
  // Tile 12: bedrock
  fillTile(12, 40, 40, 40, 20);
  // Tiles 13-16: ores
  const oreTile = (idx, r, g, b) => {
    fillTile(idx, 128, 128, 128, 20);
    const tx = (idx % N) * T, ty = Math.floor(idx / N) * T;
    for (let i = 0; i < 25; i++) {
      const x = Math.floor(Math.random() * T), y = Math.floor(Math.random() * T);
      actx.fillStyle = `rgb(${r},${g},${b})`; actx.fillRect(tx + x, ty + y, 1, 1);
    }
  };
  oreTile(13, 20, 20, 20);    // coal
  oreTile(14, 200, 170, 140); // iron
  oreTile(15, 240, 220, 60);  // gold
  oreTile(16, 80, 240, 240);  // diamond
  // Tile 17: crafting table top
  { const tx = 17 % N * T, ty = Math.floor(17 / N) * T;
    fillTile(17, 160, 120, 70, 20);
    actx.fillStyle = 'rgba(0,0,0,0.5)';
    actx.fillRect(tx, ty + 4, T, 1); actx.fillRect(tx, ty + 11, T, 1);
    actx.fillRect(tx + 4, ty, 1, T); actx.fillRect(tx + 11, ty, 1, T);
  }
  // Tile 18: crafting table side
  { const tx = 18 % N * T, ty = Math.floor(18 / N) * T;
    fillTile(18, 160, 120, 70, 20);
    actx.fillStyle = 'rgba(0,0,0,0.4)';
    actx.fillRect(tx + 2, ty + 2, 12, 1);
    actx.fillRect(tx + 2, ty + 13, 12, 1);
    actx.fillStyle = 'rgba(0,0,0,0.3)';
    actx.fillRect(tx, ty + 7, T, 1);
  }
  // Tile 19: furnace front
  { const tx = 19 % N * T, ty = Math.floor(19 / N) * T;
    fillTile(19, 128, 128, 128, 25);
    actx.fillStyle = 'rgba(0,0,0,0.7)';
    actx.fillRect(tx + 4, ty + 8, 8, 6);
    actx.fillStyle = 'rgba(255,100,0,0.8)';
    actx.fillRect(tx + 5, ty + 10, 6, 3);
    actx.fillStyle = 'rgba(0,0,0,0.5)';
    actx.fillRect(tx + 3, ty + 3, 10, 2);
  }
  // Tile 20: furnace side
  fillTile(20, 128, 128, 128, 25);
  // Tile 21: wool
  fillTile(21, 240, 240, 240, 10);
  // Tile 22: iron block
  fillTile(22, 220, 220, 220, 12);
  // Tile 23: diamond block
  { const tx = 23 % N * T, ty = Math.floor(23 / N) * T;
    fillTile(23, 90, 230, 230, 10);
    actx.fillStyle = 'rgba(255,255,255,0.6)';
    actx.fillRect(tx + 2, ty + 2, 3, 3); actx.fillRect(tx + 11, ty + 2, 3, 3);
    actx.fillRect(tx + 2, ty + 11, 3, 3); actx.fillRect(tx + 11, ty + 11, 3, 3);
  }
  // Tile 24: snow
  fillTile(24, 240, 245, 255, 10);

  const atlas = new THREE.CanvasTexture(atlasCanvas);
  atlas.magFilter = THREE.NearestFilter;
  atlas.minFilter = THREE.NearestFilter;

  const BLOCK_TILES = {
    1: { top: 0, side: 1, bottom: 2 },
    2: { all: 2 }, 3: { all: 3 }, 4: { all: 4 }, 5: { all: 5 },
    6: { top: 7, side: 6, bottom: 7 }, 7: { all: 8 }, 8: { all: 9 },
    9: { all: 10 }, 10: { all: 11 }, 11: { all: 12 },
    12: { all: 13 }, 13: { all: 14 }, 14: { all: 15 }, 15: { all: 16 },
    16: { top: 17, side: 18, bottom: 9 }, 17: { top: 20, side: 19, bottom: 20 },
    19: { all: 21 }, 20: { all: 22 }, 21: { all: 23 }, 22: { all: 24 },
  };

  /* ========== CRACK OVERLAY TEXTURES ========== */
  function buildCrackTextures() {
    const arr = [];
    for (let lvl = 0; lvl < 10; lvl++) {
      const c = document.createElement('canvas');
      c.width = c.height = 16;
      const ctx = c.getContext('2d');
      ctx.strokeStyle = 'rgba(0,0,0,0.85)';
      ctx.lineWidth = 1;
      const nLines = Math.floor(lvl * 2) + 1;
      for (let i = 0; i < nLines; i++) {
        const sx = Math.floor(Math.random() * 16);
        const sy = Math.floor(Math.random() * 16);
        const len = 3 + Math.random() * 5;
        const ang = Math.random() * Math.PI * 2;
        ctx.beginPath();
        ctx.moveTo(sx, sy);
        ctx.lineTo(sx + Math.cos(ang) * len, sy + Math.sin(ang) * len);
        ctx.stroke();
      }
      const tex = new THREE.CanvasTexture(c);
      tex.magFilter = THREE.NearestFilter;
      arr.push(tex);
    }
    return arr;
  }
  const crackTextures = buildCrackTextures();
  const crackMat = new THREE.MeshBasicMaterial({
    map: crackTextures[0], transparent: true, opacity: 0.85,
    depthWrite: false, polygonOffset: true, polygonOffsetFactor: -1,
  });
  const crackMesh = new THREE.Mesh(new THREE.BoxGeometry(1.01, 1.01, 1.01), crackMat);
  crackMesh.visible = false;
  scene.add(crackMesh);

  /* ========== ITEM DEFINITIONS ========== */
  const ITEMS = {
    // Tools
    wooden_pickaxe: { name: 'Wooden Pickaxe', type: 'tool', kind: 'pickaxe', power: 2, dur: 60, color: 0xa0784a },
    stone_pickaxe: { name: 'Stone Pickaxe', type: 'tool', kind: 'pickaxe', power: 3, dur: 132, color: 0x808080 },
    iron_pickaxe: { name: 'Iron Pickaxe', type: 'tool', kind: 'pickaxe', power: 4, dur: 251, color: 0xd8d8d8 },
    diamond_pickaxe: { name: 'Diamond Pickaxe', type: 'tool', kind: 'pickaxe', power: 5, dur: 1562, color: 0x66e0e0 },
    wooden_sword: { name: 'Wooden Sword', type: 'tool', kind: 'sword', damage: 4, dur: 60, color: 0xa0784a },
    stone_sword: { name: 'Stone Sword', type: 'tool', kind: 'sword', damage: 5, dur: 132, color: 0x808080 },
    iron_sword: { name: 'Iron Sword', type: 'tool', kind: 'sword', damage: 6, dur: 251, color: 0xd8d8d8 },
    diamond_sword: { name: 'Diamond Sword', type: 'tool', kind: 'sword', damage: 8, dur: 1562, color: 0x66e0e0 },
    wooden_axe: { name: 'Wooden Axe', type: 'tool', kind: 'axe', power: 2, dur: 60, color: 0xa0784a },
    stone_axe: { name: 'Stone Axe', type: 'tool', kind: 'axe', power: 3, dur: 132, color: 0x808080 },
    iron_axe: { name: 'Iron Axe', type: 'tool', kind: 'axe', power: 4, dur: 251, color: 0xd8d8d8 },
    wooden_shovel: { name: 'Wooden Shovel', type: 'tool', kind: 'shovel', power: 2, dur: 60, color: 0xa0784a },
    stone_shovel: { name: 'Stone Shovel', type: 'tool', kind: 'shovel', power: 3, dur: 132, color: 0x808080 },
    // Materials
    stick: { name: 'Stick', type: 'item', color: 0x8b5a2b },
    coal: { name: 'Coal', type: 'item', color: 0x222222 },
    iron_ingot: { name: 'Iron Ingot', type: 'item', color: 0xd8d8d8 },
    gold_ingot: { name: 'Gold Ingot', type: 'item', color: 0xffd700 },
    diamond: { name: 'Diamond', type: 'item', color: 0x66e0e0 },
    // Food
    raw_beef: { name: 'Raw Beef', type: 'food', hunger: 3, color: 0xd04040 },
    cooked_beef: { name: 'Cooked Beef', type: 'food', hunger: 8, color: 0x603020 },
    raw_pork: { name: 'Raw Pork', type: 'food', hunger: 3, color: 0xff9090 },
    cooked_pork: { name: 'Cooked Pork', type: 'food', hunger: 8, color: 0xc08060 },
    // Blocks as items
    grass: { name: 'Grass Block', type: 'block', blockId: 1 },
    dirt: { name: 'Dirt', type: 'block', blockId: 2 },
    stone: { name: 'Stone', type: 'block', blockId: 3 },
    cobblestone: { name: 'Cobblestone', type: 'block', blockId: 4 },
    sand: { name: 'Sand', type: 'block', blockId: 5 },
    log: { name: 'Oak Log', type: 'block', blockId: 6 },
    leaves: { name: 'Oak Leaves', type: 'block', blockId: 7 },
    planks: { name: 'Oak Planks', type: 'block', blockId: 8 },
    glass: { name: 'Glass', type: 'block', blockId: 10 },
    crafting_table: { name: 'Crafting Table', type: 'block', blockId: 16 },
    furnace: { name: 'Furnace', type: 'block', blockId: 17 },
    wool: { name: 'Wool', type: 'block', blockId: 19 },
    iron_block: { name: 'Iron Block', type: 'block', blockId: 20 },
    diamond_block: { name: 'Diamond Block', type: 'block', blockId: 21 },
  };

  const BLOCK_DROPS = {
    1: 'dirt', 2: 'dirt', 3: 'cobblestone', 4: 'cobblestone', 5: 'sand',
    6: 'log', 7: 'leaves', 8: 'planks', 10: 'glass', 16: 'crafting_table',
    17: 'furnace', 19: 'wool', 20: 'iron_block', 21: 'diamond_block',
    12: 'coal', 13: 'iron_ingot', 14: 'gold_ingot', 15: 'diamond',
  };

  /* ========== WORLD ACCESS ========== */
  const idx = (x, y, z) => (y * D + z) * W + x;
  const getBlock = (x, y, z) => {
    if (x < 0 || x >= W || y < 0 || y >= H || z < 0 || z >= D) return 0;
    return worldData[idx(x, y, z)];
  };
  const setBlock = (x, y, z, b) => {
    if (x < 0 || x >= W || y < 0 || y >= H || z < 0 || z >= D) return;
    worldData[idx(x, y, z)] = b;
  };

  /* ========== NOISE + BIOMES ========== */
  function hash2(x, z) {
    let h = (x * 374761393 + z * 668265263) | 0;
    h = ((h ^ (h >> 13)) * 1274126177) | 0;
    return ((h ^ (h >> 16)) & 0x7fffffff) / 0x7fffffff;
  }
  function vnoise(x, z) {
    const ix = Math.floor(x), iz = Math.floor(z);
    const fx = x - ix, fz = z - iz;
    const u = fx * fx * (3 - 2 * fx), v = fz * fz * (3 - 2 * fz);
    const a = hash2(ix, iz), b = hash2(ix + 1, iz), c = hash2(ix, iz + 1), d = hash2(ix + 1, iz + 1);
    return (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v;
  }
  function fbm(x, z) {
    let v = 0, amp = 0.5, freq = 1;
    for (let i = 0; i < 4; i++) { v += amp * vnoise(x * freq, z * freq); amp *= 0.5; freq *= 2; }
    return v;
  }
  function biomeAt(x, z) {
    const temp = fbm(x * 0.015 + 200, z * 0.015 + 200);
    const humid = fbm(x * 0.015 + 500, z * 0.015 + 500);
    if (temp < 0.35) return 'snow';
    if (temp > 0.65 && humid < 0.4) return 'desert';
    if (humid > 0.6) return 'forest';
    return 'plains';
  }

  const WATER_LEVEL = 16;
  function surfaceHeight(x, z) {
    const b = biomeAt(x, z);
    const base = 18 + fbm(x * 0.035 + 100, z * 0.035 + 100) * 14;
    if (b === 'snow') return Math.floor(base * 1.2);
    if (b === 'desert') return Math.floor(base * 0.85);
    return Math.floor(base);
  }

  function generateWorld() {
    for (let x = 0; x < W; x++) {
      for (let z = 0; z < D; z++) {
        const h = surfaceHeight(x, z);
        const biome = biomeAt(x, z);
        for (let y = 0; y < h; y++) {
          let b = B.STONE;
          if (y === 0) b = B.BEDROCK;
          else if (y < h - 3) {
            const r = Math.random();
            if (r < 0.004) b = B.DIAMOND_ORE;
            else if (r < 0.012) b = B.GOLD_ORE;
            else if (r < 0.032) b = B.IRON_ORE;
            else if (r < 0.075) b = B.COAL_ORE;
            else b = B.STONE;
          } else if (y < h - 1) {
            b = biome === 'desert' ? B.SAND : B.DIRT;
          } else {
            if (y <= WATER_LEVEL) b = B.SAND;
            else if (biome === 'snow') b = B.SNOW;
            else if (biome === 'desert') b = B.SAND;
            else b = B.GRASS;
          }
          setBlock(x, y, z, b);
        }
        for (let y = h; y <= WATER_LEVEL; y++) setBlock(x, y, z, B.WATER);
      }
    }
    // Trees
    for (let x = 3; x < W - 3; x++) {
      for (let z = 3; z < D - 3; z++) {
        const biome = biomeAt(x, z);
        if (biome !== 'forest' && biome !== 'plains') continue;
        const prob = biome === 'forest' ? 0.03 : 0.008;
        if (Math.random() < prob) {
          const h = surfaceHeight(x, z);
          if (getBlock(x, h - 1, z) === B.GRASS) placeTree(x, h, z);
        }
      }
    }
  }

  function placeTree(x, y, z) {
    const trunkH = 4 + Math.floor(Math.random() * 2);
    for (let i = 0; i < trunkH; i++) setBlock(x, y + i, z, B.LOG);
    const topY = y + trunkH;
    for (let dy = -1; dy <= 2; dy++) {
      const rad = dy === -1 || dy === 2 ? 2 : 2;
      for (let dx = -rad; dx <= rad; dx++) {
        for (let dz = -rad; dz <= rad; dz++) {
          if (dx === 0 && dz === 0 && dy < 2) continue;
          if (Math.abs(dx) === rad && Math.abs(dz) === rad) continue;
          if (getBlock(x + dx, topY + dy, z + dz) === B.AIR) {
            setBlock(x + dx, topY + dy, z + dz, B.LEAVES);
          }
        }
      }
    }
  }
  generateWorld();

  /* ========== CHUNK MESHING ========== */
  const chunkMat = new THREE.MeshLambertMaterial({ map: atlas, alphaTest: 0.5 });
  const chunkMeshes = [];
  const FACES = [
    { n: [0, 1, 0],  c: [[0,1,1],[1,1,1],[1,1,0],[0,1,0]] },
    { n: [0, -1, 0], c: [[0,0,0],[1,0,0],[1,0,1],[0,0,1]] },
    { n: [1, 0, 0],  c: [[1,0,1],[1,0,0],[1,1,0],[1,1,1]] },
    { n: [-1, 0, 0], c: [[0,0,0],[0,0,1],[0,1,1],[0,1,0]] },
    { n: [0, 0, 1],  c: [[0,0,1],[1,0,1],[1,1,1],[0,1,1]] },
    { n: [0, 0, -1], c: [[1,0,0],[0,0,0],[0,1,0],[1,1,0]] },
  ];
  function shouldDrawFace(block, nb) {
    if (nb === 0) return true;
    if (block === nb) return false;
    const isOpaque = (b) => b !== B.WATER && b !== B.GLASS && b !== B.LEAVES;
    if (isOpaque(block) && isOpaque(nb)) return false;
    if (isOpaque(block)) return true;
    if (isOpaque(nb)) return false;
    return true;
  }
  function buildChunkGeo(cx, cz) {
    const pos = [], nor = [], uv = [], ind = [];
    const x0 = cx * CS, z0 = cz * CS;
    for (let x = x0; x < x0 + CS; x++) {
      for (let y = 0; y < H; y++) {
        for (let z = z0; z < z0 + CS; z++) {
          const block = getBlock(x, y, z);
          if (block === 0) continue;
          const tiles = BLOCK_TILES[block];
          if (!tiles) continue;
          for (const face of FACES) {
            const [dx, dy, dz] = face.n;
            const nb = getBlock(x + dx, y + dy, z + dz);
            if (!shouldDrawFace(block, nb)) continue;
            let tileIdx;
            if (tiles.all !== undefined) tileIdx = tiles.all;
            else if (dy > 0) tileIdx = tiles.top;
            else if (dy < 0) tileIdx = tiles.bottom;
            else tileIdx = tiles.side;
            const col = tileIdx % 16, row = Math.floor(tileIdx / 16);
            const u0 = col / 16, v0 = 1 - (row + 1) / 16;
            const u1 = (col + 1) / 16, v1 = 1 - row / 16;
            const vb = pos.length / 3;
            for (let i = 0; i < 4; i++) {
              const c = face.c[i];
              pos.push(x + c[0], y + c[1], z + c[2]);
              nor.push(face.n[0], face.n[1], face.n[2]);
            }
            uv.push(u0, v0, u1, v0, u1, v1, u0, v1);
            ind.push(vb, vb + 1, vb + 2, vb, vb + 2, vb + 3);
          }
        }
      }
    }
    if (pos.length === 0) return null;
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    g.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3));
    g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
    g.setIndex(ind);
    g.computeBoundingSphere();
    return g;
  }
  function buildAllChunks() {
    for (let cx = 0; cx < CHUNKS_X; cx++) {
      for (let cz = 0; cz < CHUNKS_Z; cz++) {
        const geo = buildChunkGeo(cx, cz);
        if (!geo) continue;
        const m = new THREE.Mesh(geo, chunkMat);
        scene.add(m);
        chunkMeshes[cx + cz * CHUNKS_X] = m;
      }
    }
  }
  buildAllChunks();
  function rebuildChunk(cx, cz) {
    if (cx < 0 || cx >= CHUNKS_X || cz < 0 || cz >= CHUNKS_Z) return;
    const i = cx + cz * CHUNKS_X;
    const old = chunkMeshes[i];
    if (old) { scene.remove(old); old.geometry.dispose(); }
    const geo = buildChunkGeo(cx, cz);
    if (!geo) { chunkMeshes[i] = null; return; }
    const m = new THREE.Mesh(geo, chunkMat);
    scene.add(m);
    chunkMeshes[i] = m;
  }
  function setBlockAndRebuild(x, y, z, b) {
    setBlock(x, y, z, b);
    const cx = Math.floor(x / CS), cz = Math.floor(z / CS);
    rebuildChunk(cx, cz);
    if (x % CS === 0) rebuildChunk(cx - 1, cz);
    if (x % CS === CS - 1) rebuildChunk(cx + 1, cz);
    if (z % CS === 0) rebuildChunk(cx, cz - 1);
    if (z % CS === CS - 1) rebuildChunk(cx, cz + 1);
  }

  /* ========== PLAYER ========== */
  const player = {
    pos: new THREE.Vector3(W / 2 + 0.5, 0, D / 2 + 0.5),
    vel: new THREE.Vector3(),
    yaw: 0, pitch: 0,
    onGround: false,
    width: 0.6, height: 1.8, eye: 1.62,
    health: 20, maxHealth: 20,
    hunger: 20, maxHunger: 20,
    xp: 0, xpLevel: 0,
    hungerTimer: 0,
    gameMode: 'survival',
    invuln: 0,
  };
  {
    const sx = W / 2, sz = D / 2;
    let sy = H - 1;
    while (sy > 0 && getBlock(sx, sy, sz) === 0) sy--;
    player.pos.set(sx + 0.5, sy + 2, sz + 0.5);
  }
  const spawnPoint = player.pos.clone();

  /* ========== INVENTORY ========== */
  const inventory = {
    slots: new Array(36).fill(null),
    selected: 0,
    add(itemId, count = 1) {
      // Try to stack
      for (let i = 0; i < 36; i++) {
        const s = this.slots[i];
        if (s && s.itemId === itemId && s.count < 64 && !ITEMS[itemId]?.dur) {
          const add = Math.min(64 - s.count, count);
          s.count += add;
          count -= add;
          if (count === 0) return true;
        }
      }
      // Find empty
      for (let i = 0; i < 36; i++) {
        if (!this.slots[i]) {
          const it = ITEMS[itemId];
          const slot = { itemId, count: Math.min(64, count) };
          if (it && it.dur) slot.durability = it.dur;
          this.slots[i] = slot;
          count -= slot.count;
          if (count === 0) return true;
        }
      }
      return false;
    },
    remove(itemId, count = 1) {
      for (let i = 0; i < 36; i++) {
        const s = this.slots[i];
        if (s && s.itemId === itemId) {
          const take = Math.min(s.count, count);
          s.count -= take;
          count -= take;
          if (s.count <= 0) this.slots[i] = null;
          if (count === 0) return true;
        }
      }
      return count === 0;
    },
    count(itemId) {
      let total = 0;
      for (const s of this.slots) if (s && s.itemId === itemId) total += s.count;
      return total;
    },
    removeFromSelected(count = 1) {
      const s = this.slots[this.selected];
      if (!s) return false;
      s.count -= count;
      if (s.count <= 0) this.slots[this.selected] = null;
      return true;
    },
    getSelected() { return this.slots[this.selected]; },
    damageSelected(amount = 1) {
      const s = this.slots[this.selected];
      if (!s || !s.durability) return;
      s.durability -= amount;
      if (s.durability <= 0) {
        this.slots[this.selected] = null;
        showChatMessage('Your ' + ITEMS[s.itemId].name + ' broke!');
      }
    },
  };

  /* ========== DROPS ========== */
  const drops = [];
  const ITEM_EMOJI = {
    stick: '🪵', coal: '⚫', iron_ingot: '⬜', gold_ingot: '🟨', diamond: '💎',
    raw_beef: '🥩', cooked_beef: '🍖', raw_pork: '🥓', cooked_pork: '🥓',
    wooden_pickaxe: '⛏️', stone_pickaxe: '⛏️', iron_pickaxe: '⛏️', diamond_pickaxe: '⛏️',
    wooden_sword: '⚔️', stone_sword: '⚔️', iron_sword: '⚔️', diamond_sword: '⚔️',
    wooden_axe: '🪓', stone_axe: '🪓', iron_axe: '🪓',
    wooden_shovel: '🥄', stone_shovel: '🥄',
  };

  function makeDropMesh(itemId) {
    const it = ITEMS[itemId];
    if (it && it.type === 'block' && it.blockId) {
      // Small cube with per-face atlas UVs
      const geo = new THREE.BoxGeometry(0.28, 0.28, 0.28);
      const uv = geo.attributes.uv;
      const tiles = BLOCK_TILES[it.blockId];
      const topTile  = tiles.top    !== undefined ? tiles.top    : tiles.all;
      const sideTile = tiles.side   !== undefined ? tiles.side   : tiles.all;
      const botTile  = tiles.bottom !== undefined ? tiles.bottom : tiles.all;
      // BoxGeometry face order: +X, -X, +Y, -Y, +Z, -Z
      const faceTiles = [sideTile, sideTile, topTile, botTile, sideTile, sideTile];
      for (let face = 0; face < 6; face++) {
        const tileIdx = faceTiles[face];
        const col = tileIdx % 16, row = Math.floor(tileIdx / 16);
        const u0 = col / 16, v0 = 1 - (row + 1) / 16;
        const u1 = (col + 1) / 16, v1 = 1 - row / 16;
        uv.setXY(face * 4 + 0, u0, v0);
        uv.setXY(face * 4 + 1, u1, v0);
        uv.setXY(face * 4 + 2, u1, v1);
        uv.setXY(face * 4 + 3, u0, v1);
      }
      uv.needsUpdate = true;
      return new THREE.Mesh(geo, new THREE.MeshLambertMaterial({ map: atlas, alphaTest: 0.5 }));
    }
    // Item sprite (billboard) with emoji
    const emoji = ITEM_EMOJI[itemId] || '❓';
    const canvas = document.createElement('canvas');
    canvas.width = canvas.height = 64;
    const ctx = canvas.getContext('2d');
    ctx.font = '48px serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(emoji, 32, 32);
    const tex = new THREE.CanvasTexture(canvas);
    tex.magFilter = THREE.NearestFilter;
    const sprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: tex, transparent: true }));
    sprite.scale.set(0.45, 0.45, 0.45);
    return sprite;
  }

  function spawnDrop(x, y, z, itemId, count = 1) {
    const it = ITEMS[itemId];
    if (!it) return;
    const group = new THREE.Group();
    const mainMesh = makeDropMesh(itemId);
    group.add(mainMesh);
    // Shadow — semi-transparent circle on the ground
    const shadowGeo = new THREE.CircleGeometry(0.2, 14);
    const shadowMat = new THREE.MeshBasicMaterial({
      color: 0x000000, transparent: true, opacity: 0.4, depthWrite: false
    });
    const shadow = new THREE.Mesh(shadowGeo, shadowMat);
    shadow.rotation.x = -Math.PI / 2;
    group.add(shadow);
    group.position.set(x + 0.5, y + 0.5, z + 0.5);
    scene.add(group);
    drops.push({
      itemId, count, group, mainMesh, shadow,
      pos: group.position,
      vel: new THREE.Vector3((Math.random() - 0.5) * 3, 3 + Math.random() * 2, (Math.random() - 0.5) * 3),
      age: 0,
      isBlock: it.type === 'block',
    });
  }
  function updateDrops(dt) {
    for (let i = drops.length - 1; i >= 0; i--) {
      const d = drops[i];
      d.age += dt;
      // Physics
      d.vel.y -= 20 * dt;
      d.pos.y += d.vel.y * dt;
      const restY = getTopSurfaceY(d.pos.x, d.pos.z) + 0.25;
      if (d.pos.y < restY) { d.pos.y = restY; d.vel.y = 0; d.vel.x *= 0.7; d.vel.z *= 0.7; }
      d.pos.x += d.vel.x * dt;
      d.pos.z += d.vel.z * dt;
      // Bob the main mesh (visual only)
      d.mainMesh.position.y = Math.sin(d.age * 3) * 0.08;
      // Rotate blocks slowly
      if (d.isBlock) d.mainMesh.rotation.y += dt * 1.6;
      // Shadow stays on the ground
      const gy = getTopSurfaceY(d.pos.x, d.pos.z);
      d.shadow.position.y = (gy + 0.02) - d.pos.y;
      // Pickup
      const dx = d.pos.x - player.pos.x;
      const dy = d.pos.y - player.pos.y;
      const dz = d.pos.z - player.pos.z;
      if (d.age > 0.4 && Math.hypot(dx, dy, dz) < 1.5) {
        if (inventory.add(d.itemId, d.count)) {
          scene.remove(d.group);
          d.group.traverse(o => {
            if (o.geometry) o.geometry.dispose();
            if (o.material) {
              const mats = Array.isArray(o.material) ? o.material : [o.material];
              mats.forEach(x => { if (x.map) x.map.dispose(); x.dispose(); });
            }
          });
          drops.splice(i, 1);
          if (d.itemId === 'diamond') unlockAchievement('diamonds');
          if (d.itemId === 'iron_ingot') unlockAchievement('acquire_hardware');
        }
      }
    }
  }
  function getTopSurfaceY(x, z) {
    const bx = Math.floor(x), bz = Math.floor(z);
    for (let y = H - 1; y >= 0; y--) {
      const b = getBlock(bx, y, bz);
      if (b !== 0 && b !== B.WATER) return y + 1;
    }
    return 0;
  }

  /* ========== PARTICLES ========== */
  const particles = [];
  function spawnParticles(x, y, z, color, count = 8, size = 0.15) {
    for (let i = 0; i < count; i++) {
      const m = new THREE.Mesh(
        new THREE.BoxGeometry(size, size, size),
        new THREE.MeshBasicMaterial({ color })
      );
      m.position.set(
        x + 0.5 + (Math.random() - 0.5) * 0.6,
        y + 0.5 + (Math.random() - 0.5) * 0.6,
        z + 0.5 + (Math.random() - 0.5) * 0.6
      );
      scene.add(m);
      particles.push({
        mesh: m,
        vel: new THREE.Vector3((Math.random() - 0.5) * 4, 2 + Math.random() * 3, (Math.random() - 0.5) * 4),
        life: 0.8, max: 0.8, size,
      });
    }
  }
  function updateParticles(dt) {
    for (let i = particles.length - 1; i >= 0; i--) {
      const p = particles[i];
      p.life -= dt;
      p.vel.y -= 15 * dt;
      p.mesh.position.addScaledVector(p.vel, dt);
      const s = Math.max(0, p.life / p.max);
      p.mesh.scale.setScalar(s);
      if (p.life <= 0) {
        scene.remove(p.mesh);
        p.mesh.geometry.dispose();
        p.mesh.material.dispose();
        particles.splice(i, 1);
      }
    }
  }
  function getBlockParticleColor(blockId) {
    const colors = {
      1: 0x64aa50, 2: 0x866040, 3: 0x808080, 4: 0x6e6e6e, 5: 0xdcc88c,
      6: 0x644628, 7: 0x3c8c32, 8: 0xb48c50, 10: 0xb4dcff, 12: 0x141414,
      13: 0xc8aa8c, 14: 0xf0dc3c, 15: 0x50f0f0, 16: 0xa07846, 17: 0x808080,
      19: 0xf0f0f0, 20: 0xdcdcdc, 21: 0x5ae6e6, 22: 0xf0f5ff,
    };
    return colors[blockId] || 0x888888;
  }

  /* ========== MOBS ========== */
  const MOB_TYPES = {
    cow: { name: 'Cow', hp: 10, color: 0x8b4513, speed: 1.5, hostile: false, drops: [{ id: 'raw_beef', min: 1, max: 3 }] },
    pig: { name: 'Pig', hp: 10, color: 0xffb6c1, speed: 1.5, hostile: false, drops: [{ id: 'raw_pork', min: 1, max: 3 }] },
    sheep: { name: 'Sheep', hp: 8, color: 0xf0f0f0, speed: 1.5, hostile: false, drops: [{ id: 'wool', min: 1, max: 1 }] },
    zombie: { name: 'Zombie', hp: 20, color: 0x4a6b4a, speed: 2.5, hostile: true, damage: 3, drops: [] },
    skeleton: { name: 'Skeleton', hp: 20, color: 0xdddddd, speed: 2.5, hostile: true, damage: 2, drops: [] },
    creeper: { name: 'Creeper', hp: 20, color: 0x44cc44, speed: 2.0, hostile: true, damage: 15, explodes: true, drops: [] },
  };
  const mobs = [];

  function spawnMob(type, x, y, z) {
    const t = MOB_TYPES[type];
    if (!t) return;
    // Body (box)
    const body = new THREE.Mesh(
      new THREE.BoxGeometry(0.7, 0.7, 1.0),
      new THREE.MeshLambertMaterial({ color: t.color })
    );
    body.position.set(0, 0.6, 0);
    // Head
    const head = new THREE.Mesh(
      new THREE.BoxGeometry(0.5, 0.5, 0.5),
      new THREE.MeshLambertMaterial({ color: t.color })
    );
    head.position.set(0, 1.25, -0.4);
    // Legs (4 small boxes)
    const legMat = new THREE.MeshLambertMaterial({ color: t.color });
    const legGeo = new THREE.BoxGeometry(0.25, 0.5, 0.25);
    const legs = [];
    const legPositions = [[-0.25, 0.25, -0.35], [0.25, 0.25, -0.35], [-0.25, 0.25, 0.35], [0.25, 0.25, 0.35]];
    for (const [lx, ly, lz] of legPositions) {
      const leg = new THREE.Mesh(legGeo, legMat);
      leg.position.set(lx, ly, lz);
      legs.push(leg);
    }
    const group = new THREE.Group();
    group.add(body, head, ...legs);
    group.position.set(x, y, z);
    scene.add(group);
    mobs.push({
      type, group, body, head, legs,
      pos: group.position,
      vel: new THREE.Vector3(),
      hp: t.hp, maxHp: t.hp,
      state: 'idle',
      wanderTimer: Math.random() * 3,
      wanderDir: new THREE.Vector3(),
      attackCooldown: 0,
      hurtTimer: 0,
      spec: t,
    });
  }

  function updateMobs(dt) {
    for (const m of mobs) {
      const dx = player.pos.x - m.pos.x;
      const dz = player.pos.z - m.pos.z;
      const dist = Math.hypot(dx, dz);
      const spec = m.spec;

      if (m.hurtTimer > 0) {
        m.hurtTimer -= dt;
        m.body.material.color.setHex(0xff6666);
      } else {
        m.body.material.color.setHex(spec.color);
      }

      if (m.attackCooldown > 0) m.attackCooldown -= dt;

      if (spec.hostile) {
        // Chase player
        if (dist < 20 && dist > 1.5) {
          const nx = dx / dist, nz = dz / dist;
          m.vel.x += (nx * spec.speed - m.vel.x) * Math.min(1, 5 * dt);
          m.vel.z += (nz * spec.speed - m.vel.z) * Math.min(1, 5 * dt);
        }
        // Attack when close
        if (dist < 1.8 && m.attackCooldown <= 0) {
          m.attackCooldown = 1.2;
          damagePlayer(spec.damage);
          const dxx = player.pos.x - m.pos.x;
          const dzz = player.pos.z - m.pos.z;
          m.group.rotation.y = Math.atan2(-dxx, -dzz);
        }
      } else {
        // Passive — wander
        m.wanderTimer -= dt;
        if (m.wanderTimer <= 0) {
          m.wanderTimer = 2 + Math.random() * 3;
          const ang = Math.random() * Math.PI * 2;
          m.wanderDir.set(Math.cos(ang), 0, Math.sin(ang));
        }
        m.vel.x += (m.wanderDir.x * spec.speed - m.vel.x) * Math.min(1, 3 * dt);
        m.vel.z += (m.wanderDir.z * spec.speed - m.vel.z) * Math.min(1, 3 * dt);
        // Flee if hit
        if (m.hurtTimer > 0 && dist < 5) {
          m.vel.x -= (dx / dist) * spec.speed * 2;
          m.vel.z -= (dz / dist) * spec.speed * 2;
        }
      }

      // Apply velocity + gravity
      m.vel.y -= 25 * dt;
      m.pos.x += m.vel.x * dt;
      m.pos.z += m.vel.z * dt;
      m.pos.y += m.vel.y * dt;

      // Simple collision with ground
      const groundY = getTopSurfaceY(m.pos.x, m.pos.z);
      if (m.pos.y <= groundY) {
        m.pos.y = groundY;
        m.vel.y = 0;
        // Jump over obstacles
        const aheadX = m.pos.x + m.vel.x * 0.2;
        const aheadZ = m.pos.z + m.vel.z * 0.2;
        const obstacleY = getTopSurfaceY(aheadX, aheadZ);
        if (obstacleY > groundY + 0.5) {
          m.vel.y = 7;
        }
      }

      // Face movement direction (mob's head is at -Z, so negate for forward-facing)
      if (Math.hypot(m.vel.x, m.vel.z) > 0.1) {
        m.group.rotation.y = Math.atan2(-m.vel.x, -m.vel.z);
      }
      // Leg animation
      const walkSpeed = Math.hypot(m.vel.x, m.vel.z);
      const legPhase = performance.now() * 0.008 * walkSpeed;
      for (let i = 0; i < m.legs.length; i++) {
        const phase = (i % 2 === 0 ? 1 : -1) * (i < 2 ? 1 : -1);
        m.legs[i].rotation.x = Math.sin(legPhase) * 0.5 * phase;
      }
    }
  }

  function damagePlayer(amount) {
    if (player.gameMode === 'creative') return;
    if (player.invuln > 0) return;
    player.health -= amount;
    player.invuln = 0.5;
    flashScreen();
    if (player.health <= 0) {
      player.health = 0;
      die();
    }
    updateHUD();
  }

  function die() {
    showChatMessage('You died! Respawning...');
    player.health = player.maxHealth;
    player.hunger = player.maxHunger;
    player.pos.copy(spawnPoint);
    player.vel.set(0, 0, 0);
    player.invuln = 2.0;
    updateHUD();
  }

  /* ========== TOOL SYSTEM ========== */
  function miningTime(blockId, tool) {
    const base = BLOCK_HARDNESS[blockId] || 1;
    if (base > 100) return Infinity;
    if (!tool || tool.type !== 'tool') return base;
    const preferred = BLOCK_TOOL[blockId];
    if (preferred && tool.kind === preferred) {
      // Faster
      return base / tool.power;
    }
    return base;
  }

  /* ========== RAYCAST ========== */
  function raycastBlock(origin, direction, maxDist) {
    let x = Math.floor(origin.x), y = Math.floor(origin.y), z = Math.floor(origin.z);
    const stepX = Math.sign(direction.x) || 1;
    const stepY = Math.sign(direction.y) || 1;
    const stepZ = Math.sign(direction.z) || 1;
    const tDX = Math.abs(1 / (direction.x || 1e-9));
    const tDY = Math.abs(1 / (direction.y || 1e-9));
    const tDZ = Math.abs(1 / (direction.z || 1e-9));
    let tMX = stepX > 0 ? (x + 1 - origin.x) * tDX : (origin.x - x) * tDX;
    let tMY = stepY > 0 ? (y + 1 - origin.y) * tDY : (origin.y - y) * tDY;
    let tMZ = stepZ > 0 ? (z + 1 - origin.z) * tDZ : (origin.z - z) * tDZ;
    let face = null, t = 0, iter = 0;
    while (t < maxDist && iter < 200) {
      iter++;
      if (x < 0 || x >= W || y < 0 || y >= H || z < 0 || z >= D) return null;
      const b = getBlock(x, y, z);
      if (b !== 0 && b !== B.WATER) return { x, y, z, face, block: b };
      if (tMX < tMY && tMX < tMZ) { t = tMX; tMX += tDX; x += stepX; face = [-stepX, 0, 0]; }
      else if (tMY < tMZ) { t = tMY; tMY += tDY; y += stepY; face = [0, -stepY, 0]; }
      else { t = tMZ; tMZ += tDZ; z += stepZ; face = [0, 0, -stepZ]; }
    }
    return null;
  }

  function raycastMob(origin, direction, maxDist) {
    let closest = null, closestT = Infinity;
    for (const m of mobs) {
      const cx = m.pos.x, cy = m.pos.y + 0.75, cz = m.pos.z;
      // Simple sphere approximation
      const dx = cx - origin.x, dy = cy - origin.y, dz = cz - origin.z;
      const t = dx * direction.x + dy * direction.y + dz * direction.z;
      if (t < 0 || t > maxDist) continue;
      const px = origin.x + direction.x * t;
      const py = origin.y + direction.y * t;
      const pz = origin.z + direction.z * t;
      const d = Math.hypot(px - cx, py - cy, pz - cz);
      if (d < 1.0 && t < closestT) { closestT = t; closest = m; }
    }
    return closest;
  }

  /* ========== MINING STATE ========== */
  const mining = { block: null, progress: 0, target: null };
  const highlightMesh = new THREE.Mesh(
    new THREE.BoxGeometry(1.005, 1.005, 1.005),
    new THREE.MeshBasicMaterial({ color: 0x000000, wireframe: true, transparent: true, opacity: 0.6 })
  );
  highlightMesh.visible = false;
  scene.add(highlightMesh);

  function startMining(hit) {
    if (!hit) return;
    mining.block = hit;
    mining.progress = 0;
    mining.target = getBlock(hit.x, hit.y, hit.z);
  }
  function stopMining() {
    mining.block = null;
    mining.progress = 0;
    crackMesh.visible = false;
    const el = document.querySelector('.mc-mining');
    if (el) el.style.display = 'none';
  }
  function updateMining(dt) {
    if (!mining.block) return;
    const tool = inventory.getSelected()?.itemId;
    const toolSpec = tool ? ITEMS[tool] : null;
    const need = miningTime(mining.target, toolSpec);
    if (need === Infinity) {
      stopMining();
      return;
    }
    mining.progress += dt;
    const pct = Math.min(100, mining.progress / need * 100);
    let el = document.querySelector('.mc-mining');
    if (!el) {
      el = document.createElement('div');
      el.className = 'mc-mining';
      el.innerHTML = '<i></i>';
      document.body.appendChild(el);
    }
    el.style.display = 'block';
    el.querySelector('i').style.width = pct + '%';

    // Crack overlay
    const lvl = Math.min(9, Math.floor(mining.progress / need * 10));
    crackMat.map = crackTextures[lvl];
    crackMat.needsUpdate = true;
    crackMesh.position.set(mining.block.x + 0.5, mining.block.y + 0.5, mining.block.z + 0.5);
    crackMesh.visible = true;

    if (mining.progress >= need) {
      const b = mining.target;
      const bx = mining.block.x, by = mining.block.y, bz = mining.block.z;
      // Drop item
      const dropId = BLOCK_DROPS[b];
      if (dropId) spawnDrop(bx, by, bz, dropId, 1);
      // Particles
      spawnParticles(bx, by, bz, getBlockParticleColor(b), 10, 0.15);
      // Remove block
      setBlockAndRebuild(bx, by, bz, 0);
      // Damage tool
      if (toolSpec && toolSpec.type === 'tool') inventory.damageSelected(1);
      // Achievements
      if (b === B.LOG) unlockAchievement('getting_wood');
      if (b === B.DIAMOND_ORE) unlockAchievement('diamonds');
      if (toolSpec && toolSpec.kind === 'pickaxe') unlockAchievement('time_to_mine');
      stopMining();
    }
  }

  /* ========== BLOCK PLACEMENT ========== */
  function placeBlock() {
    const origin = camera.position.clone();
    const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(camera.quaternion);
    const hit = raycastBlock(origin, dir, 6);
    if (!hit || !hit.face) return;
    const [fx, fy, fz] = hit.face;
    const bx = hit.x + fx, by = hit.y + fy, bz = hit.z + fz;
    if (by < 0 || by >= H) return;
    // Can't place inside player
    if (bx === Math.floor(player.pos.x) && bz === Math.floor(player.pos.z)
        && (by === Math.floor(player.pos.y) || by === Math.floor(player.pos.y + 1))) return;
    const existing = getBlock(bx, by, bz);
    if (existing !== 0 && existing !== B.WATER) return;

    const sel = inventory.getSelected();
    if (!sel) return;
    const spec = ITEMS[sel.itemId];
    if (!spec || spec.type !== 'block') return;

    setBlockAndRebuild(bx, by, bz, spec.blockId);
    spawnParticles(bx, by, bz, getBlockParticleColor(spec.blockId), 3, 0.1);

    if (player.gameMode !== 'creative') inventory.removeFromSelected(1);
    if (spec.blockId === B.CRAFTING) unlockAchievement('benchmark');
    if (spec.blockId === B.FURNACE) unlockAchievement('hot_topic');
    if (spec.blockId === B.DIAMOND_BLOCK) unlockAchievement('diamonds');
  }

  /* ========== COMBAT ========== */
  function attack() {
    const origin = camera.position.clone();
    const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(camera.quaternion);
    const mob = raycastMob(origin, dir, 4);
    if (!mob) return;
    const sel = inventory.getSelected();
    const spec = sel ? ITEMS[sel.itemId] : null;
    let damage = 2;
    if (spec && spec.type === 'tool' && spec.kind === 'sword') damage = spec.damage;
    mob.hp -= damage;
    mob.hurtTimer = 0.3;
    // Knockback
    const dx = mob.pos.x - player.pos.x, dz = mob.pos.z - player.pos.z;
    const d = Math.hypot(dx, dz) || 1;
    mob.vel.x = (dx / d) * 5;
    mob.vel.z = (dz / d) * 5;
    mob.vel.y = 4;
    // Damage sword
    if (spec && spec.type === 'tool') inventory.damageSelected(1);
    // Particles
    spawnParticles(Math.floor(mob.pos.x), Math.floor(mob.pos.y), Math.floor(mob.pos.z), 0xff4444, 4, 0.1);

    if (mob.hp <= 0) {
      // Drops
      for (const dr of mob.spec.drops) {
        const cnt = dr.min + Math.floor(Math.random() * (dr.max - dr.min + 1));
        spawnDrop(Math.floor(mob.pos.x), Math.floor(mob.pos.y), Math.floor(mob.pos.z), dr.id, cnt);
      }
      // Particles
      spawnParticles(Math.floor(mob.pos.x), Math.floor(mob.pos.y), Math.floor(mob.pos.z), 0x888888, 8, 0.15);
      scene.remove(mob.group);
      mob.group.traverse(o => { if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); });
      mobs.splice(mobs.indexOf(mob), 1);
      if (mob.spec.hostile) unlockAchievement('monster_hunter');
    }
  }

  /* ========== CRAFTING ========== */
  const RECIPES = [
    { out: 'planks', count: 4, ing: { log: 1 } },
    { out: 'stick', count: 4, ing: { planks: 2 } },
    { out: 'crafting_table', count: 1, ing: { planks: 4 } },
    { out: 'wooden_pickaxe', count: 1, ing: { planks: 3, stick: 2 } },
    { out: 'wooden_sword', count: 1, ing: { planks: 2, stick: 1 } },
    { out: 'wooden_axe', count: 1, ing: { planks: 3, stick: 2 } },
    { out: 'wooden_shovel', count: 1, ing: { planks: 1, stick: 2 } },
    { out: 'stone_pickaxe', count: 1, ing: { cobblestone: 3, stick: 2 } },
    { out: 'stone_sword', count: 1, ing: { cobblestone: 2, stick: 1 } },
    { out: 'stone_axe', count: 1, ing: { cobblestone: 3, stick: 2 } },
    { out: 'stone_shovel', count: 1, ing: { cobblestone: 1, stick: 2 } },
    { out: 'iron_pickaxe', count: 1, ing: { iron_ingot: 3, stick: 2 } },
    { out: 'iron_sword', count: 1, ing: { iron_ingot: 2, stick: 1 } },
    { out: 'iron_axe', count: 1, ing: { iron_ingot: 3, stick: 2 } },
    { out: 'diamond_pickaxe', count: 1, ing: { diamond: 3, stick: 2 } },
    { out: 'diamond_sword', count: 1, ing: { diamond: 2, stick: 1 } },
    { out: 'furnace', count: 1, ing: { cobblestone: 8 } },
    { out: 'iron_block', count: 1, ing: { iron_ingot: 9 } },
    { out: 'diamond_block', count: 1, ing: { diamond: 9 } },
  ];
  function canCraft(r) {
    for (const [id, need] of Object.entries(r.ing)) {
      if (inventory.count(id) < need) return false;
    }
    return true;
  }
  function craft(recipeIdx) {
    const r = RECIPES[recipeIdx];
    if (!canCraft(r)) return;
    for (const [id, need] of Object.entries(r.ing)) {
      inventory.remove(id, need);
    }
    inventory.add(r.out, r.count);
    showChatMessage('Crafted ' + ITEMS[r.out].name + ' x' + r.count);
  }

  /* ========== FURNACE ========== */
  function smeltAtFurnace() {
    if (inventory.count('iron_ingot') >= 0 && inventory.count('coal') > 0) {
      // Simple smelt: use coal to cook raw ore if any
    }
    // Simple: if have cobblestone, cook it? No, smelting recipes:
    // iron_ingot already comes from iron_ore drops (we made iron_ore drop iron_ingot directly)
    // Simpler: raw_beef -> cooked_beef with coal
    if (inventory.count('raw_beef') > 0 && inventory.count('coal') > 0) {
      inventory.remove('raw_beef', 1);
      inventory.remove('coal', 1);
      inventory.add('cooked_beef', 1);
      showChatMessage('Smelted Cooked Beef');
      return;
    }
    if (inventory.count('raw_pork') > 0 && inventory.count('coal') > 0) {
      inventory.remove('raw_pork', 1);
      inventory.remove('coal', 1);
      inventory.add('cooked_pork', 1);
      showChatMessage('Smelted Cooked Pork');
      return;
    }
    showChatMessage('Nothing to smelt — need raw food + coal');
  }

  /* ========== ACHIEVEMENTS ========== */
  const ACHIEVEMENTS = {
    taking_inventory: { name: 'Taking Inventory', desc: 'Open your inventory', icon: '📦' },
    getting_wood: { name: 'Getting Wood', desc: 'Punch a tree', icon: '🪵' },
    benchmark: { name: 'Benchmarking', desc: 'Craft a crafting table', icon: '🛠️' },
    time_to_mine: { name: 'Time to Mine!', desc: 'Use a pickaxe', icon: '⛏️' },
    hot_topic: { name: 'Hot Topic', desc: 'Construct a furnace', icon: '🔥' },
    acquire_hardware: { name: 'Acquire Hardware', desc: 'Smelt an iron ingot', icon: '⚙️' },
    monster_hunter: { name: 'Monster Hunter', desc: 'Kill a monster', icon: '⚔️' },
    diamonds: { name: 'DIAMONDS!', desc: 'Get a diamond', icon: '💎' },
    open_chat: { name: 'Commands', desc: 'Open the chat bar', icon: '💬' },
  };
  const unlockedAch = new Set();
  function unlockAchievement(id) {
    if (unlockedAch.has(id)) return;
    unlockedAch.add(id);
    const a = ACHIEVEMENTS[id];
    if (!a) return;
    const el = document.createElement('div');
    el.className = 'mc-achievement';
    el.innerHTML = `<div class="icon">${a.icon}</div>
      <div><div class="t1">Achievement Unlocked</div>
      <div class="t2">${a.name}</div>
      <div class="t3">${a.desc}</div></div>`;
    document.body.appendChild(el);
    setTimeout(() => {
      el.style.transition = 'opacity 0.4s, transform 0.4s';
      el.style.opacity = '0';
      el.style.transform = 'translateX(100%)';
      setTimeout(() => el.remove(), 400);
    }, 3500);
  }

  /* ========== CHAT / COMMANDS ========== */
  const chatLog = [];
  function showChatMessage(msg) {
    chatLog.push({ msg, time: performance.now() });
    renderChatLog();
  }
  function renderChatLog() {
    const log = document.querySelector('.mc-chat-log');
    if (!log) return;
    const now = performance.now();
    log.innerHTML = chatLog.filter(c => now - c.time < 6000).map(c => `<div class="mc-chat-msg">${escapeHtml(c.msg)}</div>`).join('');
  }
  function escapeHtml(s) {
    return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }
  let chatOpen = false;
  function openChat() {
    chatOpen = true;
    const el = document.querySelector('.mc-chat');
    if (el) el.classList.remove('hidden');
    const inp = document.querySelector('.mc-chat-input');
    if (inp) { inp.value = ''; inp.focus(); }
    if (document.pointerLockElement) document.exitPointerLock();
    unlockAchievement('open_chat');
  }
  function closeChat() {
    chatOpen = false;
    const el = document.querySelector('.mc-chat');
    if (el) el.classList.add('hidden');
  }
  function executeCommand(cmd) {
    const parts = cmd.trim().split(/\s+/);
    if (parts[0] !== '/') { showChatMessage('<player> ' + cmd); return; }
    const name = parts[0].slice(1).toLowerCase();
    const args = parts.slice(1);
    switch (name) {
      case 'gamemode':
      case 'gm':
        if (args[0] === 'creative' || args[0] === 'c' || args[0] === '1') {
          player.gameMode = 'creative';
          showChatMessage('Game mode set to Creative');
          showModeBanner('Creative Mode');
        } else if (args[0] === 'survival' || args[0] === 's' || args[0] === '0') {
          player.gameMode = 'survival';
          showChatMessage('Game mode set to Survival');
          showModeBanner('Survival Mode');
        } else {
          showChatMessage('Usage: /gamemode survival|creative');
        }
        break;
      case 'time':
        if (args[0] === 'set') {
          const t = args[1];
          if (t === 'day' || t === '1000') timeOfDay = 1000;
          else if (t === 'noon' || t === '6000') timeOfDay = 6000;
          else if (t === 'night' || t === '13000') timeOfDay = 13000;
          else if (t === 'midnight' || t === '18000') timeOfDay = 18000;
          else if (t === 'sunset' || t === '12000') timeOfDay = 12000;
          else if (t === 'sunrise' || t === '23000') timeOfDay = 23000;
          else timeOfDay = parseInt(t) || 0;
          showChatMessage('Time set to ' + Math.floor(timeOfDay));
        } else {
          showChatMessage('Usage: /time set day|night|noon|midnight|<ticks>');
        }
        break;
      case 'give':
        if (args[0] && ITEMS[args[0]]) {
          const cnt = parseInt(args[1]) || 1;
          inventory.add(args[0], cnt);
          showChatMessage('Gave ' + cnt + ' × ' + ITEMS[args[0]].name);
        } else {
          showChatMessage('Unknown item: ' + (args[0] || '?'));
        }
        break;
      case 'tp':
        if (args.length >= 3) {
          player.pos.set(parseFloat(args[0]) + 0.5, parseFloat(args[1]), parseFloat(args[2]) + 0.5);
          player.vel.set(0, 0, 0);
          showChatMessage('Teleported to ' + args.join(', '));
        } else {
          showChatMessage('Usage: /tp <x> <y> <z>');
        }
        break;
      case 'kill':
        for (const m of [...mobs]) {
          scene.remove(m.group);
          m.group.traverse(o => { if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); });
        }
        mobs.length = 0;
        showChatMessage('Killed all mobs');
        break;
      case 'spawn':
        if (args[0] && MOB_TYPES[args[0]]) {
          const ang = Math.random() * Math.PI * 2;
          const dist = 5 + Math.random() * 5;
          const mx = player.pos.x + Math.cos(ang) * dist;
          const mz = player.pos.z + Math.sin(ang) * dist;
          const my = getTopSurfaceY(mx, mz);
          spawnMob(args[0], mx, my, mz);
          showChatMessage('Spawned ' + MOB_TYPES[args[0]].name);
        } else {
          showChatMessage('Usage: /spawn cow|pig|sheep|zombie|skeleton|creeper');
        }
        break;
      case 'help':
        showChatMessage('Commands: /gamemode, /time, /give, /tp, /kill, /spawn, /help');
        break;
      default:
        showChatMessage('Unknown command: ' + name);
    }
  }
  function showModeBanner(text) {
    let el = document.querySelector('.mc-mode-banner');
    if (!el) {
      el = document.createElement('div');
      el.className = 'mc-mode-banner';
      document.body.appendChild(el);
    }
    el.textContent = text;
    el.classList.add('show');
    setTimeout(() => el.classList.remove('show'), 1500);
  }

  /* ========== DAY/NIGHT ========== */
  let timeOfDay = 1000;  // ticks 0-24000

  function updateDayNight(dt) {
    timeOfDay = (timeOfDay + dt * 180) % 24000;
    const angle = (timeOfDay / 24000) * Math.PI * 2 - Math.PI / 2;
    const sunX = Math.cos(angle) * 60;
    const sunY = Math.sin(angle) * 60;
    sunLight.position.set(sunX + player.pos.x, Math.max(1, sunY), sunZ = 40);
    sunMesh.position.set(sunX * 3 + player.pos.x, sunY * 3, 40);
    moonMesh.position.set(-sunX * 3 + player.pos.x, -sunY * 3, 40);

    const lightLevel = Math.max(0, Math.sin(angle));
    const skyColor = new THREE.Color(0x000000).lerp(new THREE.Color(0x87ceeb), lightLevel);
    scene.background = skyColor;
    scene.fog.color = skyColor;
    sunLight.intensity = 0.15 + lightLevel * 1.2;
    hemiLight.intensity = 0.25 + lightLevel * 0.85;
  }
  var sunZ;

  /* ========== HUD ========== */
  let statsEl = null, hotbarEl = null, invEl = null, craftingEl = null, chatEl = null;

  function setHUD() {
    hudEl.innerHTML = `<div class="mc-crosshair"></div>`;
  }

  function createHotbar() {
    hotbarEl = document.createElement('div');
    hotbarEl.className = 'mc-hotbar';
    document.body.appendChild(hotbarEl);
    renderHotbar();
  }
  function renderHotbar() {
    if (!hotbarEl) return;
    hotbarEl.innerHTML = '';
    for (let i = 0; i < 9; i++) {
      const slot = document.createElement('div');
      slot.className = 'mc-slot' + (i === inventory.selected ? ' selected' : '');
      slot.dataset.i = i;
      const num = document.createElement('div');
      num.className = 'num';
      num.textContent = i + 1;
      slot.appendChild(num);
      const s = inventory.slots[i];
      if (s) {
        const spec = ITEMS[s.itemId];
        if (spec && spec.type === 'block' && spec.blockId) {
          const icon = document.createElement('canvas');
          icon.width = icon.height = 32;
          const ctx = icon.getContext('2d');
          const tiles = BLOCK_TILES[spec.blockId];
          const tileIdx = tiles.all !== undefined ? tiles.all : tiles.top;
          const col = tileIdx % 16, row = Math.floor(tileIdx / 16);
          ctx.drawImage(atlasCanvas, col * 16, row * 16, 16, 16, 0, 0, 32, 32);
          slot.appendChild(icon);
        } else if (spec) {
          // Emoji or colored box for items
          const emojiMap = {
            stick: '🪵', coal: '⚫', iron_ingot: '⬜', gold_ingot: '🟨', diamond: '💎',
            raw_beef: '🥩', cooked_beef: '🍖', raw_pork: '🥓', cooked_pork: '🥓',
            wooden_pickaxe: '⛏️', stone_pickaxe: '⛏️', iron_pickaxe: '⛏️', diamond_pickaxe: '⛏️',
            wooden_sword: '⚔️', stone_sword: '⚔️', iron_sword: '⚔️', diamond_sword: '⚔️',
            wooden_axe: '🪓', stone_axe: '🪓', iron_axe: '🪓',
            wooden_shovel: '🥄', stone_shovel: '🥄',
          };
          const em = document.createElement('div');
          em.className = 'emoji';
          em.textContent = emojiMap[s.itemId] || '?';
          slot.appendChild(em);
        }
        if (s.count > 1) {
          const c = document.createElement('div');
          c.className = 'count';
          c.textContent = s.count;
          slot.appendChild(c);
        }
        if (s.durability) {
          const d = document.createElement('div');
          d.className = 'dur';
          const fill = document.createElement('i');
          const pct = s.durability / ITEMS[s.itemId].dur * 100;
          fill.style.width = pct + '%';
          fill.style.background = pct > 50 ? '#4caf50' : pct > 20 ? '#ff9800' : '#f44336';
          d.appendChild(fill);
          slot.appendChild(d);
        }
      }
      slot.addEventListener('click', () => selectSlot(i));
      hotbarEl.appendChild(slot);
    }
  }
  function selectSlot(i) {
    inventory.selected = i;
    renderHotbar();
  }

  function createStats() {
    statsEl = document.createElement('div');
    statsEl.className = 'mc-stats';
    document.body.appendChild(statsEl);
    updateHUD();
  }
  function updateHUD() {
    if (!statsEl) return;
    let hpHTML = '<div class="mc-bar">';
    for (let i = 0; i < 10; i++) {
      const filled = i < Math.ceil(player.health / 2);
      hpHTML += `<div class="pip heart ${filled ? '' : 'empty'}">${filled ? '❤' : ''}</div>`;
    }
    hpHTML += '</div>';
    let hungerHTML = '<div class="mc-bar">';
    for (let i = 0; i < 10; i++) {
      const filled = i < Math.ceil(player.hunger / 2);
      hungerHTML += `<div class="pip hunger ${filled ? '' : 'empty'}">${filled ? '🍗' : ''}</div>`;
    }
    hungerHTML += '</div>';
    const xpPct = Math.min(100, player.xp / 100 * 100);
    const xpHtml = `<div class="mc-xp"><i style="width:${xpPct}%"></i></div>`;
    statsEl.innerHTML = hungerHTML + hpHTML + xpHtml + `<div class="mc-level">Lv ${player.xpLevel}</div>`;
  }

  function createInventoryUI() {
    invEl = document.createElement('div');
    invEl.className = 'mc-inventory hidden';
    invEl.innerHTML = `<div class="mc-inv-panel"><div class="mc-inv-title">Inventory</div><div class="mc-inv-grid"></div></div>`;
    document.body.appendChild(invEl);
    invEl.addEventListener('click', (e) => { if (e.target === invEl) toggleInventory(); });
  }
  function renderInventoryUI() {
    if (!invEl) return;
    const grid = invEl.querySelector('.mc-inv-grid');
    grid.innerHTML = '';
    for (let i = 0; i < 36; i++) {
      const s = inventory.slots[i];
      const slot = document.createElement('div');
      slot.className = 'mc-inv-slot';
      slot.dataset.i = i;
      if (s) {
        const spec = ITEMS[s.itemId];
        if (spec && spec.type === 'block' && spec.blockId) {
          const icon = document.createElement('canvas');
          icon.width = icon.height = 28;
          const ctx = icon.getContext('2d');
          const tiles = BLOCK_TILES[spec.blockId];
          const tileIdx = tiles.all !== undefined ? tiles.all : tiles.top;
          const col = tileIdx % 16, row = Math.floor(tileIdx / 16);
          ctx.drawImage(atlasCanvas, col * 16, row * 16, 16, 16, 0, 0, 28, 28);
          slot.appendChild(icon);
        } else if (spec) {
          const em = document.createElement('div');
          em.className = 'emoji';
          const emojiMap = {
            stick: '🪵', coal: '⚫', iron_ingot: '⬜', gold_ingot: '🟨', diamond: '💎',
            raw_beef: '🥩', cooked_beef: '🍖', raw_pork: '🥓', cooked_pork: '🥓',
            wooden_pickaxe: '⛏️', stone_pickaxe: '⛏️', iron_pickaxe: '⛏️', diamond_pickaxe: '⛏️',
            wooden_sword: '⚔️', stone_sword: '⚔️', iron_sword: '⚔️', diamond_sword: '⚔️',
            wooden_axe: '🪓', stone_axe: '🪓', iron_axe: '🪓',
            wooden_shovel: '🥄', stone_shovel: '🥄',
          };
          em.textContent = emojiMap[s.itemId] || '?';
          slot.appendChild(em);
        }
        if (s.count > 1) {
          const c = document.createElement('div');
          c.className = 'count';
          c.textContent = s.count;
          slot.appendChild(c);
        }
        if (s.durability) {
          const d = document.createElement('div');
          d.className = 'dur';
          const fill = document.createElement('i');
          const pct = s.durability / ITEMS[s.itemId].dur * 100;
          fill.style.width = pct + '%';
          fill.style.background = pct > 50 ? '#4caf50' : pct > 20 ? '#ff9800' : '#f44336';
          d.appendChild(fill);
          slot.appendChild(d);
        }
        // Food — click to eat
        if (spec && spec.type === 'food') {
          slot.addEventListener('click', () => eatFood(i));
        }
      }
      grid.appendChild(slot);
    }
  }
  function eatFood(slotIdx) {
    if (player.hunger >= player.maxHunger) return;
    const s = inventory.slots[slotIdx];
    if (!s) return;
    const spec = ITEMS[s.itemId];
    if (!spec || spec.type !== 'food') return;
    player.hunger = Math.min(player.maxHunger, player.hunger + spec.hunger);
    inventory.slots[slotIdx] = s.count > 1 ? { ...s, count: s.count - 1 } : null;
    updateHUD();
    renderHotbar();
    renderInventoryUI();
    showChatMessage('Ate ' + spec.name);
  }
  function toggleInventory() {
    if (!invEl) return;
    if (invEl.classList.contains('hidden')) {
      invEl.classList.remove('hidden');
      renderInventoryUI();
      if (document.pointerLockElement) document.exitPointerLock();
      unlockAchievement('taking_inventory');
    } else {
      invEl.classList.add('hidden');
    }
  }

  function createCraftingUI() {
    craftingEl = document.createElement('div');
    craftingEl.className = 'mc-crafting hidden';
    craftingEl.innerHTML = `<div class="mc-craft-panel"><div class="mc-craft-title">Crafting</div><div class="mc-craft-list"></div></div>`;
    document.body.appendChild(craftingEl);
    craftingEl.addEventListener('click', (e) => { if (e.target === craftingEl) toggleCrafting(); });
  }
  function renderCraftingUI() {
    if (!craftingEl) return;
    const list = craftingEl.querySelector('.mc-craft-list');
    list.innerHTML = '';
    RECIPES.forEach((r, i) => {
      const can = canCraft(r);
      const item = document.createElement('div');
      item.className = 'mc-craft-item' + (can ? '' : ' unavailable');
      const spec = ITEMS[r.out];
      let ingStr = Object.entries(r.ing).map(([id, n]) => `${ITEMS[id].name} ×${n}`).join(' + ');
      item.innerHTML = `<div class="emoji">📦</div><div class="info"><div class="name">${spec.name} ×${r.count}</div><div class="ing">${ingStr}</div></div>`;
      if (can) item.addEventListener('click', () => { craft(i); renderCraftingUI(); renderHotbar(); });
      list.appendChild(item);
    });
  }
  function toggleCrafting() {
    if (!craftingEl) return;
    if (craftingEl.classList.contains('hidden')) {
      craftingEl.classList.remove('hidden');
      renderCraftingUI();
      if (document.pointerLockElement) document.exitPointerLock();
    } else {
      craftingEl.classList.add('hidden');
    }
  }

  function createChatUI() {
    chatEl = document.createElement('div');
    chatEl.className = 'mc-chat hidden';
    chatEl.innerHTML = `<div class="mc-chat-log"></div><input class="mc-chat-input" placeholder="Type a command (try /help)" />`;
    document.body.appendChild(chatEl);
    const inp = chatEl.querySelector('.mc-chat-input');
    inp.addEventListener('keydown', (e) => {
      if (e.code === 'Enter') {
        const v = inp.value.trim();
        if (v) executeCommand(v);
        closeChat();
        e.preventDefault();
      } else if (e.code === 'Escape') {
        closeChat();
        e.preventDefault();
      }
    });
  }

  /* ========== PHYSICS ========== */
  function collidesAt(x, y, z) {
    const hw = player.width / 2;
    const minX = Math.floor(x - hw), maxX = Math.floor(x + hw);
    const minY = Math.floor(y), maxY = Math.floor(y + player.height);
    const minZ = Math.floor(z - hw), maxZ = Math.floor(z + hw);
    for (let bx = minX; bx <= maxX; bx++) {
      for (let by = minY; by <= maxY; by++) {
        for (let bz = minZ; bz <= maxZ; bz++) {
          const b = getBlock(bx, by, bz);
          if (b !== 0 && b !== B.WATER) return true;
        }
      }
    }
    return false;
  }

  const keys = new Set();
  let gameState = 'menu';
  let lastSpacePress = 0;

  // ---- Sprint state ----
  let sprintToggle = false;       // true while double-tap sprint is active
  let lastWPressTime = 0;         // timestamp of last W keydown (for double-tap detection)
  const SPRINT_MULT = 1.4;        // 1.4× speed
  const SPRINT_HUNGER_MULT = 2.0; // hunger drains 2× faster
  const DOUBLE_TAP_WINDOW = 300;  // ms

  function updatePlayer(dt) {
    let f = 0, s = 0;
    if (keys.has('KeyW')) f += 1;
    if (keys.has('KeyS')) f -= 1;
    if (keys.has('KeyD')) s += 1;
    if (keys.has('KeyA')) s -= 1;
    const len = Math.hypot(f, s);
    if (len > 0) { f /= len; s /= len; }

    const movingForward = keys.has('KeyW');
    const holdingSprintKey = keys.has('ControlLeft') || keys.has('ControlRight') || keys.has('KeyR');
    const wantsSprint = (sprintToggle || holdingSprintKey) && movingForward;
    const canSprint = player.hunger > 6 && player.gameMode !== 'creative';
    const isSprinting = wantsSprint && canSprint;
    player.sprinting = isSprinting;   // exposed for HUD / FOV if needed

    const baseSpeed = player.gameMode === 'creative' ? 8.0 : 4.3;
    const speed = isSprinting ? baseSpeed * SPRINT_MULT : baseSpeed;
    const fx = -Math.sin(player.yaw), fz = -Math.cos(player.yaw);
    const rx = Math.cos(player.yaw), rz = -Math.sin(player.yaw);
    const wishX = (fx * f + rx * s) * speed;
    const wishZ = (fz * f + rz * s) * speed;

    player.vel.x += (wishX - player.vel.x) * Math.min(1, 14 * dt);
    player.vel.z += (wishZ - player.vel.z) * Math.min(1, 14 * dt);

    if (player.gameMode === 'creative') {
      // Creative flight
      if (keys.has('Space')) player.vel.y = 6;
      else if (keys.has('ShiftLeft') || keys.has('ShiftRight')) player.vel.y = -6;
      else player.vel.y = 0;
    } else {
      // Jump
      if (player.onGround && keys.has('Space')) {
        player.vel.y = 9.5;
        player.onGround = false;
      }
      player.vel.y -= 32 * dt;
      if (player.vel.y < -60) player.vel.y = -60;
    }

    // Move with collision
    const hw = player.width / 2;
    let nx = player.pos.x + player.vel.x * dt;
    if (!collidesAt(nx, player.pos.y, player.pos.z)) player.pos.x = nx;
    else player.vel.x = 0;

    let nz = player.pos.z + player.vel.z * dt;
    if (!collidesAt(player.pos.x, player.pos.y, nz)) player.pos.z = nz;
    else player.vel.z = 0;

    let ny = player.pos.y + player.vel.y * dt;
    if (!collidesAt(player.pos.x, ny, player.pos.z)) {
      player.pos.y = ny;
      player.onGround = false;
    } else {
      if (player.vel.y < 0) {
        player.pos.y = Math.ceil(ny);
        player.onGround = true;
      }
      player.vel.y = 0;
    }

    if (player.gameMode !== 'creative') {
      if (!collidesAt(player.pos.x, player.pos.y - 0.1, player.pos.z)) player.onGround = false;
    }

    // Hunger drain (faster when sprinting)
    if (player.gameMode === 'survival') {
      player.hungerTimer += dt * (isSprinting ? SPRINT_HUNGER_MULT : 1);
      if (player.hungerTimer > 30) {
        player.hungerTimer = 0;
        if (player.hunger > 0) {
          player.hunger = Math.max(0, player.hunger - 1);
          if (player.hunger <= 0) {
            player.health = Math.max(0, player.health - 1);
            if (player.health <= 0) die();
          }
          updateHUD();
        }
      }
      // Regen
      if (player.hunger >= 18 && player.health < player.maxHealth) {
        player.regenTimer = (player.regenTimer || 0) + dt;
        if (player.regenTimer > 4) {
          player.regenTimer = 0;
          player.health = Math.min(player.maxHealth, player.health + 1);
          updateHUD();
        }
      }
    }

    if (player.invuln > 0) player.invuln -= dt;

    if (player.pos.y < -20) {
      player.pos.copy(spawnPoint);
      player.vel.set(0, 0, 0);
    }
  }

  /* ========== MOB SPAWNING ========== */
  let spawnTimer = 0;
  function trySpawnMob(dt) {
    spawnTimer += dt;
    if (spawnTimer < 3) return;
    spawnTimer = 0;
    const isNight = timeOfDay < 400 || timeOfDay > 23000;
    const maxMobs = 15;
    if (mobs.length >= maxMobs) return;

    const ang = Math.random() * Math.PI * 2;
    const dist = 25 + Math.random() * 20;
    const mx = player.pos.x + Math.cos(ang) * dist;
    const mz = player.pos.z + Math.sin(ang) * dist;
    if (mx < 5 || mx >= W - 5 || mz < 5 || mz >= D - 5) return;
    const my = getTopSurfaceY(mx, mz);
    if (my < 1) return;

    if (isNight) {
      const hostileTypes = ['zombie', 'skeleton', 'creeper'];
      if (Math.random() < 0.6) {
        spawnMob(hostileTypes[Math.floor(Math.random() * hostileTypes.length)], mx, my, mz);
      }
    } else {
      const passiveTypes = ['cow', 'pig', 'sheep'];
      if (Math.random() < 0.3) {
        spawnMob(passiveTypes[Math.floor(Math.random() * passiveTypes.length)], mx, my, mz);
      }
    }
  }

  /* ========== INPUT HANDLERS ========== */
  const plcHandler = () => {
    const locked = document.pointerLockElement === renderer.domElement;
    if (!locked && gameState === 'playing' && !chatOpen && (!invEl || invEl.classList.contains('hidden')) && (!craftingEl || craftingEl.classList.contains('hidden'))) {
      gameState = 'paused';
      keys.clear();
      stopMining();
      showOverlay('Paused', 'Click to resume.',
        [{ label: 'Resume', action: () => {
          hideOverlay();
          gameState = 'playing';
          const p = renderer.domElement.requestPointerLock();
          if (p && p.catch) p.catch(() => {});
        } }, { label: 'Menu', action: showMenu, ghost: true }]);
    }
  };
  document.addEventListener('pointerlockchange', plcHandler);

  function onKeyDown(e) {
    if (chatOpen) return;
    // Sprint: double-tap W within 300ms
    if (e.code === 'KeyW') {
      const now = performance.now();
      if (now - lastWPressTime < DOUBLE_TAP_WINDOW) sprintToggle = true;
      lastWPressTime = now;
    }
    if (e.code === 'Escape') {
      if (invEl && !invEl.classList.contains('hidden')) { toggleInventory(); return; }
      if (craftingEl && !craftingEl.classList.contains('hidden')) { toggleCrafting(); return; }
      return;
    }
    if (e.code === 'KeyE') { toggleInventory(); e.preventDefault(); return; }
    if (e.code === 'KeyT' || e.code === 'Slash') { openChat(); e.preventDefault(); return; }
    if (e.code === 'KeyC') { toggleCrafting(); e.preventDefault(); return; }

    if (['Space', 'KeyW', 'KeyA', 'KeyS', 'KeyD'].includes(e.code)) e.preventDefault();
    keys.add(e.code);
    if (e.code.startsWith('Digit')) {
      const n = parseInt(e.code.slice(5), 10);
      if (n >= 1 && n <= 9) selectSlot(n - 1);
    }
  }
  function onKeyUp(e) {
    keys.delete(e.code);
    if (e.code === 'KeyW') sprintToggle = false;
  }

  function onPointerDown(e) {
    if (chatOpen || (invEl && !invEl.classList.contains('hidden')) || (craftingEl && !craftingEl.classList.contains('hidden'))) return;
    if (!document.pointerLockElement) {
      if (gameState === 'playing') {
        const p = renderer.domElement.requestPointerLock();
        if (p && p.catch) p.catch(() => {});
      }
      return;
    }
    if (e.button === 0) {
      // Try attack first
      const origin = camera.position.clone();
      const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(camera.quaternion);
      const mob = raycastMob(origin, dir, 4);
      if (mob) {
        attack();
        return;
      }
      // Otherwise start mining
      const hit = raycastBlock(origin, dir, 6);
      if (hit) startMining(hit);
    } else if (e.button === 2) {
      // Right click — place block, or interact with crafting/furnace
      const origin = camera.position.clone();
      const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(camera.quaternion);
      const hit = raycastBlock(origin, dir, 6);
      if (hit) {
        if (hit.block === B.CRAFTING) {
          toggleCrafting();
          return;
        }
        if (hit.block === B.FURNACE) {
          smeltAtFurnace();
          return;
        }
      }
      placeBlock();
    }
  }
  function onPointerUp(e) {
    if (e.button === 0) stopMining();
  }
  function onPointerMove(e) {
    if (document.pointerLockElement !== renderer.domElement) return;
    player.yaw -= e.movementX * 0.0022;
    player.pitch -= e.movementY * 0.0022;
    player.pitch = Math.max(-Math.PI / 2 + 0.01, Math.min(Math.PI / 2 - 0.01, player.pitch));
  }

  const ctxHandler = (e) => e.preventDefault();
  renderer.domElement.addEventListener('contextmenu', ctxHandler);

  /* ========== UPDATE / RENDER ========== */
  function update(dt) {
    if (gameState !== 'playing' || chatOpen) return;
    if (invEl && !invEl.classList.contains('hidden')) return;
    if (craftingEl && !craftingEl.classList.contains('hidden')) return;

    updateDayNight(dt);
    updatePlayer(dt);
    updateMining(dt);
    updateDrops(dt);
    updateParticles(dt);
    updateMobs(dt);
    trySpawnMob(dt);
    renderChatLog();

    // Camera
    camera.position.set(player.pos.x, player.pos.y + player.eye, player.pos.z);
    camera.rotation.set(player.pitch, player.yaw, 0, 'YXZ');
    // Sprint FOV boost
    const targetFov = player.sprinting ? 80 : 75;
    camera.fov += (targetFov - camera.fov) * Math.min(1, 8 * dt);
    camera.updateProjectionMatrix();

    // Highlight
    const origin = camera.position.clone();
    const dir = new THREE.Vector3(0, 0, -1).applyQuaternion(camera.quaternion);
    const hit = raycastBlock(origin, dir, 6);
    if (hit && !mining.block) {
      highlightMesh.position.set(hit.x + 0.5, hit.y + 0.5, hit.z + 0.5);
      highlightMesh.visible = true;
    } else if (!hit) highlightMesh.visible = false;

    // HUD refresh occasionally
    if (Math.floor(performance.now() / 500) % 2 === 0) {
      // Just update HUD when needed
    }
    renderHotbar();
  }

  function render() {
    renderer.render(scene, camera);
  }

  function beginPlay() {
    hideOverlay();
    gameState = 'playing';
    const p = renderer.domElement.requestPointerLock();
    if (p && p.catch) p.catch(() => {});
  }

  return {
    init() {
      setHUD();
      createHotbar();
      createStats();
      createInventoryUI();
      createCraftingUI();
      createChatUI();

      renderHotbar();
      // Spawn some starting mobs
      for (let i = 0; i < 5; i++) {
        const ang = Math.random() * Math.PI * 2;
        const dist = 15 + Math.random() * 15;
        const mx = player.pos.x + Math.cos(ang) * dist;
        const mz = player.pos.z + Math.sin(ang) * dist;
        const my = getTopSurfaceY(mx, mz);
        const types = ['cow', 'pig', 'sheep'];
        spawnMob(types[Math.floor(Math.random() * types.length)], mx, my, mz);
      }
      gameState = 'menu';
      camera.position.set(player.pos.x, player.pos.y + player.eye, player.pos.z);
      showOverlay('Block World',
        'Survival Minecraft clone. Explore, mine with tools, collect drops, craft items, eat food, fight mobs. Press E for inventory, T for chat/commands, C for crafting.',
        [{ label: 'Enter World', action: () => beginPlay() }, { label: 'Menu', action: showMenu, ghost: true }],
        'WASD — Move · SPACE — Jump · SHIFT — Sneak/Fly down · MOUSE — Look<br>LMB — Mine / Attack · RMB — Place / Use · E — Inventory · C — Crafting<br>T — Chat/commands · 1-9 — Hotbar · ESC — Pause');
    },
    update, render,
    onKeyDown, onKeyUp,
    onPointerDown, onPointerMove, onPointerUp,
    onResize() { camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix(); },
    dispose() {
      document.removeEventListener('pointerlockchange', plcHandler);
      renderer.domElement.removeEventListener('contextmenu', ctxHandler);
      disposeScene(scene);
    },
  };
}

/* ============================================================
   MAIN LOOP
   ============================================================ */
let lastTime = performance.now();
function loop(now) {
  requestAnimationFrame(loop);
  const dt = Math.min((now - lastTime) / 1000, 0.05);
  lastTime = now;
  if (currentGame) {
    if (currentGame.update) currentGame.update(dt);
    if (currentGame.render) currentGame.render();
  } else {
    renderer.clear();
    renderer.render(new THREE.Scene(), new THREE.Camera());
  }
}
showMenu();
requestAnimationFrame(loop);
</script>
</body>
</html>
