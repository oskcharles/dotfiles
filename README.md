# dotfiles

Charles's machine setup. Right now: the global Claude Code instructions.

- `claude/CLAUDE.md` — global rules for every Claude Code session.
- `setup.sh` — Mac, Raspberry Pi, Linux.
- `setup.ps1` — Windows.

## Install

Mac / Pi:

```
git clone https://github.com/oskcharles/dotfiles.git ~/dotfiles && bash ~/dotfiles/setup.sh
```

Windows (PowerShell, no admin needed):

```
git clone https://github.com/oskcharles/dotfiles.git $HOME\dotfiles; powershell -ExecutionPolicy Bypass -File $HOME\dotfiles\setup.ps1
```

Setup writes one line into `~/.claude/CLAUDE.md`: an `@import` of `claude/CLAUDE.md` in this repo. Any existing file is backed up first, and an old symlink (e.g. to Google Drive) is replaced.

## Update

Edit `claude/CLAUDE.md`, commit, push. On each machine: `git -C ~/dotfiles pull`.

## Check it works

Start `claude` in any folder, run `/memory`, and confirm the user memory file is listed. Or ask "What machines do I use?"
