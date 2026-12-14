[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)][string]$Source,
  [Parameter(Mandatory = $true)][string]$Destination
)
$ErrorActionPreference = 'Stop'
$sourceRoot = [IO.Path]::GetFullPath($Source)
$target = [IO.Path]::GetFullPath($Destination)
if (Test-Path -LiteralPath $target) { throw 'Destination already exists; choose a new folder.' }
foreach ($path in @('server/dist/index.js', 'server/package.json', 'client/dist/index.html')) {
  if (-not (Test-Path -LiteralPath (Join-Path $sourceRoot $path))) { throw "Missing $path; build the source first." }
}
$major = [int]((& node -p 'process.versions.node').Split('.')[0])
if ($major -lt 22 -or $major -ge 25) { throw 'Use Windows Node.js 22 or 24.' }
New-Item -ItemType Directory -Path $target | Out-Null
$stage = Join-Path $target 'runtime'
New-Item -ItemType Directory -Path $stage, "$stage/server", "$stage/client" | Out-Null
Copy-Item -Recurse (Join-Path $sourceRoot 'server/dist') "$stage/server/dist"
Copy-Item (Join-Path $sourceRoot 'server/package.json') "$stage/server/package.json"
Copy-Item -Recurse (Join-Path $sourceRoot 'client/dist') "$stage/client/dist"
Copy-Item (Join-Path $PSScriptRoot 'runtime/package*.json') $stage
Push-Location $stage
try {
  & npm ci --omit=dev --no-audit --no-fund
  if ($LASTEXITCODE -ne 0) { throw 'Installing runtime dependencies failed.' }
  Compress-Archive -Path (Join-Path $stage '*') -DestinationPath (Join-Path $target 'freellmapi-runtime.zip')
} finally { Pop-Location }
Copy-Item (Join-Path $PSScriptRoot 'web.config') (Join-Path $target 'web.config')
Write-Host "Package: $(Join-Path $target 'freellmapi-runtime.zip')"
Write-Host 'Upload and extract the ZIP, then upload web.config separately.'
