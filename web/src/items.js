// Item names, pictures and the needs (hunger, thirst, poison) as the original shows them.

import { ITEMDATA } from "./data/items.js";
import { t } from "./i18n.js";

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
  if (p.type === "LIGHT") return item.equipped ? "Löschen" : "Anzünden";
  if (["POTION", "ALCOHOLIC"].includes(p.type) || p.key === "WASSERSCHLAUCH" || p.key === "BLOOD") return "Trinken";
  if (["FOOD", "MUSHROOM"].includes(p.type) || p.key === "KRAEUTER") return "Essen";
  if (p.key === "HORN") return "Benutzen";
  if (p.type === "SCROLL") return "Lesen";
  if (p.key === "GOLDENER_SCHLUESSEL" || p.key === "SILBERNER_SCHLUESSEL") return "Aufschließen";
  // wands and tools (ActivateItem): MESSAGE_0551 "Benutzen?", 0559 "Hinabsteigen?", 0560 "Hier angeln?", 0561 "Graben?"
  if (p.type === "BASTON") return "Zaubern";
  const tools = { SPITZHACKE: "Hacken", SCHAUFEL: "Graben", ANGEL: "Angeln", SEIL: "Hinabklettern", SEIL_MAGISCH: "Hinabklettern",
    KALLIGRAFIE_SET: "Abschreiben" };
  if (tools[p.key]) return tools[p.key];
  if (["DIETRICHE", "FALLENWERKZEUG", "ZAUBEREI", "KESSEL", "BUCH", "FORCE_SHIELD"].includes(p.key)) return "Benutzen";
  if (p.quality === "CHARGED" && p.use === "USE" && p.a2 > 0) return "Benutzen";
  return null;
}

/** Can be worn or wielded (PlayerEquipItem) */
export function equippable(item) {
  const p = ITEMS[item.id];
  return !!p && p.type !== "LIGHT" && (p.use === "EQUIP" || p.key === "BESEN" || ["RING", "NECKLACE", "MASK", "BELT"].includes(p.type));
}

/** Short details: weapon and armour values, charges, burn time */
/** #ENCHANT_* bits (constants.pbi) and how the item description names them */
const ENCHANT_NAMES = [
  [1 << 0, "magisch"], [1 << 1, "Frostaura"], [1 << 2, "Gift"], [1 << 3, "Dämonentöter"], [1 << 4, "Drachentöter"],
  [1 << 5, "durchschlagend"], [1 << 6, "Licht"], [1 << 7, "Blitz"], [1 << 8, "vampirisch"], [1 << 9, "Feueraura"],
  [1 << 10, "trifft immer"], [1 << 11, "Feuer"], [1 << 12, "Kälte"], [1 << 13, "explodiert"], [1 << 14, "Eisstrahl"],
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
  return ENCHANT_NAMES.filter(([b]) => bits & b).map(([, n]) => n);
}

export function itemDetails(item) {
  const p = ITEMS[item.id];
  if (!p) return "";
  const parts = [];
  const bonus = WORN_BONUS[p.key];
  if (bonus) parts.push(bonus.replaceAll("P", String(item.power ?? 0)).replaceAll("Q", String((item.power ?? 0) * 10)));
  const ench = item.enchantments ?? p.enchantments ?? 0;
  if (ench && ["WEAPON", "AMMUNITION", "BOW"].includes(p.type)) parts.push(enchantNames(ench).join(", "));
  if (p.type === "WEAPON") parts.push(`Angriff ${p.a1 >= 0 ? "+" : ""}${p.a1}, Schaden ${p.a2}, Krit ${p.a3}%${p.a4 === 2 ? ", zweihändig" : ""}`);
  if (["ARMOR", "SHIELD", "HELMET", "GLOVE", "BOOTS", "MASK"].includes(p.type)) parts.push(`Rüstung ${p.a2}-${p.a3}${p.a1 ? `, Behinderung ${p.a1}` : ""}`);
  if (p.type === "BOW") parts.push(`Fernkampf: Angriff +${p.a1}, Schaden ${p.a2}, Krit ${p.a3}% (Taste F)`);
  if (p.type === "AMMUNITION") parts.push(`${p.key === "STEINE" || p.key === "STAHLKUGELN" ? "für die Schleuder" : "für Bögen"}: Angriff +${p.a2}, Schaden +${p.a3}, Krit +${p.a4}%`);
  if (p.type === "LIGHT") parts.push(`brennt noch ${item.status} Runden`);
  if (p.type === "SCROLL" && item.status > 0) parts.push(`Zauberstufe ${Math.max(1, (item.power ?? 0) & 255)}`);
  if (p.key === "WASSERSCHLAUCH") parts.push(`${item.status} Schlucke`);
  if (p.type === "FOOD" && p.a1) parts.push(`sättigt ${p.a1}`);
  if (item.duration > 0) parts.push(`herbeigezaubert, verschwindet in ${item.duration} Runden`); // MESSAGE_0526
  if (p.durability && item.durability < p.durability / 2) parts.push(item.durability === 0 ? "kaputt" : "beschädigt");
  parts.push(`${(p.weight * item.amount / 1000).toLocaleString("de-DE")} kg`);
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
