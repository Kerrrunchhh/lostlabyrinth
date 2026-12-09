// Entry point: lobby (create/join), input and the main loop.

import { loadAssets } from "./assets.js";
import { loadLanguage, t } from "./i18n.js";
import { Game } from "./game.js";
import { Renderer } from "./render.js";
import { DIR } from "./neighbour.js";
import { api, tokens } from "./net.js";
import { characterScreen } from "./charcreate.js";
import { showSheet } from "./sheet.js";
import { showInventory, inventoryOpen } from "./inventory.js";
import { openShop, closeShop, showShop, shopOpen } from "./shop.js";
import { SKILL_ID } from "./skills.js";
import { showLevelUp, levelUpOpen, levelUpKey } from "./levelup.js";
import { showSpells, spellsOpen, spellsKey, useQuickbar, quickbarKey, quickbar, spellName, quickbarBlocked } from "./spells.js";
import { quickbarSlotAt } from "./render.js";
import { showSaves, savesOpen, closeSaves, quicksave } from "./saves.js";
import { showSkills, skillsOpen, skillsKey } from "./skillbar.js";
import { unlockSound, cycleSound, playMusic, playSound } from "./sound.js";
import { showHighscores, highscoresOpen, closeHighscores } from "./highscores.js";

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
  // sound needs a first key or click (browser autoplay); the menu has its own music (#MUSIC_ARCHONS)
  window.addEventListener("pointerdown", unlockSound);
  window.addEventListener("keydown", unlockSound);
  playMusic("archonsoflight");
  await Promise.all([loadAssets(), loadLanguage(params.get("lang") || "german")]);

  const code = (params.get("game") || "").toUpperCase();
  const token = code && tokens.get(code);
  const session = token ? { code, token } : await lobby(code);

  // keep the code in the URL so it can be shared and reloaded
  params.set("game", session.code);
  history.replaceState(null, "", `?${params}`);

  const game = new Game(session.code, session.token);
  await game.poll();

  // dead: the death screen offers a new character or a save game
  if (!game.me.hasCharacter) await newCharacter(game);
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
  $("lobby-highscores").onclick = () => showHighscores();
  form.hidden = false;
  $("lobby-code").value = prefillCode;
  $("lobby-name").value = localStorage.getItem("lostlaby:name") || "";
  $("lobby-name").focus();

  return new Promise((resolve) => {
    continueList(form, resolve);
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

/** The games this browser has a token for: continue one of them (the "Laden" of the main menu) */
async function continueList(form, resolve) {
  const mine = {};
  for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i);
    if (key.startsWith("lostlaby:token:")) mine[key.slice(15)] = localStorage.getItem(key);
  }
  if (!Object.keys(mine).length) return;
  let games;
  try {
    ({ games } = await api("games", { tokens: mine }));
  } catch {
    return;
  }
  const list = $("lobby-games");
  list.replaceChildren(...games.map((g) => {
    const b = document.createElement("button");
    b.type = "button";
    const sub = document.createElement("small");
    sub.textContent = [g.dead ? "tot" : g.life ? `Leben ${g.life[0]}/${g.life[1]}` : "ohne Charakter", `Ebene ${g.depth}`,
      g.players > 1 ? `${g.players} Spieler` : null, g.saves ? `${g.saves} Spielstände` : null].filter(Boolean).join(" · ");
    b.append(`${g.code} – ${g.name}`, sub);
    b.onclick = () => {
      form.hidden = true;
      resolve({ code: g.code, token: mine[g.code] });
    };
    return b;
  }));
  $("lobby-continue").hidden = !games.length;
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
  $("dead-load").onclick = () => showSaves(game);
  $("dead-highscores").onclick = () => showHighscores(null, game.me.name);
  $("victory-highscores").onclick = () => showHighscores(null, game.me.name);
  // the score (PlayerGetHighScore) on the death and the victory screen
  const scoreLine = () => {
    const p = game.me.character?.points;
    return p ? `Punkte: ${p.total} (Ebenen ${p.level}, Gold ${p.gold}, Kampf ${p.combat}, Abenteuer ${p.adventure}, Stab ${p.staff})` : "";
  };
  game.onChange(() => {
    $("dead-score").textContent = scoreLine();
    $("victory-score").textContent = scoreLine();
  });
  game.onChange(showDeath);
  showDeath();
  // the staff put together: the game is won (PlayerWinGame)
  const victory = $("victory");
  const showVictory = () => {
    if (!game.staff?.won || !victory.hidden || victory.dataset.seen) return;
    victory.dataset.seen = "1";
    victory.hidden = false;
    playMusic("archonsoflight");
  };
  $("victory-ok").onclick = () => { victory.hidden = true; };
  game.onChange(showVictory);
  showVictory();
  game.onChange(() => { if (inventoryOpen()) showInventory(game); });
  game.onChange(() => { if (shopOpen()) showShop(game); });
  game.onChange(() => { if (spellsOpen()) showSpells(game); });
  game.onChange(() => showLevelUp(game));
  showLevelUp(game);

  // activate the own tile; at a merchant this opens his wares first, leaving him ends the turn
  // a teacher (lehrer): his offer, then train or not
  const trainer = $("trainer");
  const closeTrainer = () => { trainer.hidden = true; };
  $("trainer-no").onclick = closeTrainer;
  $("trainer-yes").onclick = () => {
    closeTrainer();
    game.send(game.trainer?.hire ? "hire" : "train");
  };
  // a teacher's offer, or a companion to hire (gefaehrte)
  const showTrainer = () => {
    const tr = game.trainer;
    $("trainer-title").textContent = tr.hire ? `${t(tr.hire)}` : t(`TRAINER_${tr.which}`);
    $("trainer-text").textContent = tr.refused ? t("MESSAGE_0327") : tr.done ? t("MESSAGE_0232")
      : tr.hire ? `Er begleitet dich für ${tr.cost} Gold (er ersetzt eine Kreatur, die du hast) · Du hast ${game.me.gold} Gold`
      : `${t("MESSAGE_0213")}${tr.cost} Gold · ${t("MESSAGE_0216")} ${tr.value} · Du hast ${game.me.gold} Gold`;
    $("trainer-yes").textContent = tr.hire ? "Anheuern" : "Trainieren";
    $("trainer-yes").disabled = tr.refused || tr.done || game.me.gold < tr.cost;
    trainer.hidden = false;
  };

  const activate = () => {
    const outcast = game.me.character?.skills.includes(SKILL_ID.AUSGESTOSSEN);
    if (game.trainer && game.myTurn) {
      showTrainer();
    } else if (game.shop && game.myTurn && !outcast) {
      showInventory(game, false);
      showSheet(game, false);
      openShop(game, () => game.activate());
    } else {
      game.activate();
    }
  };

  // explored rooms show their picture and text (DisplayEventScreen), one after another
  const room = $("room");
  const nextRoom = () => {
    const r = game.roomScreens.shift();
    if (!r) { room.hidden = true; return; }
    $("room-pic").hidden = !r.pic;
    if (r.pic) $("room-pic").src = r.pic;
    $("room-title").textContent = r.title;
    $("room-text").textContent = r.text;
    room.hidden = false;
  };
  $("room-ok").onclick = nextRoom;
  game.onChange(() => { if (room.hidden && game.roomScreens.length) nextRoom(); });

  // animate my own step when the server confirms it
  game.onChange((before) => {
    if (!before || before.depth !== game.me.depth) return;
    const dx = game.me.x - before.x, dy = game.me.y - before.y;
    if (Math.abs(dx) + Math.abs(dy) === 1) anim = { dx, dy, start: performance.now(), t: 0 };
  });

  // the level-up sound (lvlup.ogg) when a new improvement is waiting
  game.onChange((before) => {
    if (before && before.id === game.me.id && (game.me.character?.levelUps ?? 0) > before.levelUps) playSound("lvlup.ogg");
  });

  window.addEventListener("keydown", (e) => {
    unlockSound();
    if (!$("create").hidden) return; // typing into the creation screen
    if (!trainer.hidden) {
      if (e.code === "Escape") closeTrainer();
      if (e.code === "Enter" || e.code === "NumpadEnter") $("trainer-yes").click();
      e.preventDefault();
      return;
    }
    if (skillsOpen()) {
      skillsKey(game, e.code);
      e.preventDefault();
      return;
    }
    if (highscoresOpen()) {            // the high score list: any key of these closes it
      if (["Escape", "Enter", "Space"].includes(e.code)) closeHighscores();
      e.preventDefault();
      return;
    }
    if (savesOpen()) {                 // typing a name; Esc closes
      if (e.code === "Escape") { closeSaves(); e.preventDefault(); }
      return;
    }
    if (levelUpOpen() && room.hidden) {
      levelUpKey(game, e.code);
      e.preventDefault();
      return;
    }
    if (!room.hidden) {
      if (["Enter", "Space", "Escape", "NumpadEnter"].includes(e.code)) { nextRoom(); e.preventDefault(); }
      return;
    }
    if (shopOpen()) {
      if (e.code === "Escape") closeShop();
      if (KEYS[e.code] || ACTIVATE_KEYS.has(e.code)) e.preventDefault();
      return;
    }
    if (spellsOpen()) {
      spellsKey(game, e.code);
      e.preventDefault();
      return;
    }
    // the automap: arrows scroll, Enter centres on me, M or Esc closes
    if (game.automap) {
      const d = KEYS[e.code];
      if (d) game.moveAutomap(...[[0, -1], [1, 0], [0, 1], [-1, 0]][d - 1]);
      else if (e.code === "Enter" || e.code === "NumpadEnter") game.openAutomap(game.automap.mode);
      else if (e.code === "KeyM" || e.code === "Escape" || e.code === "Space") game.automap = null;
      e.preventDefault();
      return;
    }
    // aiming a spell: arrows move the cursor, Enter/Space casts, Esc aborts
    if (game.aim) {
      const d = KEYS[e.code];
      if (d) game.moveAim(...[[0, -1], [1, 0], [0, 1], [-1, 0]][d - 1]);
      else if (ACTIVATE_KEYS.has(e.code) || (e.code === "KeyF" && game.aim.kind === "shoot") || (e.code === "KeyV" && game.aim.kind === "arcane")) game.fireAim();
      else if (e.code === "Escape") game.aim = null;
      e.preventDefault();
      return;
    }
    if (KEYS[e.code]) {
      e.preventDefault(); // no page scrolling; the step happens on keyup
    } else if (ACTIVATE_KEYS.has(e.code)) {
      activate();
      e.preventDefault();
    } else if (quickbarKey(e.code)) {                       // the quick bar: keys 1..0
      showInventory(game, false);
      showSheet(game, false);
      useQuickbar(game, quickbarKey(e.code));
    } else if (e.code === "KeyX") {
      game.skip();
    } else if (e.code === "KeyF" || e.code === "KeyV") {   // shoot with the bow, the arcane shot
      showInventory(game, false);
      showSheet(game, false);
      game.startShooting(e.code === "KeyV");
    } else if (e.code === "KeyM") {
      showInventory(game, false);
      showSheet(game, false);
      game.openAutomap(0);
    } else if (e.code === "KeyZ" || e.code === "KeyY") {
      showInventory(game, false);
      showSheet(game, false);
      showSpells(game, true);
    } else if (e.code === "KeyT") {                         // sound: all -> sounds only -> off
      game.message(cycleSound(), "#aaaaaa");
    } else if (e.code === "KeyK") {                         // the skills (DoSkillSelectionScreen)
      showInventory(game, false);
      showSheet(game, false);
      showSkills(game);
    } else if (e.code === "KeyL") {                         // sneaking on / off (S in the original)
      game.sendAnytime("sneak");
    } else if (e.code === "KeyQ" && e.shiftKey) {        // quicksave (MESSAGE_KEY_QUICKSAVE)
      quicksave(game);
    } else if (e.code === "Escape" && $("sheet").hidden && !inventoryOpen()) {
      showSaves(game);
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
    if (!$("create").hidden || savesOpen() || skillsOpen() || !KEYS[e.code] || shopOpen() || !room.hidden || levelUpOpen() || spellsOpen() || game.aim || game.automap) return;
    e.preventDefault();
    game.path = [];
    if (!game.busy) game.move(KEYS[e.code]);
  });

  const toCanvas = (e) => {
    const r = canvas.getBoundingClientRect();
    return { x: ((e.clientX - r.left) * canvas.width) / r.width, y: ((e.clientY - r.top) * canvas.height) / r.height };
  };
  canvas.addEventListener("click", (e) => {
    if (game.automap) {                  // a click closes the automap
      game.automap = null;
      return;
    }
    const p = toCanvas(e);
    const slot = quickbarSlotAt(p.x, p.y);
    if (slot && !game.aim) {
      useQuickbar(game, slot);
      return;
    }
    const tile = renderer.screenToTile(game, p.x, p.y);
    if (!tile) return;
    if (game.aim) {                      // aiming: the click chooses the target
      game.aim.x = tile.x;
      game.aim.y = tile.y;
      game.fireAim();
      return;
    }
    if (tile.x === game.me.x && tile.y === game.me.y) activate();
    else game.planPath(tile.x, tile.y);
  });
  canvas.addEventListener("mousemove", (e) => {
    const p = toCanvas(e);
    const tile = renderer.screenToTile(game, p.x, p.y);
    hoverText = tile && game.isVisible(tile.x, tile.y) ? game.tileName(tile.x, tile.y) : "";
    // a quick bar slot: the spell, its cost or why it cannot be cast (DescribeSpell)
    game.quickbarHover = quickbarSlotAt(p.x, p.y);
    const key = game.quickbarHover && game.me ? quickbar(game)[game.quickbarHover - 1] : null;
    if (key) {
      const why = quickbarBlocked(game, key);
      hoverText = `${spellName(key)}${game.me.spellbook?.[key] ? ` (${game.me.spellbook[key].cost} Mana)` : ""}${why ? ` – ${why}` : ""}`;
    }
    if (tile && game.aim) { game.aim.x = tile.x; game.aim.y = tile.y; }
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
