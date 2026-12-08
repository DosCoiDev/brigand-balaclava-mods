[CmdletBinding()]
param([string]$TestRoot='',[string]$ModsRoot='')
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
if (-not $ModsRoot) {$ModsRoot=Join-Path $repo 'mods'}
if (-not $TestRoot) {$TestRoot=Join-Path ([IO.Path]::GetTempPath()) ('brigand-mod-test-'+[guid]::NewGuid().ToString('N'))}
if (Test-Path -LiteralPath $TestRoot) {throw 'Choose a fresh TestRoot.'}
$game=Join-Path $TestRoot 'game';$packages=Join-Path $TestRoot 'packages'
New-Item -ItemType Directory -Path $game,$packages,(Join-Path $game 'Assets/DEFAULT'),(Join-Path $game 'Stories') -Force | Out-Null
foreach ($name in @('main','dlc','panama-oaxaca')) {
 $dest=Join-Path $packages $name;New-Item -ItemType Directory -Path $dest | Out-Null
 Copy-Item -Path (Join-Path $ModsRoot ($name+'/*')) -Destination $dest -Recurse
}
$main=Join-Path $packages 'main';$dlc=Join-Path $packages 'dlc';$panama=Join-Path $packages 'panama-oaxaca';$duplicate=Join-Path $packages 'dlc-reextracted'
function Bytes([string]$tag) {[Text.Encoding]::UTF8.GetBytes('Synthetic original fixture: '+$tag)}
function Digest([byte[]]$bytes) {$h=[Security.Cryptography.SHA256]::Create();try {([BitConverter]::ToString($h.ComputeHash($bytes))).Replace('-','').ToLowerInvariant()} finally {$h.Dispose()}}
function Put([string]$path,[byte[]]$bytes) {New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null;[IO.File]::WriteAllBytes($path,$bytes)}
function HashTree {$h=@{};Get-ChildItem -LiteralPath $game -File -Recurse | ForEach-Object {$h[$_.FullName.Substring($game.Length)]=(Get-FileHash -LiteralPath $_.FullName).Hash};return $h}
function Same($expected) {$actual=HashTree;if ($actual.Count -ne $expected.Count) {throw 'Game file count changed'};foreach ($k in $expected.Keys) {if ($actual[$k] -ne $expected[$k]) {throw "Game hash mismatch: $k"}}}
function MustFail([scriptblock]$code,[string]$contains='') {$caught=$false;try {& $code | Out-Null} catch {$caught=$true;if ($contains -and $_.Exception.Message -notlike ('*'+$contains+'*')) {throw}};if (-not $caught) {throw 'Expected a safe refusal'}}
function ReadManifest([string]$path) {Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json}
function ForProfile([string]$name) {
 $p=(ReadManifest (Join-Path $dlc 'profiles.json')).profiles.PSObject.Properties[$name]
 if ($p.Value.family -eq 'Core') {return ReadManifest (Join-Path $dlc 'manifest.json')}
 return ReadManifest (Join-Path (Join-Path (Join-Path $dlc 'DLC') $p.Value.family) 'manifest.json')
}
# Originals are synthetic fixture bytes. No original game assets or executable
# are required. The installed mod payloads remain the real distributed files.
foreach ($p in Get-ChildItem -LiteralPath $packages -Recurse -Filter 'manifest.json' -File) {
 $m=ReadManifest $p.FullName
 foreach ($f in $m.files) {
  $tag=if ($null -ne $f.PSObject.Properties['source']) {$f.source} else {$f.original_source}
  $bytes=Bytes $tag;$f.original_sha256=Digest $bytes
  if ($tag.StartsWith('Assets/DEFAULT/')) {Put (Join-Path $game $tag) $bytes}
 }
 $m | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $p.FullName -Encoding UTF8
}
$profiles=(ReadManifest (Join-Path $dlc 'profiles.json')).profiles
foreach ($p in $profiles.PSObject.Properties) {
 $name=$p.Name;Put (Join-Path (Join-Path $game 'Stories') ($name+'.gam')) (Bytes ('Story '+$name))
 if ($name -ne 'BRIGAND - FORTRESS (RU)') {Put (Join-Path (Join-Path (Join-Path $game 'Assets') $name) 'Scripts/outfits.bsl') (Bytes ('Script '+$name))}
 $m=ForProfile $name
 foreach ($f in $m.files) {if ($f.payloadSet -ne 'Core') {Put (Join-Path (Join-Path (Join-Path $game 'Assets') $name) $f.path) (Bytes $f.source)}}
}
Put (Join-Path $game 'Brigand.exe') (Bytes 'NON-EXECUTABLE TEST MARKER')
Put (Join-Path $game 'Settings.ini') (Bytes 'Settings')
Put (Join-Path $game 'Saves/test.sav') (Bytes 'Save')
New-Item -ItemType Directory -Path $duplicate | Out-Null;Copy-Item -Path (Join-Path $dlc '*') -Destination $duplicate -Recurse
$vanilla=HashTree
foreach ($name in @('BRIGAND - OAXACA','BRIGAND - OAXACA (CN)','BRIGAND - OAXACA (RU)')) {
 & (Join-Path $main 'Install.ps1') -GamePath $game -AssetSet $name | Out-Null
 & (Join-Path $main 'Install.ps1') -GamePath $game -AssetSet $name | Out-Null
 & (Join-Path $main 'Status.ps1') -GamePath $game -AssetSet $name | Out-Null
}
$mainOnly=HashTree
& (Join-Path $dlc 'Install-DLC.ps1') -GamePath $game | Out-Null
& (Join-Path $dlc 'Install-DLC.ps1') -GamePath $game | Out-Null
$withDLC=HashTree;$targets=0
foreach ($p in $profiles.PSObject.Properties) {
 if (-not $p.Value.isDLC) {continue}
 foreach ($f in (ForProfile $p.Name).files) {
  $path=Join-Path (Join-Path (Join-Path $game 'Assets') $p.Name) $f.path
  if ((Get-FileHash -LiteralPath $path).Hash.ToLowerInvariant() -ne $f.mod_sha256) {throw 'Wrong DLC payload'}
  $targets++
 }
}
if ($targets -ne 392) {throw 'DLC target count changed'}
MustFail {& (Join-Path $duplicate 'Install-DLC.ps1') -GamePath $game} 'State/Backups'
Same $withDLC
$backup=(Get-ChildItem -LiteralPath (Join-Path $dlc 'Backups') -Recurse -Filter 'facePlayer.bmp' -File | Select-Object -First 1).FullName
$saved=[IO.File]::ReadAllBytes($backup);Put $backup (Bytes 'corrupt backup')
MustFail {& (Join-Path $duplicate 'Recover-Installation.ps1') -SourcePackage $dlc -DestinationPackage $duplicate -GamePath $game}
Same $withDLC;Put $backup $saved
& (Join-Path $duplicate 'Recover-Installation.ps1') -SourcePackage $dlc -DestinationPackage $duplicate -GamePath $game | Out-Null
& (Join-Path $duplicate 'Install-DLC.ps1') -GamePath $game | Out-Null
Same $withDLC
MustFail {& (Join-Path $panama 'Install.ps1') -GamePath $game -AssetSet 'BRIGAND - BATTLES'}
Same $withDLC
& (Join-Path $panama 'Install-All.ps1') -GamePath $game | Out-Null
& (Join-Path $panama 'Install-All.ps1') -GamePath $game | Out-Null
foreach ($name in @('BRIGAND - PANAMA','BRIGAND - PANAMA (CN)')) {
 foreach ($f in (ReadManifest (Join-Path $panama 'manifest.json')).files) {
  $p=Join-Path (Join-Path (Join-Path $game 'Assets') $name) $f.path
  if ((Get-FileHash -LiteralPath $p).Hash.ToLowerInvariant() -ne $f.mod_sha256) {throw 'Wrong Panama payload'}
 }
}
$afterPanama=HashTree
foreach ($k in $withDLC.Keys) {if ($k -notlike '\Assets\BRIGAND - PANAMA\*' -and $k -notlike '\Assets\BRIGAND - PANAMA (CN)\*') {if ($afterPanama[$k] -ne $withDLC[$k]) {throw 'Panama changed a non-Panama image or script'}}}
$target=Join-Path $game 'Assets/BRIGAND - PANAMA/Images/Faces/facePlayerF.bmp';$saved=[IO.File]::ReadAllBytes($target);Put $target (Bytes 'edited portrait');$edited=HashTree
MustFail {& (Join-Path $panama 'Uninstall.ps1') -GamePath $game}
Same $edited;Put $target $saved
# Recovery of a partially written installation must restore the previous DLC.
$stateFile=Get-ChildItem -LiteralPath (Join-Path $panama 'State') -Filter '*.json' | Where-Object {(ReadManifest $_.FullName).assetSet -eq 'BRIGAND - PANAMA'}
$s=ReadManifest $stateFile.FullName;$s.status='installing';$s | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $stateFile.FullName -Encoding UTF8
Remove-Item -LiteralPath (Join-Path $game 'Assets/BRIGAND - PANAMA/Images/Textures/player.dds')
& (Join-Path $panama 'Uninstall-All.ps1') -GamePath $game | Out-Null
Same $withDLC
& (Join-Path $duplicate 'Uninstall-DLC.ps1') -GamePath $game | Out-Null
Same $mainOnly
foreach ($name in @('BRIGAND - OAXACA','BRIGAND - OAXACA (CN)','BRIGAND - OAXACA (RU)')) {& (Join-Path $main 'Uninstall.ps1') -GamePath $game -AssetSet $name | Out-Null}
Same $vanilla
if (Test-Path -LiteralPath (Join-Path $game 'Assets/BRIGAND - FORTRESS (RU)')) {throw 'Added root directory not removed'}
& (Join-Path $panama 'Install-All.ps1') -GamePath $game | Out-Null
& (Join-Path $panama 'Uninstall-All.ps1') -GamePath $game | Out-Null
Same $vanilla
Write-Output "PASS: Main (3 profiles), DLC (15 profiles/$targets images), Panama overlay and vanilla (2 profiles), duplicate-extraction recovery, corruption refusal, target restriction, and exact restoration. PowerShell $($PSVersionTable.PSVersion)."
