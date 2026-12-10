// Skill selection rules for the creation screen (skills.pbi: AddSkill, RemoveSkill, locken).
// The server checks the same rules again (server/lib/character.php) - this is only for the UI.

import { SKILLDATA } from "./data/skills.js";
import { t } from "./i18n.js";

export const STARTING_POINTS = SKILLDATA.startingPoints;
export const SKILLS = new Map(SKILLDATA.skills.map((s) => [s.id, s]));
export const SKILL_ID = SKILLDATA.id;
export const TEMPLATES = SKILLDATA.templates;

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

// group id -> language key of the group name (GetSkillTypeString) and colour (GetSkillColor)
export const GROUPS = [
  { id: 1, key: "SKILL_Way_of_the_Sword_name", rgb: [255, 1, 1] },
  { id: 2, key: "SKILL_Way_of_the_Bow_name", rgb: [255, 128, 1] },
  { id: 3, key: "SKILL_Way_of_Magic_name", rgb: [255, 1, 255] },
  { id: 4, key: "SKILL_Way_of_Shadows_name", rgb: [20, 20, 255] },
  { id: 5, key: "SKILL_Way_of_Adventure_name", rgb: [1, 255, 1] },
  { id: 6, key: "SKILL_Way_of_the_Gods_name", rgb: [1, 255, 255] },
  { id: 7, key: "SKILL_Perks_name", rgb: [130, 115, 32] },
  { id: 8, key: "SKILL_Flaws_name", rgb: [150, 150, 150] },
  { id: 9, key: "SKILL_Quirks_name", rgb: [97, 56, 36] },
];

export function groupColor(groupId, selected) {
  const g = GROUPS.find((x) => x.id === groupId);
  const [r, gg, b] = (g?.rgb ?? [255, 255, 1]).map((v) => (selected ? Math.min(255, v + 80) : v));
  return `rgb(${r},${gg},${b})`;
}

// exclusive pairs, both directions (AddExclusiveSkills)
const EXCLUSIVE = new Map();
for (const [a, b] of SKILLDATA.exclusive) {
  if (!EXCLUSIVE.has(a)) EXCLUSIVE.set(a, new Set());
  if (!EXCLUSIVE.has(b)) EXCLUSIVE.set(b, new Set());
  EXCLUSIVE.get(a).add(b);
  EXCLUSIVE.get(b).add(a);
}

export const selectable = (id) => (SKILLS.get(id)?.group ?? -1) > 0;

export function pointsLeft(selected) {
  let p = STARTING_POINTS;
  for (const id of selected) p -= SKILLS.get(id).cost;
  return p;
}

/** Why a skill cannot be added right now, or null if it can. Returns a language key or text. */
export function blockedReason(selected, id) {
  if (selected.has(id)) return null;
  const s = SKILLS.get(id);
  for (const other of EXCLUSIVE.get(id) ?? []) {
    if (selected.has(other)) return { exclusiveWith: other };
  }
  if (s.cost > 0 && pointsLeft(selected) < s.cost) return { points: true };
  const outcast = selected.has(SKILL_ID.AUSGESTOSSEN);
  if ((id === SKILL_ID.CANNIBAL || id === SKILL_ID.VAMPIRISM) && !outcast) return { requires: [SKILL_ID.AUSGESTOSSEN] };
  if (id === SKILL_ID.VAMPIRISM && !selected.has(SKILL_ID.GOTTLOS)) return { requires: [SKILL_ID.GOTTLOS] };
  return null;
}

/** RemoveSkill: Outcast/Forsaken stay while something depends on them. */
export function canRemove(selected, id) {
  if (id === SKILL_ID.AUSGESTOSSEN) return !selected.has(SKILL_ID.CANNIBAL) && !selected.has(SKILL_ID.VAMPIRISM);
  if (id === SKILL_ID.GOTTLOS) return !selected.has(SKILL_ID.VAMPIRISM);
  return true;
}

export function isValid(selected) {
  if (pointsLeft(selected) < 0) return false;
  const rest = new Set();
  for (const id of selected) {
    if (blockedReason(rest, id)?.exclusiveWith) return false;
    rest.add(id);
  }
  return true;
}
