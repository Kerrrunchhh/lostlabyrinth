// The skills with an action of their own (DoSkillSelectionScreen / ActivateSkill), key K.
// Skills without a target act at once, the others aim like a spell.

import { SKILLS, SKILL_ID } from "./skills.js";
import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { api } from "./net.js";
import { ITEMS, itemName } from "./items.js";
import { SPELLS, spellName } from "./spells.js";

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
  ["KLETTERN", null, "auf einem Minenschacht hinab zur nächsten Ebene (ohne Seil)"],
  ["MYSTISCHE_ATTACKE", "monster", "bannender Schaden auf ein Monster in gerader Linie, kostet 1 Leben"],
  ["DIPLOMACY", "near", "besticht ein Monster neben dir (Mensch, Drache, Dämon, Engel, Untoter)"],
  ["PICK_POCKETS", "near", "bestiehlt einen Menschen neben dir, der nicht alarmiert ist"],
  ["ALCHEMIE", "craft", "Pilz wird zu einem Trank, oder zwei Tränke mischen"],
  ["THAUMATURGIE", "craft", "Edelstein wird zu einem Zauberstab"],
  ["ARCANE_WRITINGS", "craft", "einen eigenen Zauber als Schriftrolle aufschreiben (Zirkel × 15 Gold + Mana)"],
  ["SCHMIEDEKUNST", "craft", "eine Waffe mit einem Edelstein verzaubern"],
  ["PFEILMACHER", "craft", "Munition mit einem Edelstein verzaubern"],
  ["DRUNKEN_MASTER", "craft", "Trauben oder Kirschen zu Wein, Brot zu Bier, Honig zu Met, Äpfel und Birnen zu Cider"],
];

/** BrewAlcohol (activate_skills.pbi): what the drunken master brews from what */
const BREW = { TRAUBEN: "WEIN", KIRSCHEN: "WEIN", BROT: "BIER", HONIG: "MEAD", APFEL: "CIDER", APFEL_GRUEN: "CIDER", BIRNE: "CIDER" };

export const skillsOpen = () => !$("skills").hidden;

export function closeSkills() {
  $("skills").hidden = true;
}

/** The skills this character can activate (with the always-there sneaking and shooting) */
export function activeSkills(game) {
  const known = new Set(game.me.character?.skills ?? []);
  const list = ACTIVE.filter(([key]) => known.has(SKILL_ID[key]));
  // a creature can set itself free (#SKILL_DISMISS)
  if (game.me.character?.creature) list.push(["DISMISS", null, "die Kreatur verschwindet"]);
  return list;
}

