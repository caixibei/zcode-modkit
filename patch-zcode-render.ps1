# ZCode render patch v1 (4.2.0) - grayscale AA + GPU rasterization switches
# - Injects three Chromium command-line switches into the main-process bundle
#   (out/main/index.js inside app.asar), immediately after the existing
#   appendSwitch("remote-debugging-port","9229") call:
#     --disable-lcd-text          grayscale antialiasing (drops subpixel LCD AA)
#     --enable-gpu-rasterization  rasterize page content on the GPU
#     --ignore-gpu-blocklist      keep GPU paths enabled on blocklisted drivers
# - The receiver object (the minified app alias, "Q" in 4.2.0) is captured from
#   the anchor with a regex at runtime, so a future build that only renames it
#   still patches correctly; the anchor itself must stay unique.
# - app.asar is FULLY REBUILT (same technique as patch-zcode-boot-animation.ps1):
#   only out/main/index.js changes, every other payload byte is copied verbatim,
#   offsets are recomputed and the rebuilt file is self-checked against untouched
#   sentinel files before it replaces the original.
# - Idempotent via the /*ZCODE-RENDER*/ marker; restore-zcode-render.ps1 removes
#   the injected statements in place. Other asar patches (font / wallpaper /
#   boot animation / draft logo / icon / updates) are preserved: their bytes are
#   copied through untouched, so apply order does not matter.
# - ZCode must be closed: app.asar is opened by the running app.
# - No backup file is written (the reverse is marker-based and exact); the
#   rebuilt asar is verified before the original is replaced.
param(
    [switch]$NoRestart,    # toolbox/testing: do not relaunch ZCode after patching
    [string]$TargetAsar    # advanced/testing: operate on this app.asar instead of the auto-located one (skips the running check)
)
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
try { Remove-Item Env:NODE_OPTIONS -ErrorAction SilentlyContinue } catch {}
$latin1 = [System.Text.Encoding]::GetEncoding(28591)

# marker + injected statement shape (single source of truth for both scripts)
$renderMarker = '/*ZCODE-RENDER*/'
$anchorPattern = '([A-Za-z_$][A-Za-z0-9_$]*)\.commandLine\.appendSwitch\("remote-debugging-port","9229"\)'

