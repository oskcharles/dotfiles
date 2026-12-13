# dotfiles

Charles's machine setup: global Claude Code instructions and project sync.

- `projects.json` — where each project lives: its git repo, cloud drive (provider, account, folder) and/or local folder, each optional. Claude asks before working on any project not listed, then adds it.
- `claude/CLAUDE.md` — global rules for every Claude Code session.
- `bin/sync-projects.sh` / `.ps1` — pulls every git repo in `projects.json` that's clean; reports unpushed, uncommitted or diverged work. Never pushes, never discards.
- `setup.sh` — Mac, Raspberry Pi, Linux.
- `setup.ps1` — Windows (no admin needed).

## Install (once per machine)

Mac / Pi:

```
git clone https://github.com/oskcharles/dotfiles.git ~/dotfiles && bash ~/dotfiles/setup.sh
```

Windows (PowerShell):

```
git clone https://github.com/oskcharles/dotfiles.git $HOME\dotfiles; powershell -ExecutionPolicy Bypass -File $HOME\dotfiles\setup.ps1
```

Setup does three things, and is safe to re-run:

1. Writes `~/.claude/CLAUDE.md` as one `@import` line pointing at `claude/CLAUDE.md` here. Backs up any existing file; replaces an old symlink.
2. Adds a SessionStart hook to `~/.claude/settings.json` (backed up, other settings kept) so every Claude Code session starts with a sync.
3. Runs the same sync at login: LaunchAgent on Mac, crontab `@reboot` on Pi, Startup folder on Windows. Log: `~/.claude/sync-projects.log`.

The sync covers every project in `projects.json` that has a git repo, and looks for its folder in `~`, `~/Code`, `~/Documents/Code`, `~/Documents/@Web Sites`, `~/Documents` and `~/Projects` (edit `ROOTS` in the sync script to add more). Drive-only and local-only projects aren't touched: Drive for desktop syncs those folders itself.

## Add or change a project

Edit `projects.json` (or just tell Claude), commit, push.

## Manual sync

Mac / Pi: `~/dotfiles/bin/sync-projects.sh` · Windows: `powershell -File $HOME\dotfiles\bin\sync-projects.ps1` · Or tell Claude: "sync oskcharles projects".

## Update the rules

Edit `claude/CLAUDE.md`, commit, push. Every machine picks it up at its next login or Claude Code session.

## Check it works

Start `claude` in any folder. The first reply should mention sync status only if something needs attention. Run `/memory` to confirm the user CLAUDE.md is loaded, or `/hooks` to see the SessionStart hook.
