// Item names, pictures and the needs (hunger, thirst, poison) as the original shows them.

import { ITEMDATA } from "./data/items.js";
import { t } from "./i18n.js";
import { ui } from "./ui.js";
import { SKILLS, SKILL_ID, schoolName } from "./skills.js";

export const ITEMS = ITEMDATA.items;

const SPELL_BY_ID = Object.fromEntries(Object.values(ITEMDATA.spells).map((s) => [s.id, s]));

/**
 * Display name (GetItemName); potions and mushrooms only tell their effect once identified (known: id -> spell name
 * key or null), scrolls their spell once it is among the known scrolls (spell ids)
 */
export function itemName(id, known = {}, item = null, scrolls = []) {
  const p = ITEMS[id];
  if (!p) return "?";
  if (p.type === "SCROLL") {
    const spell = item && SPELL_BY_ID[item.status];
    return spell && scrolls.includes(item.status) ? `${t("MESSAGE_0658")} (${t(spell.hash + "_name")})` : t("MESSAGE_0584");
  }
  const isKnown = Object.prototype.hasOwnProperty.call(known, id);
  if (p.type === "POTION") return isKnown ? `${t("MESSAGE_0734")} (${t(known[id] ?? "MESSAGE_0722")})` : t("MESSAGE_0586");
  if (p.type === "MUSHROOM") return `${t("MESSAGE_0585")} (${isKnown ? t(known[id] ?? "MESSAGE_0722") : t("MESSAGE_0553")})`;
  return t(p.hash + "_name");
}

/** Position of the item picture in items.png: one 32x32 tile per item id, 16 per row */
export function itemIcon(id) {
  return { x: ((id - 1) % 16) * 32, y: Math.floor((id - 1) / 16) * 32 };
}

/** What a click on "use" does (ActivateItem), or null */
export function useLabel(item) {
  const p = ITEMS[item.id];
  if (!p) return null;
  if (p.type === "LIGHT") return ui(item.equipped ? "Löschen" : "Anzünden");
  if (["POTION", "ALCOHOLIC"].includes(p.type) || p.key === "WASSERSCHLAUCH" || p.key === "BLOOD") return ui("Trinken");
  if (["FOOD", "MUSHROOM"].includes(p.type) || p.key === "KRAEUTER") return ui("Essen");
  if (p.key === "HORN" || p.key === "CRYSOLIT") return ui("Benutzen");
  if (p.type === "SCROLL") return ui("Lesen");
  if (p.key === "GOLDENER_SCHLUESSEL" || p.key === "SILBERNER_SCHLUESSEL") return ui("Aufschließen");
  // wands and tools (ActivateItem): MESSAGE_0551 "Benutzen?", 0559 "Hinabsteigen?", 0560 "Hier angeln?", 0561 "Graben?"
  if (p.type === "BASTON") return ui("Zaubern");
  const tools = { SPITZHACKE: "Hacken", SCHAUFEL: "Graben", ANGEL: "Angeln", SEIL: "Hinabklettern", SEIL_MAGISCH: "Hinabklettern",
    KALLIGRAFIE_SET: "Abschreiben" };
  if (tools[p.key]) return ui(tools[p.key]);
  if (["DIETRICHE", "FALLENWERKZEUG", "ZAUBEREI", "KESSEL", "BUCH", "FORCE_SHIELD"].includes(p.key)) return ui("Benutzen");
  if (p.quality === "CHARGED" && p.use === "USE" && p.a2 > 0) return ui("Benutzen");
  return null;
}

/** Can be worn or wielded (PlayerEquipItem) */
export function equippable(item) {
  const p = ITEMS[item.id];
  return !!p && p.type !== "LIGHT" && (p.use === "EQUIP" || p.key === "BESEN" || ["RING", "NECKLACE", "MASK", "BELT"].includes(p.type));
}

