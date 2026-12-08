[CmdletBinding()]
param(
 [Parameter(Mandatory=$true)][ValidateSet('Install','Uninstall','Status')][string]$Action,
 [Parameter(Mandatory=$true)][string]$GamePath,
 [ValidateSet('BRIGAND - PANAMA','BRIGAND - PANAMA (CN)')][string]$AssetSet='BRIGAND - PANAMA'
)
Set-StrictMode -Version Latest
$ErrorActionPreference='Stop'
$package=$PSScriptRoot
$game=(Resolve-Path -LiteralPath $GamePath).Path.TrimEnd('\')
$assetRoot=Join-Path (Join-Path $game 'Assets') $AssetSet
if (-not (Test-Path -LiteralPath (Join-Path $game 'Brigand.exe') -PathType Leaf) -or -not (Test-Path -LiteralPath $assetRoot -PathType Container)) { throw 'GamePath must contain Brigand.exe and the selected Panama assets folder.' }
if (Get-Process -Name 'Brigand','Brigand NoPlugin','Brigand Launcher' -ErrorAction SilentlyContinue) { throw 'Close Brigand and its launcher first.' }
function Hash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLowerInvariant() }
function SafePath([string]$root,[string]$relative) {
 if ($relative -notmatch '^Images/(Textures/player[23]?[BCDE]?\.dds|Faces/facePlayer[23]?[BCDEF]?\.bmp)$') { throw "Unexpected image path: $relative" }
 $root=[IO.Path]::GetFullPath($root).TrimEnd('\');$full=[IO.Path]::GetFullPath((Join-Path $root $relative))
 if (-not $full.StartsWith(($root+'\'),[StringComparison]::OrdinalIgnoreCase)) {throw 'Path escaped the selected folder.'}
 $check=$full
 while ($check.Length -ge $root.Length) {
  if ((Test-Path -LiteralPath $check) -and ((Get-Item -LiteralPath $check).Attributes -band [IO.FileAttributes]::ReparsePoint)) {throw "Linked paths are not supported: $check"}
  $check=Split-Path -Parent $check
 }
 return $full
}
$hasher=[Security.Cryptography.SHA256]::Create()
try {$id=([BitConverter]::ToString($hasher.ComputeHash([Text.Encoding]::UTF8.GetBytes(($game+'|'+$AssetSet).ToLowerInvariant())))).Replace('-','').Substring(0,16).ToLowerInvariant()} finally {$hasher.Dispose()}
$stateDir=Join-Path $package 'State';$backupRoot=Join-Path (Join-Path $package 'Backups') $id;$statePath=Join-Path $stateDir ($id+'.json')
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
$lock=[IO.File]::Open((Join-Path $stateDir ($id+'.lock')),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
 $manifest=Get-Content -LiteralPath (Join-Path $package 'manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json
 if ($manifest.id -ne 'Brigand.PanamaOaxaca2Hole' -or @($manifest.files).Count -ne 27 -or @($manifest.files.path | Sort-Object -Unique).Count -ne 27) {throw 'Invalid Panama manifest.'}
 if (Test-Path -LiteralPath $statePath) {
  $state=Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
  if ($state.modId -ne $manifest.id -or $state.game -ne $game -or $state.assetSet -ne $AssetSet -or $state.id -ne $id -or @($state.files).Count -ne 27) {throw 'Installation state does not match this target.'}
  if ($Action -eq 'Install') {
   if ($state.status -ne 'installed') {throw 'Interrupted operation found. Run Uninstall first.'}
   foreach ($f in $state.files) { $target=SafePath $assetRoot $f.path;if (-not (Test-Path -LiteralPath $target) -or (Hash $target) -ne $f.modHash) {throw "Installed image changed: $($f.path)"} }
   Write-Output "Already installed: $AssetSet";return
  }
 } else {
  if ($Action -ne 'Install') {Write-Output 'Not installed by this package. No game files changed.';return}
  $state=$null
 }
 if ($Action -eq 'Status') {
  $changed=@($state.files | Where-Object {$target=SafePath $assetRoot $_.path;-not (Test-Path -LiteralPath $target) -or (Hash $target) -ne $_.modHash})
  Write-Output "Status: $($state.status); target: $AssetSet; changed/missing: $($changed.Count)";return
 }
 if ($Action -eq 'Uninstall') {
  foreach ($f in $state.files) {
   $backup=SafePath $backupRoot $f.path;if (-not (Test-Path -LiteralPath $backup) -or (Hash $backup) -ne $f.beforeHash) {throw "Missing or changed backup: $($f.path)"}
   $target=SafePath $assetRoot $f.path
   if (Test-Path -LiteralPath $target) {$h=Hash $target;if ($h -ne $f.modHash -and $h -ne $f.beforeHash) {throw "Image edited after installation: $($f.path)"}}
  }
  $state.status='uninstalling';$state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
  foreach ($f in $state.files) {
   $target=SafePath $assetRoot $f.path
   if ($f.existed) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
    Copy-Item -LiteralPath (SafePath $backupRoot $f.path) -Destination $target -Force
    if ((Hash $target) -ne $f.beforeHash) {throw "Restore verification failed: $($f.path)"}
   } elseif (Test-Path -LiteralPath $target) {Remove-Item -LiteralPath $target}
  }
  foreach ($relative in @('Images/Textures','Images/Faces','Images')) {
   if ($relative -in $state.createdDirs) {$dir=Join-Path $assetRoot $relative;if ((Test-Path -LiteralPath $dir) -and @(Get-ChildItem -LiteralPath $dir -Force).Count -eq 0) {Remove-Item -LiteralPath $dir}}
  }
  Copy-Item -LiteralPath $statePath -Destination (Join-Path $backupRoot 'last-uninstall.json') -Force
  Remove-Item -LiteralPath $statePath
  Write-Output "Restored the pre-install appearance: $AssetSet. Backups retained: $backupRoot";return
 }
 # Preflight all images before touching the game. Accept either vanilla or the
 # known 1.2.0 Panama mask package, backing up the actual current bytes.
 $records=@()
 foreach ($f in $manifest.files) {
  $payload=SafePath (Join-Path $package 'Payload') $f.path
  if ((Hash $payload) -ne $f.mod_sha256) {throw "Payload hash mismatch: $($f.path)"}
  $target=SafePath $assetRoot $f.path;$stem=Join-Path (Split-Path -Parent $target) ([IO.Path]::GetFileNameWithoutExtension($target))
  foreach ($extension in @('.png','.dds','.bmp','.jpg','.tga')) {if (($stem+$extension) -ne $target -and (Test-Path -LiteralPath ($stem+$extension))) {throw "Conflicting image format: $stem$extension"}}
  $existed=Test-Path -LiteralPath $target -PathType Leaf
  $source=if ($existed) {$target} else {SafePath (Join-Path $game 'Assets/DEFAULT') $f.path}
  if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {throw "Missing source image: $source"}
  $beforeHash=Hash $source
  if ($beforeHash -ne $f.original_sha256 -and $beforeHash -ne $f.previous_mod_sha256) {
   if ($beforeHash -eq $f.mod_sha256) {throw 'Mod images are already present, but this extraction has no State/Backups. Use the original installation folder. See the included installation guide.'}
   throw "Unsupported original or another mod: $source"
  }
  $records += [pscustomobject]@{path=$f.path;existed=$existed;source=$source;beforeHash=$beforeHash;modHash=$f.mod_sha256}
 }
 $createdDirs=@('Images','Images/Textures','Images/Faces') | Where-Object {-not (Test-Path -LiteralPath (Join-Path $assetRoot $_))}
 foreach ($f in $records) {
  $backup=SafePath $backupRoot $f.path;New-Item -ItemType Directory -Path (Split-Path -Parent $backup) -Force | Out-Null
  Copy-Item -LiteralPath $f.source -Destination $backup -Force
  if ((Hash $backup) -ne $f.beforeHash) {throw "Backup verification failed: $($f.path)"}
 }
 $state=[pscustomobject]@{modId=$manifest.id;id=$id;game=$game;assetSet=$AssetSet;version=$manifest.version;status='installing';createdDirs=@($createdDirs);files=$records}
 $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
 try {
  foreach ($f in $records) {$target=SafePath $assetRoot $f.path;New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null;Copy-Item -LiteralPath (SafePath (Join-Path $package 'Payload') $f.path) -Destination $target -Force;if ((Hash $target) -ne $f.modHash) {throw "Install verification failed: $($f.path)"}}
  $state.status='installed';$state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
 } catch {Write-Warning 'Operation interrupted. Keep State/Backups and run Uninstall with the same arguments to recover.';throw}
 Write-Output "Installed and verified 27 images: $AssetSet. Backups: $backupRoot"
} finally {$lock.Dispose()}
