// The high score list (show_highscore in highscore.pbi): the best 30 characters of all games on this server,
// for all or one number of players. Opened from the lobby, the death screen and the victory screen.

import { api } from "./net.js";
import { images } from "./assets.js";
import { ui } from "./ui.js";
import { t } from "./i18n.js";
import { SKILLS, groupColor } from "./skills.js";

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

export const highscoresOpen = () => !$("highscores").hidden;

export function closeHighscores() {
  $("highscores").hidden = true;
}

/** What the list shows now, for the way back from an entry */
let shown = null;

/**
 * Keys while the list is open, in the lobby as in the game (before every other key handler): Esc, Enter and Space
 * close an entry (back to the list), then the list; no other key reaches the game meanwhile
 */
window.addEventListener("keydown", (e) => {
  if (!highscoresOpen()) return;
  if (["Escape", "Enter", "Space"].includes(e.code)) {
    if (shown?.detail) renderList();
    else closeHighscores();
  }
  e.preventDefault();
  e.stopImmediatePropagation();
}, true);

/** The playing piece, facing down (characters.png: row = figure, column = face * 2) */
function drawFigures(box) {
  box.querySelectorAll("canvas[data-figure]").forEach((cv) => {
    const sheet = images.characters;
    if (sheet) cv.getContext("2d").drawImage(sheet, 4 * 32, Number(cv.dataset.figure) * 32, 32, 32, 0, 0, 32, 32);
  });
}

/**
 * One entry in detail (show_detail in highscore.pbi): the figure, name, level, gold, monsters killed, points,
 * the attributes, staff pieces and the skills in the colour of their group, eight to a column. The original also
 * shows the turns played and the cause of death; the web version does not keep those.
 */
export function entryDetail(h) {
  const d = h.data ?? {};
  const a = d.attributes ?? {};
  const row = (label, value, color = "#fff") =>
    `<tr style="color:${color}"><td>${esc(label)}</td><td>${esc(value)}</td></tr>`;
  const label = (key) => t(key).replace(/:\s*$/, "");
  const rows = [
    row(label("MESSAGE_0115"), h.name),
    row(ui("Stufe"), d.level ?? 1, "rgb(154,251,120)"),
    row(ui("Tiefe"), h.depth),
    row(t("MESSAGE_0156"), h.gold, "rgb(255,255,1)"),
    row(t("MESSAGE_0155"), d.stats?.monstersKilled ?? 0),
    row(t("MESSAGE_0093"), h.score),
    row(label("PLAYER_STAT_1"), a.attack ?? "–"),
    row(label("PLAYER_STAT_2"), a.dexterity ?? "–"),
    row(label("PLAYER_STAT_3"), a.strength ?? "–"),
    row(label("PLAYER_STAT_4"), a.maxLife ?? "–", "rgb(247,36,61)"),
    row(label("PLAYER_STAT_5"), a.maxSpeed ?? "–", "rgb(239,131,44)"),
    row(label("PLAYER_STAT_6"), a.perception ?? "–"),
    row(label("PLAYER_STAT_7"), a.luck ?? "–"),
    row(label("PLAYER_STAT_8"), a.maxMana ?? "–", "rgb(130,125,250)"),
    row(label("PLAYER_STAT_9"), a.power ?? "–", "rgb(130,125,250)"),
    row(label("PLAYER_STAT_10"), d.circle ?? 0, "rgb(130,125,250)"),
    row(label("MESSAGE_0239"), `${Math.round((d.points?.staff ?? 0) / 100)}/9`),
  ].join("");
  const skills = (d.skills ?? []).map((id) => SKILLS.get(id)).filter(Boolean)
    .map((sk) => `<li style="color:${groupColor(sk.group, false)}">${esc(t(sk.hash + "_name"))}</li>`).join("");
  return `<div class="hs-detail">
      <canvas width="32" height="32" data-figure="${h.appearance}"></canvas>
      <table>${rows}</table>
    </div>
    ${skills ? `<ul class="hs-skills">${skills}</ul>` : ""}`;
}

