# SAWT | صوت - one-shot verification.
# Runs every check in order and writes ONE log file (verify-log.txt) at the repo root.
# Send that file back instead of pasting many messages. The log contains no secrets:
# it does not print database passwords or API keys.
#
# Usage (from the repo root, in PowerShell):
#   powershell -ExecutionPolicy Bypass -File scripts\verify-setup.ps1

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $PSScriptRoot
$log = Join-Path $root 'verify-log.txt'

Set-Location $root
Remove-Item $log -ErrorAction SilentlyContinue

function Step([string]$title, [scriptblock]$block) {
  "`n===== $title =====" | Tee-Object -FilePath $log -Append
  try {
    & $block 2>&1 | Tee-Object -FilePath $log -Append
    "[exit code: $LASTEXITCODE]" | Tee-Object -FilePath $log -Append
  } catch {
    "ERROR: $_" | Tee-Object -FilePath $log -Append
  }
  Set-Location $root
}

Step 'tools' {
  flutter --version
  supabase --version
  git --version
}

Step 'git state' {
  git status --short
  git log --oneline -3
}

Step 'supabase migrations (remote)' {
  if (-not $env:SUPABASE_PROJECT_REF) {
    'SKIPPED: set $env:SUPABASE_PROJECT_REF to your project ref, then run again.'
  } else {
    supabase migration list "--remote=$env:SUPABASE_PROJECT_REF"
  }
}

Step 'mobile: platform folders' {
  Set-Location (Join-Path $root 'mobile_app')
  if (-not (Test-Path 'android')) {
    flutter create --platforms=android,ios --org com.sawt --project-name sawt .
  } else {
    'android folder already exists'
  }
}

Step 'mobile: pub get' { Set-Location (Join-Path $root 'mobile_app'); flutter pub get }
Step 'mobile: analyze' { Set-Location (Join-Path $root 'mobile_app'); flutter analyze }
Step 'mobile: test'    { Set-Location (Join-Path $root 'mobile_app'); flutter test }

Step 'admin: platform folders' {
  Set-Location (Join-Path $root 'admin_web')
  if (-not (Test-Path 'web')) {
    flutter create --platforms=web --org com.sawt --project-name sawt_admin .
  } else {
    'web folder already exists'
  }
}

Step 'admin: pub get' { Set-Location (Join-Path $root 'admin_web'); flutter pub get }
Step 'admin: analyze' { Set-Location (Join-Path $root 'admin_web'); flutter analyze }
Step 'admin: test'    { Set-Location (Join-Path $root 'admin_web'); flutter test }

Set-Location $root
Write-Host "`nDone. Send this file back: $log" -ForegroundColor Green
