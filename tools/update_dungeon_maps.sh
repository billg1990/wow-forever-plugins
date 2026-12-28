#!/bin/sh
# Replace DungeonMaps/ with an unmodified copy of a released version of KullThran's Dungeon Maps
# (https://github.com/KullThran/DungeonMaps). Its license allows unmodified copies to be
# redistributed with its LICENSE and folder structure kept, so nothing in the folder is edited.
#
# Usage: tools/update_dungeon_maps.sh v1.8.2
set -eu
tag="${1:?Usage: tools/update_dungeon_maps.sh <version tag, e.g. v1.8.2>}"
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
git clone -q --depth 1 --branch "$tag" https://github.com/KullThran/DungeonMaps "$work/src"
[ -f "$work/src/DungeonMaps/LICENSE" ] || { echo "No DungeonMaps/LICENSE in $tag; not copying." >&2; exit 1; }
rm -rf "$root/DungeonMaps"
cp -r "$work/src/DungeonMaps" "$root/DungeonMaps"
echo "DungeonMaps is now $tag: $(grep -m1 '^## Version:' "$root/DungeonMaps/DungeonMaps_Forever.toc")"
