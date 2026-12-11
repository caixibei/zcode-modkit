# ZCode Patch Toolbox (v1, portable) - unified menu for all patch/restore tasks
# - Lists the 11 patches (apply) and 11 restores as a picklist; the user selects
#   ONE OR MANY tasks (e.g. "1 3" or "1,3"), they run in ascending order.
# - ZCode running-check happens ONCE up front; ZCode (if found) is restarted
#   ONCE at the end when any selected task actually patched something.
# - Each task shells out to the existing single-purpose script with -NoRestart,
#   so behavior, backups and state detection stay identical to the standalone
#   .bat entries (those keep working unchanged).
# - Interactive inputs (wallpaper photo / veil selection, gear image veil,
#   manual install dir) still come from the underlying scripts; run tasks one
#   at a time if you prefer. Exits automatically when done; pauses only on errors.
# Save as UTF-8 WITHOUT BOM
param(
    [string]$PsExe = 'powershell',   # host used to run the sub scripts
    [ValidateRange(1, 100)]
    [int]$RefreshTurns = 3  # title patch [2]: re-title after every N successful turns
)
$ErrorActionPreference = 'Continue'
# Clear NODE_OPTIONS from this process so the ZCode.exe we (re)start never
# inherits unsupported flags (packaged Electron apps print a startup ERROR for
# e.g. --max-old-space-size); the machine/user registry value is NOT touched.
try { Remove-Item Env:NODE_OPTIONS -ErrorAction SilentlyContinue } catch {}
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

$tasks = @(
    [pscustomobject]@{ Id = '1'; Kind = 'patch';   Label = 'UI font patch';            Script = 'patch-zcode-font.ps1' },
    [pscustomobject]@{ Id = '2'; Kind = 'patch';   Label = 'session title: task-type prefix + refresh (3.18.2 / 4.0.0 / 4.1.2 / 4.2.0, default 3 turns)'; Script = 'patch-zcode-title-lastturn.ps1' },
    [pscustomobject]@{ Id = '3'; Kind = 'patch';   Label = 'wallpaper patch';          Script = 'patch-zcode-wallpaper.ps1' },
    [pscustomobject]@{ Id = '4'; Kind = 'patch';   Label = 'disable update checks';    Script = 'patch-zcode-updates.ps1' },
    [pscustomobject]@{ Id = '5'; Kind = 'patch';   Label = 'Shanghai timezone fix';    Script = 'patch-zcode-timezone.ps1' },
    [pscustomobject]@{ Id = '6'; Kind = 'patch';   Label = 'keep usage history (obsolete on 3.18.2+: no-op)'; Script = 'patch-zcode-usage.ps1' },
    [pscustomobject]@{ Id = '7'; Kind = 'patch';   Label = 'gear wallpaper (thought-level switch)'; Script = 'patch-zcode-wallpaper-gear.ps1' },
    [pscustomobject]@{ Id = '8'; Kind = 'patch';   Label = 'boot animation (intro video on launch)'; Script = 'patch-zcode-boot-animation.ps1' },
    [pscustomobject]@{ Id = '9'; Kind = 'patch';   Label = 'empty-draft watermark text (replaces the big Z)'; Script = 'patch-zcode-draft-logo.ps1' },
    [pscustomobject]@{ Id = '10'; Kind = 'patch';  Label = 'app icon (tray + taskbar + about + sidebar + shortcuts)'; Script = 'patch-zcode-icon.ps1' },
    [pscustomobject]@{ Id = '11'; Kind = 'patch';  Label = 'render: grayscale AA (--disable-lcd-text) + GPU rasterization'; Script = 'patch-zcode-render.ps1' },
    [pscustomobject]@{ Id = '12'; Kind = 'restore'; Label = 'restore render switches';  Script = 'restore-zcode-render.ps1' },
    [pscustomobject]@{ Id = '13'; Kind = 'restore'; Label = 'restore font';            Script = 'restore-zcode-font.ps1' },
    [pscustomobject]@{ Id = '14'; Kind = 'restore'; Label = 'restore title prefix + refresh'; Script = 'restore-zcode-title-lastturn.ps1' },
    [pscustomobject]@{ Id = '15'; Kind = 'restore'; Label = 'restore wallpaper';       Script = 'restore-zcode-wallpaper.ps1' },
    [pscustomobject]@{ Id = '16'; Kind = 'restore'; Label = 're-enable update checks'; Script = 'restore-zcode-updates.ps1' },
    [pscustomobject]@{ Id = '17'; Kind = 'restore'; Label = 'restore timezone setting'; Script = 'restore-zcode-timezone.ps1' },
    [pscustomobject]@{ Id = '18'; Kind = 'restore'; Label = 'restore 30d usage prune'; Script = 'restore-zcode-usage.ps1' },
    [pscustomobject]@{ Id = '19'; Kind = 'restore'; Label = 'restore gear wallpaper';  Script = 'restore-zcode-wallpaper-gear.ps1' },
    [pscustomobject]@{ Id = '20'; Kind = 'restore'; Label = 'restore boot animation';  Script = 'restore-zcode-boot-animation.ps1' },
    [pscustomobject]@{ Id = '21'; Kind = 'restore'; Label = 'restore draft watermark (big Z)'; Script = 'restore-zcode-draft-logo.ps1' },
    [pscustomobject]@{ Id = '22'; Kind = 'restore'; Label = 'restore original app icon'; Script = 'restore-zcode-icon.ps1' }
)

