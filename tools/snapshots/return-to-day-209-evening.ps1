# Returns Bohemian Paris to the saved version "snapshot/day-209-evening" (21 Dec 2026, evening, day 209:
# v3.5.0 plus the evening's work: 21 Gallery works with encores and mouse play, second decisions in
# seven later chapters; 6529 tests green).
#
#   .\return-to-day-209-evening.ps1          switch C:\dev\bohemian-paris to this version
#   .\return-to-day-209-evening.ps1 -Copy    put this version in its own folder instead,
#                                            C:\dev\bohemian-paris-day-209, leaving your project alone
#
# It takes the branch from GitHub, or from the local bundle if GitHub can't be reached.
# To go back to normal work afterwards:  git checkout develop
param([switch]$Copy)

$Branch = "snapshot/day-209-evening"
$Repo   = "C:\dev\bohemian-paris"
$Bundle = "C:\dev\bohemian-paris-backups\bohemian-paris-snapshot-day-209-evening.bundle"
$Url    = "https://github.com/griffinrogersilver/laboheme.git"

if ($Copy) {
    $Dest = "C:\dev\bohemian-paris-day-209"
    if (Test-Path $Dest) { Write-Host "$Dest already exists: delete or rename it first."; exit 1 }
    git clone --branch $Branch $Url $Dest
    if ($LASTEXITCODE -ne 0) {
        Write-Host "GitHub didn't answer; using the local bundle."
        git clone --branch $Branch $Bundle $Dest
    }
    if ($LASTEXITCODE -eq 0) { Write-Host "Done: open $Dest\project.godot in Godot." }
    exit $LASTEXITCODE
}

Set-Location $Repo
if (git status --porcelain --untracked-files=no) {
    Write-Host "There are unsaved changes in $Repo. Commit or stash them first, or use -Copy."
    exit 1
}
git fetch origin "+${Branch}:refs/remotes/origin/${Branch}"
if ($LASTEXITCODE -eq 0) {
    git checkout -B $Branch "origin/$Branch"
} else {
    Write-Host "GitHub didn't answer; using the local bundle."
    git fetch $Bundle "+${Branch}:refs/snapshots/${Branch}"
    if ($LASTEXITCODE -ne 0) { Write-Host "No bundle at $Bundle either."; exit 1 }
    git checkout -B $Branch "refs/snapshots/$Branch"
}
if ($LASTEXITCODE -eq 0) { Write-Host "The project is now on $Branch. Back to normal work: git checkout develop" }
