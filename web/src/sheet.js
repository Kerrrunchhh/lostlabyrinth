// Character sheet overlay (key C): attributes with their limits, resistances and skills.

import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { SKILLS, groupColor } from "./skills.js";
import { ITEMS } from "./items.js";
import { styleName } from "./skillbar.js";

const el = () => document.getElementById("sheet");
let chosen = null;      // the skill whose explanation is shown (clicked)

export function showSheet(game, open) {
  const root = el();
  if (!open) {
    root.hidden = true;
    return;
  }
  const c = game.me.character;
  // an attribute raised by an enchantment: the effective value, the bonus in green
  const withBonus = (base, bonus, unit = "") =>
    bonus ? `${base + bonus}${unit} <span style="color:#6c6">(+${bonus})</span>` : base + unit;
  const row = (label, value, limit) =>
    `<tr><td>${label}</td><td><b>${value}</b></td><td class="dim">${limit != null ? ui("max {n}", { n: limit }) : ""}</td></tr>`;
  const esc = (s) => String(s).replace(/[&<>"]/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[ch]);

  const cb = game.me.combat;
  const rg = game.me.ranged;
  // monster lore (raised by kills): names as in the original's messages
  const LORE_NAMES = { GOBLINOID: "MESSAGE_0618", SPIDER: "MESSAGE_0619", UNDEAD: "MESSAGE_0620", ANIMAL: "MESSAGE_0621", PLANT: "MESSAGE_0628", DEMON: null };
  const lore = Object.entries(c.lore ?? {})
    .filter(([, v]) => v > 0)
    .map(([k, v]) => row(LORE_NAMES[k] ? esc(t(LORE_NAMES[k])) : ui("Dämonenkunde"), v))
    .join("") + (c.trapLore ? row(esc(t("MESSAGE_0622")), c.trapLore) : "");

  const skills = [...c.skills]
    .map((id) => SKILLS.get(id))
    .sort((a, b) => a.group - b.group)
    .map((s) => `<div data-skill="${s.id}" class="${s.id === chosen ? "sel" : ""}" title="${esc(t(s.hash + "_text"))}"
      style="color:${groupColor(s.group, true)}">${esc(t(s.hash + "_name"))}</div>`)
    .join("");
  if (!c.skills.includes(chosen)) chosen = null;
  const info = chosen
    ? `<b>${esc(t(SKILLS.get(chosen).hash + "_name"))}</b>: ${esc(t(SKILLS.get(chosen).hash + "_text"))}`
    : `<span class="dim">${ui("Eine Fertigkeit anklicken, um sie erklärt zu bekommen.")}</span>`;

  root.innerHTML = `
    <h2 style="margin:0;color:#e8d8a8;font:bold 18px serif">${esc(game.me.name)}</h2>
    <div style="display:flex;gap:32px">
      <table>
        ${row(ui("Leben"), `${c.life}/${c.maxLife}`, c.lifeLimit)}
        ${row(ui("Mana"), `${c.mana}/${c.maxMana}`, c.manaLimit)}
        ${row(ui("Angriff"), withBonus(c.attack, c.bonus?.attack))}
        ${row(ui("Stärke"), withBonus(c.strength, c.bonus?.strength), c.strengthLimit)}
        ${row(ui("Geschick"), withBonus(c.dexterity, c.bonus?.dexterity), c.dexterityLimit)}
        ${row(ui("Wahrnehmung"), withBonus(c.perception, c.bonus?.perception), c.perceptionLimit)}
        ${row(ui("Glück"), withBonus(c.luck, c.bonus?.luck), c.luckLimit)}
        ${row(ui("Zaubermacht"), withBonus(c.power, c.bonus?.power), c.powerLimit)}
        ${row(ui("Geschwindigkeit"), c.speed, c.speedLimit)}
        ${row(ui("Zirkel"), c.circle)}
        ${row(ui("Gold"), game.me.gold)}
        ${c.points ? row(ui("Punkte"), c.points.total) : ""}
      </table>
      <table>
        ${row(ui("Magieresistenz"), withBonus(c.resistMagic ?? 0, c.bonus?.resistMagic, "%"))}
        ${row(ui("Giftresistenz"), withBonus(c.resistPoison ?? 0, c.bonus?.resistPoison, "%"))}
        ${row(ui("Feuerresistenz"), withBonus(c.resistFire ?? 0, c.bonus?.resistFire, "%"))}
        ${row(ui("Kälteresistenz"), withBonus(c.resistCold ?? 0, c.bonus?.resistCold, "%"))}
        ${row(ui("Blitzresistenz"), withBonus(c.resistLightning ?? 0, c.bonus?.resistLightning, "%"))}
      </table>
      <table>
        ${row(ui("Waffe"), esc((c.inventory ?? []).filter((i) => i.equipped && ITEMS[i.id]?.type === "WEAPON").map((i) => t(ITEMS[i.id].hash + "_name")).join(", ") || ui("keine")))}
        ${cb?.armour ? row(ui("Rüstung"), `${cb.armour[0]}-${cb.armour[1]}`) : ""}
        ${cb ? row(ui("Angriffswert"), cb.attack + "%") : ""}
        ${cb ? row(ui("Schaden"), `${cb.damage[0]}-${cb.damage[1]}`) : ""}
        ${cb ? row(ui("Kritisch"), cb.crit + "%") : ""}
        ${cb ? row(ui("Ausweichen"), cb.dodge + "%") : ""}
        ${cb?.findTrap != null ? row(ui("Fallen finden"), cb.findTrap + "%") : ""}
        ${cb?.findDoor != null ? row(esc(t("MESSAGE_0915").replace(/:\s*$/, "")), cb.findDoor + "%") : ""}
        ${cb?.style && cb.style !== "NORMAL" ? row(ui("Kampftechnik"), esc(styleName(cb.style))) : ""}
        ${cb ? row(ui("Schleichen"), cb.sneak + "%" + (c.sneaking ? ui(" (an)") : "")) : ""}
        ${rg?.bow ? row(ui("Fernkampf"), rg.ready ? ui("{attack}%, {min}-{max}, Krit {crit}%", { attack: rg.attack, min: rg.damage[0], max: rg.damage[1], crit: rg.crit }) : ui("keine Munition")) : ""}
        ${lore}
      </table>
    </div>
    <h3 style="margin:8px 0 4px;color:#e8d8a8">${ui("Fertigkeiten")}</h3>
    <div class="skills">${skills || `<i>${ui("keine")}</i>`}</div>
    <div class="skill-info">${info}</div>
    <p class="dim">${ui("C oder Esc schließt")}</p>`;
  root.hidden = false;
  root.querySelectorAll("[data-skill]").forEach((d) => {
    d.onclick = () => {
      chosen = Number(d.dataset.skill);
      showSheet(game, true);
    };
  });
}
