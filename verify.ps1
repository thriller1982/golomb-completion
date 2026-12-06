$ErrorActionPreference = 'Stop'
$oldPath = $env:PATH
Push-Location $PSScriptRoot
try {
    if (Test-Path -LiteralPath '..\Enter-Lean.ps1') { & '..\Enter-Lean.ps1' }
    & lake build
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & lake env lean --trust=0 -DwarningAsError=true Golomb.lean
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    & node audit.mjs
    exit $LASTEXITCODE
} finally {
    $env:PATH = $oldPath
    Pop-Location
}
