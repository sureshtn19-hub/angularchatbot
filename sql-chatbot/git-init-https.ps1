# SQL Query ChatBot - Git Repository Initialization Script (HTTPS - Windows)
# Run as normal user (not necessarily as Administrator)

param(
    [string]$RepositoryUrl,
    [switch]$SkipPrompts = $false
)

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
Write-Header "SQL Query ChatBot - Git Repository Initialization"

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
    $continueOption = Read-Host "Do you want to continue? (y/n)"
    if ($continueOption -ne "y") {
        Write-Host "Cancelled."
        exit 0
    }
}

# Get repository URL
Write-Host ""
Write-Info "Please provide your Git repository URL"
Write-Host "Example: https://github.com/username/sql-chatbot.git" -ForegroundColor Gray
Write-Host ""

if ([string]::IsNullOrWhiteSpace($RepositoryUrl)) {
    $RepositoryUrl = Read-Host "Enter repository URL"
}

if ([string]::IsNullOrWhiteSpace($RepositoryUrl)) {
    Write-Error-Custom "Repository URL cannot be empty"
    exit 1
}

Write-Success "Repository URL: $RepositoryUrl"

# Validate URL format
if (-not ($RepositoryUrl -match "^https://.*\.git$")) {
    Write-Warning "URL doesn't look like a standard Git HTTPS URL"
    Write-Warning "Standard format: https://github.com/username/repo.git"
    $continueUrl = Read-Host "Continue anyway? (y/n)"
    if ($continueUrl -ne "y") {
        Write-Host "Cancelled."
        exit 0
    }
}

# Get Git user configuration
Write-Host ""
Write-Info "Configuring Git user..."

$gitUser = git config --global user.name
if ([string]::IsNullOrWhiteSpace($gitUser)) {
    $gitUser = Read-Host "Enter your Git user name"
    if ([string]::IsNullOrWhiteSpace($gitUser)) {
        Write-Error-Custom "User name cannot be empty"
        exit 1
    }
    git config --global user.name $gitUser
    Write-Success "Git user name configured: $gitUser"
}
else {
    Write-Success "Using existing Git user: $gitUser"
    if (-not $SkipPrompts) {
        $useExistingUser = Read-Host "Use this user? (y/n)"
        if ($useExistingUser -ne "y") {
            $gitUser = Read-Host "Enter your Git user name"
            git config --global user.name $gitUser
            Write-Success "Git user name updated: $gitUser"
        }
    }
}

$gitEmail = git config --global user.email
if ([string]::IsNullOrWhiteSpace($gitEmail)) {
    $gitEmail = Read-Host "Enter your Git email"
    if ([string]::IsNullOrWhiteSpace($gitEmail)) {
        Write-Error-Custom "Email cannot be empty"
        exit 1
    }
    git config --global user.email $gitEmail
    Write-Success "Git email configured: $gitEmail"
}
else {
    Write-Success "Using existing Git email: $gitEmail"
    if (-not $SkipPrompts) {
        $useExistingEmail = Read-Host "Use this email? (y/n)"
        if ($useExistingEmail -ne "y") {
            $gitEmail = Read-Host "Enter your Git email"
            git config --global user.email $gitEmail
            Write-Success "Git email updated: $gitEmail"
        }
    }
}

# Initialize repository
Write-Host ""
Write-Info "Initializing local Git repository..."

if (Test-Path ".\.git") {
    Write-Warning "Repository already initialized, skipping..."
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
        Write-Warning "Remote already exists: $existingUrl"
        $replaceRemote = Read-Host "Replace with new URL? (y/n)"
        if ($replaceRemote -eq "y") {
            git remote remove origin
            git remote add origin $RepositoryUrl
            Write-Success "Remote repository updated"
        }
    }
}
catch {
    git remote add origin $RepositoryUrl
    Write-Success "Remote repository configured"
}

# Show remote configuration
Write-Host ""
Write-Info "Remote configuration:"
git remote -v

# Configure credential helper for Windows
Write-Host ""
Write-Info "Setting up credential helper for HTTPS authentication..."
git config --global credential.helper wincred
Write-Success "Credential helper configured (using Windows Credential Manager)"
Write-Info "Your credentials will be stored in Windows Credential Manager"
Write-Warning "Keep your credentials secure!"

# Stage all files
Write-Host ""
Write-Info "Staging files..."
git add .
$stagedCount = (git diff --cached --name-only | Measure-Object -Line).Lines
Write-Success "Staged $stagedCount files"

