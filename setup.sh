#!/usr/bin/env bash
# Mac / Raspberry Pi / Linux setup for oskcharles/dotfiles.
# Points ~/.claude/CLAUDE.md at the copy in this repo (via a Claude Code @import),
# so `git pull` in ~/dotfiles is all it takes to update.
set -euo pipefail

DOT="$HOME/dotfiles"
TARGET="$HOME/.claude/CLAUDE.md"
LINE="@~/dotfiles/claude/CLAUDE.md"

if [ ! -d "$DOT/.git" ]; then
  git clone https://github.com/oskcharles/dotfiles.git "$DOT"
else
  git -C "$DOT" pull --ff-only
fi

mkdir -p "$HOME/.claude"

if [ -L "$TARGET" ]; then
  rm "$TARGET"   # old symlink (e.g. to Google Drive)
elif [ -f "$TARGET" ] && ! grep -qxF "$LINE" "$TARGET"; then
  cp "$TARGET" "$TARGET.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backed up existing CLAUDE.md"
fi

if [ ! -f "$TARGET" ] || ! grep -qxF "$LINE" "$TARGET"; then
  printf '%s\n' "$LINE" > "$TARGET"
fi

echo "Done. ~/.claude/CLAUDE.md now imports $DOT/claude/CLAUDE.md"
