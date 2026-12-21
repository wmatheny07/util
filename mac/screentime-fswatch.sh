#!/usr/bin/env bash
# screentime-fswatch.sh — run ON THE MAC. Read-only. Records which files the Screen Time
# processes open while you view a family member's Screen Time, for 45 seconds.
set -u
out=$(mktemp)
sudo -v
echo
echo "Recording for 45 seconds. Right now, open System Settings → Screen Time,"
echo "pick Landon, open App & Website Activity and click through a few days."
sudo fs_usage -w -f filesys 2>/dev/null > "$out" &
pid=$!
sleep 45
sudo kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null
echo; echo "== Files opened by Screen Time / usage / family processes"
grep -iE 'ScreenTime|UsageTracking|DeviceActivity|FamilyControls|familycircle|ManagedSettings|cloudd|Settings' "$out" \
  | grep -E '/' | grep -oE '(/(Users|private|Library|System|var)[^ ]+)' \
  | grep -viE '\.(dylib|png|car|nib|strings|loctable|plist\.lock)$|/System/Library/|/Frameworks/|/Caches/com\.apple\.iconservices|/Resources/' \
  | sort | uniq -c | sort -rn | head -60
echo; echo "== Processes seen"
grep -iE 'ScreenTime|UsageTracking|DeviceActivity|FamilyControls|familycircle' "$out" | awk '{print $NF}' | sort | uniq -c | sort -rn | head -15
rm -f "$out"
