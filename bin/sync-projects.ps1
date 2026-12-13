# Sync Charles's oskcharles repos on this machine (Windows).
# Safe by design: only fast-forward pulls a clean repo. Never pushes, never discards.
# Used by: Claude Code SessionStart hook, login job, and "sync oskcharles projects".

$Repos = @('dotfiles', 'estateone-command-centre', 'mindywongsg')
$Roots = @($HOME, "$HOME\Code", "$HOME\Documents\Code", "$HOME\Documents\@Web Sites", "$HOME\Documents", "$HOME\Projects")
$env:GIT_TERMINAL_PROMPT = '0'

Write-Output "oskcharles sync on $env:COMPUTERNAME ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"

foreach ($r in $Repos) {
  $dir = $Roots | ForEach-Object { Join-Path $_ $r } | Where-Object { Test-Path (Join-Path $_ '.git') } | Select-Object -First 1
  if (-not $dir) { Write-Output "- ${r}: not cloned on this machine"; continue }

  git -C $dir fetch --quiet origin 2>$null
  if ($LASTEXITCODE -ne 0) { Write-Output "- ${r}: could not reach GitHub (offline or not signed in)"; continue }

  $branch = git -C $dir rev-parse --abbrev-ref HEAD
  git -C $dir rev-parse --abbrev-ref '@{u}' 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) { Write-Output "- $r (${branch}): no upstream branch, skipped"; continue }

  $dirty = git -C $dir status --porcelain
  $counts = (git -C $dir rev-list --left-right --count 'HEAD...@{u}') -split '\s+'
  $ahead = [int]$counts[0]; $behind = [int]$counts[1]

  if ($behind -gt 0 -and -not $dirty -and $ahead -eq 0) {
    git -C $dir pull --ff-only --quiet
    if ($LASTEXITCODE -eq 0) { Write-Output "- $r (${branch}): PULLED $behind new commit(s) pushed from another machine" }
    else { Write-Output "- $r (${branch}): pull failed, check manually" }
  } elseif ($behind -gt 0 -and $ahead -gt 0) {
    Write-Output "- $r (${branch}): DIVERGED ($ahead local, $behind on GitHub), not pulled"
  } elseif ($behind -gt 0) {
    Write-Output "- $r (${branch}): $behind new commit(s) on GitHub but uncommitted changes here, not pulled"
  } else {
    $msg = 'up to date'
    if ($ahead -gt 0) { $msg = "$ahead UNPUSHED commit(s), push before switching machines" }
    if ($dirty) { $msg = "$msg; UNCOMMITTED changes" }
    Write-Output "- $r (${branch}): $msg"
  }
}
