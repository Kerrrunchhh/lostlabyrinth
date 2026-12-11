// Entry point: lobby (create/join), input and the main loop.

import { loadAssets, images } from "./assets.js";
import { loadLanguage, t } from "./i18n.js";
import { ui, translatePage, loadUi } from "./ui.js";
import { Game } from "./game.js";
import { Renderer } from "./render.js";
import { DIR } from "./neighbour.js";
import { api, tokens } from "./net.js";
import { characterScreen } from "./charcreate.js";
import { showSheet } from "./sheet.js";
import { showInventory, inventoryOpen } from "./inventory.js";
import { openShop, closeShop, showShop, shopOpen } from "./shop.js";
import { SKILL_ID } from "./skills.js";
import { itemName } from "./items.js";
import { showLevelUp, levelUpOpen, levelUpKey } from "./levelup.js";
import { showSpells, spellsOpen, spellsKey, useQuickbar, quickbarKey, quickbar, spellName, quickbarBlocked } from "./spells.js";
import { quickbarSlotAt } from "./render.js";
import { showSaves, savesOpen, closeSaves, quicksave } from "./saves.js";
import { showSkills, skillsOpen, skillsKey } from "./skillbar.js";
import { unlockSound, cycleSound, playMusic, playSound, soundSettings, setSoundSettings } from "./sound.js";
import { showHighscores, highscoresOpen, closeHighscores } from "./highscores.js";
import { applyTouch, initTouchBars, longPress, touchSetting, setTouchSetting } from "./touch.js";
import { initInstall } from "./pwa.js";

let stepMs = Number(localStorage.getItem("lostlaby:speed")) || 110;   // duration of one step animation (settings)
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
  applyTouch();                            // phones and tablets: touch bars and layout (touch.js)
  // sound needs a first key or click (browser autoplay); the menu has its own music (#MUSIC_ARCHONS)
  window.addEventListener("pointerdown", unlockSound);
  window.addEventListener("keydown", unlockSound);
  playMusic("archonsoflight");
  const lang = LANGUAGES[params.get("lang")] ? params.get("lang") : (LANGUAGES[localStorage.getItem("lostlaby:lang")] ? localStorage.getItem("lostlaby:lang") : "german");
  await Promise.all([loadAssets(), loadLanguage(lang), loadUi(lang)]);
  translatePage();                          // the start page, menus and dialogs of index.html (ui.js)

  const code = (params.get("game") || "").toUpperCase();
  let session = null;
  let room = null;
  const token = code && tokens.get(code);
  if (token) {
    try {
      room = await api("room", {}, token);
      session = { code, token };
    } catch {
      tokens.remove(code);                 // the game or the player is gone: back to the start page
    }
  }
  if (!session) {
    session = await lobby(code);
    room = await api("room", {}, session.token);
  }

  // keep the code in the URL so it can be shared and reloaded
  params.set("game", session.code);
  history.replaceState(null, "", `?${params}`);

  // a multiplayer game waits until its host starts it
  if (room.waiting) await waitingRoom(session, room);

  const game = new Game(session.code, session.token);
  await game.poll();

  // dead: the death screen offers a new character or a save game
  if (!game.me.hasCharacter) await newCharacter(game);
  run(game, room.mode);
}

/** Character creation, also after death (pieces of the others stay taken). */
function newCharacter(game) {
  const taken = new Set(game.players.filter((p) => p.hasCharacter && p.id !== game.me.id).map((p) => p.appearance));
  return characterScreen(game.me.name, taken, async (choice) => {
    await api("character", choice, game.token);
    game.messages = [];   // a new character, a new log
    game.version = 0; // force a full refresh
    await game.poll();
  });
}

/** The languages of the original (pb/languages), by their own names */
const LANGUAGES = {
  german: "Deutsch", english: "English", french: "Français", spanish: "Español", norwegian: "Norsk", polish: "Polski",
  hungarian: "Magyar", russian: "Русский", chinese: "中文", japanese: "日本語",
};

