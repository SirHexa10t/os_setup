<#
  Migrate uTorrent -> qBittorrent on Windows.

  Run from PowerShell:

      powershell -ExecutionPolicy Bypass -File .\Migrate-uTorrent-to-qBittorrent.ps1

  By default the script downloads the latest Windows x64 bt2qbt release
  from GitHub into its own folder. Pass -Bt2qbtPath to use an existing copy.

  What it does, in order:
    1. Downloads the latest Windows x64 bt2qbt release from GitHub if it
       isn't already present at the expected path.
    2. Stops uTorrent and qBittorrent if either is running.
    3. Verifies every path the migration depends on exists.
    4. Backs up qBittorrent.ini with a timestamped suffix.
    5. Forces qBittorrent's resume-data storage to Legacy (fastresume files),
       which is what bt2qbt writes.
    6. Runs bt2qbt to convert resume.dat into per-torrent .fastresume files
       in qBittorrent's BT_backup directory. Save paths are auto-detected
       from uTorrent's resume.dat; the -r remap flag is not applied.
    7. Optionally relaunches qBittorrent (-LaunchQBitAfter).

  Safety: bt2qbt only reads from uTorrent's appdata; it never writes there.
  If anything fails partway through, uTorrent's data is intact and the
  qBittorrent.ini backup (path printed below) lets you revert qBittorrent.

  After success, open qBittorrent and right-click any partially-completed
  torrent -> Force recheck. Fully-completed torrents need no action.
#>

param(
    [string] $Bt2qbtPath    = "$PSScriptRoot\bt2qbt.exe",
    [string] $UTorrentDir   = "$env:APPDATA\uTorrent",
    [string] $QBitBackupDir = "$env:LOCALAPPDATA\qBittorrent\BT_backup",
    [string] $QBitConfig    = "$env:APPDATA\qBittorrent\qBittorrent.ini",
    [switch] $LaunchQBitAfter
)

$ErrorActionPreference = 'Stop'

# 1. Download bt2qbt if it isn't already at the expected path
if (-not (Test-Path -LiteralPath $Bt2qbtPath)) {
    Write-Host "bt2qbt not found at $Bt2qbtPath."
    Write-Host "Fetching latest Windows x64 release from GitHub..."

    # TLS 1.2 is required by GitHub on older PowerShell hosts (Windows PowerShell 5.1)
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $apiUrl  = 'https://api.github.com/repos/rumanzo/bt2qbt/releases/latest'
    $headers = @{ 'User-Agent' = 'Migrate-uTorrent-to-qBittorrent-PS' }

    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers $headers
    } catch {
        throw "Could not query GitHub API for the latest bt2qbt release: $_"
    }

    # Windows x64 asset is the one whose name ends in '_amd64.exe'
    $asset = $release.assets |
        Where-Object { $_.name -like '*_amd64.exe' } |
        Select-Object -First 1
    if (-not $asset) {
        throw "No Windows x64 asset (matching '*_amd64.exe') found in bt2qbt release $($release.tag_name)."
    }

    $destDir = Split-Path $Bt2qbtPath -Parent
    if (-not (Test-Path -LiteralPath $destDir)) {
        New-Item -ItemType Directory -Path $destDir -Force | Out-Null
    }

    Write-Host "  Release : $($release.tag_name)"
    Write-Host "  Asset   : $($asset.name) ($([math]::Round($asset.size / 1MB, 2)) MB)"
    Write-Host "  Saving  : $Bt2qbtPath"
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $Bt2qbtPath -UseBasicParsing -Headers $headers
    Write-Host "  Downloaded.`n"
}

# 2. Stop both clients (no-op if not running)
Write-Host "Stopping uTorrent and qBittorrent..."
Get-Process -Name 'uTorrent','qBittorrent' -ErrorAction SilentlyContinue |
    Stop-Process -Force
Start-Sleep -Seconds 2

# 3. Validate every assumed path before touching anything destructive
Write-Host "`nValidating paths..."
$resumeDat   = Join-Path $UTorrentDir 'resume.dat'
$qbitConfDir = Split-Path $QBitConfig -Parent

