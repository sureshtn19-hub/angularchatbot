# SQL Query ChatBot - Git Push Script (PowerShell for Windows)
# Run as Administrator: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned

param(
    [string]$RepoUrl,
    [string]$Branch = "main",
    [string]$Action = "push"
)

Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   SQL Query ChatBot - Git Repository Setup (Windows)      ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# Check if Git is installed
try {
    git --version | Out-Null
    Write-Host "Git version:" -ForegroundColor Blue
    git --version
}
catch {
    Write-Host "❌ Git is not installed or not in PATH" -ForegroundColor Red
    Write-Host "Please install Git from https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Function to initialize new repository
function Initialize-NewRepo {
    param(
        [string]$RepoName,
        [string]$RepoUrl
    )
    
    Write-Host "Initializing new local repository..." -ForegroundColor Yellow
    
    # Create directory
    if (-not (Test-Path $RepoName)) {
        New-Item -ItemType Directory -Path $RepoName | Out-Null
    }
    
    Set-Location $RepoName
    
    # Initialize git
    git init
    Write-Host "✓ Repository initialized" -ForegroundColor Green
    
    # Configure git user
    $GitUser = git config user.name
    if (-not $GitUser) {
        $GitUser = Read-Host "Enter your Git user name"
        git config user.name $GitUser
    }
    
    $GitEmail = git config user.email
    if (-not $GitEmail) {
        $GitEmail = Read-Host "Enter your Git email"
        git config user.email $GitEmail
    }
    
    Write-Host "✓ Git user configured ($GitUser)" -ForegroundColor Green
    
    # Add remote
    git remote add origin $RepoUrl
    Write-Host "✓ Remote repository added" -ForegroundColor Green
}

# Function to push code
function Push-Code {
    param(
        [string]$Branch = "main"
    )
    
    Write-Host ""
    Write-Host "Staging files..." -ForegroundColor Yellow
    git add .
    Write-Host "✓ Files staged" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "Creating commit..." -ForegroundColor Yellow
    git commit -m "Initial commit: SQL Query ChatBot - Angular 16 & .NET 4.5 API"
    Write-Host "✓ Commit created" -ForegroundColor Green
    
    Write-Host ""
    Write-Host "Checking remote URL..." -ForegroundColor Yellow
    git remote -v
    Write-Host ""
    
    Write-Host "Pushing to repository (branch: $Branch)..." -ForegroundColor Yellow
    git push -u origin $Branch
    Write-Host "✓ Code pushed successfully!" -ForegroundColor Green
}

# Function to show SSH setup
function Show-SSHSetup {
    Write-Host ""
    Write-Host "SSH Setup Instructions:" -ForegroundColor Cyan
    Write-Host "1. Generate SSH key (if you don't have one):" -ForegroundColor Yellow
    Write-Host "   ssh-keygen -t ed25519 -C 'your_email@example.com'" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. Add to SSH agent:" -ForegroundColor Yellow
    Write-Host "   eval `$(ssh-agent -s)" -ForegroundColor Gray
    Write-Host "   ssh-add ~/.ssh/id_ed25519" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3. Add public key to GitHub/GitLab:" -ForegroundColor Yellow
    Write-Host "   cat ~/.ssh/id_ed25519.pub" -ForegroundColor Gray
    Write-Host "   Copy output and add to your Git platform's SSH keys" -ForegroundColor Gray
    Write-Host ""
    Write-Host "4. Test connection:" -ForegroundColor Yellow
    Write-Host "   ssh -T git@github.com  (for GitHub)" -ForegroundColor Gray
    Write-Host "   ssh -T git@gitlab.com  (for GitLab)" -ForegroundColor Gray
    Write-Host ""
}

# Function to show HTTPS setup
function Show-HTTPSSetup {
    Write-Host ""
    Write-Host "HTTPS Setup Instructions:" -ForegroundColor Cyan
    Write-Host "1. GitHub:" -ForegroundColor Yellow
    Write-Host "   Create Personal Access Token at: https://github.com/settings/tokens" -ForegroundColor Gray
    Write-Host "   Use token as password when prompted" -ForegroundColor Gray
    Write-Host ""
    Write-Host "2. GitLab:" -ForegroundColor Yellow
    Write-Host "   Create Personal Access Token at: https://gitlab.com/-/user_settings/personal_access_tokens" -ForegroundColor Gray
    Write-Host "   Use token as password when prompted" -ForegroundColor Gray
    Write-Host ""
    Write-Host "3. To store credentials (optional):" -ForegroundColor Yellow
    Write-Host "   git config --global credential.helper wincred" -ForegroundColor Gray
    Write-Host ""
}

# Main Menu
if (-not $RepoUrl) {
    Write-Host "Choose an option:" -ForegroundColor Yellow
    Write-Host "1. Initialize new local repository and push" -ForegroundColor White
    Write-Host "2. Push to existing repository" -ForegroundColor White
    Write-Host "3. Show SSH setup help" -ForegroundColor White
    Write-Host "4. Show HTTPS setup help" -ForegroundColor White
    Write-Host ""
    
    $choice = Read-Host "Enter your choice (1-4)"
    
    switch ($choice) {
        "1" {
            $repoName = Read-Host "Enter repository name (or press Enter for current directory)"
            $repoName = if ([string]::IsNullOrWhiteSpace($repoName)) { "." } else { $repoName }
            
            $repoUrl = Read-Host "Enter repository URL (e.g., https://github.com/user/repo.git)"
            
            if ($repoName -eq ".") {
                git init
                $gitUser = git config --global user.name
                $gitEmail = git config --global user.email
                if ($gitUser) { git config user.name $gitUser }
                if ($gitEmail) { git config user.email $gitEmail }
                git remote add origin $repoUrl
                Write-Host "✓ Repository initialized in current directory" -ForegroundColor Green
            }
            else {
                Initialize-NewRepo -RepoName $repoName -RepoUrl $repoUrl
            }
            
            Push-Code -Branch "main"
        }
        
        "2" {
            $repoUrl = Read-Host "Enter repository URL"
            $branch = Read-Host "Enter branch name (default: main)"
            $branch = if ([string]::IsNullOrWhiteSpace($branch)) { "main" } else { $branch }
            
            Push-Code -Branch $branch
        }
        
        "3" {
            Show-SSHSetup
        }
        
        "4" {
            Show-HTTPSSetup
        }
        
        default {
            Write-Host "❌ Invalid choice" -ForegroundColor Red
            exit 1
        }
    }
}
else {
    # Command line parameters provided
    Write-Host "Using provided parameters..." -ForegroundColor Yellow
    Push-Code -Branch $Branch
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║   Setup Complete!                                          ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""

Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Verify your repository at your Git platform" -ForegroundColor White
Write-Host "2. Clone the repository on other machines:" -ForegroundColor White
Write-Host "   git clone $RepoUrl" -ForegroundColor Gray
Write-Host "3. Create branches for features:" -ForegroundColor White
Write-Host "   git checkout -b feature/your-feature" -ForegroundColor Gray
Write-Host ""
