# Git Repository Setup Guide

## Quick Start (Choose Your Method)

### Option 1: Using Bash Script (Linux/Mac)

```bash
# Download the script
# Make it executable
chmod +x git-push.sh

# Run the script
./git-push.sh

# Follow the interactive prompts
```

### Option 2: Using PowerShell Script (Windows)

```powershell
# Open PowerShell as Administrator
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned

# Navigate to your project directory
cd C:\path\to\sql-chatbot

# Run the script
.\git-push.ps1

# Follow the interactive prompts
```

### Option 3: Manual Git Commands

#### Step 1: Initialize Repository (if new)

```bash
# Create a new directory
mkdir sql-chatbot
cd sql-chatbot

# Initialize git
git init

# Configure user
git config user.name "Your Name"
git config user.email "your.email@example.com"
```

#### Step 2: Add Remote Repository

```bash
# Add remote (replace with your repository URL)
git remote add origin https://github.com/your-username/sql-chatbot.git

# Or for GitLab
git remote add origin https://gitlab.com/your-username/sql-chatbot.git

# Or for Azure DevOps
git remote add origin https://dev.azure.com/your-org/your-project/_git/sql-chatbot

# Verify remote
git remote -v
```

#### Step 3: Stage, Commit, and Push

```bash
# Stage all files
git add .

# Create commit
git commit -m "Initial commit: SQL Query ChatBot - Angular 16 & .NET 4.5 API

- Angular 16 chatbot frontend with modern UI
- .NET 4.5 Web API backend
- OpenAI GPT-4 integration for SQL generation
- Oracle database support
- Production-ready with logging and security"

# Push to repository
git push -u origin main
```

---

## Authentication Setup

### GitHub HTTPS (Recommended for Beginners)

1. **Create Personal Access Token**
   - Go to https://github.com/settings/tokens
   - Click "Generate new token"
   - Select scopes: `repo`, `write:packages`, `delete:packages`
   - Copy the token

2. **Configure Git**
   ```bash
   git config --global credential.helper store
   ```

3. **Push Code**
   ```bash
   git push origin main
   # When prompted for password, use your token
   ```

### GitHub SSH (Recommended for Advanced Users)

1. **Generate SSH Key**
   ```bash
   ssh-keygen -t ed25519 -C "your_email@example.com"
   # Press Enter for default location
   # Enter passphrase (optional)
   ```

2. **Add to SSH Agent**
   ```bash
   # Linux/Mac
   eval "$(ssh-agent -s)"
   ssh-add ~/.ssh/id_ed25519
   
   # Windows (PowerShell)
   ssh-agent
   ssh-add $env:USERPROFILE\.ssh\id_ed25519
   ```

3. **Add Public Key to GitHub**
   ```bash
   # Copy public key
   cat ~/.ssh/id_ed25519.pub  # Linux/Mac
   type $env:USERPROFILE\.ssh\id_ed25519.pub  # Windows
   
   # Go to https://github.com/settings/keys
   # Click "New SSH key"
   # Paste the public key
   ```

4. **Test Connection**
   ```bash
   ssh -T git@github.com
   # Should see: Hi username! You've successfully authenticated...
   ```

5. **Push Code with SSH**
   ```bash
   # Use SSH URL
   git remote set-url origin git@github.com:your-username/sql-chatbot.git
   git push -u origin main
   ```

### GitLab HTTPS

1. **Create Personal Access Token**
   - Go to https://gitlab.com/-/user_settings/personal_access_tokens
   - Create token with `api`, `read_repository`, `write_repository` scopes
   - Copy the token

2. **Configure Git**
   ```bash
   git config --global credential.helper store
   ```

3. **Push Code**
   ```bash
   git push origin main
   ```

### Azure DevOps

1. **Create Personal Access Token**
   - Go to https://dev.azure.com/your-org/_usersSettings/tokens
   - Create token with "Code (Read & Write)" scope
   - Copy the token

2. **Configure Credentials**
   ```bash
   git config --global credential.helper manager-core  # Windows
   git config --global credential.helper store  # Linux/Mac
   ```

3. **Push Code**
   ```bash
   git push origin main
   ```

---

## Repository Structure After Push

```
your-repo/
├── .gitignore                          # Git ignore file
├── README.md                           # Project overview
├── SETUP_GUIDE.md                      # Setup instructions
├── API_DOCUMENTATION.md                # API reference
│
├── Angular Frontend/
│   ├── chat.component.ts
│   ├── chat.component.html
│   ├── chat.component.scss
│   ├── chat.service.ts
│   ├── app.module.ts
│   ├── environment.ts
│   ├── environment.prod.ts
│   └── package.json
│
└── .NET Backend/
    ├── ChatController.cs
    ├── AiService.cs
    ├── OracleDatabaseService.cs
    ├── Models.cs
    ├── WebApiConfig.cs
    └── Logger.cs
```