function Show-Menu {
    Write-Host ''
    Write-Host '===== ZCode Patch Toolbox =====' -ForegroundColor Cyan
    Write-Host '  apply patches:' -ForegroundColor Gray
    foreach ($t in ($tasks | Where-Object { $_.Kind -eq 'patch' })) {
        Write-Host ("  [{0}] {1}" -f $t.Id, $t.Label)
    }
    Write-Host '  restore:' -ForegroundColor Gray
    foreach ($t in ($tasks | Where-Object { $_.Kind -eq 'restore' })) {
        Write-Host ("  [{0}] {1}" -f $t.Id, $t.Label)
    }
    Write-Host '  [0] exit'
}

function Get-ZCodeExePath {
    try {
        $p = Get-Process -Name 'ZCode' -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1
        if ($p) { return $p.Path }
    } catch {}
    $candidates = @('D:\installer\zcode\ZCode.exe', "$env:LOCALAPPDATA\Programs\zcode\ZCode.exe", "$env:ProgramFiles\zcode\ZCode.exe")
    foreach ($c in $candidates) {
        if (Test-Path $c) { return $c }
    }
    return $null
}

# 0) ZCode must not be running while we patch (single check covers all tasks)
$zcodeExe = Get-ZCodeExePath
$procs = Get-Process -Name 'ZCode' -ErrorAction SilentlyContinue
if ($procs) {
    Write-Host '[X] ZCode is running, app.asar / zcode.cjs are locked.' -ForegroundColor Red
    Write-Host '    Quit ZCode first (right-click tray icon -> Quit; clicking X may only minimize to tray).' -ForegroundColor Yellow
    Read-Host 'Press Enter to exit'
    exit 1
}

# 0b) resolve the install path ONCE and hand it to every child script through
#     ZCODE_RESOURCES_DIR; without this each selected task re-detected (and, when
#     detection failed, re-asked) for the same resources folder.
function Get-ZCodeResourcesDir {
    try {
        $p = Get-Process -Name 'ZCode' -ErrorAction SilentlyContinue | Where-Object Path | Select-Object -First 1
        if ($p) {
            $cand = Join-Path (Split-Path $p.Path -Parent) 'resources\app.asar'
            if (Test-Path $cand) { return (Split-Path $cand -Parent) }
        }
    } catch {}
    $keys = @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
              'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*')
    foreach ($k in $keys) {
        try {
            $hit = Get-ItemProperty $k -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like '*ZCode*' -and $_.InstallLocation } | Select-Object -First 1
            if ($hit) {
                $cand = Join-Path $hit.InstallLocation 'resources\app.asar'
                if (Test-Path $cand) { return (Split-Path $cand -Parent) }
            }
        } catch {}
    }
    $candidates = @('D:\installer\zcode', "$env:LOCALAPPDATA\Programs\zcode", "$env:ProgramFiles\zcode", "${env:ProgramFiles(x86)}\zcode")
    foreach ($d in $candidates) {
        try {
            if (-not (Test-Path $d)) { continue }
            $cand = Join-Path $d 'resources\app.asar'
            if (Test-Path $cand) { return (Split-Path $cand -Parent) }
        } catch { continue }
    }
    return $null
}
$resourcesDir = Get-ZCodeResourcesDir
if (-not $resourcesDir) {
    Write-Host '[?] Could not auto-locate ZCode. Example: D:\installer\zcode\resources' -ForegroundColor Yellow
    $manual = Read-Host 'Enter the folder that contains app.asar (resources dir)'
    if (-not $manual -or -not (Test-Path (Join-Path $manual 'app.asar'))) {
        Write-Host "[X] app.asar not found under: $manual" -ForegroundColor Red
        Read-Host 'Press Enter to exit'
        exit 1
    }
    $resourcesDir = $manual
}
$env:ZCODE_RESOURCES_DIR = $resourcesDir
$env:ZCODE_INSTALL_DIR = Split-Path $resourcesDir -Parent
Write-Host ("resources: " + $resourcesDir) -ForegroundColor DarkGray

