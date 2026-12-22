# AIDD installer for Windows PowerShell 5.1 or newer. Safe to run again: it installs or updates.
#   .\install.ps1            install or update
#   .\install.ps1 -Check     check only, change nothing
#   .\install.ps1 -Yes       answer yes to questions
# $env:AIDD_SOURCE installs from a fork or a local folder instead of velizario/AIDD.
param([switch]$Check, [switch]$Yes)

function Invoke-AiddInstall([bool]$CheckOnly, [bool]$AssumeYes) {
  $ErrorActionPreference = 'Continue'
  $OpenSpecVersion = '2.4.1'
  $SuperpowersVersion = '7.0.2'
  $Source = if ($env:AIDD_SOURCE) { $env:AIDD_SOURCE } else { 'velizario/AIDD' }
  $script:AiddProblems = 0

  function Write-Ok($m)   { Write-Host "  [ok]   $m" -ForegroundColor Green }
  function Write-Bad($m)  { Write-Host "  [FAIL] $m" -ForegroundColor Red; $script:AiddProblems++ }
  function Write-Note($m) { Write-Host "  [note] $m" -ForegroundColor Yellow }
  function Test-Tool($n)  { [bool](Get-Command $n -ErrorAction SilentlyContinue) }
  function Get-Plugins {
    $json = (& claude plugin list --json 2>$null) -join "`n"
    if (-not $json) { return @() }
    try { $list = ConvertFrom-Json $json } catch { return @() }
    foreach ($p in $list) { $p }
  }
  function Get-PluginVersion($id) { Get-Plugins | Where-Object { $_.id -eq $id } | Select-Object -First 1 -ExpandProperty version }
  function Get-OpenSpecVersion {
    if (-not (Test-Tool openspec)) { return $null }
    $text = (& openspec --version 2>$null) -join ' '
    if ($text -match '\d+\.\d+\.\d+') { return $Matches[0] }
    return $null
  }
  function Invoke-Step($label, [scriptblock]$step) {
    if ($label) { Write-Host "  $label" }
    $out = & $step 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { $out | Select-Object -Last 3 | ForEach-Object { Write-Host "         $_" } }
  }

  Write-Host 'AIDD: checking required tools'
  if (-not (Test-Tool claude)) { Write-Bad 'Claude Code is missing. Install it and sign in, then run this again: https://code.claude.com/docs/en/setup'; return }
  if (-not (Test-Tool git)) { Write-Bad 'Git for Windows is missing. Install it, then run this again.'; return }
  Write-Ok 'Claude Code and Git found'

  if (-not $CheckOnly) {
    Write-Host 'AIDD: installing'
    if ((Get-OpenSpecVersion) -ne $OpenSpecVersion) {
      $nodeOk = $false
      if ((Test-Tool node) -and (Test-Tool npm)) {
        $nodeText = (& node --version) -replace '[^0-9.]', ''
        $nodeOk = ([version]$nodeText) -ge ([version]'22.12.0')
      }
      if ($nodeOk) { Invoke-Step "Installing OpenSpec $OpenSpecVersion" { npm install -g "@fission-ai/openspec@$OpenSpecVersion" } }
      else { Write-Note 'OpenSpec needs Node 22.12 or newer. Install Node, or see INSTALL.md for the build without Node.' }
    }
    if (Test-Tool openspec) { Invoke-Step '' { openspec config set telemetry.enabled false } }

    $extra = Get-Plugins | Where-Object { $_.id -like 'superpowers@*' -and $_.id -notin @('superpowers@aidd', 'superpowers@synced') } |
      Select-Object -ExpandProperty id -Unique
    foreach ($id in $extra) {
      $remove = $AssumeYes
      if (-not $remove) { $remove = (Read-Host "  Remove the second copy of Superpowers ($id)? [y/N]") -match '^(y|yes)$' }
      if ($remove) { Invoke-Step "Removing $id" { claude plugin uninstall $id } }
    }

    $markets = (& claude plugin marketplace list --json 2>$null) -join "`n"
    if ($markets -match '"name":\s*"aidd"') { Invoke-Step 'Updating the AIDD marketplace' { claude plugin marketplace update aidd } }
    else { Invoke-Step 'Adding the AIDD marketplace' { claude plugin marketplace add $Source } }
    foreach ($p in @('aidd', 'superpowers')) {
      if (Get-PluginVersion "$p@aidd") { Invoke-Step "Updating $p" { claude plugin update "$p@aidd" } }
      else { Invoke-Step "Installing $p" { claude plugin install "$p@aidd" } }
    }
  }

  Write-Host 'AIDD: result'
  $v = Get-OpenSpecVersion
  if ($v -eq $OpenSpecVersion) { Write-Ok "OpenSpec $v" } else { Write-Bad "OpenSpec is $(if ($v) { $v } else { 'missing' }), needs $OpenSpecVersion" }
  if ($v -and ((& openspec config get telemetry.enabled 2>$null) -join '').Trim() -ne 'false') { Write-Note 'OpenSpec usage statistics are on' }
  $v = Get-PluginVersion 'aidd@aidd'
  if ($v) { Write-Ok "AIDD $v" } else { Write-Bad 'The AIDD plugin is not installed' }
  $v = Get-PluginVersion 'superpowers@aidd'
  if ($v -eq $SuperpowersVersion) { Write-Ok "Superpowers $v" } else { Write-Bad "Superpowers from AIDD is $(if ($v) { $v } else { 'missing' }), needs $SuperpowersVersion" }
  if (Get-Plugins | Where-Object { $_.id -like 'superpowers@*' -and $_.id -notin @('superpowers@aidd', 'superpowers@synced') }) {
    Write-Bad 'A second copy of Superpowers is installed. Remove it, or its skills load twice.'
  }
  if ((& git config --global user.name) -and (& git config --global user.email)) { Write-Ok 'Git identity set' }
  else { Write-Note "No global Git name and email. Agents can't commit until you set them." }

  if ($script:AiddProblems -gt 0) { Write-Host "AIDD: $($script:AiddProblems) problem(s) left. See INSTALL.md, Troubleshooting." }
  elseif (-not $CheckOnly) { Write-Host 'AIDD: ready. Restart Claude Code, then run /aidd:setup in a repo, or /aidd:new-project in an empty one.' }
}

Invoke-AiddInstall $Check.IsPresent $Yes.IsPresent
# Set an exit code only when run as a file: "exit" would close the window of someone who pasted the one-line command.
if ($PSCommandPath) { if ($script:AiddProblems -gt 0) { exit 1 } else { exit 0 } }
