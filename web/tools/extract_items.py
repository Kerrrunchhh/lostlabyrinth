#!/usr/bin/env python3
"""Generate src/data/items.js (browser) and server/data/items.json (PHP) from the PureBasic sources.

Reads:
  constants.pbi     all #CONSTANTS and enumerations (#OBJECT_*, #ITEMTYPE_*, #USE_*, #CLASS_*, #QUALITY_*, ...)
  init_items.pbi    item(#OBJECT_X)\\field = value  (the item profiles)
  init_spells.pbi   spell id -> hash, level (names and effects of potions and mushrooms)

The picture of item id N is tile N-1 of pb/tiles/items.png, 16 per row (draw_item).

Usage: python3 tools/extract_items.py [path/to/pb]   (default: ../pb next to web/)
"""
import json
import re
import sys
from pathlib import Path

WEB = Path(__file__).resolve().parent.parent
PB = Path(sys.argv[1]) if len(sys.argv) > 1 else WEB.parent / "pb"
OUT_JS = WEB / "src" / "data" / "items.js"
OUT_JSON = WEB / "server" / "data" / "items.json"

SPELL_FIELDS = {
    "hash": "hash", "cost": "cost", "level": "level", "duration": "duration", "school": "school", "icon": "icon",
    "light": "light", "weavable": "weavable", "attack": "attack", "min_damage": "minDamage", "max_damage": "maxDamage",
    "area": "area", "maxcastperlevel": "maxCast", "needreagent": "reagent", "minvalue": "minValue",
    "shapechanging": "shapechanging", "summoning": "summoning", "exendedonly": "extendedOnly",
    "scroll_chance": "scrollChance",
}

FIELDS = {
    "hash": "hash", "type": "type", "klasse": "class", "magisch": "magic", "qualitaet": "quality",
    "use_type": "use", "basevalue": "value", "weight": "weight", "unique": "unique", "stackable": "stackable",
    "minlevel": "minlevel", "maxdurability": "durability", "baseenchantments": "enchantments",
    "attri1": "a1", "attri2": "a2", "attri3": "a3", "attri4": "a4",
}


def strip_comment(line):
    # a ; inside a string does not start a comment
    out, quoted = "", False
    for ch in line:
        if ch == '"':
            quoted = not quoted
        if ch == ";" and not quoted:
            break
        out += ch
    return out.strip()


class Constants:
    """All #NAME values of the sources: enumerations and #NAME = expression definitions."""

    def __init__(self):
        self.values = {"True": 1, "False": 0, "Null": 0}

    def eval(self, expr):
        expr = expr.strip()
        if not expr:
            raise ValueError("empty")
        py = re.sub(r"#(\w+)", lambda m: str(self.values[m.group(1)]), expr)  # KeyError if unknown
        py = re.sub(r"\$([0-9A-Fa-f]+)", lambda m: str(int(m.group(1), 16)), py)
        if not re.fullmatch(r"[\d\s()+\-*/|&<>~]+", py):
            raise ValueError(expr)
        return int(eval(py.replace("/", "//")))

    def scan(self, text):
        enum_value = None
        for raw in text.splitlines():
            line = strip_comment(raw)
            m = re.match(r"Enumeration\b\s*(.*)$", line)
            if m:
                rest = m.group(1).split()
                try:
                    enum_value = self.eval(rest[0]) if rest and not rest[0].startswith("#PB_") else 0
                except (KeyError, ValueError):
                    enum_value = 0
                continue
            if line.startswith("EndEnumeration"):
                enum_value = None
                continue
            m = re.match(r"#(\w+)\s*(?:=\s*(.+))?$", line)
            if not m:
                continue
            name, expr = m.groups()
            if expr is not None:
                try:
                    v = self.eval(expr)
                except (KeyError, ValueError, SyntaxError, ZeroDivisionError):
                    if enum_value is not None:
                        enum_value += 1
                    continue
                self.values.setdefault(name, v)
                if enum_value is not None:
                    enum_value = v + 1
            elif enum_value is not None:
                self.values.setdefault(name, enum_value)
                enum_value += 1


