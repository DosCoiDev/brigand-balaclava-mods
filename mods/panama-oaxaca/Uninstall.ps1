[CmdletBinding()]
param([Parameter(Mandatory=$true)][string]$GamePath,[ValidateSet('BRIGAND - PANAMA','BRIGAND - PANAMA (CN)')][string]$AssetSet='BRIGAND - PANAMA')
$ErrorActionPreference='Stop'
& (Join-Path $PSScriptRoot 'Manage-Mod.ps1') -Action Uninstall -GamePath $GamePath -AssetSet $AssetSet