---

## Common Git Commands

### View Status
```bash
git status
```

### View Commit History
```bash
git log --oneline -10
```

### Create a Branch for Development
```bash
git checkout -b feature/add-authentication
git push origin feature/add-authentication
```

### Merge a Branch
```bash
git checkout main
git pull origin main
git merge feature/add-authentication
git push origin main
```

### Undo Last Commit (before push)
```bash
git reset --soft HEAD~1
```

### Undo Last Commit (after push)
```bash
git revert HEAD
git push origin main
```

### Clone Repository Locally
```bash
git clone https://github.com/your-username/sql-chatbot.git
cd sql-chatbot
```

### Pull Latest Changes
```bash
git pull origin main
```

---

## Useful Git Configuration

### Global Configuration
```bash
# Set global user
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"

# Set default branch name
git config --global init.defaultBranch main

# Use credential helper
git config --global credential.helper store

# Enable colors
git config --global color.ui true

# Set default editor
git config --global core.editor "code"  # VS Code
```

### Project-Specific Configuration
```bash
# View all config
git config --list

# Set local user (for this repo only)
git config user.name "Local Name"
git config user.email "local@example.com"
```

---

## .gitignore Explained

The `.gitignore` file prevents committing:

- **Node modules** - `node_modules/` (220MB+, reinstalled with npm install)
- **Build outputs** - `dist/`, `bin/`, `obj/`
- **IDE files** - `.vscode/`, `.idea/`, `*.suo`
- **Environment files** - `.env` (contains secrets)
- **Database files** - `*.mdf`, `*.ldf`
- **Logs** - `logs/`, `*.log`
- **Dependencies** - `packages/`

**Never commit:**
- API keys (OpenAI, GitHub tokens)
- Database connection strings
- Passwords or secrets
- Large binary files

---

## GitHub Repository Settings (Recommended)

### 1. Branch Protection
- Go to Settings → Branches
- Add rule for `main` branch
- Require pull request reviews before merging
- Require status checks to pass

### 2. Secrets Management
- Go to Settings → Secrets and variables → Actions
- Add secrets for:
  - `OPENAI_API_KEY`
  - `DB_CONNECTION_STRING`
  - etc.

### 3. Actions (CI/CD)
- Create `.github/workflows/build.yml` for automated builds
- Example triggers: on push, on pull request

### 4. Collaborators
- Go to Settings → Collaborators
- Add team members with appropriate permissions

---

## Troubleshooting

### "fatal: not a git repository"
```bash
git init
git remote add origin <url>
```

### "Permission denied (publickey)"
```bash
# Check SSH key
ssh-keygen -l -f ~/.ssh/id_ed25519.pub

# Add to SSH agent
ssh-add ~/.ssh/id_ed25519

# Test connection
ssh -T git@github.com
```

### "fatal: the current branch main has no upstream branch"
```bash
git push -u origin main
```

### "Updates were rejected because the tip of your current branch is behind"
```bash
git pull origin main
git push origin main
```

### "Authentication failed"
```bash
# For HTTPS
git config --global credential.helper store
git config --global --unset credential.helper  # Reset if needed

# For SSH
ssh -T git@github.com  # Test connection
```

---

## Best Practices

1. **Commit Often**
   - Make small, meaningful commits
   - Each commit should represent one logical change

2. **Clear Commit Messages**
   - First line: summary (50 chars)
   - Second line: blank
   - Rest: detailed explanation

3. **Branch Strategy**
   - `main` - production-ready code
   - `develop` - integration branch
   - `feature/*` - feature branches
   - `bugfix/*` - bug fix branches

4. **Pull Before Push**
   ```bash
   git pull origin main
   git push origin main
   ```

5. **Regular Backups**
   - Clone repository in multiple locations
   - Push frequently

6. **Code Review**
   - Use pull requests for code review
   - Get approvals before merging

---

## Resources

- **GitHub**: https://github.com
- **GitLab**: https://gitlab.com
- **Azure DevOps**: https://dev.azure.com
- **Git Documentation**: https://git-scm.com/doc
- **GitHub Docs**: https://docs.github.com
- **Pro Git Book**: https://git-scm.com/book

---

## Next Steps After Push

1. ✅ **Verify Push** - Check your repository online
2. 📝 **Update README** - Add team instructions
3. 🔐 **Set Secrets** - Configure API keys in repository settings
4. 🔧 **Enable CI/CD** - Set up automated builds/tests
5. 👥 **Invite Collaborators** - Add team members
6. 📌 **Create Issues** - Track features/bugs to implement
7. 🎯 **Create Milestones** - Plan releases

---

For more help, run the scripts with the help option or check Git documentation at https://git-scm.com
