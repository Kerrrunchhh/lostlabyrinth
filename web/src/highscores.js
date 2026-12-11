// The high score list (show_highscore in highscore.pbi): the best 30 characters of all games on this server,
// for all or one number of players. Opened from the lobby, the death screen and the victory screen.

import { api } from "./net.js";
import { images } from "./assets.js";
import { ui } from "./ui.js";

const $ = (id) => document.getElementById(id);
const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

export const highscoresOpen = () => !$("highscores").hidden;

export function closeHighscores() {
  $("highscores").hidden = true;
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
  const tabs = [null, 1, 2, 3, 4].map((n) =>
    `<button type="button" data-party="${n ?? ""}" class="${n === party ? "sel" : ""}">${n ? ui("{n} Spieler", { n }) : ui("Alle")}</button>`).join("");
  const rows = list.map((h, i) => {
    const p = h.data?.points ?? {};
    const tip = ui("Ebenen {level} · Gold {gold} · Kampf {combat} · Abenteuer {adventure} · Stab {staff}", { level: p.level ?? 0, gold: p.gold ?? 0, combat: p.combat ?? 0, adventure: p.adventure ?? 0, staff: p.staff ?? 0 });
    return `<tr class="${h.name === mark ? "mark" : ""}" title="${esc(tip)}">
      <td>${i + 1}.</td><td><canvas width="32" height="32" data-figure="${h.appearance}"></canvas></td>
      <td><b>${esc(h.name)}</b>${h.won ? ` <span class="tag">${ui("Sieg")}</span>` : ""}<br><small class="dim">${esc((h.ended ?? "").slice(0, 10))}</small></td>
      <td>${h.score}</td><td>${ui("Ebene {n}", { n: h.depth })}</td><td>${ui("{n} Gold", { n: h.gold })}</td><td>${ui("Stufe {n}", { n: h.data?.level ?? 1 })}</td><td>${h.party}</td></tr>`;
  }).join("");
  box.innerHTML = `
    <h2>${ui("Bestenliste")}</h2>
    <div class="tabs">${tabs}</div>
    ${list.length ? `<table><tr class="dim"><th></th><th></th><th>${ui("Name")}</th><th>${ui("Punkte")}</th><th>${ui("Tiefe")}</th><th>${ui("Gold")}</th><th></th><th>${ui("Spieler")}</th></tr>${rows}</table>`
      : `<p class="dim">${ui("Noch keine Einträge – wer stirbt oder den Stab zusammensetzt, kommt auf die Liste.")}</p>`}
    <p class="dim">${ui("Punkte: 10 je erreichter Ebene, dazu Gold/50, Kampf- und Abenteuerpunkte (je höchstens so viel wie die Ebenenpunkte) und 100 je gefundenem Stabteil.")}</p>
    <button type="button" id="hs-close">${ui("Schließen")}</button>`;
  // the playing piece, facing down (characters.png: row = figure, column = face * 2)
  box.querySelectorAll("canvas[data-figure]").forEach((cv) => {
    const sheet = images.characters;
    if (sheet) cv.getContext("2d").drawImage(sheet, 4 * 32, Number(cv.dataset.figure) * 32, 32, 32, 0, 0, 32, 32);
  });
  box.querySelectorAll("[data-party]").forEach((b) => {
    b.onclick = () => showHighscores(b.dataset.party ? Number(b.dataset.party) : null, mark);
  });
  $("hs-close").onclick = closeHighscores;
}
