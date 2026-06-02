param(
    [string]$RepoName = "",
    [string]$RepoUrl = ""
)

Set-Location -Path $PSScriptRoot

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "git is not installed or not on PATH. Install Git and retry."
    exit 1
}

# Ensure there is at least one commit
$hasCommit = & git rev-parse --verify HEAD 2>$null
if ($LASTEXITCODE -ne 0) {
    git add .
    git commit -m "Initial commit"
}

if (Get-Command gh -ErrorAction SilentlyContinue) {
    if (-not $RepoName) {
        $RepoName = Read-Host "Enter new GitHub repo name (leave empty to use folder name)"
    }
    if (-not $RepoName) { $RepoName = Split-Path -Leaf (Get-Location) }
    Write-Output "Creating GitHub repo '$RepoName' using gh..."
    gh repo create $RepoName --public --source=. --remote=origin --push
    if ($LASTEXITCODE -eq 0) { Write-Output "Pushed to https://github.com/$(gh repo view --json nameWithOwner -q .nameWithOwner)" }
    exit $LASTEXITCODE
}

if (-not $RepoUrl) {
    $RepoUrl = Read-Host "Enter the repository HTTPS URL (e.g. https://github.com/you/repo.git)"
}

if (-not $RepoUrl) {
    Write-Error "No repository URL provided. Aborting."
    exit 1
}

git remote remove origin 2>$null
git remote add origin $RepoUrl
git push -u origin main