def main():
    consts = Constants()
    texts = {p.name: p.read_text(encoding="utf-8", errors="replace") for p in PB.glob("*.pbi")}
    consts.scan(texts["constants.pbi"])
    for name, text in texts.items():          # e.g. #GEM_PRICE_FACTOR lives elsewhere
        if name != "constants.pbi":
            consts.scan(text)
    C = consts.values

    def prefixed(prefix):
        return {k[len(prefix):]: v for k, v in C.items() if k.startswith(prefix)}

    object_ids = prefixed("OBJECT_")
    itemtypes = {v: k for k, v in prefixed("ITEMTYPE_").items()}
    uses = {v: k for k, v in prefixed("USE_").items()}
    weapon_classes = {C[f"CLASS_{k}"]: k for k in
                      ["UNARMED", "LONGBLADE", "AXE", "POLEARM", "HAMMER", "SHORTBLADE", "EXOTIC", "DAGGER"]}
    qualities = {v: k for k, v in prefixed("QUALITY_").items()}

    # --- items -----------------------------------------------------------------
    items = {}
    current = None   # "ItemID = #OBJECT_X" followed by item(ItemID)\field = ...
    for line in texts["init_items.pbi"].splitlines():
        line = strip_comment(line)
        m = re.match(r"ItemID\s*=\s*#OBJECT_(\w+)$", line)
        if m:
            current = m.group(1)
            continue
        m = re.match(r"item\(#OBJECT_(\w+)\)\\(\w+)\s*=\s*(.+)$", line)
        if not m and current:
            m2 = re.match(r"item\(ItemID\)\\(\w+)\s*=\s*(.+)$", line)
            if m2:
                m = (current, *m2.groups())
        if not m:
            continue
        key, field, expr = m if isinstance(m, tuple) else m.groups()
        field = FIELDS.get(field.lower())
        if not field:
            continue
        item = items.setdefault(key, {"id": object_ids[key], "key": key})
        if expr.startswith('"'):
            item[field] = expr.strip('"')
            continue
        try:
            item[field] = consts.eval(expr)
        except (KeyError, ValueError) as e:
            print(f"warning: {key}.{field} = {expr}: {e}", file=sys.stderr)

    # potions and mushrooms are defined in loops (no name of their own: their effect is shuffled per game)
    def loop_items(first, count, itemtype, use, weight):
        for i in range(count):
            iid = C[first] + i
            key = next((k for k, v in object_ids.items() if v == iid), f"ITEM{iid}")
            items[key] = {"id": iid, "key": key, "hash": "", "type": itemtype, "use": use, "weight": weight,
                          "stackable": 1, "minlevel": 1}
    loop_items("OBJECT_TRANK1", 41, C["ITEMTYPE_POTION"], C["USE_DRINK"], 200)
    loop_items("OBJECT_PILZE_SCHWARZ", 10, C["ITEMTYPE_MUSHROOM"], C["USE_EAT"], 80)
    loop_items("OBJECT_BROWN_MUSHROOMS", 1, C["ITEMTYPE_MUSHROOM"], C["USE_EAT"], 80)
    loop_items("OBJECT_MUSHROOM_TEAL", 9, C["ITEMTYPE_MUSHROOM"], C["USE_EAT"], 80)

    for item in items.values():
        item["type"] = itemtypes.get(item.get("type", 0), "OTHER") if item.get("type") else "NONE"
        item["use"] = uses.get(item.get("use", 0), "NONE")
        if "class" in item:
            item["class"] = weapon_classes.get(item["class"])
        item["quality"] = qualities.get(item.get("quality", 0), "NONE")
        for f in ["magic", "unique", "stackable", "minlevel", "value", "weight", "durability",
                  "enchantments", "a1", "a2", "a3", "a4"]:
            item.setdefault(f, 0)
    items = sorted((i for i in items.values() if i.get("hash") or i["type"] in ("POTION", "MUSHROOM")), key=lambda i: i["id"])

    # --- spells (only names/levels: potions and mushrooms cast them) ------------
    spells = {}
    current = None
    for line in texts["init_spells.pbi"].splitlines():
        line = strip_comment(line)
        m = re.match(r"SpellID\s*=\s*#SPELL_(\w+)$", line)
        if m:
            current = m.group(1)
            spells[current] = {"id": C["SPELL_" + current]}
            continue
        m = re.match(r"spells\(SpellID\)\\(\w+)\s*=\s*(.+)$", line)
        if m and current:
            field, raw = SPELL_FIELDS.get(m.group(1).lower()), m.group(2).strip()
            if field is None:
                continue
            if field == "hash":
                spells[current][field] = raw.strip('"')
            elif field == "school":
                spells[current][field] = raw[len("#SCHOOL_"):] if raw.startswith("#SCHOOL_") else None
            elif field == "reagent":
                spells[current][field] = raw[len("#ITEMTYPE_"):] if raw.startswith("#ITEMTYPE_") else raw.lstrip("#")
            else:
                spells[current][field] = consts.eval(raw)

    # effect lists of InitializePotions / InitializeMushrooms, in source order
    def effect_list(proc, array):
        body = texts["init_items.pbi"]
        body = body[body.index(f"Procedure {proc}"):]
        body = body[:body.index("EndProcedure")]
        found = {}
        for idx, value in re.findall(rf"{array}\((\d+)\)\s*=\s*(#\w+|0)", body):
            found[int(idx)] = value[len("#SPELL_"):] if value.startswith("#") else None   # later lines win
        return [found[i] for i in sorted(found)]

    data = {
        "items": items,
        "spells": {k: v for k, v in spells.items() if "hash" in v},
        "potionEffects": effect_list("InitializePotions", "PotionTypes"),
        "mushroomEffects": effect_list("InitializeMushrooms", "MushroomTypes"),
        "backpack": C["BACKPACK_LIMIT"] - 10,
        "starving": [C[f"STARVING_{i}"] for i in range(1, 6)],
        "dehydration": [C[f"DEHYDRATION_{i}"] for i in range(1, 5)],
    }

    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
    client = {
        "items": {i["id"]: {k: i[k] for k in ["key", "hash", "type", "use", "class", "weight", "a1", "a2", "a3", "a4",
                                              "stackable", "quality", "durability"] if k in i}
                      | {k: i[k] for k in ["magic", "enchantments"] if i.get(k)} for i in items},
        "spells": data["spells"],
        "starving": data["starving"],
        "dehydration": data["dehydration"],
    }
    OUT_JS.write_text(
        "// GENERATED by tools/extract_items.py from constants.pbi, init_items.pbi, init_spells.pbi.\n"
        "// Do not edit by hand.\n\n"
        f"export const ITEMDATA = {json.dumps(client, separators=(',', ':'), ensure_ascii=False)};\n",
        encoding="utf-8",
    )
    print(f"wrote {OUT_JS} and {OUT_JSON}: {len(items)} items, {len(data['spells'])} spells, "
          f"{len(data['potionEffects'])} potion / {len(data['mushroomEffects'])} mushroom effects")


if __name__ == "__main__":
    main()
