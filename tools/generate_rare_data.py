#!/usr/bin/env python3
"""Regenerate Rares/Data/Rares.lua (rare monsters and their spawn spots for WoW Forever).

Rares and their spawn spots come from QuestieDB's Forever NPC data. Zones are turned into the
game's map IDs with QuestieDB's Forever zone table.

Usage:
    python3 tools/generate_rare_data.py
"""

import re
import urllib.request
from collections import defaultdict
from pathlib import Path

QUESTIEDB = "https://raw.githubusercontent.com/Questie/QuestieDB/master/"
NPCS = QUESTIEDB + "data/Forever/foreverNpcDB.lua"
ZONES = QUESTIEDB + "support/Forever/Zones/areaIdToUiMapId.lua"

OUT = Path(__file__).resolve().parent.parent / "Rares" / "Data" / "Rares.lua"

# QuestieDB.npcKeys (1-based in Lua, 0-based here)
NAME, MIN_LEVEL, MAX_LEVEL, RANK, SPAWNS, FRIENDLY_TO = 0, 3, 4, 5, 6, 12
RARE_ELITE, RARE = 2, 4


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "wow-forever-plugins data generator"})
    with urllib.request.urlopen(req, timeout=180) as resp:
        return resp.read().decode("utf-8")


class LuaReader:
    """Reads the Lua literals QuestieDB uses: tables, strings, numbers, nil, true, false."""

    TOKEN = re.compile(r"\s*(?:(-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)|('(?:[^'\\]|\\.)*'|\"(?:[^\"\\]|\\.)*\")"
                       r"|(nil|true|false)|([{}\[\]=,]))")

    def __init__(self, text):
        self.text, self.pos = text, 0

    def token(self):
        match = self.TOKEN.match(self.text, self.pos)
        if not match:
            raise ValueError("Can't read Lua at: " + self.text[self.pos:self.pos + 40])
        self.pos = match.end()
        number, string, word, symbol = match.groups()
        if number is not None:
            return ("value", float(number) if "." in number or "e" in number.lower() else int(number))
        if string is not None:
            return ("value", re.sub(r"\\(.)", r"\1", string[1:-1]))
        if word is not None:
            return ("value", {"nil": None, "true": True, "false": False}[word])
        return ("symbol", symbol)

    def value(self, first=None):
        kind, val = first or self.token()
        if kind == "value":
            return val
        if val != "{":
            raise ValueError("Expected a value, got " + val)
        return self.table()

    def table(self):
        result, index = {}, 1
        while True:
            kind, val = self.token()
            if (kind, val) == ("symbol", "}"):
                return result
            if (kind, val) == ("symbol", ","):
                continue
            if (kind, val) == ("symbol", "["):
                key = self.value()
                self.expect("]")
                self.expect("=")
                result[key] = self.value()
            else:
                result[index] = self.value((kind, val))
                index += 1

    def expect(self, symbol):
        if self.token() != ("symbol", symbol):
            raise ValueError("Expected " + symbol)


def as_list(table):
    """A Lua array (dict with keys 1..n, holes for nil) as a Python list."""
    if not isinstance(table, dict):
        return []
    return [table.get(i) for i in range(1, max((k for k in table if isinstance(k, int)), default=0) + 1)]


def zone_maps():
    text = fetch(ZONES)
    main = text.split("ZoneDB.private.areaIdToUiMapId = [[", 1)[1].split("]]", 1)[0]
    maps = {int(area): int(ui_map) for area, ui_map in re.findall(r"\[(\d+)\]\s*=\s*(\d+)", main)}
    if len(maps) < 500:
        raise SystemExit(f"Only {len(maps)} zones found; the zone table looks wrong.")
    return maps


def npcs():
    text = fetch(NPCS)
    body = text.split("QuestieDB.npcData = [[", 1)[1].split("]]", 1)[0]
    body = body.strip()
    if not body.startswith("return"):
        raise SystemExit("The NPC data doesn't look as expected.")
    data = LuaReader(body[len("return"):]).value()
    if len(data) < 5000:
        raise SystemExit(f"Only {len(data)} NPCs found; the export looks wrong.")
    return data


def pack(points):
    packed = set()
    for x, y in points:
        if 0 <= x <= 100 and 0 <= y <= 100:
            packed.add("%04d%04d" % (min(9999, round(x * 100)), min(9999, round(y * 100))))
    return "".join(sorted(packed))


def lua_string(text):
    return '"' + text.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    maps = zone_maps()
    rares, spots = {}, defaultdict(dict)
    for npc_id, row in npcs().items():
        fields = as_list(row)
        fields += [None] * (16 - len(fields))
        if fields[RANK] not in (RARE, RARE_ELITE):
            continue
        if fields[FRIENDLY_TO] and "A" in fields[FRIENDLY_TO] and "H" in fields[FRIENDLY_TO]:
            continue  # friendly to everyone: not something to hunt
        by_map = defaultdict(list)
        for area, points in (fields[SPAWNS] or {}).items():
            if area in maps:
                by_map[maps[area]] += [(p[1], p[2]) for p in as_list(points) if isinstance(p, dict)]
        placed = False
        for ui_map, points in by_map.items():
            packed = pack(points)
            if packed:
                spots[ui_map][npc_id] = packed
                placed = True
        if placed:
            rares[npc_id] = (fields[NAME], fields[MIN_LEVEL] or 0, fields[MAX_LEVEL] or 0,
                             fields[RANK] == RARE_ELITE)

    lines = [
        "-- AUTO GENERATED by tools/generate_rare_data.py from QuestieDB's Forever data. Do not edit.",
        "-- rares: NPC ID = { name, min level, max level, elite }",
        "-- spots: map ID = { NPC ID = 8 digits per spot: x then y, in hundredths of a percent }",
        "",
        "local _, ns = ...",
        "",
        "ns.rares = {",
    ]
    for npc_id in sorted(rares):
        name, low, high, elite = rares[npc_id]
        lines.append(f"   [{npc_id}] = {{ {lua_string(name)}, {low}, {high}, {'true' if elite else 'false'} }},")
    lines += ["}", "", "ns.spots = {"]
    for ui_map in sorted(spots):
        lines.append(f"   [{ui_map}] = {{")
        for npc_id in sorted(spots[ui_map]):
            lines.append(f"      [{npc_id}] = {lua_string(spots[ui_map][npc_id])},")
        lines.append("   },")
    lines.append("}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"{len(rares)} rares on {len(spots)} maps. Wrote {OUT}")


if __name__ == "__main__":
    main()