function Count-Str([string]$hay, [string]$s) {
    return ([regex]::Matches($hay, [regex]::Escape($s))).Count
}
function Hash-Bytes([byte[]]$b) {
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try { return (($sha.ComputeHash($b) | ForEach-Object { $_.ToString('X2') }) -join '') } finally { $sha.Dispose() }
}
function Test-JsSyntax([string]$js) {
    # Returns @{ ok; exitCode; detail }. A missing node means the gate cannot
    # run at all, reported as ok=true with a note: a machine without node must
    # not block a patch whose anchors were already verified.
    $node = Get-Command node -ErrorAction SilentlyContinue
    if (-not $node) {
        return @{ ok = $true; exitCode = 0; detail = 'node not found on PATH - syntax gate skipped' }
    }
    # out/main/index.js is an ES module (leading import statements), so the
    # temp file must use .mjs for node --check to parse it as ESM.
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ([System.IO.Path]::GetRandomFileName() + '.mjs')
    # $ErrorActionPreference='Stop' turns every stderr line of a native command
    # into a terminating NativeCommandError; keep the raw parser text instead.
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        [System.IO.File]::WriteAllBytes($tmp, $latin1.GetBytes($js))
        $out = & $node.Source --check $tmp 2>&1
        $code = $LASTEXITCODE
        $detail = ($out | ForEach-Object { $_.ToString() }) -join "`r`n"
        return @{ ok = ($code -eq 0); exitCode = $code; detail = $detail }
    } finally {
        $ErrorActionPreference = $prevEap
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    }
}
function Get-NodeVersionText {
    $n = Get-Command node -ErrorAction SilentlyContinue
    if (-not $n) { return 'not found' }
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'SilentlyContinue'
    try {
        $v = (& $n.Source --version 2>$null | Select-Object -First 1)
        if ($v) { return $v }
        return 'version unavailable (this node exits non-zero on --version)'
    } finally { $ErrorActionPreference = $prevEap }
}
function Find-ZCodeDir {
    # toolbox resolves the folder once and passes it down (ZCODE_RESOURCES_DIR)
    if ($env:ZCODE_RESOURCES_DIR -and (Test-Path (Join-Path $env:ZCODE_RESOURCES_DIR 'app.asar'))) { return $env:ZCODE_RESOURCES_DIR }
    # all branches return the resources dir (the folder containing app.asar)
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

# ---- asar primitives (same as patch-zcode-boot-animation.ps1; self-contained by design) ----
function Read-Asar([string]$path) {
    $bytes = [System.IO.File]::ReadAllBytes($path)
    $hdrTotal    = [BitConverter]::ToUInt32($bytes, 4)
    $jsonLen     = [BitConverter]::ToUInt32($bytes, 12)
    $json        = [System.Text.Encoding]::UTF8.GetString($bytes, 16, [int]$jsonLen)
    $header      = $json | ConvertFrom-Json
    return @{
        bytes        = $bytes
        header       = $header
        contentBase  = 8 + [int]$hdrTotal
    }
}

function Get-EntryAndBytes($asar, [string]$relPath) {
    $parts = $relPath -split '/'
    $node = $asar.header
    $last = $parts[-1]
    foreach ($seg in ($parts | Select-Object -First ($parts.Count - 1))) {
        if (-not $node.files -or -not $node.files.PSObject.Properties[$seg]) { return $null }
        $node = $node.files.$seg
    }
    if (-not $node.files -or -not $node.files.PSObject.Properties[$last]) { return $null }
    $file = $node.files.$last
    if ($file.unpacked -or $file.link) { return $null }
    $len = [int]$file.size
    $off = [long]$file.offset
    $bytes = New-Object byte[] $len
    [Array]::Copy($asar.bytes, $asar.contentBase + $off, $bytes, 0, $len)
    return @{ node = $file; bytes = $bytes }
}

# Electron asar integrity: SHA256 of the whole payload (hex) plus SHA256 of
# every 4 MiB block (hex), matching electron/asar's filesystem integrity
# format verified against the 3.16.3 header.
function New-AsarIntegrity([byte[]]$bytes) {
    $blocks = New-Object System.Collections.Generic.List[string]
    $blockSize = 4194304
    for ($off = 0; $off -lt $bytes.Length; $off += $blockSize) {
        $len = [Math]::Min($blockSize, $bytes.Length - $off)
        $chunk = New-Object byte[] $len
        [Array]::Copy($bytes, $off, $chunk, 0, $len)
        [void]$blocks.Add((Hash-Bytes $chunk).ToLowerInvariant())
    }
    return @{
        algorithm = 'SHA256'
        hash      = (Hash-Bytes $bytes).ToLowerInvariant()
        blockSize = $blockSize
        blocks    = $blocks.ToArray()
    }
}

function Write-Asar($asar, [string]$relPath, [byte[]]$newBytes, [string]$outPath) {
    # Walk-Assign2 below rewrites offsets in place, so it must walk a CLONE of
    # the header: a second Write-Asar call on the same $asar (backup rebuild +
    # patch write) would otherwise treat already-shifted offsets as source
    # positions and corrupt every payload file after the replaced one.
    $header = ($asar.header | ConvertTo-Json -Depth 100 -Compress) | ConvertFrom-Json
    $script:zba_rel = $relPath
    $script:zba_new = $newBytes
    $script:zba_cursor = 0L
    $script:zba_map = @{}
    function Walk-Assign2($node, [string]$path) {
        if ($node.PSObject.Properties['files']) {
            foreach ($p in $node.files.PSObject.Properties) {
                $child = if ($path) { $path + '/' + $p.Name } else { $p.Name }
                Walk-Assign2 $p.Value $child
            }
            return
        }
        if ($node.PSObject.Properties['link'] -and $null -ne $node.link) { return }
        if ($node.PSObject.Properties['unpacked'] -and $node.unpacked) { return }
        if (-not ($node.PSObject.Properties['offset'])) { return }
        $script:zba_map[$path] = [long]$node.offset
        $size = [long]$node.size
        $newSize = $size
        if ($path -eq $script:zba_rel) {
            $newSize = [long]$script:zba_new.Length
            $node.size = $newSize
            if ($node.PSObject.Properties['integrity'] -and $null -ne $node.integrity) {
                $node.integrity = New-AsarIntegrity $script:zba_new
            }
        }
        $node.offset = [string]$script:zba_cursor
        $script:zba_cursor += $newSize
    }
    Walk-Assign2 $header ''

    $json      = $header | ConvertTo-Json -Depth 100 -Compress
    $jsonBytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    $padLen        = (4 - ($jsonBytes.Length % 4)) % 4
    $headerBufLen  = 8 + $jsonBytes.Length + $padLen
    $payloadSize   = 4 + $jsonBytes.Length + $padLen

    $ms = New-Object System.IO.MemoryStream
    $bw = New-Object System.IO.BinaryWriter($ms)
    $bw.Write([uint32]4)
    $bw.Write([uint32]$headerBufLen)
    $bw.Write([uint32]$payloadSize)
    $bw.Write([uint32]$jsonBytes.Length)
    $bw.Write($jsonBytes)
    if ($padLen -gt 0) { $bw.Write((New-Object byte[] $padLen)) }

    function Walk-Write($node, [string]$path) {
        if ($node.PSObject.Properties['files']) {
            foreach ($p in $node.files.PSObject.Properties) {
                $child = if ($path) { $path + '/' + $p.Name } else { $p.Name }
                Walk-Write $p.Value $child
            }
            return
        }
        if ($node.PSObject.Properties['link'] -and $null -ne $node.link) { return }
        if ($node.PSObject.Properties['unpacked'] -and $node.unpacked) { return }
        if (-not ($node.PSObject.Properties['offset'])) { return }
        $size = [int]$node.size
        if ($path -eq $script:zba_rel) {
            $bw.Write($script:zba_new)
        } elseif ($size -gt 0) {
            $oldOff = [long]$script:zba_map[$path]
            $srcOff = $asar.contentBase + $oldOff
            $chunk = New-Object byte[] $size
            [Array]::Copy($asar.bytes, $srcOff, $chunk, 0, $size)
            $bw.Write($chunk)
        }
    }
    Walk-Write $header ''
    $bw.Flush()
    [System.IO.File]::WriteAllBytes($outPath, $ms.ToArray())
    $bw.Dispose(); $ms.Dispose()
}

# Re-read the rebuilt asar and compare untouched sentinel files (package.json
# and the renderer entry page) byte-for-byte against the source. Catches a
# shifted-offset rebuild that marker checks cannot see.
function Assert-SentinelsUnchanged([string]$srcPath, $tmpAsar, [string]$tmpPath) {
    $srcCheck = [System.IO.File]::ReadAllBytes($srcPath)
    $hdrTotal2 = [BitConverter]::ToUInt32($srcCheck, 4)
    $jsonLen2 = [BitConverter]::ToUInt32($srcCheck, 12)
    $srcHdr = ([System.Text.Encoding]::UTF8.GetString($srcCheck, 16, [int]$jsonLen2)) | ConvertFrom-Json
    $srcBase = 8 + [int]$hdrTotal2
    foreach ($sentinel in @('package.json', 'out/renderer/index.html')) {
        $n = $srcHdr
        foreach ($s in ($sentinel -split '/')) { $n = $n.files.$s }
        $sLen = [int]$n.size
        $srcBytes = New-Object byte[] $sLen
        [Array]::Copy($srcCheck, $srcBase + [long]$n.offset, $srcBytes, 0, $sLen)
        $t = $tmpAsar.header
        foreach ($s in ($sentinel -split '/')) { $t = $t.files.$s }
        $tLen = [int]$t.size
        $tmpBytes = New-Object byte[] $tLen
        [Array]::Copy($tmpAsar.bytes, $tmpAsar.contentBase + [long]$t.offset, $tmpBytes, 0, $tLen)
        if ($sLen -ne $tLen -or -not [System.Linq.Enumerable]::SequenceEqual([byte[]]$srcBytes, [byte[]]$tmpBytes)) {
            Remove-Item $tmpPath -ErrorAction SilentlyContinue
            throw "rebuilt asar failed self-check (payload sentinel $sentinel differs from source); original untouched."
        }
    }
}

# ================= main =================
$resourcesDir = Find-ZCodeDir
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
$asarPath = Join-Path $resourcesDir 'app.asar'
$zcodeExe = Join-Path (Split-Path $resourcesDir -Parent) 'ZCode.exe'
if (-not (Test-Path $zcodeExe)) { $zcodeExe = $null }
if ($TargetAsar) {
    $asarPath = $TargetAsar
    $zcodeExe = $null
    Write-Host "target (override): $asarPath"
} else {
    Write-Host "target: $asarPath"
}

if (-not $TargetAsar) {
    $procs = Get-Process -Name 'ZCode' -ErrorAction SilentlyContinue
    if ($procs) {
        Write-Host '[X] ZCode is running. Quit it from the tray icon first, then run this script again.' -ForegroundColor Red
        Read-Host 'Press Enter to exit'
        exit 1
    }
}

# 1) read the main-process bundle and classify its state
$asar = Read-Asar $asarPath
$entry = Get-EntryAndBytes $asar 'out/main/index.js'
if (-not $entry) { throw 'out/main/index.js not found in app.asar; version changed? Refusing.' }
$text = $latin1.GetString($entry.bytes)
$markerCount = Count-Str $text $renderMarker
$anchorMatches = [regex]::Matches($text, $anchorPattern)

$isPatchedShape = $false
if ($markerCount -eq 1 -and $anchorMatches.Count -eq 1) {
    # the marker is present: the exact injected block must also be found once
    $recv0 = $anchorMatches[0].Groups[1].Value
    $expected0 = ';' + $recv0 + '.commandLine.appendSwitch("disable-lcd-text");' +
                 $recv0 + '.commandLine.appendSwitch("enable-gpu-rasterization");' +
                 $recv0 + '.commandLine.appendSwitch("ignore-gpu-blocklist");' + $renderMarker
    if ((Count-Str $text $expected0) -eq 1) { $isPatchedShape = $true }
}
if ($markerCount -eq 1 -and $isPatchedShape) {
    Write-Host '[1/3] render patch already present; nothing to patch.'
    if ($NoRestart) {
        Write-Host '[3/3] done (NoRestart: leave ZCode closed).'
    } elseif ($zcodeExe) {
        Start-Process $zcodeExe
        Write-Host '[3/3] ZCode restarted.'
    } else {
        Write-Host '[3/3] done. Start ZCode manually.'
    }
    exit 0
}
if ($markerCount -ne 0) { throw "render marker occurs $markerCount times but the injected block is not the expected shape; refusing." }
if ($anchorMatches.Count -ne 1) {
    throw "main-process appendSwitch anchor occurs $($anchorMatches.Count) times (expected 1); ZCode version changed? Refusing."
}

# 2) inject the three switches right after the remote-debugging switch call
$receiver = $anchorMatches[0].Groups[1].Value
$insert = ';' + $receiver + '.commandLine.appendSwitch("disable-lcd-text");' +
          $receiver + '.commandLine.appendSwitch("enable-gpu-rasterization");' +
          $receiver + '.commandLine.appendSwitch("ignore-gpu-blocklist");' + $renderMarker
$matchEnd = $anchorMatches[0].Index + $anchorMatches[0].Length
$newText = $text.Substring(0, $matchEnd) + $insert + $text.Substring($matchEnd)
Write-Host "[1/3] anchor found (receiver '$receiver'); injecting --disable-lcd-text / --enable-gpu-rasterization / --ignore-gpu-blocklist"

$gate = Test-JsSyntax $newText
if (-not $gate.ok) {
    $origGate = Test-JsSyntax $text
    if ($origGate.ok) {
        Write-Host '[X] patched out/main/index.js failed the JS syntax gate.' -ForegroundColor Red
        ($gate.detail -split "`r?`n") | ForEach-Object { Write-Host ("    " + $_) -ForegroundColor DarkYellow }
        throw 'node --check failed after patch; refusing to write.'
    }
    Write-Host '[!] node cannot parse the pristine out/main/index.js either; skipping the syntax gate.' -ForegroundColor Yellow
    Write-Host ("    node: " + ((Get-Command node -ErrorAction SilentlyContinue).Source) + " (" + (Get-NodeVersionText) + ")") -ForegroundColor Yellow
}

# 3) rebuild the asar, self-check, then replace the original atomically
$newBytes = $latin1.GetBytes($newText)
$tmpAsarPath = "$asarPath.render.tmp"
Write-Asar $asar 'out/main/index.js' $newBytes $tmpAsarPath
$tmpAsar = Read-Asar $tmpAsarPath
Assert-SentinelsUnchanged $asarPath $tmpAsar $tmpAsarPath
$chkEntry = Get-EntryAndBytes $tmpAsar 'out/main/index.js'
$chkText = $latin1.GetString($chkEntry.bytes)
if ((Count-Str $chkText $renderMarker) -ne 1 -or (Count-Str $chkText $insert) -ne 1) {
    Remove-Item $tmpAsarPath -ErrorAction SilentlyContinue
    throw 'rebuilt asar marker check failed; original untouched.'
}
Move-Item -Force $tmpAsarPath $asarPath
Write-Host '[2/3] app.asar rebuilt (out/main/index.js only; other patches preserved).'

if ($NoRestart) {
    Write-Host '[3/3] done (NoRestart: leave ZCode closed).'
} elseif ($zcodeExe) {
    Start-Process $zcodeExe
    Write-Host '[3/3] ZCode restarted.'
} else {
    Write-Host '[3/3] done. Start ZCode manually.'
}
