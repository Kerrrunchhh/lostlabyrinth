// The skills with an action of their own (DoSkillSelectionScreen / ActivateSkill), key K.
// Skills without a target act at once, the others aim like a spell.

import { SKILLS, SKILL_ID } from "./skills.js";
import { t } from "./i18n.js";
import { api } from "./net.js";

const $ = (id) => document.getElementById(id);

/** Name of a fighting style (the skill FIGHTSTYLE_<style>) */
export const styleName = (style) => t(SKILLS.get(SKILL_ID["FIGHTSTYLE_" + style]).hash + "_name");

/** What each style does (quickbar.pbi mouse-over texts) */
const STYLE_TEXT = {
  NORMAL: "keine Besonderheit",
  OFFENSIVE: "halber Angriff, Schaden + Angriff/5",
  DEFENSIVE: "halber Angriff, Ausweichen + Angriff/2",
  SUNDER_HAMMER: "Hammer: halber Angriff, Rüstung wird durchschlagen",
  IMPALE_SPEAR: "Stangenwaffe: halber Angriff, doppelte Chance auf kritische Treffer",
  WHIRLING_BLADE: "Langschwert: −25 % Schaden, halb so viele Fehlschläge",
  STAFF_DEFENSE: "Stangenwaffe: −25 % Schaden, weicht Schlägen zu 50 % aus",
  SWIFTBLADE: "Kurzschwert: Angriff −20, nach einem Treffer ein zweiter Schlag",
  HIDDEN_BLADE: "Dolch: tötet Schlafende, doppelter Schaden gegen nicht Alarmierte",
  SWEEPING_ATTACK: "Stangenwaffe: Angriff −20, trifft alle Monster ringsum",
  RECKLESS_ATTACK: "Axt: doppelte Trefferchance – für dich und die Monster",
};

/** [skill key, target: null | "monster" (straight line) | "near" (next to me), what it does] */
const ACTIVE = [
  ["HEILKUNDE", null, "heilt voll, einmal pro Ebene"],
  ["LEYKONTAKT", null, "füllt das Mana, beendet alle Verzauberungen; einmal pro Ebene"],
  ["VAMPIRISM", null, "Fledermausgestalt, viermal pro Ebene"],
  ["MYSTISCHE_ATTACKE", "monster", "bannender Schaden auf ein Monster in gerader Linie, kostet 1 Leben"],
  ["DIPLOMACY", "near", "besticht ein Monster neben dir (Mensch, Drache, Dämon, Engel, Untoter)"],
  ["PICK_POCKETS", "near", "bestiehlt einen Menschen neben dir, der nicht alarmiert ist"],
];

export const skillsOpen = () => !$("skills").hidden;

export function closeSkills() {
  $("skills").hidden = true;
}

/** The skills this character can activate (with the always-there sneaking and shooting) */
export function activeSkills(game) {
  const known = new Set(game.me.character?.skills ?? []);
  return ACTIVE.filter(([key]) => known.has(SKILL_ID[key]));
}

export function showSkills(game) {
  const box = $("skills");
  const list = activeSkills(game);
  const h = document.createElement("header");
  const title = document.createElement("h2");
  title.textContent = "Fertigkeiten";
  const close = document.createElement("button");
  close.type = "button";
  close.textContent = "Schließen (Esc)";
  close.onclick = closeSkills;
  h.append(title, close);
  const rows = list.map(([key, target, text], n) => {
    const b = document.createElement("button");
    b.type = "button";
    b.className = "skill-row";
    const name = document.createElement("b");
    name.textContent = `${n + 1}. ${t(SKILLS.get(SKILL_ID[key]).hash + "_name")}`;
    const info = document.createElement("small");
    info.textContent = text;
    b.append(name, info);
    b.onclick = () => {
      closeSkills();
      game.useSkill(key, target);
    };
    return b;
  });
  // the fighting styles the weapon in hand allows (fighting techniques)
  const styles = game.me.combat?.styles ?? [];
  const styleBox = document.createElement("div");
  styleBox.className = "styles";
  if (styles.length > 1) {
    const head = document.createElement("h3");
    head.textContent = t("SKILL_Fighting_Styles_name");
    styleBox.append(head);
    for (const st of styles) {
      const b = document.createElement("button");
      b.type = "button";
      b.className = "skill-row" + (st === game.me.combat.style ? " chosen" : "");
      const name = document.createElement("b");
      name.textContent = styleName(st);
      const info = document.createElement("small");
      info.textContent = STYLE_TEXT[st] ?? "";
      b.append(name, info);
      b.onclick = async () => {
        try {
          await api("style", { style: st }, game.token);
        } catch (err) {
          game.message(err.message);
        }
        await game.poll();
        showSkills(game);
      };
      styleBox.append(b);
    }
  }
  const fixed = document.createElement("p");
  fixed.className = "dim";
  fixed.textContent = "Immer: L Schleichen an/aus · F Schießen" + (game.me.ranged?.arcane ? " · V Arkaner Schuss" : "");
  const none = document.createElement("p");
  none.textContent = list.length || styles.length > 1 ? "" : "Du hast keine Fertigkeit, die man auslösen kann.";
  box.replaceChildren(h, ...rows, styleBox, none, fixed);
  box.hidden = false;
}

/** Keys while the window is open: 1..9 pick, Esc or K closes */
export function skillsKey(game, code) {
  if (code === "Escape" || code === "KeyK") return closeSkills();
  const n = /^(Digit|Numpad)([1-9])$/.exec(code)?.[2];
  const pick = n && activeSkills(game)[Number(n) - 1];
  if (pick) {
    closeSkills();
    game.useSkill(pick[0], pick[1]);
  }
}
