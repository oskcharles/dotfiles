#!/usr/bin/env bash
# Sync the git repos listed in ~/dotfiles/projects.json on this machine (Mac / Pi / Linux).
# Safe by design: only fast-forward pulls a clean repo. Never pushes, never discards.
# Used by: Claude Code SessionStart hook, login job, and "sync oskcharles projects".

DOT="$HOME/dotfiles"
ROOTS=("$HOME" "$HOME/Code" "$HOME/Documents/Code" "$HOME/Documents/@Web Sites" "$HOME/Documents" "$HOME/Projects")
export GIT_TERMINAL_PROMPT=0   # never hang waiting for a password

host=$(hostname -s 2>/dev/null || hostname)
echo "Project sync on $host ($(date '+%Y-%m-%d %H:%M'))"

# Update dotfiles first so the project list itself is current.
if [ -d "$DOT/.git" ] && [ -z "$(git -C "$DOT" status --porcelain)" ]; then
  git -C "$DOT" pull --ff-only --quiet 2>/dev/null || true
fi

# "<project>\t<repo name>" for every project with a git repo.
LIST=$(python3 - "$DOT/projects.json" <<'EOF'
import json, sys
try:
    projects = json.load(open(sys.argv[1]))["projects"]
except Exception as e:
    print(f"ERROR\t{e}"); sys.exit()
for key, p in projects.items():
    g = p.get("git") or {}
    if g.get("repo"):
        print(f"{key}\t{g['repo'].split('/')[-1]}")
EOF
)

if [ -z "$LIST" ] || [[ "$LIST" == ERROR* ]]; then
  echo "- could not read $DOT/projects.json ${LIST#ERROR}"
  exit 0
fi

find_repo() {
  for root in "${ROOTS[@]}"; do
    [ -d "$root/$1/.git" ] && { echo "$root/$1"; return; }
  done
}

while IFS=$'\t' read -r key r; do
  dir=$(find_repo "$r")
  if [ -z "$dir" ]; then
    echo "- $key ($r): not cloned on this machine"
    continue
  fi
  cd "$dir" || continue
  if ! git fetch --quiet origin 2>/dev/null; then
    echo "- $key: could not reach GitHub (offline or not signed in)"
    continue
  fi
  branch=$(git rev-parse --abbrev-ref HEAD)
  if ! git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
    echo "- $key ($branch): no upstream branch, skipped"
    continue
  fi
  dirty=$(git status --porcelain | head -1)
  read -r ahead behind < <(git rev-list --left-right --count HEAD...@{u})

  if [ "$behind" -gt 0 ] && [ -z "$dirty" ] && [ "$ahead" -eq 0 ]; then
    if git pull --ff-only --quiet; then
      echo "- $key ($branch): PULLED $behind new commit(s) pushed from another machine"
    else
      echo "- $key ($branch): pull failed, check manually"
    fi
  elif [ "$behind" -gt 0 ] && [ "$ahead" -gt 0 ]; then
    echo "- $key ($branch): DIVERGED ($ahead local, $behind on GitHub), not pulled"
  elif [ "$behind" -gt 0 ]; then
    echo "- $key ($branch): $behind new commit(s) on GitHub but uncommitted changes here, not pulled"
  else
    msg="up to date"
    [ "$ahead" -gt 0 ] && msg="$ahead UNPUSHED commit(s), push before switching machines"
    [ -n "$dirty" ] && msg="$msg; UNCOMMITTED changes"
    echo "- $key ($branch): $msg"
  fi
done <<< "$LIST"
