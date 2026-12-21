#!/usr/bin/env bash
# screentime-trace.sh — run ON THE MAC. Read-only. Finds where macOS keeps a family
# member's Screen Time by listing files that change while you view it in System Settings.
set -u
marker=$(mktemp); sleep 1
sudo -v   # ask for the password now, not halfway through
echo
echo "Now, on this Mac:"
echo "  1. Open System Settings → Screen Time"
echo "  2. Choose Landon from the person menu at the top"
echo "  3. Open 'App & Website Activity' and switch between Day/Week and a few days"
echo "  4. Note whether his iPad usage actually appears"
read -r -p "Press Enter here when done... " _

echo; echo "== Files changed while viewing (excluding caches and logs)"
sudo find "$HOME/Library" /private/var/folders /private/var/db -newer "$marker" -type f 2>/dev/null \
  | grep -viE '/Caches/|/Logs/|\.log$|/tmp/|com\.apple\.metal|/Safari/|/Mail/|diagnostics|/Biome/.*/local/|powerlog|spotlight' \
  | while read -r f; do printf '%10s  %s\n' "$(sudo stat -f %z "$f" 2>/dev/null)" "$f"; done \
  | head -80

echo; echo "== Group containers that look Screen Time related"
ls -d "$HOME/Library/Group Containers/"* 2>/dev/null | grep -iE 'screen|usage|family|familycontrols|managedsettings|deviceactivity'

echo; echo "== Remote (other-device) Biome streams"
sudo find "$HOME/Library/Biome/streams/restricted" -maxdepth 3 -type d -name remote 2>/dev/null | head -20
rm -f "$marker"