/** #ENCHANT_* bits (constants.pbi) and how the tooltip names them (GetEnchantmentDescription, inventory.pbi) */
const ENCHANT_TEXTS = [
  [1 << 0, "MESSAGE_1059"], [1 << 12, "MESSAGE_1060"], [1 << 3, "MESSAGE_1061"], [1 << 4, "MESSAGE_1062"],
  [1 << 11, "MESSAGE_1063"], [1 << 6, "MESSAGE_1064"], [1 << 7, "MESSAGE_1065"], [1 << 5, "MESSAGE_1066"],
  [1 << 2, "MESSAGE_1067"], [1 << 8, "MESSAGE_1068"], [1 << 9, "MESSAGE_1069"], [1 << 1, "MESSAGE_1070"],
  [1 << 13, "MESSAGE_1071"], [1 << 14, "MESSAGE_1072"], [1 << 10, "MESSAGE_1073"],
];

/** What worn items give (PlayerEquipItem; P = power level, Q = 10 x power level), as on the server (Inventory::BONUS) */
const WORN_BONUS = {
  UMHANG_VIOLETT: "Zauberkraft +P", UMHANG_BLAU: "Leben +4", UMHANG2: "Schleichen +2 %", UMHANG_ROT: "Stärke +P",
  UMHANG_GRAU: "Magieresistenz +20 %", UMHANG_HELLBLAU: "Atem des Winters", ARCHMAGE_ROBE: "Magieresistenz +20 %, Mana +10",
  RUESTUNG_ROT: "Feuerresistenz +30 %", RUESTUNG_BLAU: "Kälteresistenz +30 %", RUESTUNG_GOLD: "Giftresistenz +50 %",
  HANDSCHUHE3: "Stärke +2", GLOVES_OF_PICKPOCKET: "Diebstahl +20 %",
  SCHILD_ROTBLAU: "Feuer-, Kälte-, Blitzresistenz +15 %", SCHILD_GOLDROT: "Schutz vor Geschossen", SCHILD_LOEWE_BLAUWEISS: "Glück +2",
  RING1: "Mana +4", RING_BLAU: "Zauberkraft +P", RING_ROT: "Wahrnehmung +P", RING_GRUEN: "Schaden +P", TOTENKOPFRING: "Stärke +P",
  RING_KLEIN1: "Schleichen +P %", RING_KLEIN2: "Fernkampf-Angriff +P", RING_KLEIN3: "Fernkampf-Schaden +P", RING_KLEIN4: "Magieresistenz +Q %",
  AMULETT2: "Blitzresistenz +Q %", AMULETT4: "Zauberkraft +P", AMULETT1_BLAU: "Glück +P", AMULETT1_GELB: "Schritte +P",
  TALISMAN_OF_THE_SUN: "Seele des Feuers, Kälteresistenz −25 %", MASK_VISION: "sieht Unsichtbares", MASK_PURIFY: "Giftresistenz +30 %",
  MASK_PERCEPTION: "Wahrnehmung +P", GUERTEL_DUNKEL: "Schleichen +10 %", GUERTEL: "Stärke +P",
  STIEFEL_DUNKEL: "Schritte +3", SCHUHE1: "über Wasser gehen", SCHUHE3: "Feuerresistenz +Q %", SCHUHE2: "Kälteresistenz +Q %",
  FEDERHUT: "Fernkampf-Angriff +10", GRUENERHELM: "Leben +7", ZAUBERERHUT: "Mana +7", KRONE1: "Zauberkraft +P", KRONE2: "Stärke +P",
  HELM_WEISS: "Mana +4", ADVENTURER_HAT: "Glück +1, Wahrnehmung +1", TARNKAPPE: "unsichtbar, Wahrnehmung −3",
  BESEN: "fliegen (nur Hexen)", BOOK_OF_SORCERY: "Zauberkraft +1",
};

export function enchantNames(bits) {
  return ENCHANT_TEXTS.filter(([b]) => bits & b).map(([, key]) => t(key));
}

/** Translated text or "" when the language has none (t() falls back to the key) */
const text = (key) => { const s = t(key); return s === key ? "" : s; };

/**
 * The item's own description line from the tooltip (DisplayItemTooltip, inventory.pbi): ITEM_x_text, with the power
 * in front for #QUALITY_LOW/HIGH ("+2" + " Stärke"), the charges for #QUALITY_CHARGED and the remaining time for
 * #QUALITY_DURATION (unless endless, attri1 = 0)
 */
