#!/usr/bin/env python3
"""Generate server/data/rooms.json from pb/maps/rooms/*/map.txt + map.dat (LoadOneMap in roomeditor.pbi).

map.dat (file_version 5), little endian, tiles x = 0..size, y = 0..size (x outer loop):
  bg.w fg.w stat1.w stat2.w
  item flag.b  [item_type: ItemID.w Status.w Amount.w Equipped.b Durability.w PowerLevel.w Duration.w Enchantments.q Identified.b]
  monster flag.b [monster hash, string terminated by a newline]
then two lists, each a count.w followed by the elements:
  triggers  x.w y.w target_x.w target_y.w signal.w action.w one_time.b
  specials  x.w y.w field.w

Usage: python3 tools/extract_rooms.py [path/to/pb]
"""
import json
import struct
import sys
from pathlib import Path

WEB = Path(__file__).resolve().parent.parent
PB = Path(sys.argv[1]) if len(sys.argv) > 1 else WEB.parent / "pb"
OUT = WEB / "server" / "data" / "rooms.json"


def read_txt(path):
    props = {}
    for line in path.read_text(encoding="utf-8-sig", errors="replace").splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            props[k.strip()] = v.strip()
    return props


def read_dat(path, size):
    data = path.read_bytes()
    pos = 0

    def take(fmt):
        nonlocal pos
        vals = struct.unpack_from("<" + fmt, data, pos)
        pos += struct.calcsize("<" + fmt)
        return vals

    tiles = []
    for x in range(size + 1):
        for y in range(size + 1):
            bg, fg, s1, s2 = take("hhhh")
            tile = {"x": x, "y": y, "bg": bg, "fg": fg, "s1": s1, "s2": s2}
            if take("b")[0]:
                item_id, status, amount, _eq, dur, power, _duration, ench, _ident = take("hhhbhhhqb")
                tile["item"] = {"id": item_id, "amount": amount, "status": status, "power": power,
                                "durability": dur, "enchantments": ench}
            if take("b")[0]:
                end = data.index(b"\n", pos)
                tile["monster"] = data[pos:end].decode("utf-8").strip("\r\x00")
                pos = end + 1
            if bg or fg or s1 or s2 or "item" in tile or "monster" in tile:
                tiles.append(tile)
    triggers = []
    for _ in range(take("h")[0]):
        x, y, tx, ty, signal, action, one_time = take("hhhhhhb")
        triggers.append({"x": x, "y": y, "tx": tx, "ty": ty, "signal": signal, "action": action, "once": one_time})
    specials = []
    for _ in range(take("h")[0]):
        x, y, field = take("hhh")
        specials.append({"x": x, "y": y, "field": field})
    if pos != len(data):
        raise ValueError(f"{path}: {len(data) - pos} bytes left over")
    return tiles, triggers, specials


def picture(d, p):
    """The room's picture; the forge and the lake have one in their folder that map.txt does not name
    (the original never shows it): then the only picture of the folder"""
    name = p.get("picture", "")
    if name:
        return name
    found = sorted(f.name for f in d.iterdir() if f.suffix.lower() in (".jpg", ".png"))
    return found[0] if len(found) == 1 else ""


def main():
    rooms = {}
    for d in sorted((PB / "maps" / "rooms").iterdir()):
        if not (d / "map.txt").exists():
            continue
        p = read_txt(d / "map.txt")
        if int(p.get("file_version", 0)) != 5:
            raise ValueError(f"{d}: unsupported file_version {p.get('file_version')}")
        size = int(p.get("size", 8))
        tiles, triggers, specials = read_dat(d / "map.dat", size)
        name = p.get("name", "Unnamed")
        rooms[name] = {
            "name": name,
            "path": f"maps/rooms/{d.name}",
            "size": size,
            "multiplier": int(p.get("chance_multiplier", 1)),
            "minlevel": int(p.get("minlevel", 1)),
            "standardTile": int(p.get("standard_tile", 0)),
            "staffPiece": int(p.get("staff_piece", 0)),
            "picture": picture(d, p),
            "sound": p.get("sound", ""),
            "color": int(p.get("message_color", 1)),
            "tiles": tiles,
            "triggers": triggers,
            "specials": specials,
        }
    OUT.write_text(json.dumps(rooms, separators=(",", ":")) + "\n")
    print(f"{len(rooms)} rooms -> {OUT}")


main()
