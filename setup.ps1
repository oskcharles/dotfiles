# Windows setup for oskcharles/dotfiles. No admin rights needed.
# Points %USERPROFILE%\.claude\CLAUDE.md at the copy in this repo (via a Claude Code @import),
# so `git pull` in %USERPROFILE%\dotfiles is all it takes to update.
$ErrorActionPreference = 'Stop'

$Dot    = Join-Path $HOME 'dotfiles'
$Dir    = Join-Path $HOME '.claude'
$Target = Join-Path $Dir 'CLAUDE.md'
$Line   = '@~/dotfiles/claude/CLAUDE.md'

if (-not (Test-Path (Join-Path $Dot '.git'))) {
  git clone https://github.com/oskcharles/dotfiles.git $Dot
} else {
  git -C $Dot pull --ff-only
}

New-Item -ItemType Directory -Force -Path $Dir | Out-Null

if (Test-Path $Target) {
  $item = Get-Item $Target -Force
  $current = (Get-Content $Target -Raw -ErrorAction SilentlyContinue)
  if ($item.LinkType) {
    Remove-Item $Target -Force   # old symlink (e.g. to Google Drive)
  } elseif ($current -and $current.Trim() -ne $Line) {
    Copy-Item $Target "$Target.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host 'Backed up existing CLAUDE.md'
  }
}

Set-Content -Path $Target -Value $Line -Encoding UTF8
Write-Host "Done. $Target now imports $Dot\claude\CLAUDE.md"
