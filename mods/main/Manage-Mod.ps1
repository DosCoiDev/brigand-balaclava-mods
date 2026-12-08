[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)][ValidateSet('Install','Uninstall','Status')][string]$Action,
    [Parameter(Mandatory=$true)][string]$GamePath,
    [string]$AssetSet = 'BRIGAND - OAXACA'
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$package = $PSScriptRoot
if ($AssetSet -eq 'DEFAULT' -or $AssetSet -match '[\\/:*?"<>|]' -or $AssetSet -in @('.','..') -or [string]::IsNullOrWhiteSpace($AssetSet)) {
    throw 'AssetSet must be the name of an existing story assets folder (not DEFAULT).'
}
$game = (Resolve-Path -LiteralPath $GamePath).Path.TrimEnd('\')
$assetRoot = Join-Path (Join-Path $game 'Assets') $AssetSet
if (-not (Test-Path -LiteralPath (Join-Path $game 'Brigand.exe') -PathType Leaf) -or -not (Test-Path -LiteralPath $assetRoot -PathType Container)) {
    throw 'GamePath must contain Brigand.exe and the requested Assets story folder.'
}
if (Get-Process -Name 'Brigand','Brigand NoPlugin','Brigand Launcher' -ErrorAction SilentlyContinue) {
    throw 'Close Brigand and its launcher before managing the mod.'
}
function Get-Hash([string]$p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash.ToLowerInvariant() }
function Get-SafePath([string]$root,[string]$relative) {
    if ($relative -notmatch '^Images/(Textures/player[23]?[BCDE]?\.dds|Faces/facePlayer[23]?[BCDE]?\.bmp)$') { throw "Unexpected payload path: $relative" }
    $full = [IO.Path]::GetFullPath((Join-Path $root $relative))
    if (-not $full.StartsWith(([IO.Path]::GetFullPath($root).TrimEnd('\')+'\'),[StringComparison]::OrdinalIgnoreCase)) { throw 'Path escaped the selected folder.' }
    $check = Split-Path -Parent $full
    while ($check.Length -ge $root.Length) {
        if ((Test-Path -LiteralPath $check) -and ((Get-Item -LiteralPath $check).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked directories are not supported: $check" }
        $check = Split-Path -Parent $check
    }
    if ((Test-Path -LiteralPath $full) -and ((Get-Item -LiteralPath $full).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Linked file: $full" }
    return $full
}
$idHasher = [Security.Cryptography.SHA256]::Create()
try { $id = ([BitConverter]::ToString($idHasher.ComputeHash([Text.Encoding]::UTF8.GetBytes(($game+'|'+$AssetSet).ToLowerInvariant())))).Replace('-','').Substring(0,16).ToLowerInvariant() }
finally { $idHasher.Dispose() }
$stateDir = Join-Path $package 'State'
$backupRoot = Join-Path (Join-Path $package 'Backups') $id
$statePath = Join-Path $stateDir ($id+'.json')
New-Item -ItemType Directory -Path $stateDir -Force | Out-Null
$lock = [IO.File]::Open((Join-Path $stateDir ($id+'.lock')),[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
    $manifest = Get-Content -LiteralPath (Join-Path $package 'manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($manifest.id -ne 'Brigand.BlackBalaclava' -or @($manifest.files).Count -ne 26 -or @($manifest.files.path | Sort-Object -Unique).Count -ne 26) { throw 'Invalid manifest.' }
    if (Test-Path -LiteralPath $statePath) {
        $state = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($state.game -ne $game -or $state.assetSet -ne $AssetSet -or $state.id -ne $id -or @($state.files).Count -ne 26) { throw 'Installation state does not match this target.' }
        if ($Action -eq 'Install') {
            if ($state.status -ne 'installed') { throw 'An interrupted operation exists. Run Uninstall to recover first.' }
            foreach ($f in $state.files) {
                $target = Get-SafePath $assetRoot $f.path
                if (-not (Test-Path -LiteralPath $target) -or (Get-Hash $target) -ne $f.modHash) { throw "Installed asset changed: $($f.path)" }
            }
            Write-Output "Already installed: $AssetSet"
            return
        }
    } else {
        if ($Action -eq 'Uninstall') { Write-Output 'No installation state found. No game files were changed.'; return }
        if ($Action -eq 'Status') { Write-Output 'Not installed.'; return }
        $state = $null
    }
    if ($Action -eq 'Status') {
        $changed = @($state.files | Where-Object { $t=Get-SafePath $assetRoot $_.path; -not (Test-Path -LiteralPath $t) -or (Get-Hash $t) -ne $_.modHash })
        Write-Output ("Status: {0}; target: {1}; changed/missing: {2}" -f $state.status,$AssetSet,$changed.Count)
        return
    }
    if ($Action -eq 'Uninstall') {
        # Validate every backup and target before the first restore/delete.
        foreach ($f in $state.files) {
            $backup = Get-SafePath $backupRoot $f.path
            if (-not (Test-Path -LiteralPath $backup) -or (Get-Hash $backup) -ne $f.originalHash) { throw "Missing or changed backup: $($f.path)" }
            $target = Get-SafePath $assetRoot $f.path
            if (Test-Path -LiteralPath $target) {
                $hash = Get-Hash $target
                if ($hash -ne $f.modHash -and $hash -ne $f.originalHash) { throw "Asset was edited after install; preserve it before uninstalling: $($f.path)" }
            }
        }
        $state.status = 'uninstalling'
        $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
        foreach ($f in $state.files) {
            $target = Get-SafePath $assetRoot $f.path
            if ($f.existed) {
                New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
                Copy-Item -LiteralPath (Get-SafePath $backupRoot $f.path) -Destination $target -Force
                if ((Get-Hash $target) -ne $f.originalHash) { throw "Restore verification failed: $($f.path)" }
            } elseif (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target }
        }
        foreach ($relative in @('Images/Textures','Images/Faces','Images')) {
            if ($relative -in $state.createdDirs) {
                $dir = Join-Path $assetRoot $relative
                if ((Test-Path -LiteralPath $dir) -and @(Get-ChildItem -LiteralPath $dir -Force).Count -eq 0) { Remove-Item -LiteralPath $dir }
            }
        }
        # Retain the verified original backups and a history record.
        Copy-Item -LiteralPath $statePath -Destination (Join-Path $backupRoot 'last-uninstall.json') -Force
        Remove-Item -LiteralPath $statePath
        Write-Output "Uninstalled and verified: $AssetSet. Backups retained: $backupRoot"
        return
    }
    # Complete preflight before writing any game asset.
    $records = @()
    foreach ($f in $manifest.files) {
        $payload = Get-SafePath (Join-Path $package 'Payload') $f.path
        if ((Get-Hash $payload) -ne $f.mod_sha256) { throw "Payload hash mismatch: $($f.path)" }
        $target = Get-SafePath $assetRoot $f.path
        # Reject extension conflicts rather than guessing the engine's priority.
        $stem = Join-Path (Split-Path -Parent $target) ([IO.Path]::GetFileNameWithoutExtension($target))
        foreach ($extension in @('.png','.dds','.bmp','.jpg','.tga')) {
            $alternative = $stem+$extension
            if ($alternative -ne $target -and (Test-Path -LiteralPath $alternative)) { throw "Conflicting texture format: $alternative" }
        }
        $existed = Test-Path -LiteralPath $target -PathType Leaf
        $source = if ($existed) { $target } else { Get-SafePath (Join-Path $game 'Assets/DEFAULT') $f.path }
        if (-not (Test-Path -LiteralPath $source)) { throw "Missing original image: $source" }
        $currentHash = Get-Hash $source
        if ($currentHash -ne $f.original_sha256) {
            if ($currentHash -eq $f.mod_sha256) { throw 'Mod images are already present, but this extraction has no State/Backups. Use your original installation folder, or recover its verified records before reinstalling. See the included installation guide.' }
            throw "Unsupported original or another appearance mod: $source"
        }
        $records += [pscustomobject]@{path=$f.path;existed=$existed;originalHash=$f.original_sha256;modHash=$f.mod_sha256;source=$source}
    }
    $createdDirs = @('Images','Images/Textures','Images/Faces') | Where-Object { -not (Test-Path -LiteralPath (Join-Path $assetRoot $_)) }
    New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
    foreach ($f in $records) {
        $backup = Get-SafePath $backupRoot $f.path
        New-Item -ItemType Directory -Path (Split-Path -Parent $backup) -Force | Out-Null
        Copy-Item -LiteralPath $f.source -Destination $backup -Force
        if ((Get-Hash $backup) -ne $f.originalHash) { throw "Backup verification failed: $($f.path)" }
    }
    $state = [pscustomobject]@{id=$id;game=$game;assetSet=$AssetSet;version=$manifest.version;status='installing';createdDirs=@($createdDirs);files=$records}
    $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
    try {
        foreach ($f in $records) {
            $target = Get-SafePath $assetRoot $f.path
            New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
            Copy-Item -LiteralPath (Get-SafePath (Join-Path $package 'Payload') $f.path) -Destination $target -Force
            if ((Get-Hash $target) -ne $f.modHash) { throw "Install verification failed: $($f.path)" }
        }
        $state.status = 'installed'
        $state | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $statePath -Encoding UTF8
    } catch {
        Write-Warning 'Install did not finish. Verified backups and recovery state were retained. Run Uninstall with the same arguments to restore.'
        throw
    }
    Write-Output "Installed and verified 26 assets: $AssetSet. Backups: $backupRoot"
} finally { $lock.Dispose() }
