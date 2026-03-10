# SQL Query ChatBot - Git Repository Initialization Script (Windows)
# Customized for: sureshtn19-hub/angularchatbot
# Repository: https://github.com/sureshtn19-hub/angularchatbot.git

# Configuration (Pre-filled for you)
$repoUrl = "https://github.com/sureshtn19-hub/angularchatbot.git"
$repoName = "angularchatbot"
$githubUser = "sureshtn19-hub"

# Color functions
function Write-Header {
    param([string]$Message)
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║  $Message" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ $Message" -ForegroundColor Cyan
}

# Start
Clear-Host
Write-Header "SQL Query ChatBot - Git Push to Your Repository"
Write-Host ""
Write-Host "Repository: $repoUrl" -ForegroundColor Cyan
Write-Host "Owner: $githubUser" -ForegroundColor Cyan
Write-Host ""

# Check if Git is installed
Write-Host "Checking Git installation..."
try {
    $gitVersion = git --version
    Write-Success "Git is installed ($gitVersion)"
}
catch {
    Write-Error-Custom "Git is not installed or not in PATH"
    Write-Host "Please install Git from: https://git-scm.com/downloads" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Get current directory
$currentDir = Get-Location
Write-Info "Current directory: $currentDir"

# Check if already a git repo
if (Test-Path ".\.git") {
    Write-Warning "This folder is already a Git repository"
    $reinitOption = Read-Host "Do you want to reinitialize? (y/n)"
    if ($reinitOption -eq "y") {
        Remove-Item -Recurse -Force ".\.git"
        Write-Success "Old repository removed"
    }
    else {
        Write-Warning "Skipping reinitialization"
        Write-Host ""
    }
}

# Check for Git configuration
Write-Host ""
Write-Info "Checking Git configuration..."

$gitUser = git config --global user.name
$gitEmail = git config --global user.email

if ([string]::IsNullOrWhiteSpace($gitUser) -or [string]::IsNullOrWhiteSpace($gitEmail)) {
    Write-Warning "Git user not configured globally"
    Write-Host ""
    
    if ([string]::IsNullOrWhiteSpace($gitUser)) {
        $gitUser = Read-Host "Enter your Git user name"
        git config --global user.name $gitUser
    }
    
    if ([string]::IsNullOrWhiteSpace($gitEmail)) {
        $gitEmail = Read-Host "Enter your Git email"
        git config --global user.email $gitEmail
    }
    
    Write-Success "Git configured: $gitUser <$gitEmail>"
}
else {
    Write-Success "Git user: $gitUser <$gitEmail>"
}

Write-Host ""

# Initialize repository
Write-Info "Initializing local Git repository..."

if (Test-Path ".\.git") {
    Write-Warning "Repository already initialized"
}
else {
    git init
    Write-Success "Local Git repository initialized"
}

# Configure remote
Write-Host ""
Write-Info "Configuring remote repository..."

try {
    $existingUrl = git remote get-url origin 2>$null
    if ($null -ne $existingUrl) {
        if ($existingUrl -ne $repoUrl) {
            Write-Warning "Different remote exists: $existingUrl"
            git remote remove origin
            git remote add origin $repoUrl
            Write-Success "Remote updated to: $repoUrl"
        }
        else {
            Write-Success "Remote already configured correctly"
        }
    }
}
catch {
    git remote add origin $repoUrl
    Write-Success "Remote configured: $repoUrl"
}

Write-Host ""
Write-Info "Remote configuration:"
git remote -v

# Configure credential helper
Write-Host ""
Write-Info "Configuring credential helper..."
git config --global credential.helper wincred
Write-Success "Credential helper configured (Windows Credential Manager)"
Write-Warning "You will be prompted for your GitHub credentials (use Personal Access Token as password)"

# Stage all files
Write-Host ""
Write-Info "Staging all files..."
git add .
$stagedFiles = git diff --cached --name-only
$stagedCount = ($stagedFiles | Measure-Object -Line).Lines
Write-Success "Staged $stagedCount files"

# Show what's being staged
Write-Host ""
Write-Info "Files to be committed:"
if ($stagedCount -gt 0) {
    $stagedFiles | Select-Object -First 15 | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
    if ($stagedCount -gt 15) {
        Write-Host "  ... and $($stagedCount - 15) more files" -ForegroundColor Gray
    }
}

# Create commit
Write-Host ""
Write-Info "Creating commit..."

$commitMessage = @"
Initial commit: SQL Query ChatBot

- Angular 16 chatbot frontend with modern UI
- .NET 4.5 Web API backend
- OpenAI GPT-4 integration for SQL generation
- Oracle database support
- Production-ready with logging and security
- Complete documentation included
"@

git commit -m $commitMessage
Write-Success "Commit created"

Write-Host ""
Write-Info "Commit details:"
git log -1 --oneline

# Final confirmation
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host "READY TO PUSH" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host ""
Write-Info "Repository: $repoUrl"
Write-Info "Branch: main"
Write-Info "Files: $stagedCount"
Write-Info "Commit: Initial commit: SQL Query ChatBot"
Write-Host ""

$proceedPush = Read-Host "Proceed with push? (y/n)"

if ($proceedPush -ne "y") {
    Write-Warning "Push cancelled"
    Write-Host ""
    Write-Host "Your repository is ready. To push later, run:" -ForegroundColor Gray
    Write-Host "  git push -u origin main" -ForegroundColor Gray
    Write-Host ""
    exit 0
}

# Push to repository
Write-Host ""
Write-Info "Pushing to GitHub..."
Write-Host "You will be prompted for credentials." -ForegroundColor Yellow
Write-Host "Use your GitHub Personal Access Token as the password." -ForegroundColor Yellow
Write-Host ""

$pushSuccess = $false
try {
    git push -u origin main
    $pushSuccess = $true
}
catch {
    $pushSuccess = $false
}

if ($pushSuccess -or ($LASTEXITCODE -eq 0)) {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║  ✅ PUSH COMPLETED SUCCESSFULLY!                         ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    
    Write-Success "Your code is now on GitHub!"
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Yellow
    Write-Host "  1. Visit your repository:" -ForegroundColor White
    Write-Host "     $repoUrl" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  2. Verify all files are there" -ForegroundColor White
    Write-Host ""
    Write-Host "  3. Clone on another machine:" -ForegroundColor White
    Write-Host "     git clone $repoUrl" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  4. Install dependencies:" -ForegroundColor White
    Write-Host "     cd angularchatbot" -ForegroundColor Gray
    Write-Host "     npm install" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  5. Read the documentation:" -ForegroundColor White
    Write-Host "     - README.md" -ForegroundColor Gray
    Write-Host "     - SETUP_GUIDE.md" -ForegroundColor Gray
    Write-Host "     - API_DOCUMENTATION.md" -ForegroundColor Gray
    Write-Host ""
    
    # Display helpful Git commands
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "NEXT GIT COMMANDS" -ForegroundColor Cyan
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Pull latest changes:" -ForegroundColor Yellow
    Write-Host "  git pull origin main" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Create a feature branch:" -ForegroundColor Yellow
    Write-Host "  git checkout -b feature/your-feature-name" -ForegroundColor Gray
    Write-Host ""
    Write-Host "Push feature branch:" -ForegroundColor Yellow
    Write-Host "  git push origin feature/your-feature-name" -ForegroundColor Gray
    Write-Host ""
    Write-Host "See commit history:" -ForegroundColor Yellow
    Write-Host "  git log --oneline -10" -ForegroundColor Gray
    Write-Host ""
    
    Write-Host "🎉 Congratulations! Your repository is set up and pushed!" -ForegroundColor Green
    Write-Host ""
}
else {
    Write-Error-Custom "Push failed!"
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "  1. Check your internet connection" -ForegroundColor White
    Write-Host "  2. Verify repository URL: $repoUrl" -ForegroundColor White
    Write-Host "  3. Check your GitHub credentials" -ForegroundColor White
    Write-Host "  4. Ensure Personal Access Token is valid and not expired" -ForegroundColor White
    Write-Host ""
    Write-Host "To try again, run:" -ForegroundColor Gray
    Write-Host "  git push -u origin main" -ForegroundColor Gray
    Write-Host ""
    exit 1
}
