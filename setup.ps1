# Windows setup for oskcharles/dotfiles. No admin rights needed. Safe to re-run.
#  1. %USERPROFILE%\.claude\CLAUDE.md imports claude/CLAUDE.md from this repo.
#  2. Claude Code runs bin\sync-projects.ps1 at the start of every session (SessionStart hook).
#  3. The same sync runs at login (Startup folder).
$ErrorActionPreference = 'Stop'

$Dot    = Join-Path $HOME 'dotfiles'
$Dir    = Join-Path $HOME '.claude'
$Target = Join-Path $Dir 'CLAUDE.md'
$Line   = '@~/dotfiles/claude/CLAUDE.md'
$Sync   = Join-Path $Dot 'bin\sync-projects.ps1'
$Log    = Join-Path $Dir 'sync-projects.log'
$Cmd    = "powershell -NoProfile -ExecutionPolicy Bypass -File `"$Sync`""

if (-not (Test-Path (Join-Path $Dot '.git'))) {
  git clone https://github.com/oskcharles/dotfiles.git $Dot
} else {
  git -C $Dot pull --ff-only
}
New-Item -ItemType Directory -Force -Path $Dir | Out-Null

# 1. Global CLAUDE.md
if (Test-Path $Target) {
  $item = Get-Item $Target -Force
  $current = Get-Content $Target -Raw -ErrorAction SilentlyContinue
  if ($item.LinkType) {
    Remove-Item $Target -Force   # old symlink (e.g. to Google Drive)
  } elseif ($current -and $current.Trim() -ne $Line) {
    Copy-Item $Target "$Target.bak.$(Get-Date -Format yyyyMMddHHmmss)"
    Write-Host 'Backed up existing CLAUDE.md'
  }
}
Set-Content -Path $Target -Value $Line -Encoding UTF8
Write-Host "OK  CLAUDE.md -> $Dot\claude\CLAUDE.md"

# 2. SessionStart hook in settings.json (merged, existing settings kept)
$Settings = Join-Path $Dir 'settings.json'
if (Test-Path $Settings) {
  Copy-Item $Settings "$Settings.bak.$(Get-Date -Format yyyyMMddHHmmss)"
  $data = Get-Content $Settings -Raw | ConvertFrom-Json
} else {
  $data = [pscustomobject]@{}
}
if (-not $data.PSObject.Properties['hooks']) { $data | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{}) }
if (-not $data.hooks.PSObject.Properties['SessionStart']) { $data.hooks | Add-Member -NotePropertyName SessionStart -NotePropertyValue @() }
$exists = $data.hooks.SessionStart | ForEach-Object { $_.hooks } | Where-Object { $_.command -eq $Cmd }
if (-not $exists) {
  $data.hooks.SessionStart = @($data.hooks.SessionStart) + [pscustomobject]@{
    matcher = 'startup'
    hooks   = @([pscustomobject]@{ type = 'command'; command = $Cmd })
  }
}
$data | ConvertTo-Json -Depth 20 | Set-Content -Path $Settings -Encoding UTF8
Write-Host 'OK  Claude Code syncs at session start'

# 3. Sync at login (Startup folder, no admin needed)
$Startup = [Environment]::GetFolderPath('Startup')
$Launcher = Join-Path $Startup 'oskcharles-sync-projects.cmd'
Set-Content -Path $Launcher -Encoding ASCII -Value @(
  '@echo off',
  'timeout /t 30 /nobreak >nul',
  "powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$Sync`" >> `"$Log`" 2>&1"
)
Write-Host "OK  Syncs at login (Startup folder). Log: $Log"

Write-Host ''
& powershell -NoProfile -ExecutionPolicy Bypass -File $Sync
