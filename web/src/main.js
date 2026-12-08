// Entry point: lobby (create/join), input and the main loop.

import { loadAssets } from "./assets.js";
import { loadLanguage } from "./i18n.js";
import { Game } from "./game.js";
import { Renderer } from "./render.js";
import { DIR } from "./neighbour.js";
import { api, tokens } from "./net.js";
import { characterScreen } from "./charcreate.js";
import { showSheet } from "./sheet.js";
import { showInventory, inventoryOpen } from "./inventory.js";

const STEP_MS = 110;     // duration of one step animation
const POLL_MS = 1000;    // how often to ask the server for changes

const KEYS = {
  ArrowUp: DIR.UP, KeyW: DIR.UP, Numpad8: DIR.UP,
  ArrowRight: DIR.RIGHT, KeyD: DIR.RIGHT, Numpad6: DIR.RIGHT,
  ArrowDown: DIR.DOWN, KeyS: DIR.DOWN, Numpad2: DIR.DOWN,
  ArrowLeft: DIR.LEFT, KeyA: DIR.LEFT, Numpad4: DIR.LEFT,
};
const ACTIVATE_KEYS = new Set(["Space", "Enter", "NumpadEnter", "Numpad5"]);

const $ = (id) => document.getElementById(id);

async function start() {
  const params = new URLSearchParams(location.search);
  await Promise.all([loadAssets(), loadLanguage(params.get("lang") || "german")]);

  const code = (params.get("game") || "").toUpperCase();
  const token = code && tokens.get(code);
  const session = token ? { code, token } : await lobby(code);

  // keep the code in the URL so it can be shared and reloaded
  params.set("game", session.code);
  history.replaceState(null, "", `?${params}`);

  const game = new Game(session.code, session.token);
  await game.poll();

  if (!game.me.hasCharacter || game.me.dead) await newCharacter(game);
  run(game);
}

/** Character creation, also after death (pieces of the others stay taken). */
function newCharacter(game) {
  const taken = new Set(game.players.filter((p) => p.hasCharacter && p.id !== game.me.id).map((p) => p.appearance));
  return characterScreen(game.me.name, taken, async (choice) => {
    await api("character", choice, game.token);
    game.version = 0; // force a full refresh
    await game.poll();
  });
}

/** Lobby form: create a new game or join one by code. Resolves with {code, token}. */
function lobby(prefillCode) {
  const form = $("lobby");
  form.hidden = false;
  $("lobby-code").value = prefillCode;
  $("lobby-name").value = localStorage.getItem("lostlaby:name") || "";
  $("lobby-name").focus();

  return new Promise((resolve) => {
    form.addEventListener("submit", async (e) => {
      e.preventDefault();
      const name = $("lobby-name").value.trim();
      const joinCode = $("lobby-code").value.trim().toUpperCase();
      const join = e.submitter?.value === "join";
      $("lobby-error").textContent = "";
      try {
        const res = join ? await api("join", { code: joinCode, name }) : await api("create", { name });
        localStorage.setItem("lostlaby:name", name);
        tokens.set(res.code, res.token);
        form.hidden = true;
        resolve(res);
      } catch (err) {
        $("lobby-error").textContent = err.message;
      }
    });
  });
}

function run(game) {
  const canvas = $("screen");
  const renderer = new Renderer(canvas);
  $("share").hidden = false;
  $("share-link").textContent = location.href;

  let anim = null;
  let hoverText = "";

  // death: offer a new character (KillPlayer; the original ends the game here)
  const dead = $("dead");
  const showDeath = () => { dead.hidden = !game.me.dead || !$("create").hidden; };
  $("dead-new").onclick = async () => {
    dead.hidden = true;
    await newCharacter(game);
  };
  game.onChange(showDeath);
  showDeath();
  game.onChange(() => { if (inventoryOpen()) showInventory(game); });

  // animate my own step when the server confirms it
  game.onChange((before) => {
    if (!before || before.depth !== game.me.depth) return;
    const dx = game.me.x - before.x, dy = game.me.y - before.y;
    if (Math.abs(dx) + Math.abs(dy) === 1) anim = { dx, dy, start: performance.now(), t: 0 };
  });

  window.addEventListener("keydown", (e) => {
    if (!$("create").hidden) return; // typing into the creation screen
    if (KEYS[e.code]) {
      e.preventDefault(); // no page scrolling; the step happens on keyup
    } else if (ACTIVATE_KEYS.has(e.code)) {
      game.activate();
      e.preventDefault();
    } else if (e.code === "KeyX") {
      game.skip();
    } else if (e.code === "KeyC" || (e.code === "Escape" && !$("sheet").hidden)) {
      showInventory(game, false);
      showSheet(game, $("sheet").hidden);
    } else if (e.code === "KeyI" || (e.code === "Escape" && inventoryOpen())) {
      showSheet(game, false);
      showInventory(game, !inventoryOpen());
    }
  });
  // one step per key press, on release: no double steps from key repeat
  window.addEventListener("keyup", (e) => {
    if (!$("create").hidden || !KEYS[e.code]) return;
    e.preventDefault();
    game.path = [];
    if (!game.busy) game.move(KEYS[e.code]);
  });

  const toCanvas = (e) => {
    const r = canvas.getBoundingClientRect();
    return { x: ((e.clientX - r.left) * canvas.width) / r.width, y: ((e.clientY - r.top) * canvas.height) / r.height };
  };
  canvas.addEventListener("click", (e) => {
    const p = toCanvas(e);
    const tile = renderer.screenToTile(game, p.x, p.y);
    if (!tile) return;
    if (tile.x === game.me.x && tile.y === game.me.y) game.activate();
    else game.planPath(tile.x, tile.y);
  });
  canvas.addEventListener("mousemove", (e) => {
    const p = toCanvas(e);
    const tile = renderer.screenToTile(game, p.x, p.y);
    hoverText = tile && game.isVisible(tile.x, tile.y) ? game.tileName(tile.x, tile.y) : "";
  });

  // poll for other players' moves
  setInterval(() => {
    if (!game.busy) game.poll().catch((err) => game.message(err.message, "#ff5555"));
  }, POLL_MS);

  function frame(now) {
    if (anim) {
      anim.t = Math.min(1, (now - anim.start) / STEP_MS);
      if (anim.t >= 1) anim = null;
    }
    if (!anim && !game.busy && game.myTurn) game.stepPath();
    renderer.render(game, anim, hoverText);
    requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
}

start().catch((err) => {
  document.body.insertAdjacentHTML("beforeend", `<pre class="error">${err.stack || err}</pre>`);
  console.error(err);
});