export function itemText(item) {
  const p = ITEMS[item.id];
  let d = p?.hash ? text(p.hash + "_text") : "";
  if (!d) return "";
  if (p.quality === "LOW" || p.quality === "HIGH") d = `+${item.power ?? 0}${d}`;
  else if (p.quality === "CHARGED") d += `, ${t("MESSAGE_0548")}${item.status ?? 0}`;
  else if (p.quality === "DURATION" && p.a1 > 0) d += `, ${t("MESSAGE_0526")}${item.status ?? 0}`;
  return d;
}

/** Is the item magical (its name is drawn green in the tooltip: item\magisch or enchantments) */
export function isMagic(item) {
  const p = ITEMS[item.id];
  return !!p && !!(p.magic || item.enchantments || p.enchantments);
}

/**
 * Spell description of an identified item (DescribeItemSpell, inventory.pbi): the spell's text and, unless basic
 * magic, its school and circle; "Unbekannt" (MESSAGE_0553) while not identified
 */
function describeSpell(spell, identified, withSchool) {
  if (!identified) return [t("MESSAGE_0553")];
  if (!spell) return [];
  const out = [text(spell.hash + "_text")].filter(Boolean);
  if (withSchool && spell.school !== "BASIC") out.push(`${schoolName(spell.school)} ${spell.level}`);
  return out;
}

/**
 * What the tooltip of the original explains about an item beyond its numbers (DisplayItemTooltip, inventory.pbi),
 * as lines: weapon enchantments, the spell of potions, mushrooms, scrolls and wands, what herbs, crysolit and blood
 * do, and the item's own description. known: potion/mushroom id -> spell name key (null: no effect), scrolls: known
 * scroll spell ids, skills: the character's skill ids
 */
export function itemExplain(item, known = {}, scrolls = [], skills = []) {
  const p = ITEMS[item.id];
  if (!p) return [];
  const has = (key) => skills.includes(SKILL_ID[key]);
  const out = [];
  const ench = item.enchantments ?? p.enchantments ?? 0;
  if (ench && ["WEAPON", "AMMUNITION", "BOW"].includes(p.type)) out.push(...enchantNames(ench));
  const byName = (key) => key && Object.values(ITEMDATA.spells).find((s) => s.hash + "_name" === key);
  const identified = Object.prototype.hasOwnProperty.call(known, item.id);
  if (p.type === "MUSHROOM") {
    if (has("VAMPIRISM")) out.push(t("MESSAGE_0124"));
    else out.push(...describeSpell(byName(known[item.id]), identified, false));
  }
  if (p.type === "POTION") out.push(...describeSpell(byName(known[item.id]), identified, true));
  if (p.type === "SCROLL" && !has("ILLITERATE") && item.status > 0)
    out.push(...describeSpell(SPELL_BY_ID[item.status], scrolls.includes(item.status), true));
  if (p.type === "BASTON") {
    const spell = SPELL_BY_ID[p.a1];
    if (spell) out.push(`${text("WAND_QUALITY_" + (item.power ?? 1))}${t(spell.hash + "_name")}`, ...describeSpell(spell, true, true));
  }
  if (p.key === "MEDUSAHAUPT") out.push(...describeSpell(SPELL_BY_ID[p.a1], true, false));
  if (p.key === "KRAEUTER" || p.key === "HORN") {
    if (has("VAMPIRISM")) out.push(t("MESSAGE_0987"));
    else if (has("HEILKUNDE")) out.push(`${t("MESSAGE_0531").replace("1-6", "2-12")} (${skillName("HEILKUNDE")}!)`);
    else out.push(t("MESSAGE_0531"));
  }
  if (p.key === "CRYSOLIT") {
    out.push(has("SORCERY") ? `${t("MESSAGE_0610").replace("1-6", "2-12")} (${skillName("SORCERY")}!)` : t("MESSAGE_0610"));
  }
  if (p.key === "BLOOD" && has("VAMPIRISM")) out.push(t("MESSAGE_0531").replace("1-6", "10-15"));
  const own = itemText(item);
  if (own) out.push(own);
  return out;
}

const skillName = (key) => t((SKILLS.get(SKILL_ID[key])?.hash ?? "") + "_name");

/** Short details: weapon and armour values, light, food, weight */

