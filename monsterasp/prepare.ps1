[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Destination,
  [string]$Ref = 'dc8228cd45f498ffe37f20920af480207cc3745e',
  [string]$Repository = 'https://github.com/tashfeenahmed/freellmapi.git'
)
$ErrorActionPreference = 'Stop'
function Run-Git([string[]]$Arguments) {
  & git @Arguments
  if ($LASTEXITCODE -ne 0) { throw "Git failed (exit $LASTEXITCODE)." }
}
$target = [IO.Path]::GetFullPath($Destination)
if (Test-Path -LiteralPath $target) { throw "Destination already exists: $target. Choose a new path." }
if (-not (Test-Path -LiteralPath (Split-Path -Parent $target) -PathType Container)) { throw 'Parent directory does not exist.' }
$patches = @('0001-host-managed-acl.patch', '0002-hosted-mode.patch') | ForEach-Object { Join-Path $PSScriptRoot "patches/$_" }
Run-Git @('clone','--no-checkout','--',$Repository,$target)
Push-Location -LiteralPath $target
try {
  Run-Git @('checkout','--detach',$Ref)
  $upstream = (& git rev-parse HEAD).Trim()
  if ($LASTEXITCODE -ne 0) { throw 'Cannot identify upstream commit.' }
  foreach ($patch in $patches) {
    Run-Git @('apply','--check','--',$patch)
    Run-Git @('apply','--',$patch)
  }
  Write-Host "Prepared upstream commit: $upstream"
  Write-Host "Source directory: $target"
  Write-Host 'Review git diff and run build.ps1. The patch remains uncommitted.'
} finally { Pop-Location }
