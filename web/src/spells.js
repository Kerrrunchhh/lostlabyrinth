// Spell book (key Z, like the original's spell button; Y for German keyboards): the spells this
// character can cast, by school and circle, with cost and chance. Spells with a target switch
// to aiming on the map (select_field): arrow keys move the cursor, Enter/Space casts, Esc aborts,
// a click on a tile casts there.

import { images } from "./assets.js";
import { t } from "./i18n.js";
import { ITEMDATA } from "./data/items.js";
import { SKILLS } from "./skills.js";
import { SKILL_ID } from "./skills.js";
import { ITEMS, itemName } from "./items.js";

export const SPELLS = ITEMDATA.spells;

const el = () => document.getElementById("spells");
let sheetUrl = null;
let selected = null;           // spell key under the cursor
let reagentSlot = null;        // backpack slot chosen as the reagent (SacrificeItem)

/** Backpack slots that could be sacrificed for this spell: [slot, item] (the server checks the value) */
function reagentChoices(game, key) {
  const r = game.me.spellbook[key]?.reagent;
  if (!r) return null;
  const [type] = r;
  return (game.me.character.inventory ?? []).map((item, slot) => [slot, item]).filter(([, item]) => {
    const p = ITEMS[item.id] ?? {};
    if (item.duration > 0) return false;
    if (type === null) return true;
    return (p.type === "BOW" ? "WEAPON" : p.type) === type;
  });
}

const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

/** School name (GetSchoolName): basic magic has its own text, the others are named after their skill */
const SCHOOL_SKILL = {
  EARTH: "ERDMAGIE", FIRE: "FEUERMAGIE", WATER: "WASSERMAGIE", AIR: "LUFTMAGIE", BLACK: "SCHWARZE_MAGIE",
  DRUID: "DRUIDENMAGIE", STAR: "STERNENMAGIE", WHITE: "WEISSE_MAGIE", BARD: "ZAUBERLIEDER", ILLUSION: "ILLUSIONSMAGIE",
  HIGH: "HOHE_MAGIE", WITCH: "HEXEREI", WARLOCK: "WARLOCK", TIME: "TIME_MAGIC", SUMMON: "BESCHWOERER",
  FREE: "FREIE_MAGIE", SCROLL: "SCROLLORE",
};
export function schoolName(school) {
  if (school === "BASIC") return t("MESSAGE_0885");
  const skill = SKILLS.get(SKILL_ID[SCHOOL_SKILL[school]]);
  return skill ? t(skill.hash + "_name") : school ?? "";
}

/** Position of a spell icon in spells.png: 16 per row, 34 px apart */
export function spellIcon(icon) {
  return { x: (icon % 16) * 34, y: Math.floor(icon / 16) * 34 };
}

export function spellName(key) {
  return t(SPELLS[key].hash + "_name");
}

export function spellsOpen() {
  return !el().hidden;
}

/** Spells of the book in the order shown: basic magic first, then by school, each by circle */
function ordered(book) {
  const keys = Object.keys(book);
  const school = (k) => (SPELLS[k].school === "BASIC" ? "" : SPELLS[k].school ?? "~");
  return keys.sort((a, b) => school(a).localeCompare(school(b)) || SPELLS[a].level - SPELLS[b].level);
}

/** Can the spell be cast right now? Returns the reason why not, or "" */
function blocked(game, key) {
  const b = game.me.spellbook[key];
  if (!b.ready) return "noch nicht in der Web-Version";
  if (b.limit) return "auf dieser Ebene schon zu oft";
  if (game.me.character.mana < b.cost) return t("MESSAGE_0194");
  return "";
}