Show-Menu
$sel = Read-Host 'select task number(s), separated by space or comma (e.g. 1 3 or 1,3,4)'
if ($sel -eq '0' -or -not $sel) { exit 0 }

$ids = $sel -split '[\s,;]+' | Where-Object { $_ -ne '' }
$chosen = @()
foreach ($id in $ids) {
    $hit = $tasks | Where-Object { $_.Id -eq $id } | Select-Object -First 1
    if (-not $hit) {
        Write-Host "[X] invalid selection: $id" -ForegroundColor Red
        Read-Host 'Press Enter to exit'
        exit 1
    }
    $chosen += $hit
}
# de-duplicate while preserving ascending order (numeric: 2-digit ids like
# 10-14 must sort after single-digit ones, not between 1 and 2)
$chosen = $chosen | Sort-Object { [int]$_.Id } -Unique

Write-Host ''
Write-Host 'will run:' -ForegroundColor Cyan
foreach ($t in $chosen) { Write-Host ("  [{0}] {1} ({2})" -f $t.Id, $t.Label, $t.Script) }
# interactive override for the title-refresh cadence (same pattern as the
# wallpaper veil prompt): only asked when task [2] is selected and the value
# was not already given on the command line
$hasTitleTask = ($chosen | Where-Object { $_.Script -eq 'patch-zcode-title-lastturn.ps1' }) -ne $null
$refreshTurnsFromCmd = $PSBoundParameters.ContainsKey('RefreshTurns')
if ($hasTitleTask -and -not $refreshTurnsFromCmd) {
    Write-Host ''
    Write-Host ("title re-title cadence: re-title after every N successful turns [current: {0}]" -f $RefreshTurns)
    $rt = Read-Host 'N (Enter keeps the current value)'
    if ($rt -match '^\d+$' -and [int]$rt -ge 1 -and [int]$rt -le 100) { $RefreshTurns = [int]$rt }
}
$confirm = Read-Host 'continue? [Y/n]'
if ($confirm -match '^[nN]') { exit 0 }

# 1) run each selected task with -NoRestart; abort the batch on the first hard failure
$failed = $false
$i = 0
foreach ($t in $chosen) {
    $i++
    Write-Host ''
    Write-Host ("===== task {0}/{1}: [{2}] {3} =====" -f $i, $chosen.Count, $t.Id, $t.Label) -ForegroundColor Cyan
    # only the title patch accepts -RefreshTurns; the other scripts have no
    # such parameter and must not receive it
    $scriptArgs = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot $t.Script), '-NoRestart')
    if ($t.Script -eq 'patch-zcode-title-lastturn.ps1') { $scriptArgs += @('-RefreshTurns', $RefreshTurns) }
    & $PsExe @scriptArgs
    if ($LASTEXITCODE -ne 0) {
        Write-Host ("[X] task [{0}] {1} exited with code {2}; batch stopped." -f $t.Id, $t.Label, $LASTEXITCODE) -ForegroundColor Red
        $failed = $true
        break
    }
}

# 2) restart ZCode once when anything actually ran
if (-not $failed) {
    Write-Host ''
    if ($zcodeExe) {
        Start-Process $zcodeExe
        Write-Host 'All selected tasks done. ZCode restarted.'
    } else {
        Write-Host 'All selected tasks done. Start ZCode manually.'
    }
} else {
    Write-Host 'Batch stopped early. Fix the failing task, then re-run the toolbox (done tasks keep their state).'
}
Read-Host 'Press Enter to exit'
