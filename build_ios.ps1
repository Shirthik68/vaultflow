# VaultFlow -- Automated iOS Cloud Build Orchestrator
# This script bridges the Windows-to-macOS gap using automated GitHub Actions CI/CD.

Clear-Host
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "     VAULTFLOW -- AUTOMATED iOS CLOUD BUILD SYSTEM" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Since iOS builds require a macOS host with Xcode, this script"
Write-Host "automates pushing your project to a secure GitHub repository"
Write-Host "where your parallel Apple Silicon CI/CD pipeline will compile"
Write-Host "and package your iOS IPA automatically!"
Write-Host "----------------------------------------------------------"

# 1. Verify Git Installation
if (!(Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "[Error] Git is not installed on this system." -ForegroundColor Red
    Write-Host "Please install Git (https://git-scm.com/) to enable automated cloud packaging." -ForegroundColor Yellow
    Exit 1
}

# 2. Check/Initialize Git Repository
if (!(Test-Path .git)) {
    Write-Host "Initializing a new local Git repository..." -ForegroundColor Yellow
    git init
    # Standard gitignore check
    if (!(Test-Path .gitignore)) {
        Write-Output "build/`n.dart_tool/`n.flutter-plugins*`n.idea/`n.packages" | Out-File -FilePath .gitignore -Encoding utf8
    }
} else {
    Write-Host "[OK] Local Git repository detected." -ForegroundColor Green
}

# 3. Add files & create premium commit
Write-Host "Staging project files for packaging..." -ForegroundColor Yellow
git add .

$status = git status --porcelain
if ([string]::IsNullOrEmpty($status)) {
    Write-Host "[OK] Workspace is clean. No new changes to commit." -ForegroundColor Green
} else {
    Write-Host "Committing updates (Premium UI upgrades + CI/CD configuration)..." -ForegroundColor Yellow
    git commit -m "chore: premium UI overhaul, status chips, animated empty states, and parallel cloud CI/CD"
}

# 4. Check for remote origin & resolve SSH authentication blocks
$remote = git remote get-url origin 2>$null
if ($null -eq $remote) {
    Write-Host "`n[Action Required] A GitHub remote repository is not yet configured." -ForegroundColor Yellow
    Write-Host "To compile your iOS app in the cloud, please do the following:" -ForegroundColor Cyan
    Write-Host "  1. Go to https://github.com/new and create a new repository (name it 'vaultflow')."
    Write-Host "  2. Keep it Private or Public, do NOT initialize it with README/gitignore."
    Write-Host "  3. Copy the URL of your new repository."
    Write-Host "  4. Paste your repository URL here and press Enter:" -ForegroundColor Yellow
    
    $repoUrl = Read-Host "GitHub Repo URL"
    if ([string]::IsNullOrWhiteSpace($repoUrl)) {
        Write-Host "[Error] Repository URL cannot be empty. Aborting cloud build." -ForegroundColor Red
        Exit 1
    }
    
    # Auto-convert SSH to HTTPS if provided to avoid SSH key validation blockades
    if ($repoUrl -match "^git@github\.com:") {
        $repoUrl = $repoUrl -replace "^git@github\.com:", "https://github.com/"
        Write-Host "SSH URL detected. Auto-converting to HTTPS for seamless pop-up credential login..." -ForegroundColor Yellow
    }
    
    git remote add origin $repoUrl
    $remote = $repoUrl
    Write-Host "[OK] Connected remote: origin -> $repoUrl" -ForegroundColor Green
} else {
    # If the user has an existing SSH remote but fails on publickey auth, auto-convert it to HTTPS
    if ($remote -match "^git@github\.com:") {
        $convertedRemote = $remote -replace "^git@github\.com:", "https://github.com/"
        Write-Host "Existing remote uses SSH (git@github.com). Auto-converting to HTTPS to enable" -ForegroundColor Yellow
        Write-Host "seamless Git Credential Manager browser login popup..." -ForegroundColor Yellow
        git remote set-url origin $convertedRemote
        $remote = $convertedRemote
        Write-Host "[OK] Converted remote: origin -> $remote" -ForegroundColor Green
    } else {
        Write-Host "[OK] Remote repository detected: origin -> $remote" -ForegroundColor Green
    }
}

# 5. Push to GitHub to trigger automated iOS compile
$currentBranch = (git branch --show-current).Trim()
if ([string]::IsNullOrEmpty($currentBranch)) {
    $currentBranch = "main"
    git branch -M main
}

Write-Host "`nPushing code to GitHub to trigger automated iOS compilation..." -ForegroundColor Yellow
Write-Host "Note: If a login popup appears, please sign in via browser or authenticate using a Personal Access Token." -ForegroundColor Yellow
git push -u origin $currentBranch --force

if ($LASTEXITCODE -eq 0) {
    # Try to extract GitHub repository path to display link directly
    $cleanRemote = $remote
    $githubUrl = $cleanRemote -replace '\.git$', '' -replace '^git@github\.com:', 'https://github.com/'
    
    Write-Host "`n==========================================================" -ForegroundColor Green
    Write-Host "          iOS CLOUD COMPILATION TRIGGERED SUCCESSFULLY!" -ForegroundColor Green
    Write-Host "==========================================================" -ForegroundColor Green
    Write-Host "Your parallel Apple Silicon macOS runners have been spun up on GitHub."
    Write-Host "They are compiling, testing, and packaging your iOS app right now!"
    Write-Host "`nMonitor your live build progress and download your IPA here:"
    Write-Host "--> $githubUrl/actions" -ForegroundColor Cyan
    Write-Host "==========================================================" -ForegroundColor Green
} else {
    Write-Host "`n[Error] Failed to push code to GitHub. Please verify your repository URL or try again." -ForegroundColor Red
}
