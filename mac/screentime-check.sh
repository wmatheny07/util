#!/usr/bin/env bash
# screentime-check.sh — run ON THE MAC. Read-only: finds the Screen Time databases
# and reports which people, devices and dates they cover. Changes nothing.
#
# Terminal (or iTerm) needs Full Disk Access first:
#   System Settings → Privacy & Security → Full Disk Access → enable Terminal, then reopen it.
#
# Usage:  bash screentime-check.sh
set -uo pipefail
echo "macOS $(sw_vers -productVersion)"

DBS=$(sudo find /private/var/folders -path '*com.apple.ScreenTimeAgent*' -name 'RMAdminStore*.sqlite' 2>/dev/null)
[ -z "$DBS" ] && { echo "No RMAdminStore databases found (check Full Disk Access)."; exit 1; }

for db in $DBS; do
  echo; echo "== $db"
  tmp=$(mktemp -d); sudo cp "$db"* "$tmp"/ 2>/dev/null; sudo chown -R "$USER" "$tmp"
  copy="$tmp/$(basename "$db")"   # query a copy so the live database is never locked
  sqlite3 "$copy" "SELECT name FROM sqlite_master WHERE type='table' AND name LIKE 'Z%' ORDER BY 1;" | tr '\n' ' '; echo
  echo "-- people:";  sqlite3 -header "$copy" "SELECT Z_PK, ZGIVENNAME, ZFAMILYNAME, ZFAMILYMEMBERTYPE FROM ZCOREUSER;" 2>&1
  echo "-- devices:"; sqlite3 -header "$copy" "SELECT Z_PK, ZNAME, ZPLATFORM FROM ZCOREDEVICE;" 2>&1
  echo "-- usage rows by person/device and date range:"
  sqlite3 -header "$copy" "
    SELECT u.ZGIVENNAME AS person, d.ZNAME AS device, COUNT(*) AS app_hours,
           date(MIN(b.ZSTARTDATE) + 978307200, 'unixepoch') AS first_day,
           date(MAX(b.ZSTARTDATE) + 978307200, 'unixepoch') AS last_day
    FROM ZUSAGETIMEDITEM t
    JOIN ZUSAGECATEGORY c ON c.Z_PK = t.ZCATEGORY
    JOIN ZUSAGEBLOCK b    ON b.Z_PK = c.ZBLOCK
    JOIN ZUSAGE g         ON g.Z_PK = b.ZUSAGE
    LEFT JOIN ZCOREUSER u   ON u.Z_PK = g.ZUSER
    LEFT JOIN ZCOREDEVICE d ON d.Z_PK = g.ZDEVICE
    GROUP BY 1, 2;" 2>&1
  rm -rf "$tmp"
done
