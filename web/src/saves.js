// Save and load (DoLoadSaveScreen in save_games.pbi): ten slots per game on the server.
// Saving needs no turn; loading puts the whole game back for every player.

import { api } from "./net.js";
import { COLOR } from "./game.js";
import { ui } from "./ui.js";

const $ = (id) => document.getElementById(id);

export const QUICKSAVE_SLOT = 10;

let current = null;   // the game while the screen is open

export const savesOpen = () => !$("saves").hidden;

export function closeSaves() {
  $("saves").hidden = true;
  current = null;
}

/** Open the screen (or refresh it); a failed request shows its message in the screen */
export async function showSaves(game) {
  current = game;
  const box = $("saves");
  box.hidden = false;
  let data;
  try {
    data = await api("saves", {}, game.token);
  } catch (err) {
    box.replaceChildren(header(), errorLine(err.message));
    return;
  }
  if (current !== game) return;
  const bySlot = new Map(data.saves.map((s) => [s.slot, s]));
  const rows = [];
  for (let slot = 1; slot <= data.slots; slot++) rows.push(row(game, slot, bySlot.get(slot)));
  const others = game.players.filter((p) => p.hasCharacter && p.id !== game.me.id).length;
  const note = document.createElement("p");
  note.className = "dim";
  note.textContent = (others ? ui("Laden setzt das Spiel für alle Mitspieler zurück. ") : "")
    + ui("Umschalt+Q: Schnellspeichern auf Platz {n}.", { n: QUICKSAVE_SLOT });
  const table = document.createElement("div");
  table.className = "save-slots";
  table.append(...rows);
  box.replaceChildren(header(), table, note, errorLine(""));
}

function header() {
  const h = document.createElement("header");
  const title = document.createElement("h2");
  title.textContent = ui("Speichern / Laden");
  const close = document.createElement("button");
  close.type = "button";
  close.textContent = ui("Schließen (Esc)");
  close.onclick = closeSaves;
  // back to the start page; the game is kept on the server (every turn) and stays in "continue"
  const menu = document.createElement("button");
  menu.type = "button";
  menu.textContent = ui("Hauptmenü");
  menu.title = ui("Zur Startseite – das Spiel bleibt gespeichert und lässt sich dort fortsetzen");
  menu.onclick = () => { location.href = location.pathname; };
  const buttons = document.createElement("div");
  buttons.className = "save-buttons";
  buttons.append(menu, close);
  h.append(title, buttons);
  return h;
}

function errorLine(text) {
  const p = document.createElement("p");
  p.id = "saves-error";
  p.className = "error";
  p.textContent = text;
  return p;
}

function formatDate(sql) {
  const d = new Date(sql.replace(" ", "T"));
  return isNaN(d) ? sql : d.toLocaleString(document.documentElement.lang, { dateStyle: "short", timeStyle: "short" });
}

function row(game, slot, save) {
  const r = document.createElement("div");
  r.className = "save-slot" + (save ? "" : " free");
  const nr = document.createElement("span");
  nr.className = "save-nr";
  nr.textContent = slot;
  const name = document.createElement("input");
  name.maxLength = 40;
  name.value = save?.name ?? "";
  name.placeholder = ui("freier Platz");
  const info = document.createElement("span");
  info.className = "save-info";
  info.textContent = save
    ? `${ui("Ebene {depth} · Zug {turn} · {date}", { depth: save.depth, turn: save.turn, date: formatDate(save.date) })}${save.player ? " · " + save.player : ""}${save.valid ? "" : ui(" · alte Version")}`
    : "";
  const saveBtn = document.createElement("button");
  saveBtn.type = "button";
  saveBtn.textContent = ui("Speichern");
  saveBtn.onclick = () => {
    if (save && !confirm(ui("Platz {n} („{name}“) überschreiben?", { n: slot, name: save.name }))) return;
    act(game, "save", { slot, name: name.value.trim() || new Date().toLocaleString(document.documentElement.lang, { dateStyle: "short", timeStyle: "short" }) });
  };
  name.addEventListener("keydown", (e) => { if (e.key === "Enter") saveBtn.click(); });
  const loadBtn = document.createElement("button");
  loadBtn.type = "button";
  loadBtn.textContent = ui("Laden");
  loadBtn.disabled = !save || !save.valid;
  loadBtn.onclick = () => {
    const others = game.players.filter((p) => p.hasCharacter && p.id !== game.me.id).length;
    if (!confirm(ui("„{name}“ laden?", { name: save.name }) + ui(others ? " Das Spiel wird für alle Mitspieler zurückgesetzt." : " Der aktuelle Stand geht verloren, wenn er nicht gespeichert ist."))) return;
    act(game, "load", { slot }, true);
  };
  r.append(nr, name, info, saveBtn, loadBtn);
  return r;
}

async function act(game, action, data, close = false) {
  try {
    await api(action, data, game.token);
  } catch (err) {
    const e = $("saves-error");
    if (e) e.textContent = err.message;
    return;
  }
  if (close) closeSaves();
  else showSaves(game);
  if (action === "load") game.messages = [];   // a loaded game, a new log
  game.version = 0;   // everything again (levels, the dead alive)
  await game.poll();
}

/** Umschalt+Q (MESSAGE_KEY_QUICKSAVE): straight into the last slot */
export async function quicksave(game) {
  try {
    await api("save", { slot: QUICKSAVE_SLOT, name: ui("Schnellspeicher") }, game.token);
  } catch (err) {
    game.message(err.message, COLOR.RED);
    return;
  }
  await game.poll();
}