$checks = @(
    @{ Path = $Bt2qbtPath;  Label = "bt2qbt executable           " }
    @{ Path = $UTorrentDir; Label = "uTorrent appdata directory  " }
    @{ Path = $resumeDat;   Label = "uTorrent resume.dat         " }
    @{ Path = $qbitConfDir; Label = "qBittorrent config directory" }
    @{ Path = $QBitConfig;  Label = "qBittorrent.ini             " }
)
foreach ($c in $checks) {
    if (Test-Path -LiteralPath $c.Path) {
        Write-Host "  [OK] $($c.Label) -> $($c.Path)"
    } else {
        throw @"
Missing $($c.Label.Trim()): $($c.Path)
If qBittorrent has never been launched on this machine, start it once
(then quit) so it creates qBittorrent.ini and the BT_backup folder, and
re-run this script.
"@
    }
}

# BT_backup is created on demand by qBittorrent; if it isn't there yet, make it
if (-not (Test-Path -LiteralPath $QBitBackupDir)) {
    Write-Host "  [..] BT_backup directory missing; creating it"
    New-Item -ItemType Directory -Path $QBitBackupDir -Force | Out-Null
    Write-Host "  [OK] qBittorrent BT_backup directory  -> $QBitBackupDir"
} else {
    Write-Host "  [OK] qBittorrent BT_backup directory  -> $QBitBackupDir"
}

# 4. Back up qBittorrent.ini before editing it
$backupPath = "$QBitConfig.bak.$(Get-Date -Format yyyyMMdd-HHmmss)"
Copy-Item -LiteralPath $QBitConfig -Destination $backupPath -Force

Write-Host ""
Write-Host "Backup of qBittorrent.ini was saved to:" -ForegroundColor Yellow
Write-Host "    $backupPath" -ForegroundColor Cyan
Write-Host "If the migration goes wrong, or qBittorrent misbehaves after this,"
Write-Host "fully quit qBittorrent, copy that backup file over the live config:"
Write-Host "    Copy-Item '$backupPath' '$QBitConfig' -Force"
Write-Host "and relaunch qBittorrent. That restores the config to its pre-migration state."
Write-Host "(Note: it does NOT undo the .fastresume files written into BT_backup."
Write-Host " To fully roll back, also delete the BT_backup folder contents while qBittorrent is closed.)"

# 5. Force qBittorrent into Legacy (fastresume) storage mode
Write-Host "`nConfiguring qBittorrent for fastresume storage (ResumeDataStorageType=Legacy)..."
$ini = Get-Content -LiteralPath $QBitConfig
$key = 'Session\ResumeDataStorageType'
$keyEsc = [regex]::Escape($key)

if ($ini -match "^$keyEsc=") {
    $ini = $ini -replace "^$keyEsc=.*", "$key=Legacy"
} elseif ($ini -match '^\[BitTorrent\]') {
    $ini = $ini -replace '(\[BitTorrent\])', "`$1`r`n$key=Legacy"
} else {
    $ini += '', '[BitTorrent]', "$key=Legacy"
}
$ini | Set-Content -LiteralPath $QBitConfig -Encoding UTF8

# 6. Run bt2qbt — save paths come from uTorrent's resume.dat automatically
Write-Host "`nRunning bt2qbt (save paths auto-detected from resume.dat)..."
& $Bt2qbtPath -s $UTorrentDir -d $QBitBackupDir
if ($LASTEXITCODE -ne 0) {
    throw "bt2qbt exited with code $LASTEXITCODE. The qBittorrent.ini backup at '$backupPath' is still available."
}

# 7. Optionally relaunch qBittorrent
if ($LaunchQBitAfter) {
    $qb = Get-Command qbittorrent.exe -ErrorAction SilentlyContinue
    if ($qb) {
        Start-Process $qb.Source
    } else {
        Write-Warning "qbittorrent.exe not on PATH; launch it manually from the Start menu."
    }
}

Write-Host ""
Write-Host "Done. Next steps:" -ForegroundColor Green
Write-Host "  1. Open qBittorrent and confirm your torrent list looks complete."
Write-Host "  2. Right-click any partially-completed torrent -> Force recheck."
Write-Host "  3. Fully-completed torrents need no action; they will resume seeding."
Write-Host ""
Write-Host "Backup file (keep until you've confirmed everything works): $backupPath"
