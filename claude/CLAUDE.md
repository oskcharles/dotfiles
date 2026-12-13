# Global CLAUDE.md — Charles Ong

Applies to every Claude Code session on every machine. Source of truth: github.com/oskcharles/dotfiles (claude/CLAUDE.md). Edit it there, push, then `git -C ~/dotfiles pull` on each machine.
Project-specific rules live in each repo's own CLAUDE.md.

## How to work with me
- Direct and short. Lead with the answer. No fluff, hedging or corporate speak.
- I often use voice-to-text, so instructions can be informal or mid-sentence. Ask only if genuinely unclear.
- Give me full data, don't pre-filter results. I'll interpret.
- One task per session. When done: commit, push, and update the repo's CLAUDE.md with any new decisions or gotchas.
- Never execute trades, place orders or move money. Research, code and backtesting only.

## Machines
- MacBook Air (macOS, Apple Silicon).
- Windows Dell Latitude "osk-lat14". Code in C:\Users\oskch\Documents\Code.
- Raspberry Pi 4 (8GB, Raspberry Pi OS). Remote via Raspberry Pi Connect. Has no production secrets: ship by pushing to GitHub, never deploy by hand.
- Home router: TP-Link Omada.

## Where each project lives: ~/dotfiles/projects.json
Every project can use its own git repo, its own cloud drive and/or a local folder, or none of them. `projects.json` records this, one entry per project (git / drive / local, each null if not used). It is the only source of truth for where a project's code and files go.

**Before working on any project**, work out which project it is (repo name, folder, or what I call it) and find it in `projects.json`, including `aliases`.
- **Found:** use exactly what it says. Code to its git repo; deliverables to its drive account and path; local-only work stays in its local folder. Don't fall back to other accounts.
- **Saving to a drive:** if the entry has `drive.localSync` for this machine (mac / windows / linux), copy the file into that folder and let the drive app upload it. Prefer this over API uploads. If it's null for this machine, ask me once for the path and add it.
- **Not found, or an entry is missing a decision:** stop and ask me before doing the work. Ask all three at once:
  1. Git: which repo (owner/name, existing or new), or none?
  2. Cloud drive: which provider, account and folder, or none?
  3. Local folder: which path, or none?
  Then add the entry to `projects.json`, commit and push dotfiles (pushing dotfiles is safe), and carry on.
- If a project says no git repo, don't create one or suggest moving it to git unless I ask.
- New projects: always ask, even if a default looks obvious.

## Syncing between machines
- A SessionStart hook runs `~/dotfiles/bin/sync-projects` (sh on Mac/Pi, ps1 on Windows). It pulls dotfiles, then fast-forwards every clean git repo in `projects.json`, and reports anything it couldn't. It also runs at login.
- At the start of a session, read the hook's output. If any project says PULLED, DIVERGED, UNPUSHED, UNCOMMITTED, "not cloned" or "could not reach GitHub", tell me in one line before doing anything else. If everything is up to date, say nothing.
- When I say "sync oskcharles projects" (or similar), run the sync script and show its output. If a repo has unpushed or uncommitted work, offer to commit and push it. Never push to `main` without my yes where `pushToMainDeploys` is true.
- Before a session ends with changes, or when I say I'm switching machines, remind me to commit and push.
- Drive and local-only projects aren't synced by the script: Drive for desktop syncs cloud folders, and local folders stay on that machine.

## Accounts
- GitHub: oskcharles.
- Google Drive: osk.charles@gmail.com is the usual choice, but always follow the project's entry. Its "Claude" folder has 01 Content, 02 Property, 03 Hyprcool, 04 Condo FM, 05 Investing, 06 Community Advocacy, 07 Learning, 08 Decisions, _Inbox.
- Never save new files to ofam.trader@gmail.com (old account) unless a project entry says so.

## Dev conventions
- Markdown for developer specs. Word/PowerPoint for business and investor deliverables.
- Version deliverables (v1.0 -> v1.1).
- Stay on free tiers where possible (Cloudflare free, Neon free) and flag anything that would cost money.
- No hard-coded values that should be config. Trading strategies: instrument, timeframe, session hours and tick size are always inputs.
- Don't hard-code role logic; drive behaviour from configurable permissions.

## Project notes
- mindywongsg: every change must be SEO-driven.
- TCM site (mjtcm / muse-tcmdaily): build in SEO and AEO from the start.
- quantai: CopyFlow trade copier (Next.js).
