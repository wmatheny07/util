#!/usr/bin/env bash
# screentime-store.sh — run ON THE MAC. Read-only. Tests whether the per-user Screen Time
# store is readable and, if so, summarizes each person/device and decodes the newest hour.
set -u
to_date() { date -r "$(( ${1%.*} + 978307200 ))" '+%Y-%m-%d %H:%M'; }   # Apple epoch → local time
sudo -v
# Per-user Screen Time store: <DARWIN_USER_DIR>/com.apple.ScreenTimeAgent/Store
store="$(getconf DARWIN_USER_DIR)com.apple.ScreenTimeAgent/Store"
store="/private${store#/private}"
echo "Store: ${store:-not found}"

echo; echo "== Readable?"
echo "-- as you:";  ls "$store" 2>&1 | head -3
echo "-- as root:"; sudo ls "$store" 2>&1 | head -3
if sudo ls "$store" >/dev/null 2>&1; then echo "READABLE: YES"; sudo ls -la "$store"; else
  echo "READABLE: NO — protected by macOS (data vault)."; exit 0; fi

cloud="$store/Library/com.apple.DeviceActivity/Cloud"
echo; echo "== Person / device / granularity: files, first → last"
for dir in $(sudo find "$cloud" -type d -name ActivitySegments 2>/dev/null); do
  files=$(sudo ls "$dir" | sed 's/\.plist$//' | sort -n)
  n=$(echo "$files" | grep -c .)
  printf '%6s  %s → %s  %s\n' "$n" "$(to_date "$(echo "$files" | head -1)")" "$(to_date "$(echo "$files" | tail -1)")" "${dir#$cloud/}"
done

for person in $(sudo ls "$cloud" | grep -E '^[0-9]{6}-'); do
  for dev in $(sudo ls "$cloud/$person"); do
    hourly="$cloud/$person/$dev/Hourly/ActivitySegments"
    sudo test -d "$hourly" || continue
    newest=$(sudo ls "$hourly" | sort -n | tail -1)
    echo; echo "== Newest hour for $person / $dev  ($(to_date "${newest%.plist}"))"
    sudo plutil -p "$hourly/$newest" 2>&1 | grep -E 'bundleIdentifier|domain|totalActivityDuration|numberOfPickups|start|recordZoneName' | head -25
    echo "-- device metadata:"; sudo plutil -p "$cloud/$person/$dev/Hourly/Metadata.plist" 2>&1 | head -15
  done
done
