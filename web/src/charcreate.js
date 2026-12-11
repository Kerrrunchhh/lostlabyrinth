// Character creation screen: playing piece (SelectApperance), class templates and
// skill selection with 14 points (SelectSkills). Resolves with {appearance, skills}.

import { ui } from "./ui.js";
import { images } from "./assets.js";
import { t } from "./i18n.js";
import {
  SKILLS, GROUPS, TEMPLATES, STARTING_POINTS, groupColor,
  selectable, pointsLeft, blockedReason, canRemove, isValid,
} from "./skills.js";

const APPEARANCES = 28;
const $ = (id) => document.getElementById(id);

const skillName = (id) => t(SKILLS.get(id).hash + "_name");
const skillText = (id) => t(SKILLS.get(id).hash + "_text");

/**
 * @param {string} name     player name (from the lobby)
 * @param {Set<number>} taken appearances already used in this game
 * @param {(choice) => Promise<void>} submit sends the choice; throws to show an error
 */
export function characterScreen(name, taken, submit) {
  const root = $("create");
  root.hidden = false;
  $("create-name").textContent = name;

  const selected = new Set();
  let appearance = [...Array(APPEARANCES).keys()].find((a) => !taken.has(a)) ?? 0;

  // --- playing pieces ---------------------------------------------------------------------
  const pieces = $("create-pieces");
  pieces.replaceChildren();
  for (let a = 0; a < APPEARANCES; a++) {
    const c = document.createElement("canvas");
    c.width = c.height = 32;
    const ctx = c.getContext("2d");
    // facing down (face 2), first frame - like the selection screen
    ctx.drawImage(images.characters, 2 * 64, a * 32, 32, 32, 0, 0, 32, 32);
    c.className = "piece";
    c.dataset.a = a;
    if (taken.has(a)) c.classList.add("taken");
    c.addEventListener("click", () => {
      if (taken.has(a)) return;
      appearance = a;
      render();
    });
    pieces.append(c);
  }

  // --- class templates (preset_template) --------------------------------------------------
  const tpl = $("create-templates");
  tpl.replaceChildren();
  for (const template of TEMPLATES) {
    const b = document.createElement("button");
    b.type = "button";
    b.textContent = t(template.name).replace(/\*$/, "");
    b.addEventListener("mouseenter", () => showInfo(b.textContent, t(template.description)));
    b.addEventListener("click", () => {
      showInfo(b.textContent, t(template.description));     // touch screens have no hovering
      selected.clear();
      for (const id of template.skills) selected.add(id);
      render();
    });
    tpl.append(b);
  }
  const reset = document.createElement("button");
  reset.type = "button";
  reset.textContent = ui("Zurücksetzen");
  reset.addEventListener("click", () => { selected.clear(); render(); });
  tpl.append(reset);

  // --- skill list, grouped ------------------------------------------------------------------
  // two columns, groups kept whole, balanced by number of entries
  const list = $("create-skills");
  const columns = [document.createElement("div"), document.createElement("div")];
  list.replaceChildren(...columns);
  const rows = new Map();
  const groups = GROUPS.map((g) => ({
    g,
    ids: [...SKILLS.values()].filter((s) => s.group === g.id && selectable(s.id))
      .sort((a, b) => skillName(a.id).localeCompare(skillName(b.id))),
  })).filter((x) => x.ids.length);
  const total = groups.reduce((n, x) => n + x.ids.length + 1, 0);
  let filled = 0;
  for (const { g, ids } of groups) {
    const col = filled < total / 2 ? columns[0] : columns[1];
    filled += ids.length + 1;
    const h = document.createElement("h3");
    h.textContent = t(g.key);
    h.style.color = groupColor(g.id, false);
    col.append(h);
    for (const s of ids) {
      const row = document.createElement("div");
      row.className = "skill";
      row.innerHTML = `<span class="jewel"></span><span class="name"></span><span class="cost"></span>`;
      row.querySelector(".name").textContent = skillName(s.id);
      row.querySelector(".cost").textContent = s.cost > 0 ? s.cost : s.cost < 0 ? `+${-s.cost}` : "0";
      row.addEventListener("mouseenter", () => showInfo(skillName(s.id), skillText(s.id), s.id));
      row.addEventListener("click", () => { showInfo(skillName(s.id), skillText(s.id), s.id); toggle(s.id); });
      col.append(row);
      rows.set(s.id, row);
    }
  }

  function toggle(id) {
    if (selected.has(id)) {
      if (canRemove(selected, id)) selected.delete(id);
    } else if (!blockedReason(selected, id)) {
      selected.add(id);
    }
    render();
    showInfo(skillName(id), skillText(id), id);
  }

  function showInfo(title, text, id) {
    $("create-info-title").textContent = title;
    $("create-info-text").textContent = text;
    const why = id != null ? blockedReason(selected, id) : null;
    let note = "";
    if (why?.exclusiveWith) note = ui("Nicht zusammen mit: {skill}", { skill: skillName(why.exclusiveWith) });
    else if (why?.points) note = ui("Nicht genug Punkte");
    else if (why?.requires) note = ui("Benötigt: {skills}", { skills: why.requires.map(skillName).join(", ") });
    $("create-info-note").textContent = note;
  }

  function render() {
    const left = pointsLeft(selected);
    $("create-points").textContent = `${left} / ${STARTING_POINTS}`;
    $("create-points").classList.toggle("bad", left < 0);
    for (const [id, row] of rows) {
      const on = selected.has(id);
      const g = SKILLS.get(id).group;
      row.classList.toggle("on", on);
      row.classList.toggle("blocked", !on && !!blockedReason(selected, id));
      row.querySelector(".jewel").style.background = groupColor(g, on);
      row.querySelector(".name").style.color = on ? groupColor(g, true) : "";
    }
    for (const c of pieces.children) c.classList.toggle("chosen", +c.dataset.a === appearance);
    $("create-start").disabled = !isValid(selected);
  }

  render();
  showInfo(ui("Fertigkeiten"), ui("Du hast {n} Punkte. Schwächen geben Punkte zurück. Wähle eine Vorlage oder stelle selbst zusammen.", { n: STARTING_POINTS }));

  // back to the start page (like "Hauptmenü" in the game): the game stays on the server, "continue" there
  // brings me back to this screen
  const toMenu = () => { location.href = location.pathname; };
  $("create-menu").onclick = toMenu;
  const onKey = (e) => { if (e.code === "Escape" && !root.hidden) toMenu(); };
  window.addEventListener("keydown", onKey);

  return new Promise((resolve) => {
    $("create-start").onclick = async () => {
      $("create-error").textContent = "";
      $("create-start").disabled = true;      // one adventurer per click, not two requests
      try {
        await submit({ appearance, skills: [...selected] });
        root.hidden = true;
        window.removeEventListener("keydown", onKey);
        resolve();
      } catch (err) {
        $("create-error").textContent = err.message;
        $("create-start").disabled = !isValid(selected);
      }
    };
  });
}
