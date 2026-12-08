[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GamePath,[string]$AssetSet='BRIGAND - OAXACA')
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Manage-Mod.ps1') -Action Status -GamePath $GamePath -AssetSet $AssetSet
