#!/bin/bash

# SQL Query ChatBot - Git Push Script
# This script initializes and pushes the project to your Git repository

set -e  # Exit on error

echo "╔════════════════════════════════════════════════════════════╗"
echo "║   SQL Query ChatBot - Git Repository Setup                 ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo -e "${RED}❌ Git is not installed. Please install Git first.${NC}"
    exit 1
fi

echo -e "${BLUE}Git version:${NC}"
git --version
echo ""

# Function to initialize new repository
init_new_repo() {
    local repo_name=$1
    local repo_url=$2
    
    echo -e "${YELLOW}Initializing new local repository...${NC}"
    
    # Create directory if it doesn't exist
    if [ ! -d "$repo_name" ]; then
        mkdir -p "$repo_name"
    fi
    
    cd "$repo_name"
    
    # Initialize git
    git init
    echo -e "${GREEN}✓ Repository initialized${NC}"
    
    # Configure git user (if not already configured)
    if [ -z "$(git config user.name)" ]; then
        read -p "Enter your Git user name: " git_user
        git config user.name "$git_user"
    fi
    
    if [ -z "$(git config user.email)" ]; then
        read -p "Enter your Git email: " git_email
        git config user.email "$git_email"
    fi
    
    echo -e "${GREEN}✓ Git user configured${NC}"
    
    # Add remote
    git remote add origin "$repo_url"
    echo -e "${GREEN}✓ Remote repository added${NC}"
    
    return 0
}

# Function to push to existing repository
push_to_existing() {
    local repo_url=$1
    local branch=${2:-main}
    
    echo -e "${YELLOW}Configuring existing repository...${NC}"
    
    # Check if git repo exists
    if [ ! -d ".git" ]; then
        echo -e "${RED}❌ This is not a git repository. Run 'git init' first.${NC}"
        exit 1
    fi
    
    # Add or update remote
    if git remote get-url origin &> /dev/null; then
        echo "Existing remote found:"
        git remote get-url origin
        read -p "Update remote URL? (y/n): " update_remote
        if [ "$update_remote" = "y" ]; then
            git remote set-url origin "$repo_url"
            echo -e "${GREEN}✓ Remote URL updated${NC}"
        fi
    else
        git remote add origin "$repo_url"
        echo -e "${GREEN}✓ Remote repository added${NC}"
    fi
    
    return 0
}

# Function to push code
push_code() {
    local branch=${1:-main}
    
    echo ""
    echo -e "${YELLOW}Staging files...${NC}"
    git add .
    echo -e "${GREEN}✓ Files staged${NC}"
    
    echo ""
    echo -e "${YELLOW}Creating commit...${NC}"
    git commit -m "Initial commit: SQL Query ChatBot - Angular 16 & .NET 4.5 API"
    echo -e "${GREEN}✓ Commit created${NC}"
    
    echo ""
    echo -e "${YELLOW}Checking remote URL...${NC}"
    git remote -v
    echo ""
    
    echo -e "${YELLOW}Pushing to repository (branch: $branch)...${NC}"
    git push -u origin "$branch"
    echo -e "${GREEN}✓ Code pushed successfully!${NC}"
}

# Function to setup SSH
setup_ssh() {
    echo ""
    echo -e "${BLUE}SSH Setup Instructions:${NC}"
    echo "1. Generate SSH key (if you don't have one):"
    echo "   ssh-keygen -t ed25519 -C 'your_email@example.com'"
    echo ""
    echo "2. Add to SSH agent:"
    echo "   eval \$(ssh-agent -s)"
    echo "   ssh-add ~/.ssh/id_ed25519"
    echo ""
    echo "3. Add public key to GitHub/GitLab:"
    echo "   cat ~/.ssh/id_ed25519.pub"
    echo "   Copy output and add to your Git platform's SSH keys"
    echo ""
    echo "4. Test connection:"
    echo "   ssh -T git@github.com  (for GitHub)"
    echo "   ssh -T git@gitlab.com  (for GitLab)"
    echo ""
}

# Function to setup HTTPS
setup_https() {
    echo ""
    echo -e "${BLUE}HTTPS Setup Instructions:${NC}"
    echo "1. GitHub:"
    echo "   Create Personal Access Token at: https://github.com/settings/tokens"
    echo "   Use token as password when prompted"
    echo ""
    echo "2. GitLab:"
    echo "   Create Personal Access Token at: https://gitlab.com/-/user_settings/personal_access_tokens"
    echo "   Use token as password when prompted"
    echo ""
    echo "3. To store credentials (optional):"
    echo "   git config --global credential.helper store"
    echo ""
}

# Main menu
echo "Choose an option:"
echo "1. Initialize new local repository"
echo "2. Push to existing repository"
echo "3. Show authentication setup help"
echo ""
read -p "Enter your choice (1-3): " choice

case $choice in
    1)
        read -p "Enter repository name (or press Enter for current directory): " repo_name
        repo_name=${repo_name:-.}
        
        read -p "Enter repository URL (e.g., https://github.com/user/repo.git): " repo_url
        
        if [ "$repo_name" = "." ]; then
            git init
            git config user.name "$(git config --global user.name)"
            git config user.email "$(git config --global user.email)"
            git remote add origin "$repo_url"
            echo -e "${GREEN}✓ Repository initialized in current directory${NC}"
        else
            init_new_repo "$repo_name" "$repo_url"
        fi
        
        push_code
        ;;
    
    2)
        read -p "Enter repository URL: " repo_url
        read -p "Enter branch name (default: main): " branch
        branch=${branch:-main}
        
        push_to_existing "$repo_url" "$branch"
        push_code "$branch"
        ;;
    
    3)
        read -p "Which authentication method? (1=HTTPS, 2=SSH): " auth_choice
        if [ "$auth_choice" = "1" ]; then
            setup_https
        elif [ "$auth_choice" = "2" ]; then
            setup_ssh
        else
            echo -e "${RED}Invalid choice${NC}"
        fi
        ;;
    
    *)
        echo -e "${RED}Invalid choice${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║   Setup Complete!                                          ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo "Next steps:"
echo "1. Verify your repository at your Git platform"
echo "2. Clone the repository on other machines:"
echo "   git clone $repo_url"
echo "3. Create branches for features:"
echo "   git checkout -b feature/your-feature"
echo ""
