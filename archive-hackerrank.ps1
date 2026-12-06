$sourceRoot = "$env:APPDATA\Code\User\globalStorage\longhalo1803.hackerrank-native\solutions"
$repoRoot = "C:\Users\anilk\OneDrive\Documents\GitHub\HackerRankSubmissions"

# Find most recently modified solution
$latestFile = Get-ChildItem $sourceRoot -Recurse -File |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $latestFile) {
    Write-Host "No HackerRank solution found."
    exit 1
}

# Determine track from parent folder
$track = $latestFile.Directory.Name

$trackMap = @{
    "algorithms" = "Algorithms"
    "data-structures" = "Data Structures"
    "sql" = "SQL"
    "mathematics" = "Mathematics"
    "artificial-intelligence" = "Artificial Intelligence"
    "distributed-systems" = "Distributed Systems"
    "security" = "Security"
    "tutorials" = "Tutorials"
}

if ($trackMap.ContainsKey($track)) {
    $targetFolder = Join-Path $repoRoot $trackMap[$track]
}
else {
    $targetFolder = Join-Path $repoRoot "General Programming"
}

$targetFile = Join-Path $targetFolder $latestFile.Name

# Duplicate protection
if (Test-Path $targetFile) {

    $sourceHash = (Get-FileHash $latestFile.FullName -Algorithm SHA256).Hash
    $targetHash = (Get-FileHash $targetFile -Algorithm SHA256).Hash

    if ($sourceHash -eq $targetHash) {
        Write-Host ""
        Write-Host "Same solution already archived."
        Write-Host $targetFile
        exit 0
    }

    Write-Host ""
    Write-Host "File exists but contents changed."
    Write-Host "Updating archived version..."
}

Copy-Item $latestFile.FullName $targetFile -Force

Write-Host ""
Write-Host "Archived:"
Write-Host $latestFile.Name
Write-Host "->"
Write-Host $targetFolder
Write-Host ""

$commitMessage = Read-Host "Commit message"

if ([string]::IsNullOrWhiteSpace($commitMessage)) {
    $commitMessage = "Add $($latestFile.BaseName)"
}

Set-Location $repoRoot

git add .

git diff --cached --quiet

if ($LASTEXITCODE -eq 0) {
    Write-Host "Nothing new to commit."
    exit 0
}

git commit -m $commitMessage
git push

Write-Host ""
Write-Host "Done."