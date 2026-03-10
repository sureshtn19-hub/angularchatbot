#!/bin/bash

# SQL Query ChatBot - Git Repository Initialization Script
# Customized for: sureshtn19-hub/angularchatbot
# Repository: https://github.com/sureshtn19-hub/angularchatbot.git

set -e

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration (Pre-filled for you)
REPO_URL="https://github.com/sureshtn19-hub/angularchatbot.git"
REPO_NAME="angularchatbot"
GITHUB_USER="sureshtn19-hub"

# Function to print headers
print_header() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  $1"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function to print messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${CYAN}ℹ $1${NC}"
}

# Start
clear
print_header "SQL Query ChatBot - Git Push to Your Repository"
echo ""
echo -e "${CYAN}Repository:${NC} $REPO_URL"
echo -e "${CYAN}Owner:${NC} $GITHUB_USER"
echo ""

# Check if Git is installed
echo "Checking Git installation..."
if ! command -v git &> /dev/null; then
    print_error "Git is not installed"
    echo "Please install Git from: https://git-scm.com/downloads"
    exit 1
fi

print_success "Git is installed ($(git --version))"
echo ""

# Get current directory
CURRENT_DIR=$(pwd)
print_info "Current directory: $CURRENT_DIR"

# Check if already a git repo
if [ -d ".git" ]; then
    print_warning "This folder is already a Git repository"
    read -p "Do you want to reinitialize? (y/n): " reinit_option
    if [ "$reinit_option" = "y" ]; then
        rm -rf .git
        print_success "Old repository removed"
    else
        print_warning "Skipping reinitialization"
        echo ""
    fi
fi

# Check for Git configuration
echo ""
print_info "Checking Git configuration..."

GIT_USER=$(git config --global user.name)
GIT_EMAIL=$(git config --global user.email)

if [ -z "$GIT_USER" ] || [ -z "$GIT_EMAIL" ]; then
    print_warning "Git user not configured globally"
    echo ""
    
    if [ -z "$GIT_USER" ]; then
        read -p "Enter your Git user name: " GIT_USER
        git config --global user.name "$GIT_USER"
    fi
    
    if [ -z "$GIT_EMAIL" ]; then
        read -p "Enter your Git email: " GIT_EMAIL
        git config --global user.email "$GIT_EMAIL"
    fi
    
    print_success "Git configured: $GIT_USER <$GIT_EMAIL>"
else
    print_success "Git user: $GIT_USER <$GIT_EMAIL>"
fi

echo ""

# Initialize repository
print_info "Initializing local Git repository..."

if [ -d ".git" ]; then
    print_warning "Repository already initialized"
else
    git init
    print_success "Local Git repository initialized"
fi

# Configure remote
echo ""
print_info "Configuring remote repository..."

if git remote get-url origin &> /dev/null; then
    EXISTING_URL=$(git remote get-url origin)
    if [ "$EXISTING_URL" != "$REPO_URL" ]; then
        print_warning "Different remote exists: $EXISTING_URL"
        git remote remove origin
        git remote add origin "$REPO_URL"
        print_success "Remote updated to: $REPO_URL"
    else
        print_success "Remote already configured correctly"
    fi
else
    git remote add origin "$REPO_URL"
    print_success "Remote configured: $REPO_URL"
fi

echo ""
print_info "Remote configuration:"
git remote -v

# Configure credential helper
echo ""
print_info "Configuring credential helper..."
git config --global credential.helper store
print_success "Credential helper configured"
print_warning "You will be prompted for your GitHub credentials (use Personal Access Token as password)"

# Stage all files
echo ""
print_info "Staging all files..."
git add .
STAGED_COUNT=$(git diff --cached --name-only | wc -l)
print_success "Staged $STAGED_COUNT files"

# Show what's being staged
echo ""
print_info "Files to be committed:"
git diff --cached --name-only | head -15
if [ $STAGED_COUNT -gt 15 ]; then
    echo "... and $(($STAGED_COUNT - 15)) more files"
fi

# Create commit
echo ""
print_info "Creating commit..."

git commit -m "Initial commit: SQL Query ChatBot

- Angular 16 chatbot frontend with modern UI
- .NET 4.5 Web API backend
- OpenAI GPT-4 integration for SQL generation
- Oracle database support
- Production-ready with logging and security
- Complete documentation included"

print_success "Commit created"

echo ""
print_info "Commit details:"
git log -1 --oneline

# Final confirmation
echo ""
echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}READY TO PUSH${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
echo ""
print_info "Repository: $REPO_URL"
print_info "Branch: main"
print_info "Files: $STAGED_COUNT"
print_info "Commit: Initial commit: SQL Query ChatBot"
echo ""

read -p "Proceed with push? (y/n): " proceed_push

if [ "$proceed_push" != "y" ]; then
    print_warning "Push cancelled"
    echo ""
    echo "Your repository is ready. To push later, run:"
    echo "  git push -u origin main"
    echo ""
    exit 0
fi

# Push to repository
echo ""
print_info "Pushing to GitHub..."
echo -e "${YELLOW}You will be prompted for credentials.${NC}"
echo -e "${YELLOW}Use your GitHub Personal Access Token as the password.${NC}"
echo ""

if git push -u origin main; then
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✅ PUSH COMPLETED SUCCESSFULLY!                         ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Provide success information
    print_success "Your code is now on GitHub!"
    echo ""
    echo "Next steps:"
    echo "  1. Visit your repository:"
    echo "     $REPO_URL"
    echo ""
    echo "  2. Verify all files are there"
    echo ""
    echo "  3. Clone on another machine:"
    echo "     git clone $REPO_URL"
    echo ""
    echo "  4. Install dependencies:"
    echo "     cd angularchatbot"
    echo "     npm install"
    echo ""
    echo "  5. Read the documentation:"
    echo "     - README.md"
    echo "     - SETUP_GUIDE.md"
    echo "     - API_DOCUMENTATION.md"
    echo ""
    
    # Display helpful Git commands
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}NEXT GIT COMMANDS${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "Pull latest changes:"
    echo "  git pull origin main"
    echo ""
    echo "Create a feature branch:"
    echo "  git checkout -b feature/your-feature-name"
    echo ""
    echo "Push feature branch:"
    echo "  git push origin feature/your-feature-name"
    echo ""
    echo "See commit history:"
    echo "  git log --oneline -10"
    echo ""
    
    echo -e "${GREEN}🎉 Congratulations! Your repository is set up and pushed!${NC}"
    echo ""
else
    print_error "Push failed!"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Check your internet connection"
    echo "  2. Verify repository URL: $REPO_URL"
    echo "  3. Check your GitHub credentials"
    echo "  4. Ensure Personal Access Token is valid and not expired"
    echo ""
    echo "To try again, run:"
    echo "  git push -u origin main"
    echo ""
    exit 1
fi
