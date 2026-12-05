# Opens a place file built from the repo in its own Roblox Studio window, closing the window that had
# the same file open before, and returns once the place has loaded. The Studio MCP then lists it by its
# file name. Do not add a sleep after it.
#   powershell -File tools/studio.ps1 open build-test.rbxl
#   powershell -File tools/studio.ps1 close build-test.rbxl
#   powershell -File tools/studio.ps1 done build-test.rbxl   (close the window AND delete the test place)
# `done` is what the studio-cleanup hook runs when Claude finishes a reply, for each test place that
# session built or opened (owner, 2026-11-27). It deletes only a test place: a file named
# build-<work>.rbxl(x) in the repo's top folder that git does not track. The owner's main place is the
# synced cloud place, whose window title is its name and never a file path, so no action here can
# close or delete it.
param(
    [Parameter(Mandatory = $true)][ValidateSet("open", "close", "done")][string]$Action,
    [Parameter(Mandatory = $true)][string]$Place
)

$full = [System.IO.Path]::GetFullPath((Join-Path (Get-Location).Path $Place))
$name = [System.IO.Path]::GetFileName($full)

if ($Action -eq "done") {
    $root = (Get-Location).Path.TrimEnd('\')
    $folder = [System.IO.Path]::GetDirectoryName($full).TrimEnd('\')
    if ($name -notmatch '^build-[A-Za-z0-9_.-]+\.rbxlx?$') {
        Write-Output "REFUSED: $name is not a test place (only build-<work>.rbxl is deleted)"
        exit 1
    }
    if ($folder -ne $root) {
        Write-Output "REFUSED: $full is not in the repo's top folder $root"
        exit 1
    }
    git ls-files --error-unmatch -- $name 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Output "REFUSED: $name is tracked by git, so it is not a throwaway test place"
        exit 1
    }
}

# A Studio window's title is the full path of the place it has open, then " - Roblox Studio".
# The whole path is matched (case does not matter), so another game's build.rbxl is left alone.
$open = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue |
    Where-Object { $_.MainWindowTitle -eq "$full - Roblox Studio" }
foreach ($process in $open) {
    Stop-Process -Id $process.Id -Force
}
if ($open) {
    Start-Sleep -Seconds 3
    # Studio leaves a lock file behind when it is stopped this way.
    Remove-Item "$full.lock" -ErrorAction SilentlyContinue
}

if ($Action -eq "open") {
    # Waits until the place has loaded, so no sleep is needed after this: the window's title shows the
    # place (about 4 s), then Studio's CPU use settles once loading is done (about 13 s in all, measured
    # 2026-11-24; the Studio MCP listed the place by then). A fixed `sleep 45` here cost 20 min a round.
    Start-Process $full
    $clock = [System.Diagnostics.Stopwatch]::StartNew()
    $limit = 90
    $studio = $null
    while (-not $studio -and $clock.Elapsed.TotalSeconds -lt $limit) {
        Start-Sleep -Milliseconds 250
        $studio = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowTitle -eq "$full - Roblox Studio" } | Select-Object -First 1
    }
    if (-not $studio) {
        Write-Output "STUDIO FAIL: no window showed $name within $limit s"
        exit 1
    }
    # Settled: two seconds in a row using under half a core.
    $quiet = 0
    $before = $studio.CPU
    while ($quiet -lt 2 -and $clock.Elapsed.TotalSeconds -lt $limit) {
        Start-Sleep -Seconds 1
        $studio.Refresh()
        if ($studio.HasExited) {
            Write-Output "STUDIO FAIL: the window for $name closed while loading"
            exit 1
        }
        $quiet = if (($studio.CPU - $before) -lt 0.5) { $quiet + 1 } else { 0 }
        $before = $studio.CPU
    }
    $seconds = [math]::Round($clock.Elapsed.TotalSeconds)
    if ($quiet -lt 2) {
        Write-Output "opened $name; still busy after $seconds s: list_roblox_studios until it shows"
    } else {
        Write-Output "opened $name, loaded in $seconds s: call list_roblox_studios now, no sleep needed"
    }
} elseif ($Action -eq "done") {
    Remove-Item -LiteralPath $full -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath "$full.lock" -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $full) {
        Write-Output "closed $name but could not delete it"
        exit 1
    }
    Write-Output "closed and deleted $name"
} else {
    Write-Output "closed $name"
}
