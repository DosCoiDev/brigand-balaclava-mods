[CmdletBinding()]
param([Parameter(Mandatory=$true)][ValidateSet('Install','Uninstall','Status')][string]$Action,[Parameter(Mandatory=$true)][string]$GamePath)
$ErrorActionPreference='Stop'
$profiles=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'profiles.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$game=(Resolve-Path -LiteralPath $GamePath).Path
foreach ($property in $profiles.profiles.PSObject.Properties) {
    $name=$property.Name
    if (-not $property.Value.isDLC) { continue }
    if (-not (Test-Path -LiteralPath (Join-Path (Join-Path $game 'Stories') ($name+'.gam'))) -and -not (Test-Path -LiteralPath (Join-Path (Join-Path $game 'Assets') $name))) { continue }
    & (Join-Path $PSScriptRoot 'Manage-Mod.ps1') -Action $Action -GamePath $game -AssetSet $name
}
