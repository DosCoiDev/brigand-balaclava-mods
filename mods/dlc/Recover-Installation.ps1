[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][string]$SourcePackage,
 [Parameter(Mandatory=$true)][string]$DestinationPackage,
 [Parameter(Mandatory=$true)][string]$GamePath
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$source=(Resolve-Path -LiteralPath $SourcePackage).Path.TrimEnd('\')
$destination=(Resolve-Path -LiteralPath $DestinationPackage).Path.TrimEnd('\')
$game=(Resolve-Path -LiteralPath $GamePath).Path.TrimEnd('\')
if ($source -eq $destination) {throw 'SourcePackage and DestinationPackage must differ.'}
if (Get-Process -Name 'Brigand','Brigand NoPlugin','Brigand Launcher' -ErrorAction SilentlyContinue) {throw 'Close Brigand and its launcher first.'}
function Hash([string]$path) {(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()}
function Assert-PlainPath([string]$root,[string]$path) {
 $root=[IO.Path]::GetFullPath($root).TrimEnd('\');$path=[IO.Path]::GetFullPath($path)
 if ($path -ne $root -and -not $path.StartsWith(($root+'\'),[StringComparison]::OrdinalIgnoreCase)) {throw 'Path escaped the selected directory.'}
 $check=$path
 while ($check.Length -ge $root.Length) {
  if ((Test-Path -LiteralPath $check) -and ((Get-Item -LiteralPath $check).Attributes -band [IO.FileAttributes]::ReparsePoint)) {throw "Linked paths are not supported: $check"}
  $check=Split-Path -Parent $check
 }
 return $path
}
function ImagePath([string]$root,[string]$relative) {
 if ($relative -notmatch '^Images/(Textures/player[23]?[BCDE]?\.(dds|png)|Faces/facePlayer[23]?[BCDEF]?\.bmp)$') {throw "Unexpected image path: $relative"}
 return Assert-PlainPath $root (Join-Path $root $relative)
}
function Manifest([string]$package,[string]$name) {
 $profiles=Get-Content -LiteralPath (Join-Path $package 'profiles.json') -Raw -Encoding UTF8 | ConvertFrom-Json
 $property=$profiles.profiles.PSObject.Properties[$name]
 if ($null -eq $property) {throw "Story not supported by package: $name"}
 $family=$property.Value.family
 if ($family -eq 'Core') {$p=Join-Path $package 'manifest.json'}
 elseif ($family -in @('PANAMA','BATTLES','NIGHTMARE')) {$p=Join-Path (Join-Path (Join-Path $package 'DLC') $family) 'manifest.json'}
 else {throw 'Unexpected manifest family.'}
 $m=Get-Content -LiteralPath $p -Raw -Encoding UTF8 | ConvertFrom-Json
 $count=if ($family -eq 'PANAMA') {27} else {26}
 if ($m.id -ne 'Brigand.BlackBalaclava' -or @($m.files).Count -ne $count -or @($m.files.path | Sort-Object -Unique).Count -ne $count) {throw 'Invalid source or destination manifest.'}
 return $m
}
foreach ($root in @($source,$destination)) {
 Assert-PlainPath $root $root | Out-Null
 foreach ($file in @('profiles.json','manifest.json','Manage-Mod.ps1')) {if (-not (Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) {throw "Not a DLC package: $root"}}
}
$stateFiles=@(Get-ChildItem -LiteralPath (Join-Path $source 'State') -Filter '*.json' -File)
if ($stateFiles.Count -eq 0) {throw 'No original installation records found.'}
$locks=@();$plans=@();$total=0
try {
 # Validate every live image, both manifests, all original backups, and any
 # existing destination data before writing a backup or installation record.
 foreach ($stateFile in $stateFiles) {
  Assert-PlainPath $source $stateFile.FullName | Out-Null
  $s=Get-Content -LiteralPath $stateFile.FullName -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($s.status -ne 'installed' -or $s.game -ne $game -or $s.assetSet -match '[\\/:*?"<>|]' -or [string]::IsNullOrWhiteSpace($s.assetSet)) {throw "Invalid original installation record: $($stateFile.Name)"}
  $hasher=[Security.Cryptography.SHA256]::Create()
  try {$id=([BitConverter]::ToString($hasher.ComputeHash([Text.Encoding]::UTF8.GetBytes(($game+'|'+$s.assetSet).ToLowerInvariant())))).Replace('-','').Substring(0,16).ToLowerInvariant()} finally {$hasher.Dispose()}
  if ($s.id -ne $id -or $stateFile.Name -ne ($id+'.json')) {throw 'Installation ID mismatch.'}
  $srcManifest=Manifest $source $s.assetSet;$dstManifest=Manifest $destination $s.assetSet
  if (@($s.files).Count -ne @($srcManifest.files).Count -or @($s.files.path | Sort-Object -Unique).Count -ne @($s.files).Count) {throw 'State image list mismatch.'}
  if ($s.assetRootExisted -isnot [bool]) {throw 'Invalid original asset-root flag.'}
  foreach ($dir in $s.createdDirs) {if ($dir -notin @('Images','Images/Textures','Images/Faces')) {throw 'Invalid original directory record.'}}
  foreach ($root in @($source,$destination)) {
   $dir=Assert-PlainPath $root (Join-Path $root 'State');New-Item -ItemType Directory -Path $dir -Force | Out-Null
   $lockPath=Assert-PlainPath $root (Join-Path $dir ($id+'.lock'))
   $locks += [IO.File]::Open($lockPath,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
  }
  $sourceBackupRoot=Join-Path (Join-Path $source 'Backups') $id;$destinationBackupRoot=Join-Path (Join-Path $destination 'Backups') $id
  $destState=Assert-PlainPath $destination (Join-Path (Join-Path $destination 'State') ($id+'.json'))
  if ((Test-Path -LiteralPath $destState) -and (Hash $destState) -ne (Hash $stateFile.FullName)) {throw "Destination already has a different installation state: $($s.assetSet)"}
  foreach ($f in $s.files) {
   $src=@($srcManifest.files | Where-Object {$_.path -eq $f.path});$dst=@($dstManifest.files | Where-Object {$_.path -eq $f.path})
   if ($src.Count -ne 1 -or $dst.Count -ne 1 -or $f.existed -isnot [bool]) {throw 'Unexpected state entry.'}
   if ($f.modHash -ne $src[0].mod_sha256 -or $f.modHash -ne $dst[0].mod_sha256 -or $f.originalHash -ne $src[0].original_sha256 -or $f.originalHash -ne $dst[0].original_sha256) {throw "Incompatible package or backup provenance: $($f.path)"}
   $live=ImagePath (Join-Path (Join-Path $game 'Assets') $s.assetSet) $f.path
   Assert-PlainPath $game $live | Out-Null
   if (-not (Test-Path -LiteralPath $live) -or (Hash $live) -ne $f.modHash) {throw "Live image does not match this installation (another overlay may be active): $live"}
   $backup=ImagePath $sourceBackupRoot $f.path
   Assert-PlainPath $source $backup | Out-Null
   if (-not (Test-Path -LiteralPath $backup) -or (Hash $backup) -ne $f.originalHash) {throw "Missing or modified original backup: $backup"}
   $destBackup=ImagePath $destinationBackupRoot $f.path
   Assert-PlainPath $destination $destBackup | Out-Null
   if ((Test-Path -LiteralPath $destBackup) -and (Hash $destBackup) -ne $f.originalHash) {throw "Destination backup conflict: $destBackup"}
   $plans += [pscustomobject]@{source=$backup;destination=$destBackup;hash=$f.originalHash;kind='backup'};$total++
  }
  $plans += [pscustomobject]@{source=$stateFile.FullName;destination=$destState;hash=(Hash $stateFile.FullName);kind='state'}
 }
 # Copy backups first; only then publish the byte-identical state records.
 foreach ($kind in @('backup','state')) {
  foreach ($p in $plans | Where-Object {$_.kind -eq $kind}) {
   if (-not (Test-Path -LiteralPath $p.destination)) {New-Item -ItemType Directory -Path (Split-Path -Parent $p.destination) -Force | Out-Null;Copy-Item -LiteralPath $p.source -Destination $p.destination}
   if ((Hash $p.destination) -ne $p.hash) {throw "Recovery copy verification failed: $($p.destination)"}
  }
 }
 Write-Output "Recovered $($stateFiles.Count) installation records and $total verified original backups. No game files were written."
} finally {foreach ($lock in $locks) {$lock.Dispose()}}