export function showSkills(game) {
  const box = $("skills");
  const list = activeSkills(game);
  const h = document.createElement("header");
  const title = document.createElement("h2");
  title.textContent = ui("Fertigkeiten");
  const close = document.createElement("button");
  close.type = "button";
  close.textContent = ui("Schließen (Esc)");
  close.onclick = closeSkills;
  h.append(title, close);
  const rows = list.map(([key, target, text], n) => {
    const b = document.createElement("button");
    b.type = "button";
    b.className = "skill-row";
    const name = document.createElement("b");
    name.textContent = `${n + 1}. ${t(SKILLS.get(SKILL_ID[key]).hash + "_name")}`;
    const info = document.createElement("small");
    info.textContent = ui(text);
    b.append(name, info);
    b.onclick = () => {
      if (target === "craft") return showCraft(game, key);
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
      info.textContent = ui(STYLE_TEXT[st] ?? "");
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
  fixed.textContent = ui("Immer: L Schleichen an/aus · F Schießen") + (game.me.ranged?.arcane ? ui(" · V Arkaner Schuss") : "");
  const none = document.createElement("p");
  none.textContent = list.length || styles.length > 1 ? "" : ui("Du hast keine Fertigkeit, die man auslösen kann.");
  box.replaceChildren(h, ...rows, styleBox, none, fixed);
  box.hidden = false;
}

// ---- crafting: pick the items (activate_skills.pbi: select_inventory, MixPotion, CraftScroll, EnchantWeapon) ----

/** A list of choices in the skill window; back returns to the skills */
function choose(game, title, choices, pick) {
  const box = $("skills");
  const h = document.createElement("header");
  const head = document.createElement("h2");
  head.textContent = title;
  const back = document.createElement("button");
  back.type = "button";
  back.textContent = ui("Zurück");
  back.onclick = () => showSkills(game);
  h.append(head, back);
  const list = document.createElement("div");
  list.className = "styles";
  for (const [label, info, value] of choices) {
    const b = document.createElement("button");
    b.type = "button";
    b.className = "skill-row";
    const name = document.createElement("b");
    name.textContent = label;
    const small = document.createElement("small");
    small.textContent = info;
    b.append(name, small);
    b.onclick = () => pick(value);
    list.append(b);
  }
  const none = document.createElement("p");
  none.textContent = choices.length ? "" : ui("Nichts Passendes im Rucksack.");
  box.replaceChildren(h, list, none);
}

function showCraft(game, skill) {
  const c = game.me.character;
  const inv = c.inventory ?? [];
  const known = game.me.known ?? {};
  const name = (item) => itemName(item.id, known, item, c.scrolls ?? []) + (item.amount > 1 ? ` (${item.amount})` : "");
  const slots = (types) => inv.map((item, n) => [item, n]).filter(([item]) => types.includes(ITEMS[item.id]?.type));
  const send = (data) => {
    closeSkills();
    game.send("craft", { skill, ...data });
  };
  const gemsFor = (slot) => choose(game, ui("Welcher Edelstein?"), slots(["EMERALD"]).map(([g, n]) => [name(g), "", n]),
    (gem) => send({ slot, with: gem }));

  if (skill === "ALCHEMIE") {
    return choose(game, ui("Was brauen oder mischen?"), slots(["MUSHROOM", "POTION"]).map(([item, n]) =>
      [name(item), ui(ITEMS[item.id].type === "MUSHROOM" ? "zu einem Trank brauen" : "mit einem anderen Trank mischen"), n]), (slot) => {
      if (ITEMS[inv[slot].id].type === "MUSHROOM") return send({ slot });
      const others = slots(["POTION"]).filter(([item, n]) => n !== slot && item.id !== inv[slot].id);
      choose(game, ui("{item} mischen mit …", { item: name(inv[slot]) }), others.map(([item, n]) => [name(item), "", n]), (w) => send({ slot, with: w }));
    });
  }
  if (skill === "DRUNKEN_MASTER") {
    const brewable = inv.map((item, n) => [item, n]).filter(([item]) => BREW[ITEMS[item.id]?.key]);
    const into = (key) => t(Object.values(ITEMS).find((i) => i.key === key)?.hash + "_name");
    return choose(game, t("MESSAGE_BREW_ALCOHOL"), brewable.map(([item, n]) => [name(item), ui("wird {item}", { item: into(BREW[ITEMS[item.id].key]) }), n]), (slot) => send({ slot }));
  }
  if (skill === "THAUMATURGIE") {
    return choose(game, t("MESSAGE_0604"), slots(["EMERALD"]).map(([g, n]) => [name(g), ui("wird ein Zauberstab"), n]), (slot) => send({ slot }));
  }
  if (skill === "ARCANE_WRITINGS") {
    const book = game.me.spellbook ?? {};
    const list = Object.keys(book).filter((k) => SPELLS[k].level >= 1 && SPELLS[k].level <= 15 && SPELLS[k].school !== "BARD")
      .sort((a, b) => SPELLS[a].level - SPELLS[b].level || spellName(a).localeCompare(spellName(b)));
    return choose(game, ui("Welchen Zauber aufschreiben?"), list.map((k) =>
      [spellName(k), ui("Zirkel {c} · {gold} Gold · {mana} Mana", { c: SPELLS[k].level, gold: SPELLS[k].level * 15, mana: book[k].cost }), k]), (spell) => send({ spell }));
  }
  const types = skill === "SCHMIEDEKUNST" ? ["WEAPON"] : ["AMMUNITION"];
  const fresh = slots(types).filter(([item]) => (item.enchantments ?? ITEMS[item.id].enchantments ?? 0) <= (ITEMS[item.id].enchantments ?? 0));
  return choose(game, t("MESSAGE_0565"), fresh.map(([item, n]) => [name(item), "", n]), gemsFor);
}

/** Keys while the window is open: 1..9 pick, Esc or K closes */
export function skillsKey(game, code) {
  if (code === "Escape" || code === "KeyK") return closeSkills();
  const n = /^(Digit|Numpad)([1-9])$/.exec(code)?.[2];
  const pick = n && activeSkills(game)[Number(n) - 1];
  if (pick?.[1] === "craft") return showCraft(game, pick[0]);
  if (pick) {
    closeSkills();
    game.useSkill(pick[0], pick[1]);
  }
}
