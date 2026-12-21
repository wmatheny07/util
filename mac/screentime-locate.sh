#!/usr/bin/env bash
# screentime-locate.sh — run ON THE MAC. Read-only. Works out (1) whether this terminal
# really has Full Disk Access and (2) where this macOS version keeps Screen Time data.
echo "macOS $(sw_vers -productVersion) | terminal: ${TERM_PROGRAM:-unknown}"

echo; echo "== 1. Full Disk Access test (TCC database is only readable with FDA)"
if ls "/Library/Application Support/com.apple.TCC/TCC.db" >/dev/null 2>&1 \
   && sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" "select 1" >/dev/null 2>&1; then
  echo "FDA: YES"
else
  echo "FDA: NO — enable Full Disk Access for '${TERM_PROGRAM:-this terminal}', then quit it fully (Cmd-Q) and reopen"
fi

echo; echo "== 2. Screen Time agent stores"
sudo find /private/var/folders /private/var/db "$HOME/Library" -maxdepth 7 \
  \( -iname '*RMAdminStore*' -o -ipath '*ScreenTimeAgent*' -o -iname 'knowledgeC.db' \) \
  -print 2>&1 | grep -v 'Operation not permitted' | head -30

echo; echo "== 3. Biome usage streams (newer macOS)"
for d in "$HOME/Library/Biome/streams/restricted" "/private/var/db/biome/streams/restricted"; do
  if sudo test -d "$d"; then
    echo "-- $d"
    sudo ls "$d" 2>&1 | grep -iE 'app|screen|usage|device|family|web' | head -20
  fi
done

echo; echo "== 4. Screen Time sync settings"
defaults read com.apple.ScreenTimeAgent 2>/dev/null | head -20
sudo find /private/var/folders -maxdepth 4 -name 'com.apple.ScreenTimeAgent' -type d 2>/dev/null | while read -r d; do
  echo "-- $d"; sudo ls -la "$d" "$d/Store" 2>&1 | head -20
done
