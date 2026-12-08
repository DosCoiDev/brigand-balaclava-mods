[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GamePath)
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Manage-DLC.ps1') -Action Uninstall -GamePath $GamePath