export function itemDetails(item) {
  const p = ITEMS[item.id];
  if (!p) return "";
  const parts = [];
  const bonus = WORN_BONUS[p.key];
  // P and Q only as a word of their own ("Perception +P": not the P of Perception)
  if (bonus && !itemText(item)) parts.push(ui(bonus).replace(/(?<!\p{L})([PQ])(?!\p{L})/gu, (m) => String((item.power ?? 0) * (m === "Q" ? 10 : 1))));
  if (p.type === "WEAPON") parts.push(ui("Angriff {a}, Schaden {d}, Krit {c}%", { a: (p.a1 >= 0 ? "+" : "") + p.a1, d: p.a2, c: p.a3 }) + (p.a4 === 2 ? ui(", zweihändig") : ""));
  if (["ARMOR", "SHIELD", "HELMET", "GLOVE", "BOOTS", "MASK"].includes(p.type)) parts.push(ui("Rüstung {min}-{max}", { min: p.a2, max: p.a3 }) + (p.a1 ? ui(", Behinderung {n}", { n: p.a1 }) : ""));
  if (p.type === "BOW") parts.push(ui("Fernkampf: Angriff +{a}, Schaden {d}, Krit {c}% (Taste F)", { a: p.a1, d: p.a2, c: p.a3 }));
  if (p.type === "AMMUNITION") parts.push(ui("{for}: Angriff +{a}, Schaden +{d}, Krit +{c}%", { for: ui(p.key === "STEINE" || p.key === "STAHLKUGELN" ? "für die Schleuder" : "für Bögen"), a: p.a2, d: p.a3, c: p.a4 }));
  if (p.type === "LIGHT") parts.push(ui("brennt noch {n} Runden", { n: item.status }));
  if (p.type === "SCROLL" && item.status > 0) parts.push(ui("Zauberstufe {n}", { n: Math.max(1, (item.power ?? 0) & 255) }));
  if (p.key === "WASSERSCHLAUCH") parts.push(ui("{n} Schlucke", { n: item.status }));
  if (p.type === "FOOD" && p.a1) parts.push(ui("sättigt {n}", { n: p.a1 }));
  if (item.duration > 0) parts.push(ui("herbeigezaubert, verschwindet in {n} Runden", { n: item.duration })); // MESSAGE_0526
  if (p.durability && item.durability < p.durability / 2) parts.push(ui(item.durability === 0 ? "kaputt" : "beschädigt"));
  parts.push(`${(p.weight * item.amount / 1000).toLocaleString(document.documentElement.lang)} kg`);
  return parts.join(" · ");
}

/** Hunger, thirst and poison stage like the effect list of the original: [text, colour] or null */
export function needs(c) {
  const out = [];
  const [s1, s2, s3, s4, s5] = ITEMDATA.starving;
  const [d1, d2, d3, d4] = ITEMDATA.dehydration;
  const h = c.hunger ?? 0, d = c.thirst ?? 0;
  if (h >= s5) out.push([t("MESSAGE_0772"), "#ff4040"]);
  else if (h >= s4) out.push([t("MESSAGE_0099"), "#ff4040"]);
  else if (h >= s3) out.push([t("MESSAGE_0751"), "#c88000"]);
  else if (h >= s2) out.push([t("MESSAGE_0098"), "#7fb2ff"]);
  else if (h >= s1) out.push([t("MESSAGE_0097"), "#7fb2ff"]);
  if (d >= d4) out.push([t("MESSAGE_0773"), "#ff4040"]);
  else if (d >= d3) out.push([t("MESSAGE_0096"), "#ff4040"]);
  else if (d >= d2) out.push([t("MESSAGE_0095"), "#7fb2ff"]);
  else if (d >= d1) out.push([t("MESSAGE_0094"), "#7fb2ff"]);
  if (c.poison > 0) out.push([`${t("MESSAGE_0645")}${c.poison}`, "#40ff40"]);
  if (c.disease > 0) out.push([`${t("MESSAGE_0825")} ${c.disease}`, "#40ff40"]);   // the disease and its strength
  if (c.outdoor) out.push([t("MESSAGE_0458"), "#ffff40"]);   // daylight (no light needed, vampires weakened)
  return out;
}