/** Another language: kept in this browser, the page loads again with it */
function setLanguage(lang) {
  localStorage.setItem("lostlaby:lang", lang);
  const params = new URLSearchParams(location.search);
  params.delete("lang");
  location.search = params.toString();
}

/** The start page (main menu): a single or multiplayer game, join one by code, continue one; high scores,
 *  settings and language. Resolves with {code, token}. */
function lobby(prefillCode) {
  const form = $("lobby");
  $("lobby-highscores").onclick = () => showHighscores();
  $("lobby-settings").onclick = () => showSettings();
  initInstall((text) => { $("lobby-hint").textContent = text; $("lobby-hint").hidden = false; });   // as an app (pwa.js)
  const current = localStorage.getItem("lostlaby:lang") || "german";
  $("lobby-langs").replaceChildren(...Object.entries(LANGUAGES).map(([key, name]) => {
    const b = document.createElement("button");
    b.type = "button";
    b.title = name;
    b.className = key === current ? "sel" : "";
    const img = document.createElement("img");
    img.src = `../pb/languages/${key}/flag.png`;
    img.alt = name;
    b.append(img);
    b.onclick = () => { if (key !== current) setLanguage(key); };
    return b;
  }));
  form.hidden = false;
  $("lobby-code").value = prefillCode;
  $("lobby-name").value = localStorage.getItem("lostlaby:name") || "";
  if (prefillCode) $("lobby-error").textContent = "";
  $("lobby-name").focus();

  return new Promise((resolve) => {
    continueList(form, resolve);
    form.addEventListener("submit", async (e) => {
      e.preventDefault();
      const name = $("lobby-name").value.trim();
      const joinCode = $("lobby-code").value.trim().toUpperCase();
      const how = e.submitter?.value ?? (joinCode ? "join" : "single");   // Enter in the code field: join
      $("lobby-error").textContent = "";
      if (how === "join" && !joinCode) {
        $("lobby-error").textContent = ui("Bitte den Spiel-Code eingeben (er steht im Einladungslink).");
        return;
      }
      try {
        const res = how === "join" ? await api("join", { code: joinCode, name }) : await api("create", { name, mode: how });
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
  if (!games.length) return;
  const list = $("lobby-games");
  list.replaceChildren(...games.map((g) => {
    const b = document.createElement("button");
    b.type = "button";
    const sub = document.createElement("small");
    sub.textContent = [g.waiting ? ui("im Warteraum") : g.dead ? ui("tot") : g.life ? ui("Leben {a}/{b}", { a: g.life[0], b: g.life[1] }) : ui("ohne Charakter"),
      g.waiting ? null : ui("Ebene {n}", { n: g.depth }), g.mode === "single" ? ui("Einzelspieler") : ui("{n} Spieler", { n: g.players }),
      g.saves ? ui("{n} Spielstände", { n: g.saves }) : null].filter(Boolean).join(" · ");
    b.append(`${g.code} – ${g.name}`, sub);
    b.onclick = () => {
      form.hidden = true;
      resolve({ code: g.code, token: mine[g.code] });
    };
    return b;
  }));
}

/** Settings (options.pbi): sound, volumes, walking speed, language; kept in this browser */
function showSettings() {
  const box = $("settings");
  const s = soundSettings();
  $("set-sound").value = s.mode;
  $("set-music").value = s.musicVolume;
  $("set-effects").value = s.soundVolume;
  $("set-speed").value = String(stepMs);
  const show = () => {
    $("set-music-val").textContent = `${$("set-music").value} %`;
    $("set-effects-val").textContent = `${$("set-effects").value} %`;
  };
  show();
  const lang = $("set-lang");
  const current = localStorage.getItem("lostlaby:lang") || "german";
  lang.replaceChildren(...Object.entries(LANGUAGES).map(([key, name]) => new Option(name, key, false, key === current)));
  const save = () => {
    setSoundSettings({ mode: $("set-sound").value, musicVolume: $("set-music").value, soundVolume: $("set-effects").value });
    stepMs = Number($("set-speed").value) || 110;
    localStorage.setItem("lostlaby:speed", String(stepMs));
    show();
  };
  for (const id of ["set-sound", "set-music", "set-effects", "set-speed"]) $(id).oninput = save;
  $("set-touch").value = touchSetting();
  $("set-touch").onchange = () => setTouchSetting($("set-touch").value);
  lang.onchange = () => setLanguage(lang.value);
  $("settings-close").onclick = () => { box.hidden = true; };
  box.hidden = false;
}

/** The waiting room of a multiplayer game: the invitation link, who has come; the host starts the game.
 *  Resolves when the game has started. */
function waitingRoom(session, room) {
  const box = $("waiting");
  const link = `${location.origin}${location.pathname}?game=${session.code}`;
  $("waiting-code").textContent = session.code;
  $("waiting-link").value = link;
  $("waiting-copy").onclick = async () => {
    try {
      await navigator.clipboard.writeText(link);
      $("waiting-copy").textContent = ui("Kopiert!");
    } catch {
      $("waiting-link").select();               // no clipboard (http): selected for Ctrl+C
    }
  };
  box.hidden = false;
  return new Promise((resolve) => {
    let timer = null;
    const show = (r) => {
      $("waiting-players").replaceChildren(...r.players.map((p) => {
        const li = document.createElement("li");
        li.textContent = p.name;
        if (p.host) li.append(Object.assign(document.createElement("small"), { textContent: ui(" – eröffnet das Spiel") }));
        if (p.id === r.me) li.className = "me";
        return li;
      }));
      const host = r.players.find((p) => p.host)?.name ?? "";
      $("waiting-start").hidden = !r.host;
      $("waiting-leave").textContent = ui(r.host ? "Zur Startseite" : "Verlassen");
      $("waiting-note").textContent = r.host
        ? ui(r.players.length > 1 ? "Sind alle da? Dann starte das Spiel – danach erstellt jeder seinen Charakter."
          : "Noch niemand da. Du kannst auch allein starten; wer später kommt, steigt mit dem Link noch ein.")
        : ui("Warte, bis {host} das Spiel startet …", { host });
    };
    const done = () => {
      clearInterval(timer);
      box.hidden = true;
      resolve();
    };
    const poll = async () => {
      try {
        const r = await api("room", {}, session.token);
        $("waiting-error").textContent = "";
        if (!r.waiting) return done();
        show(r);
      } catch (err) {
        $("waiting-error").textContent = err.message;
      }
    };
    show(room);
    timer = setInterval(poll, POLL_MS);
    $("waiting-start").onclick = async () => {
      try {
        await api("start", {}, session.token);
        done();
      } catch (err) {
        $("waiting-error").textContent = err.message;
      }
    };
    $("waiting-leave").onclick = async () => {
      clearInterval(timer);
      if (!room.host) {
        try { await api("leave", {}, session.token); } catch { /* started meanwhile: the game stays in the list */ }
        tokens.remove(session.code);
      }
      location.href = location.pathname;            // the start page
    };
  });
}

function run(game, mode = "multi") {
  const canvas = $("screen");
  const renderer = new Renderer(canvas);
  // phones held upright: the map as wide as the screen, the values below it (render.js); switches when turned
  const upright = matchMedia("(orientation: portrait) and (max-width: 700px)");
  const applyLayout = () => {
    renderer.setPortrait(upright.matches);
    document.documentElement.classList.toggle("portrait-view", upright.matches);
  };
  applyLayout();
  upright.addEventListener("change", applyLayout);
  $("share").hidden = mode === "single";       // a single player game cannot be joined
  $("share-link").textContent = location.href;

  let anim = null;
  let hoverText = "";

  // death: offer a new character (KillPlayer; the original ends the game here)
  const dead = $("dead");
  // (only a person: a creature has a notice of its own)
  const showDeath = () => {
    dead.hidden = !game.me.dead || game.me.owner != null || !$("create").hidden;
    // the last one died and nothing was saved: the game is deleted, only the score and the way out remain
    if (game.over) {
      tokens.remove(game.code);
      $("dead-new").hidden = $("dead-load").hidden = true;
      $("dead-text").textContent = ui("Alle Abenteurer sind tot – das Spiel ist vorbei und wurde gelöscht.");
    }
  };

  // my summoned creature died (not set free): its picture, fallen over, and its name for a few seconds
  const creatureDead = $("creature-dead");
  const mourned = new Set(game.players.filter((p) => p.owner != null && p.dead).map((p) => p.id));
  let creatureTimer = 0;
  const closeCreatureDead = () => { creatureDead.hidden = true; clearTimeout(creatureTimer); };
  creatureDead.onclick = closeCreatureDead;
  const showCreatureDeath = () => {
    const person = game.me.owner ?? game.me.id;
    for (const p of game.players) {
      if (p.owner !== person || !p.dead) { if (p.owner != null) mourned.delete(p.id); continue; }   // summoned again: may die again
      if (mourned.has(p.id)) continue;
      mourned.add(p.id);
      const owner = game.players.find((o) => o.id === person);
      if (p.freed || owner?.dead) continue;            // set free, or died with me (my own death screen)
      $("creature-dead-title").textContent = ui("{name} ist gestorben!", { name: t(p.creatureName) });
      const ctx = $("creature-dead-pic").getContext("2d");
      ctx.imageSmoothingEnabled = false;
      ctx.clearRect(0, 0, 64, 64);
      // facing down: a summoned creature from monsteranim.png, a companion looks like a person (characters.png)
      if (p.shape != null) ctx.drawImage(images.shapes, 2 * 32 * 2, p.shape * 32, 32, 32, 0, 0, 64, 64);
      else ctx.drawImage(images.characters, 2 * 32 * 2, p.appearance * 32, 32, 32, 0, 0, 64, 64);
      creatureDead.hidden = false;
      clearTimeout(creatureTimer);
      creatureTimer = setTimeout(closeCreatureDead, 4000);
    }
  };
  game.onChange(showCreatureDeath);
  $("dead-new").onclick = async () => {
    dead.hidden = true;
    await newCharacter(game);
  };
  $("dead-load").onclick = () => showSaves(game);
  $("dead-highscores").onclick = () => showHighscores(null, game.me.name);
  $("victory-highscores").onclick = () => showHighscores(null, game.me.name);
  // back to the start page (the game stays on the server and in "continue")
  $("dead-menu").onclick = $("victory-menu").onclick = () => { location.href = location.pathname; };
  // the score (PlayerGetHighScore) on the death and the victory screen
  const scoreLine = () => {
    const p = game.me.character?.points;
    return p ? ui("Punkte: {total} (Ebenen {level}, Gold {gold}, Kampf {combat}, Abenteuer {adventure}, Stab {staff})", p) : "";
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
  game.onChange(() => {
    // I ate, drank or lit a light: the backpack closes, so the animation on the map is seen
    if (game.closeBackpack) { game.closeBackpack = false; if (inventoryOpen()) showInventory(game, false); return; }
    if (inventoryOpen()) showInventory(game);
  });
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
      : tr.hire ? ui("Er begleitet dich für {cost} Gold (er ersetzt eine Kreatur, die du hast) · Du hast {gold} Gold", { cost: tr.cost, gold: game.me.gold })
      : `${t("MESSAGE_0213")}${ui("{n} Gold", { n: tr.cost })} · ${t("MESSAGE_0216")} ${tr.value} · ${ui("Du hast {gold} Gold", { gold: game.me.gold })}`;
    $("trainer-yes").textContent = ui(tr.hire ? "Anheuern" : "Trainieren");
    $("trainer-yes").disabled = tr.refused || tr.done || game.me.gold < tr.cost;
    trainer.hidden = false;
  };

  // the dialog of a tile (people.pbi): a wish of the magic lamp, the wounded hero, the helpful wizard, a gift
  // for the altar of the gods (an item of the backpack); 1..9 pick, Esc closes without a choice
  const choiceBox = $("choice");
  const closeChoice = () => { choiceBox.hidden = true; };
  $("choice-no").onclick = closeChoice;
  const choose = (option) => {
    closeChoice();
    game.send("choose", { option });
  };
  const showChoice = () => {
    const ch = game.choice;
    const c = game.me.character;
    $("choice-title").textContent = t(ch.title);
    const lines = ch.text.map((k) => t(k));
    if (ch.items) lines.push(ui("Mindestwert: {min} Gold", { min: ch.min }));
    $("choice-text").textContent = lines.join(" ");
    const options = ch.items
      ? (c.inventory ?? []).map((item, n) => [itemName(item.id, game.me.known ?? {}, item, c.scrolls ?? []) + (item.amount > 1 ? ` (${item.amount})` : ""), n])
      : ch.options.map((k, n) => [t(k), n]);
    $("choice-options").replaceChildren(...options.map(([label, n], k) => {
      const b = document.createElement("button");
      b.type = "button";
      b.textContent = k < 9 ? `${k + 1}. ${label}` : label;
      b.onclick = () => choose(n);
      return b;
    }));
    choiceBox.hidden = false;
  };

  const activate = () => {
    const outcast = game.me.character?.skills.includes(SKILL_ID.AUSGESTOSSEN);
    if (game.choice && game.myTurn) {
      showChoice();
    } else if (game.trainer && game.myTurn) {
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
    if (!before || before.id !== game.me.id || before.depth !== game.me.depth) return;   // not when I take over my creature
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
    if (!choiceBox.hidden) {
      if (e.code === "Escape") closeChoice();
      const n = /^(Digit|Numpad)([1-9])$/.exec(e.code)?.[2];
      if (n) choiceBox.querySelectorAll("#choice-options button")[Number(n) - 1]?.click();
      e.preventDefault();
      return;
    }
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
  // what resting the mouse on a field or a quick bar slot shows (also by a long press on touch screens)
  const hoverAt = (p) => {
    const tile = renderer.screenToTile(game, p.x, p.y);
    hoverText = tile && game.isVisible(tile.x, tile.y) ? game.tileName(tile.x, tile.y) : "";
    // a quick bar slot: the spell, its cost or why it cannot be cast (DescribeSpell)
    game.quickbarHover = quickbarSlotAt(p.x, p.y);
    const key = game.quickbarHover && game.me ? quickbar(game)[game.quickbarHover - 1] : null;
    if (key) {
      const why = quickbarBlocked(game, key);
      hoverText = `${spellName(key)}${game.me.spellbook?.[key] ? ` (${game.me.spellbook[key].cost} Mana)` : ""}${why ? ` – ${why}` : ""}`;
    }
    return tile;
  };
  const press = longPress(canvas, (x, y) => {
    hoverAt(toCanvas({ clientX: x, clientY: y }));
    navigator.vibrate?.(15);
  });
  initTouchBars(game);
  canvas.addEventListener("click", (e) => {
    if (press.swallowClick()) return;    // the long press only looked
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
    const tile = hoverAt(toCanvas(e));
    if (tile && game.aim) { game.aim.x = tile.x; game.aim.y = tile.y; }
  });

  // poll for other players' moves
  setInterval(() => {
    if (!game.busy) game.poll().catch((err) => {
      // the game was deleted (my fellows died last, nothing saved): it is over for me too
      if (err.message === "unknown player" && game.me?.dead) { game.over = true; showDeath(); return; }
      game.message(err.message, "#ff5555");
    });
  }, POLL_MS);

  function frame(now) {
    if (anim) {
      anim.t = Math.min(1, (now - anim.start) / stepMs);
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