/** Show (open = true), hide (false) or redraw if open (undefined) */
export function showSpells(game, open) {
  const root = el();
  const book = game.me?.spellbook;
  if (open === false || (open === undefined && root.hidden) || !book) {
    root.hidden = true;
    return;
  }
  sheetUrl ??= images.spells.toDataURL();
  const c = game.me.character;
  const keys = ordered(book);
  if (!selected || !book[selected]) selected = keys.find((k) => !blocked(game, k)) ?? keys[0];

  let lastSchool = null;
  const rows = keys.map((key) => {
    const s = SPELLS[key];
    const b = book[key];
    const icon = spellIcon(s.icon ?? 0);
    const why = blocked(game, key);
    let head = "";
    if (s.school !== lastSchool) {
      lastSchool = s.school;
      head = `<tr class="school"><td colspan="5">${esc(schoolName(s.school))}</td></tr>`;
    }
    return `${head}<tr data-key="${key}" class="${key === selected ? "sel" : ""} ${why ? "off" : ""}">
      <td><div class="icon" style="background:url(${sheetUrl}) -${icon.x}px -${icon.y}px">${quickbarSlotOf(game, key)
        ? `<span class="qslot">${quickbarSlotOf(game, key) % 10}</span>` : ""}</div></td>
      <td><b>${esc(spellName(key))}</b>${why ? `<div class="dim">${esc(why)}</div>` : ""}</td>
      <td class="num" title="Zirkel">${s.level}</td>
      <td class="num" title="Mana">${b.cost}</td>
      <td class="num" title="Erfolgschance">${b.chance}%</td></tr>`;
  }).join("");

  const active = (c.enchantments ?? []).map((e) => {
    const s = SPELLS[e.spell];
    const icon = spellIcon(s?.icon ?? 0);
    const extra = e.spell === "SHIELD" ? `, ${t("MESSAGE_0878")}${e.power}` : "";
    return `<span class="ench"><span class="icon small" style="background:url(${sheetUrl}) -${icon.x / 2}px -${icon.y / 2}px / 272px auto"></span>
      ${esc(spellName(e.spell))} (${e.duration < 0 ? "∞" : e.duration}${extra})</span>`;
  }).join("");

  // curses (init_curses.pbi): name and turns left, the description as tooltip
  const curses = (c.curses ?? []).map((k) => `<span class="ench curse" title="${esc(t(k.hash + "_text"))}">
      <span class="icon small" style="background:url(../pb/tiles/negative_effect.png) -${(k.icon % 10) * 17}px -${Math.floor(k.icon / 10) * 17}px / 169px auto"></span>
      ${esc(t(k.hash + "_name"))} (${k.duration})</span>`).join("");

  const sel = SPELLS[selected];
  root.innerHTML = `
    <header>
      <h2>${esc(t("MESSAGE_0580"))} <span class="dim">Zirkel ${c.circle} · Zauberkraft ${c.power}</span></h2>
      <div>Mana <b>${c.mana}/${c.maxManaNow ?? c.maxMana}</b></div>
    </header>
    ${active || curses ? `<div class="active">${active}${curses}</div>` : ""}
    <div class="list"><table>
      <tr class="cols"><td></td><td></td><td class="num">Zirkel</td><td class="num">Mana</td><td class="num">Chance</td></tr>
      ${rows || `<tr><td colspan="5"><i>Du kennst keine Zauber.</i></td></tr>`}
    </table></div>
    <footer>
      <div class="desc">${sel ? `<b>${esc(spellName(selected))}</b>: ${esc(t(sel.hash + "_text"))}${weaves(game) && sel.weavable ? ` <span class="dim">(webbar)</span>` : ""}` : ""}</div>
      ${weavingPanel(game)}
      ${reagentPicker(game)}
      <button id="spells-cast" ${!sel || blocked(game, selected) ? "disabled" : ""}>Zaubern</button>
    </footer>
    <p class="dim">↑↓ wählen, Enter zaubert, 1–0 legt den Zauber auf die Schnellleiste (noch einmal: entfernt), ${weaves(game) ? "+/− oder Ziffernblock 1–9: Zauberweben, " : ""}Z oder Esc schließt. Gezielte Zauber: Ziel mit den Pfeiltasten oder per Klick wählen.</p>`;
  root.hidden = false;

  root.querySelectorAll("tr[data-key]").forEach((tr) => {
    tr.onclick = () => {
      selected = tr.dataset.key;
      showSpells(game);
    };
    tr.ondblclick = () => cast(game, tr.dataset.key);
  });
  root.querySelector("#spells-cast").onclick = () => cast(game, selected);
  root.querySelector("#weave-down")?.addEventListener("click", () => setWeaving(game, weaving(game) - 1));
  root.querySelector("#weave-up")?.addEventListener("click", () => setWeaving(game, weaving(game) + 1));
  root.querySelector("#weave-reset")?.addEventListener("click", () => {
    const next = { OFF: "TURN", TURN: "USE", USE: "OFF" }[game.me.character.weaveReset ?? "OFF"];
    game.sendAnytime("weave", { reset: next }).then(() => showSpells(game));
  });
  const pick = root.querySelector("#spells-reagent");
  if (pick) pick.onchange = () => { reagentSlot = pick.value === "" ? null : Number(pick.value); };
  root.querySelector("tr.sel")?.scrollIntoView({ block: "nearest" });
}

// ---- spell weaving (magic.pbi: spellweaving): 1..9, multiplies most spells, + (level - 1) mana ----------

const weaves = (game) => game.me.character?.skills.includes(SKILL_ID.ZAUBERWEBEN);
const weaving = (game) => Math.max(1, Math.min(9, game.me.character?.spellweaving ?? 1));
const RESET_TEXT = { OFF: "MESSAGE_0959", TURN: "MESSAGE_0272", USE: "MESSAGE_0282" };

function setWeaving(game, level) {
  if (level < 1 || level > 9 || level === weaving(game)) return;
  game.sendAnytime("weave", { level }).then(() => showSpells(game));
}

