#!/usr/bin/env bash
# Mac / Raspberry Pi / Linux setup for oskcharles/dotfiles. Safe to re-run.
#  1. ~/.claude/CLAUDE.md imports claude/CLAUDE.md from this repo.
#  2. Claude Code runs bin/sync-projects.sh at the start of every session (SessionStart hook).
#  3. The same sync runs at login (macOS LaunchAgent / Linux crontab @reboot).
set -euo pipefail

DOT="$HOME/dotfiles"
TARGET="$HOME/.claude/CLAUDE.md"
LINE="@~/dotfiles/claude/CLAUDE.md"
SYNC="$DOT/bin/sync-projects.sh"
LOG="$HOME/.claude/sync-projects.log"

if [ ! -d "$DOT/.git" ]; then
  git clone https://github.com/oskcharles/dotfiles.git "$DOT"
else
  git -C "$DOT" pull --ff-only
fi
chmod +x "$SYNC"
mkdir -p "$HOME/.claude"

# 1. Global CLAUDE.md
if [ -L "$TARGET" ]; then
  rm "$TARGET"   # old symlink (e.g. to Google Drive)
elif [ -f "$TARGET" ] && ! grep -qxF "$LINE" "$TARGET"; then
  cp "$TARGET" "$TARGET.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backed up existing CLAUDE.md"
fi
if [ ! -f "$TARGET" ] || ! grep -qxF "$LINE" "$TARGET"; then
  printf '%s\n' "$LINE" > "$TARGET"
fi
echo "OK  CLAUDE.md -> $DOT/claude/CLAUDE.md"

# 2. SessionStart hook in ~/.claude/settings.json (merged, existing settings kept)
python3 - "$HOME/.claude/settings.json" "bash ~/dotfiles/bin/sync-projects.sh" <<'EOF'
import json, os, sys, shutil, time
path, cmd = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    shutil.copy(path, f"{path}.bak.{time.strftime('%Y%m%d%H%M%S')}")
    with open(path) as f:
        data = json.load(f)
groups = data.setdefault("hooks", {}).setdefault("SessionStart", [])
if not any(h.get("command") == cmd for g in groups for h in g.get("hooks", [])):
    groups.append({"matcher": "startup", "hooks": [{"type": "command", "command": cmd}]})
with open(path, "w") as f:
    json.dump(data, f, indent=2)
EOF
echo "OK  Claude Code syncs at session start"

# 3. Sync at login
if [ "$(uname)" = "Darwin" ]; then
  PLIST="$HOME/Library/LaunchAgents/com.oskcharles.sync-projects.plist"
  mkdir -p "$HOME/Library/LaunchAgents"
  cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.oskcharles.sync-projects</string>
  <key>ProgramArguments</key><array><string>/bin/bash</string><string>-lc</string><string>sleep 30; $SYNC</string></array>
  <key>RunAtLoad</key><true/>
  <key>StandardOutPath</key><string>$LOG</string>
  <key>StandardErrorPath</key><string>$LOG</string>
</dict></plist>
EOF
  launchctl unload "$PLIST" 2>/dev/null || true
  launchctl load "$PLIST"
  echo "OK  Syncs at login (LaunchAgent). Log: $LOG"
else
  JOB="@reboot sleep 60; $SYNC >> $LOG 2>&1"
  ( crontab -l 2>/dev/null | grep -vF "bin/sync-projects.sh" || true; echo "$JOB" ) | crontab -
  echo "OK  Syncs at boot (crontab). Log: $LOG"
fi

echo
"$SYNC"
