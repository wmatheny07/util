#!/usr/bin/env bash
# screentime-segments.sh — run ON THE MAC. Read-only. Summarizes the Screen Time
# activity files synced from iCloud and decodes the newest one.
set -u
root="$HOME/Library/Group Containers/group.com.apple.DeviceActivity/Library/com.apple.DeviceActivity"
to_date() { date -r "$(( ${1%.*} + 978307200 ))" '+%Y-%m-%d %H:%M'; }   # Apple epoch → local time

echo "== Folders (person / device / granularity / kind): files, first → last hour"
find "$root" -type f -name '*.plist' -path '*/Cloud/*' 2>/dev/null \
  | sed -E "s#^$root/Cloud/##; s#/[^/]+\.plist\$##" | sort | uniq -c | while read -r n path; do
    first=$(ls "$root/Cloud/$path" | sed 's/\.plist$//' | sort -n | head -1)
    last=$(ls "$root/Cloud/$path" | sed 's/\.plist$//' | sort -n | tail -1)
    printf '%6s files  %s → %s  %s\n' "$n" "$(to_date "$first")" "$(to_date "$last")" "$path"
done

echo; echo "== Other files outside Cloud/"
find "$root" -type f ! -path '*/Cloud/*' 2>/dev/null | sed "s#^$root/##"

newest=$(find "$root/Cloud" -type f -name '*.plist' -path '*ActivitySegments*' 2>/dev/null \
  | awk -F/ '{print $NF"\t"$0}' | sort -n | tail -1 | cut -f2)
echo; echo "== Newest segment: ${newest#$root/}  ($(to_date "$(basename "$newest" .plist)"))"
plutil -p "$newest" 2>&1 | head -120
