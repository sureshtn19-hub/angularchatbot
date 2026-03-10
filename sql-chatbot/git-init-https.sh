#!/bin/bash

# SQL Query ChatBot - Git Repository Initialization Script (HTTPS)
# This script initializes a new local Git repository and pushes to remote

set -e  # Exit on error

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print headers
print_header() {
    echo ""
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║${NC}  $1"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function to print success
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

# Function to print warning
print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

# Function to print error
print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Function to print info
print_info() {
    echo -e "${CYAN}ℹ $1${NC}"
}

# Start
clear
print_header "SQL Query ChatBot - Git Repository Initialization"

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
    read -p "Do you want to continue? (y/n): " continue_option
    if [ "$continue_option" != "y" ]; then
        echo "Cancelled."
        exit 0
    fi
fi

# Get repository URL
echo ""
print_info "Please provide your Git repository URL"
echo "Example: https://github.com/username/sql-chatbot.git"
echo ""
read -p "Enter repository URL: " REPO_URL

if [ -z "$REPO_URL" ]; then
    print_error "Repository URL cannot be empty"
    exit 1
fi

print_success "Repository URL: $REPO_URL"

# Validate URL format
if ! [[ $REPO_URL =~ ^https://.*\.git$ ]]; then
    print_warning "URL doesn't look like a standard Git HTTPS URL"
    print_warning "Standard format: https://github.com/username/repo.git"
    read -p "Continue anyway? (y/n): " continue_url
    if [ "$continue_url" != "y" ]; then
        echo "Cancelled."
        exit 0
    fi
fi

# Get Git user configuration
echo ""
print_info "Configuring Git user..."

GIT_USER=$(git config --global user.name)
if [ -z "$GIT_USER" ]; then
    read -p "Enter your Git user name: " GIT_USER
    if [ -z "$GIT_USER" ]; then
        print_error "User name cannot be empty"
        exit 1
    fi
    git config --global user.name "$GIT_USER"
    print_success "Git user name configured: $GIT_USER"
else
    print_success "Using existing Git user: $GIT_USER"
    read -p "Use this user? (y/n): " use_existing_user
    if [ "$use_existing_user" != "y" ]; then
        read -p "Enter your Git user name: " GIT_USER
        git config --global user.name "$GIT_USER"
        print_success "Git user name updated: $GIT_USER"
    fi
fi

GIT_EMAIL=$(git config --global user.email)
if [ -z "$GIT_EMAIL" ]; then
    read -p "Enter your Git email: " GIT_EMAIL
    if [ -z "$GIT_EMAIL" ]; then
        print_error "Email cannot be empty"
        exit 1
    fi
    git config --global user.email "$GIT_EMAIL"
    print_success "Git email configured: $GIT_EMAIL"
else
    print_success "Using existing Git email: $GIT_EMAIL"
    read -p "Use this email? (y/n): " use_existing_email
    if [ "$use_existing_email" != "y" ]; then
        read -p "Enter your Git email: " GIT_EMAIL
        git config --global user.email "$GIT_EMAIL"
        print_success "Git email updated: $GIT_EMAIL"
    fi
fi

# Initialize repository
echo ""
print_info "Initializing local Git repository..."

if [ -d ".git" ]; then
    print_warning "Repository already initialized, skipping..."
else
    git init
    print_success "Local Git repository initialized"
fi

# Configure remote
echo ""
print_info "Configuring remote repository..."

if git remote get-url origin &> /dev/null; then
    EXISTING_URL=$(git remote get-url origin)
    print_warning "Remote already exists: $EXISTING_URL"
    read -p "Replace with new URL? (y/n): " replace_remote
    if [ "$replace_remote" = "y" ]; then
        git remote remove origin
        git remote add origin "$REPO_URL"
        print_success "Remote repository updated"
    fi
else
    git remote add origin "$REPO_URL"
    print_success "Remote repository configured"
fi

# Show remote configuration
echo ""
print_info "Remote configuration:"
git remote -v

# Configure credential helper
echo ""
print_info "Setting up credential helper for HTTPS authentication..."
git config --global credential.helper store
print_success "Credential helper configured"
print_info "Your credentials will be stored in ~/.git-credentials"
print_warning "Keep this file secure!"

# Stage all files
echo ""
print_info "Staging files..."
git add .
STAGED_COUNT=$(git diff --cached --name-only | wc -l)
print_success "Staged $STAGED_COUNT files"

# Check if there are changes to commit
echo ""
print_info "Checking staged files..."
git diff --cached --name-only | head -10
if [ $STAGED_COUNT -gt 10 ]; then
    echo "... and $(($STAGED_COUNT - 10)) more files"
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

# Show commit info
echo ""
print_info "Commit details:"
git log -1 --oneline

# Final confirmation before push
echo ""
echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}READY TO PUSH TO REMOTE REPOSITORY${NC}"
echo -e "${YELLOW}═══════════════════════════════════════════════════════════${NC}"
echo ""
print_info "Remote:     $REPO_URL"
print_info "Branch:     main"
print_info "Commits:    $(git rev-list --count HEAD)"
print_info "Files:      $STAGED_COUNT"
echo ""

read -p "Proceed with push? (y/n): " proceed_push

if [ "$proceed_push" != "y" ]; then
    print_warning "Push cancelled"
    echo ""
    echo "Your repository is initialized locally. To push later, run:"
    echo "  git push -u origin main"
    echo ""
    exit 0
fi

# Push to repository
echo ""
print_info "Pushing to repository..."
echo -e "${YELLOW}Note: You may be prompted for your GitHub/GitLab credentials${NC}"
echo ""

git push -u origin main

# Verify push
echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║${NC}  ✅ PUSH COMPLETED SUCCESSFULLY!${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Provide next steps
print_info "Your code is now on the remote repository!"
echo ""
echo "Next steps:"
echo "  1. Visit your repository URL:"
echo "     $REPO_URL"
echo ""
echo "  2. Verify all files are there"
echo ""
echo "  3. Read the documentation:"
echo "     - README.md (project overview)"
echo "     - SETUP_GUIDE.md (installation guide)"
echo "     - API_DOCUMENTATION.md (API reference)"
echo ""
echo "  4. Set up locally:"
echo "     git clone $REPO_URL"
echo "     cd sql-chatbot"
echo "     npm install"
echo ""
echo "  5. Create your first feature branch:"
echo "     git checkout -b feature/your-feature"
echo ""

# Git tips
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}HELPFUL GIT COMMANDS FOR THE FUTURE${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo "Pull latest changes:"
echo "  git pull origin main"
echo ""
echo "Check status:"
echo "  git status"
echo ""
echo "Make changes and commit:"
echo "  git add ."
echo "  git commit -m \"Your message\""
echo "  git push origin main"
echo ""
echo "Create a feature branch:"
echo "  git checkout -b feature/your-feature-name"
echo "  git push origin feature/your-feature-name"
echo ""
echo "See commit history:"
echo "  git log --oneline"
echo ""

# Final message
echo ""
echo -e "${GREEN}🎉 Congratulations! Your repository is set up and pushed!${NC}"
echo ""
echo "Questions or need help?"
echo "  1. Read GIT_SETUP_GUIDE.md"
echo "  2. Check GIT_QUICK_REFERENCE.txt"
echo "  3. Visit https://git-scm.com/doc"
echo ""
echo "Happy coding! 🚀"
echo ""
