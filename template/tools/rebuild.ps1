# Builds a test place from this folder and opens it in its own Roblox Studio window.
#   powershell -File tools/rebuild.ps1 shop-window
# The place is build-<name>.rbxl in the project's top folder. Each piece of work uses its own name,
# so two pieces of work never share a test place. Finish with:
#   powershell -File tools/studio.ps1 done build-<name>.rbxl
param([Parameter(Mandatory = $true)][string]$Name)

if ($Name -notmatch '^[a-z0-9-]+$') {
    Write-Output "The name may hold only a-z, 0-9 and -: $Name"
    exit 1
}
$place = "build-$Name.rbxl"
# The test place also gets the Studio-only layout audit (tools/LayoutCheck.luau) as
# ReplicatedStorage.LayoutCheck. It is added to a copy of the project file that is deleted after the
# build, so the game's own project, and the published game, never hold it.
$project = "default.project.json"
$testProject = "build-$Name.project.json"
if (Test-Path "tools/LayoutCheck.luau") {
    try {
        $json = Get-Content $project -Raw -Encoding UTF8 | ConvertFrom-Json
        if (-not $json.tree.PSObject.Properties["ReplicatedStorage"]) {
            $json.tree | Add-Member -NotePropertyName ReplicatedStorage -NotePropertyValue ([pscustomobject]@{ '$className' = "ReplicatedStorage" })
        }
        $json.tree.ReplicatedStorage | Add-Member -Force -NotePropertyName LayoutCheck -NotePropertyValue ([pscustomobject]@{ '$path' = "tools/LayoutCheck.luau" })
        [System.IO.File]::WriteAllText((Join-Path (Get-Location).Path $testProject), ($json | ConvertTo-Json -Depth 100))
        $project = $testProject
    } catch {
        Write-Output "LayoutCheck was not added to the test place: $($_.Exception.Message)"
    }
}
rojo build $project -o $place
$built = $LASTEXITCODE
Remove-Item $testProject -ErrorAction SilentlyContinue
if ($built -ne 0) { exit $built }
powershell -File tools/studio.ps1 open $place
