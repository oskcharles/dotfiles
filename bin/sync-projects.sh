#!/usr/bin/env bash
# Sync Charles's oskcharles repos on this machine (Mac / Pi / Linux).
# Safe by design: only fast-forward pulls a clean repo. Never pushes, never discards.
# Used by: Claude Code SessionStart hook, login job, and "sync oskcharles projects".

REPOS=(dotfiles estateone-command-centre mindywongsg)
ROOTS=("$HOME" "$HOME/Code" "$HOME/Documents/Code" "$HOME/Documents/@Web Sites" "$HOME/Documents" "$HOME/Projects")
export GIT_TERMINAL_PROMPT=0   # never hang waiting for a password

host=$(hostname -s 2>/dev/null || hostname)
echo "oskcharles sync on $host ($(date '+%Y-%m-%d %H:%M'))"

find_repo() {
  for root in "${ROOTS[@]}"; do
    [ -d "$root/$1/.git" ] && { echo "$root/$1"; return; }
  done
}

for r in "${REPOS[@]}"; do
  dir=$(find_repo "$r")
  if [ -z "$dir" ]; then
    echo "- $r: not cloned on this machine"
    continue
  fi
  cd "$dir" || continue
  if ! git fetch --quiet origin 2>/dev/null; then
    echo "- $r: could not reach GitHub (offline or not signed in)"
    continue
  fi
  branch=$(git rev-parse --abbrev-ref HEAD)
  if ! git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    echo "- $r ($branch): no upstream branch, skipped"
    continue
  fi
  dirty=$(git status --porcelain | head -1)
  read -r ahead behind < <(git rev-list --left-right --count HEAD...@{u})

  if [ "$behind" -gt 0 ] && [ -z "$dirty" ] && [ "$ahead" -eq 0 ]; then
    if git pull --ff-only --quiet; then
      echo "- $r ($branch): PULLED $behind new commit(s) pushed from another machine"
    else
      echo "- $r ($branch): pull failed, check manually"
    fi
  elif [ "$behind" -gt 0 ] && [ "$ahead" -gt 0 ]; then
    echo "- $r ($branch): DIVERGED ($ahead local, $behind on GitHub), not pulled"
  elif [ "$behind" -gt 0 ]; then
    echo "- $r ($branch): $behind new commit(s) on GitHub but uncommitted changes here, not pulled"
  else
    msg="up to date"
    [ "$ahead" -gt 0 ] && msg="$ahead UNPUSHED commit(s), push before switching machines"
    [ -n "$dirty" ] && msg="$msg; UNCOMMITTED changes"
    echo "- $r ($branch): $msg"
  fi
done
