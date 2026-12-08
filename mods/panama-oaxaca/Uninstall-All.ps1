[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GamePath)
$ErrorActionPreference='Stop'
foreach ($name in @('BRIGAND - PANAMA','BRIGAND - PANAMA (CN)')) {
 if (Test-Path -LiteralPath (Join-Path (Join-Path $GamePath 'Assets') $name)) {& (Join-Path $PSScriptRoot 'Uninstall.ps1') -GamePath $GamePath -AssetSet $name}
}