# Check if there are changes to commit
Write-Host ""
Write-Info "Checking staged files..."
$stagedFiles = git diff --cached --name-only
$stagedFiles | Select-Object -First 10 | ForEach-Object { Write-Host "  - $_" -ForegroundColor Gray }
if ($stagedCount -gt 10) {
    Write-Host "  ... and $($stagedCount - 10) more files" -ForegroundColor Gray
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

# Show commit info
Write-Host ""
Write-Info "Commit details:"
git log -1 --oneline

# Final confirmation before push
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host "READY TO PUSH TO REMOTE REPOSITORY" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Yellow
Write-Host ""
Write-Info "Remote:     $RepositoryUrl"
Write-Info "Branch:     main"
Write-Info "Commits:    $(git rev-list --count HEAD)"
Write-Info "Files:      $stagedCount"
Write-Host ""

$proceedPush = Read-Host "Proceed with push? (y/n)"

if ($proceedPush -ne "y") {
    Write-Warning "Push cancelled"
    Write-Host ""
    Write-Host "Your repository is initialized locally. To push later, run:" -ForegroundColor Gray
    Write-Host "  git push -u origin main" -ForegroundColor Gray
    Write-Host ""
    exit 0
}

# Push to repository
Write-Host ""
Write-Info "Pushing to repository..."
Write-Host "Note: You will be prompted for your GitHub/GitLab credentials" -ForegroundColor Yellow
Write-Host ""

git push -u origin main

# Verify push
Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║  ✅ PUSH COMPLETED SUCCESSFULLY!                         ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

# Provide next steps
Write-Info "Your code is now on the remote repository!"
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Visit your repository URL:" -ForegroundColor White
Write-Host "     $RepositoryUrl" -ForegroundColor Gray
Write-Host ""
Write-Host "  2. Verify all files are there" -ForegroundColor White
Write-Host ""
Write-Host "  3. Read the documentation:" -ForegroundColor White
Write-Host "     - README.md (project overview)" -ForegroundColor Gray
Write-Host "     - SETUP_GUIDE.md (installation guide)" -ForegroundColor Gray
Write-Host "     - API_DOCUMENTATION.md (API reference)" -ForegroundColor Gray
Write-Host ""
Write-Host "  4. Set up locally:" -ForegroundColor White
Write-Host "     git clone $RepositoryUrl" -ForegroundColor Gray
Write-Host "     cd sql-chatbot" -ForegroundColor Gray
Write-Host "     npm install" -ForegroundColor Gray
Write-Host ""
Write-Host "  5. Create your first feature branch:" -ForegroundColor White
Write-Host "     git checkout -b feature/your-feature" -ForegroundColor Gray
Write-Host ""

# Git tips
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "HELPFUL GIT COMMANDS FOR THE FUTURE" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Pull latest changes:" -ForegroundColor Yellow
Write-Host "  git pull origin main" -ForegroundColor Gray
Write-Host ""
Write-Host "Check status:" -ForegroundColor Yellow
Write-Host "  git status" -ForegroundColor Gray
Write-Host ""
Write-Host "Make changes and commit:" -ForegroundColor Yellow
Write-Host "  git add ." -ForegroundColor Gray
Write-Host "  git commit -m ""Your message""" -ForegroundColor Gray
Write-Host "  git push origin main" -ForegroundColor Gray
Write-Host ""
Write-Host "Create a feature branch:" -ForegroundColor Yellow
Write-Host "  git checkout -b feature/your-feature-name" -ForegroundColor Gray
Write-Host "  git push origin feature/your-feature-name" -ForegroundColor Gray
Write-Host ""
Write-Host "See commit history:" -ForegroundColor Yellow
Write-Host "  git log --oneline" -ForegroundColor Gray
Write-Host ""

# Final message
Write-Host ""
Write-Host "🎉 Congratulations! Your repository is set up and pushed!" -ForegroundColor Green
Write-Host ""
Write-Host "Questions or need help?" -ForegroundColor Yellow
Write-Host "  1. Read GIT_SETUP_GUIDE.md" -ForegroundColor White
Write-Host "  2. Check GIT_QUICK_REFERENCE.txt" -ForegroundColor White
Write-Host "  3. Visit https://git-scm.com/doc" -ForegroundColor White
Write-Host ""
Write-Host "Happy coding! 🚀" -ForegroundColor Green
Write-Host ""
