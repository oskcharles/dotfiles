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

## Syncing between machines
- A SessionStart hook runs `~/dotfiles/bin/sync-projects` (sh on Mac/Pi, ps1 on Windows). It fast-forwards clean repos and reports anything it couldn't. It also runs at login.
- At the start of a session, read the hook's output. If any repo says PULLED, DIVERGED, UNPUSHED, UNCOMMITTED, "not cloned" or "could not reach GitHub", tell me in one line before doing anything else. If everything is up to date, say nothing.
- When I say "sync oskcharles projects" (or similar), run the sync script and show its output. If a repo has unpushed or uncommitted work, offer to commit and push it. Never push to `main` without my yes: on estateone-command-centre and mindywongsg a push to `main` deploys to production.
- Before a session ends with changes, or when I say I'm switching machines, remind me to commit and push.

## Accounts and where things go
- GitHub: oskcharles. Code and all CLAUDE.md files live in git. Pull at start, push at end.
- Google Drive: osk.charles@gmail.com, for deliverables only (decks, docs, PDFs, images). Folder "Claude" with 01 Content, 02 Property, 03 Hyprcool, 04 Condo FM, 05 Investing, 06 Community Advocacy, 07 Learning, 08 Decisions, _Inbox. Subfolders OK, no new top-level folders.
- Do not save to ofam.trader@gmail.com Drive (old account).

## Dev conventions
- Markdown for developer specs. Word/PowerPoint for business and investor deliverables.
- Version deliverables (v1.0 -> v1.1).
- Stay on free tiers where possible (Cloudflare free, Neon free) and flag anything that would cost money.
- No hard-coded values that should be config. Trading strategies: instrument, timeframe, session hours and tick size are always inputs.
- Don't hard-code role logic; drive behaviour from configurable permissions.

## Active repos
- estateone-command-centre — EstateOne iFM / Neivio condo FM app.
- mindywongsg — mindywongsg.com. Every change must be SEO-driven.
- quantai — CopyFlow trade copier (Next.js).
- mjtcm / muse-tcmdaily — TCM site. Build in SEO and AEO from the start.
