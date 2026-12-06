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
    "algorithms"             = "Algorithms"
    "data-structures"        = "Data Structures"
    "sql"                    = "SQL"
    "mathematics"            = "Mathematics"
    "artificial-intelligence"= "Artificial Intelligence"
    "distributed-systems"    = "Distributed Systems"
    "security"               = "Security"
    "tutorials"              = "Tutorials"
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

# Generate default commit message from filename
$problemName = $latestFile.BaseName

# Remove common language suffixes
$problemName = $problemName `
    -replace '-python3$','' `
    -replace '-python$','' `
    -replace '-java$','' `
    -replace '-cpp$','' `
    -replace '-c$','' `
    -replace '-javascript$',''

# Convert kebab-case to title case
$prettyName = ($problemName -split '-') | ForEach-Object {
    if ($_.Length -gt 0) {
        $_.Substring(0,1).ToUpper() + $_.Substring(1)
    }
}

$defaultMessage = ($prettyName -join ' ')

$userMessage = Read-Host "Commit message [$defaultMessage]"

if ([string]::IsNullOrWhiteSpace($userMessage)) {
    $commitMessage = $defaultMessage
}
else {
    $commitMessage = $userMessage
}

Set-Location $repoRoot

git add .

gitached --quiet

if ($LASTEXITCODE -eq 0) {
    Write-Host "Nothing new to commit."
    exit 0
}

git commit -m $commitMessage
git push

Write-Host ""
Write-Host "Done."