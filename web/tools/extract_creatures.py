#!/usr/bin/env python3
"""Generate server/data/creatures.json from the PureBasic sources: the summoned creatures and companions.

Reads:
  init_creatures.pbi  creature(x)\\... properties, skills[], spells[], duration_effects[]
  init_skills.pbi     skills(SkillID)\\pet_transferable (1: a summoner's creatures learn it, 2: always)

Usage: python3 tools/extract_creatures.py [path/to/pb]   (default: ../pb next to web/)
"""
import json
import re
import sys
from pathlib import Path

WEB = Path(__file__).resolve().parent.parent
PB = Path(sys.argv[1]) if len(sys.argv) > 1 else WEB.parent / "pb"
OUT_JSON = WEB / "server" / "data" / "creatures.json"

FIELDS = {
    "hash": "hash", "graphic": "graphic", "lifepoints": "life", "attack": "attack", "schaden_min": "min",
    "schaden_max": "max", "speed": "speed", "light": "light", "strength": "strength", "dexterity": "dexterity",
    "perception": "perception", "luck": "luck", "power": "power", "circle": "circle", "mana": "mana",
    "magic_resistance": "resistMagic", "poison_resistance": "resistPoison", "fire_resistance": "resistFire",
    "cold_resistance": "resistCold", "lightning_resistance": "resistLightning",
}


def read(name):
    return (PB / name).read_text(encoding="utf-8", errors="replace")


def creatures():
    out, current = {}, None
    for raw in read("init_creatures.pbi").splitlines():
        line = raw.split(";")[0].strip()
        if not line:
            continue
        m = re.match(r"x(?:\.w)?\s*=\s*#CREATURE_(\w+)$", line)
        if m:
            current = {"skills": [], "spells": [], "effects": []}
            out[m.group(1)] = current
            continue
        if current is None:
            continue
        m = re.match(r"creature\(x\)\\(\w+)\[\w+\]\s*=\s*#(SKILL|SPELL)_(\w+)", line)
        if m:
            kind = {"skills": "skills", "spells": "spells", "duration_effects": "effects"}[m.group(1)]
            current[kind].append(m.group(3))
            continue
        m = re.match(r"creature\(x\)\\(\w+)\s*=\s*(.+)$", line)
        if not m:
            continue
        field, value = m.group(1).lower(), m.group(2).strip()
        if field == "number":
            current["companion"] = value == "#CREATURE_COMPANION"
        elif field in FIELDS:
            current[FIELDS[field]] = value.strip('"') if field == "hash" else int(value)
    return out


def transferable():
    """pet_transferable of each skill, by the #SKILL_ name of the block it is set in"""
    out, skill = {}, None
    for raw in read("init_skills.pbi").splitlines():
        line = raw.split(";")[0].strip()
        m = re.match(r"SkillID\s*=\s*#SKILL_(\w+)", line)
        if m:
            skill = m.group(1)
            continue
        m = re.match(r"skills\(SkillID\)\\pet_transferable\s*=\s*(\S+)", line)
        if m and skill:
            value = {"#True": 1, "#False": 0}.get(m.group(1), None)
            out[skill] = value if value is not None else int(m.group(1))
    return {k: v for k, v in out.items() if v}


def main():
    data = {"creatures": creatures(), "transferable": transferable()}
    OUT_JSON.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"{len(data['creatures'])} creatures, {len(data['transferable'])} transferable skills -> {OUT_JSON}")


if __name__ == "__main__":
    main()
