// Level up screen (DoLevelUpScreen): on the first visit of a new level the character gets an improvement.
// Arrow keys + Enter/Space or a click choose it; it opens by itself while one is waiting.

import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { SKILL_ID } from "./skills.js";
import { SPELLS, spellName } from "./spells.js";

const el = () => document.getElementById("levelup");
let pos = 1;

// [value, maximum, gain, description key, limit shown] like draw_advancements
const STATS = [
  [1, "attack", () => 150, () => 1, "MESSAGE_0921", false],
  [2, "dexterity", (c) => c.dexterityLimit, () => 1, "MESSAGE_0922", true, "MESSAGE_0923"],
  [3, "strength", (c) => c.strengthLimit, () => 1, "MESSAGE_0924", true, "MESSAGE_0925"],
  [4, "maxLife", (c) => c.lifeLimit, (c) => c.lifeGain, "MESSAGE_0919", true],
  [5, "maxSpeed", (c) => c.speedLimit, () => 1, "MESSAGE_0926", true],
  [6, "perception", (c) => c.perceptionLimit, () => 1, "MESSAGE_0927", true],
  [7, "luck", (c) => c.luckLimit, () => 1, "MESSAGE_0928", true],
  [8, "maxMana", (c) => c.manaLimit, (c) => c.manaGain, "MESSAGE_0920", true],
  [9, "power", (c) => c.powerLimit, () => 1, "MESSAGE_0929", true],
  [10, "circle", () => 15, () => 1, "MESSAGE_0930", false],
];

const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

export function levelUpOpen() {
  return !el().hidden;
}

function stats(c) {
  return c.skills.includes(SKILL_ID.NO_MAGIC) ? STATS.slice(0, 7) : STATS;
}

function describe([, , max, , text, showMax, more], c) {
  let s = t(text);
  if (more) s += " " + t(more);
  if (showMax) s += max(c);
  return s;
}

// free magic (SelectFreeMagic): one spell of the new circle from any school, sorted by name
let spellPos = 0;

function freeChoices(game) {
  const f = game.me?.freeMagic;
  if (!f || game.me.character?.dead) return null;
  return [...f.choices].sort((a, b) => spellName(a).localeCompare(spellName(b)));
}

function showFreeMagic(game, root, list) {
  spellPos = Math.min(Math.max(spellPos, 0), list.length - 1);
  const desc = (key) => t(SPELLS[key].hash + "_text");
  root.innerHTML = `
    <h2>${esc(t("SKILL_Free_Magic_name"))}: ${ui("{n}. Zirkel", { n: game.me.freeMagic.circle })}</h2>
    <table>${list.map((key, i) => `<tr class="${i === spellPos ? "sel" : ""}" data-i="${i}">
      <td>${esc(spellName(key))}</td></tr>`).join("")}</table>
    <p class="desc">${esc(desc(list[spellPos]))}</p>
    <p class="dim">${ui("Einen Zauber wählen, den du ab jetzt beherrschst · Pfeiltasten + Enter oder Klick")}</p>`;
  root.hidden = false;
  root.querySelectorAll("tr[data-i]").forEach((tr) => {
    tr.onmouseenter = () => { root.querySelector(".desc").textContent = desc(list[Number(tr.dataset.i)]); };
    tr.onclick = () => game.sendAnytime("freemagic", { spell: list[Number(tr.dataset.i)] });
  });
}

/** Show the screen if a level up (or a free magic choice) is waiting, hide it otherwise */
export function showLevelUp(game) {
  const root = el();
  const free = freeChoices(game);
  if (free) return showFreeMagic(game, root, free);
  const c = game.me?.character;
  // the nameless curse: the improvements wait until it is gone
  if (!c || c.dead || !(c.levelUps > 0) || (c.curses ?? []).some((k) => k.curse === "NAMENLOS")) {
    root.hidden = true;
    return;
  }
  const list = stats(c);
  pos = Math.min(Math.max(pos, 1), list.length);
  const rows = list.map(([n, key, max, gain], i) => {
    const full = c[key] >= max(c);
    const cls = [full ? "full" : "", i + 1 === pos ? "sel" : ""].join(" ");
    return `<tr class="${cls}" data-stat="${n}" data-i="${i + 1}">
      <td>${esc(t("PLAYER_STAT_" + n))}</td><td>${c[key]}</td><td>+${gain(c)}</td></tr>`;
  }).join("");

  root.innerHTML = `
    <h2>${esc(t("MESSAGE_0050"))} ${esc(t("MESSAGE_0051"))}</h2>
    ${c.levelUps > 1 ? `<div class="dim">${ui("noch {n} Verbesserungen", { n: c.levelUps })}</div>` : ""}
    <table>${rows}</table>
    <p class="desc">${esc(describe(list[pos - 1], c))}</p>
    <p class="dim">${ui("Pfeiltasten + Enter oder Klick")}</p>`;
  root.hidden = false;

  root.querySelectorAll("tr[data-stat]").forEach((tr) => {
    tr.onmouseenter = () => {
      root.querySelector(".desc").textContent = describe(list[Number(tr.dataset.i) - 1], c);
    };
    tr.onclick = () => choose(game, Number(tr.dataset.i));
  });
}

async function choose(game, i) {
  const c = game.me.character;
  const [n, key, max] = stats(c)[i - 1];
  if (c[key] >= max(c)) return;   // at the limit (red)
  pos = i;
  await game.sendAnytime("advance", { stat: n });
}

/** Keyboard while the screen is open. @return true if handled */
export function levelUpKey(game, code) {
  if (!levelUpOpen()) return false;
  const free = freeChoices(game);
  if (free) {
    if (code === "ArrowUp" || code === "KeyW") spellPos = Math.max(0, spellPos - 1);
    else if (code === "ArrowDown" || code === "KeyS") spellPos = Math.min(free.length - 1, spellPos + 1);
    else if (["Enter", "Space", "NumpadEnter"].includes(code)) { game.sendAnytime("freemagic", { spell: free[spellPos] }); return true; }
    else return true;
    showLevelUp(game);
    return true;
  }
  const list = stats(game.me.character);
  if (code === "ArrowUp" || code === "KeyW") pos = Math.max(1, pos - 1);
  else if (code === "ArrowDown" || code === "KeyS") pos = Math.min(list.length, pos + 1);
  else if (["Enter", "Space", "NumpadEnter"].includes(code)) { choose(game, pos); return true; }
  else return true;
  showLevelUp(game);
  return true;
}
