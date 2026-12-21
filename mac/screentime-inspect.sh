#!/usr/bin/env bash
# screentime-inspect.sh — run ON THE MAC. Read-only. Lists the Screen Time group
# containers and, for each database in them, its tables and row counts (from a copy).
set -u
for c in group.com.apple.ScreenTime group.com.apple.DeviceActivity group.com.apple.FamilyControls; do
  dir="$HOME/Library/Group Containers/$c"
  echo; echo "=================== $c"
  [ -d "$dir" ] || { echo "(missing)"; continue; }
  find "$dir" -type f 2>&1 | grep -vE '\.(png|heic|jpg)$' | head -40 | while read -r f; do
    printf '%10s  %s  %s\n' "$(stat -f %z "$f" 2>/dev/null)" "$(stat -f %Sm -t '%Y-%m-%d' "$f" 2>/dev/null)" "${f#$dir/}"
  done
  find "$dir" -type f \( -name '*.sqlite' -o -name '*.db' -o -name '*.sqlite3' \) 2>/dev/null | while read -r db; do
    echo; echo "-- tables in ${db#$dir/}"
    tmp=$(mktemp -d); cp "$db"* "$tmp"/ 2>/dev/null; copy="$tmp/$(basename "$db")"
    for t in $(sqlite3 "$copy" "SELECT name FROM sqlite_master WHERE type='table' ORDER BY 1;" 2>&1); do
      printf '   %-40s %s rows\n' "$t" "$(sqlite3 "$copy" "SELECT COUNT(*) FROM \"$t\";" 2>&1)"
    done | head -60
    rm -rf "$tmp"
  done
done