function weavingPanel(game) {
  if (!weaves(game)) return "";
  const w = weaving(game);
  return `<div class="weaving">${esc(t("SKILL_Spellweaving_name"))}: <button id="weave-down" ${w <= 1 ? "disabled" : ""}>−</button>
    <b>${w}</b> <button id="weave-up" ${w >= 9 ? "disabled" : ""}>+</button>
    <span class="dim">(Zauberkraft ${w * game.me.character.power})</span>
    <button id="weave-reset">${esc(t("MESSAGE_0271"))} ${esc(t(RESET_TEXT[game.me.character.weaveReset ?? "OFF"]))}</button></div>`;
}

/** The item to sacrifice for a spell with a reagent (Opfer: value at least ...) */
function reagentPicker(game) {
  const choices = reagentChoices(game, selected);
  if (!choices) return "";
  const [, min] = game.me.spellbook[selected].reagent;
  if (!choices.some(([slot]) => slot === reagentSlot)) reagentSlot = choices[0]?.[0] ?? null;
  const known = game.me.known ?? {};
  const options = choices.map(([slot, item]) =>
    `<option value="${slot}" ${slot === reagentSlot ? "selected" : ""}>${esc(itemName(item.id, known, item, game.me.character.scrolls ?? []))}${item.amount > 1 ? ` (${item.amount})` : ""}</option>`).join("");
  return `<label class="reagent">Opfer${min ? ` (Wert ≥ ${min})` : ""}: ${options
    ? `<select id="spells-reagent">${options}</select>` : "<i>nichts Passendes im Rucksack</i>"}</label>`;
}

/** Cast the spell, or start aiming if it needs a target */
function cast(game, key) {
  if (!key || blocked(game, key)) return;
  showSpells(game, false);
  const b = game.me.spellbook[key];
  if (b.reagent && !reagentChoices(game, key).some(([slot]) => slot === reagentSlot)) reagentSlot = reagentChoices(game, key)[0]?.[0] ?? null;
  const reagent = b.reagent ? reagentSlot : null;
  if (b.target) game.startAiming(key, b.target, reagent);
  else game.cast(key, null, null, reagent);
}

// ---- the quick bar (quickbar.pbi): ten slots, keys 1..0 -------------------------------------------

export const QUICKBAR = 10;

/** The spells on the quick bar, slot 1..10 at index 0..9 (null = empty) */
export function quickbar(game) {
  const bar = game.me?.character?.quickbar ?? [];
  return Array.from({ length: QUICKBAR }, (_, i) => bar[i] ?? null);
}

/** Slot number (1..10) of a spell on the quick bar, or 0 */
function quickbarSlotOf(game, key) {
  return quickbar(game).indexOf(key) + 1;
}

/** Why a quick bar spell cannot be cast now ("" = it can; UpdateQuickbarSpells greys these) */
export function quickbarBlocked(game, key) {
  if (!game.me.spellbook?.[key]) return "nicht mehr im Zauberbuch";
  return blocked(game, key);
}

/** UseQuickbarSlot: cast the spell on slot n (1..10), aiming first if it needs a target */
export function useQuickbar(game, n) {
  const key = quickbar(game)[n - 1];
  if (!key) return;
  const why = quickbarBlocked(game, key);
  if (why) game.message(`${spellName(key)}: ${why}`, "#aaaaaa");
  else cast(game, key);
}

/** Digit1..Digit0 -> slot 1..10, else 0 */
export function quickbarKey(code) {
  const m = /^Digit(\d)$/.exec(code);
  return m ? (Number(m[1]) || 10) : 0;
}

/** Keys while the book is open */
export function spellsKey(game, code) {
  const keys = ordered(game.me.spellbook ?? {});
  const i = keys.indexOf(selected);
  if (code === "ArrowDown" || code === "KeyS") selected = keys[Math.min(keys.length - 1, i + 1)];
  else if (code === "ArrowUp" || code === "KeyW") selected = keys[Math.max(0, i - 1)];
  else if (code === "Enter" || code === "NumpadEnter" || code === "Space") return cast(game, selected);
  else if (code === "Escape" || code === "KeyZ" || code === "KeyY") return showSpells(game, false);
  else if (quickbarKey(code) && selected) return game.sendAnytime("quickbar", { slot: quickbarKey(code), spell: selected });
  else if (weaves(game) && (code === "NumpadAdd" || code === "Equal" || code === "BracketRight")) return setWeaving(game, weaving(game) + 1);
  else if (weaves(game) && (code === "NumpadSubtract" || code === "Minus" || code === "Slash")) return setWeaving(game, weaving(game) - 1);
  else if (weaves(game) && /^Numpad[1-9]$/.test(code)) return setWeaving(game, Number(code.slice(6)));
  else return;
  showSpells(game);
}
