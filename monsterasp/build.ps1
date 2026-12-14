[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$Source)
$ErrorActionPreference = 'Stop'
$target = [IO.Path]::GetFullPath($Source)
if (-not (Test-Path -LiteralPath (Join-Path $target 'package.json'))) { throw 'Source must point to a prepared checkout.' }
$version = (& node -p 'process.versions.node').Trim()
if ($LASTEXITCODE -ne 0) { throw 'Node.js is unavailable.' }
$major = [int]($version.Split('.')[0])
if ($major -lt 22 -or $major -ge 25) { throw "Node $version is unsupported. Use Node 22 or 24 and npm 10+." }
$npmVersion = (& npm --version).Trim()
if ($LASTEXITCODE -ne 0 -or [int]($npmVersion.Split('.')[0]) -lt 10) { throw 'npm 10 or newer is required.' }
function Run-Npm([string[]]$Arguments) {
  & npm @Arguments
  if ($LASTEXITCODE -ne 0) { throw "npm failed (exit $LASTEXITCODE)." }
}
Push-Location -LiteralPath $target
try {
  Write-Host "Node $version; npm $npmVersion"
  Run-Npm @('ci','--no-audit','--no-fund')
  Run-Npm @('exec','--workspace=server','--','vitest','run','src/__tests__/lib/file-permissions.test.ts')
  Run-Npm @('exec','--workspace=server','--','vitest','run','src/__tests__/lib/hosted-proxy.test.ts','src/__tests__/routes/update.test.ts')
  Run-Npm @('run','build')
  Write-Host 'Build and permission tests passed. Review the checkout before publishing.'
} finally { Pop-Location }