/** Draw the list (or one entry of it) that was loaded last */
function renderList(detail = null) {
  const box = $("highscores");
  const { list, party, mark } = shown;
  shown.detail = detail;
  if (detail) {
    box.innerHTML = `<h2>${ui("Bestenliste")}</h2>${entryDetail(detail)}
      <button type="button" id="hs-back">${ui("Zurück")}</button> <button type="button" id="hs-close">${ui("Schließen")}</button>`;
    drawFigures(box);
    $("hs-back").onclick = () => renderList();
    $("hs-close").onclick = closeHighscores;
    return;
  }
  const tabs = [null, 1, 2, 3, 4].map((n) =>
    `<button type="button" data-party="${n ?? ""}" class="${n === party ? "sel" : ""}">${n ? ui("{n} Spieler", { n }) : ui("Alle")}</button>`).join("");
  const rows = list.map((h, i) => {
    const p = h.data?.points ?? {};
    const tip = ui("Ebenen {level} · Gold {gold} · Kampf {combat} · Abenteuer {adventure} · Stab {staff}", { level: p.level ?? 0, gold: p.gold ?? 0, combat: p.combat ?? 0, adventure: p.adventure ?? 0, staff: p.staff ?? 0 });
    return `<tr class="entry ${h.name === mark ? "mark" : ""}" data-entry="${i}" title="${esc(tip)}">
      <td>${i + 1}.</td><td><canvas width="32" height="32" data-figure="${h.appearance}"></canvas></td>
      <td><b>${esc(h.name)}</b>${h.won ? ` <span class="tag">${ui("Sieg")}</span>` : ""}<br><small class="dim">${esc((h.ended ?? "").slice(0, 10))}</small></td>
      <td>${h.score}</td><td>${ui("Ebene {n}", { n: h.depth })}</td><td>${ui("{n} Gold", { n: h.gold })}</td><td>${ui("Stufe {n}", { n: h.data?.level ?? 1 })}</td><td>${h.party}</td></tr>`;
  }).join("");
  box.innerHTML = `
    <h2>${ui("Bestenliste")}</h2>
    <div class="tabs">${tabs}</div>
    ${list.length ? `<table><tr class="dim"><th></th><th></th><th>${ui("Name")}</th><th>${ui("Punkte")}</th><th>${ui("Tiefe")}</th><th>${ui("Gold")}</th><th></th><th>${ui("Spieler")}</th></tr>${rows}</table>
      <p class="dim">${ui("Ein Klick auf einen Eintrag zeigt Werte und Fertigkeiten.")}</p>`
      : `<p class="dim">${ui("Noch keine Einträge – wer stirbt oder den Stab zusammensetzt, kommt auf die Liste.")}</p>`}
    <p class="dim">${ui("Punkte: 10 je erreichter Ebene, dazu Gold/50, Kampf- und Abenteuerpunkte (je höchstens so viel wie die Ebenenpunkte) und 100 je gefundenem Stabteil.")}</p>
    <button type="button" id="hs-close">${ui("Schließen")}</button>`;
  drawFigures(box);
  box.querySelectorAll("[data-party]").forEach((b) => {
    b.onclick = () => showHighscores(b.dataset.party ? Number(b.dataset.party) : null, mark);
  });
  box.querySelectorAll("tr[data-entry]").forEach((tr) => {
    tr.onclick = () => renderList(list[Number(tr.dataset.entry)]);
  });
  $("hs-close").onclick = closeHighscores;
}

/** Open the list; party: null = all, 1..4 = games with that many players; mark: the name to highlight */
export async function showHighscores(party = null, mark = null) {
  const box = $("highscores");
  box.hidden = false;
  box.innerHTML = `<h2>${ui("Bestenliste")}</h2><p class="dim">${ui("Lädt …")}</p>`;
  let list;
  try {
    ({ highscores: list } = await api("highscores", party ? { party } : {}));
  } catch (err) {
    box.innerHTML = `<h2>${ui("Bestenliste")}</h2><p class="error">${esc(err.message)}</p><button type="button" id="hs-close">${ui("Schließen")}</button>`;
    $("hs-close").onclick = closeHighscores;
    return;
  }
  shown = { list, party, mark, detail: null };
  renderList();
}
