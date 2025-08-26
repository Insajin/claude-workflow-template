#!/bin/bash

# Claude Code Workflow - One-Click Installation Script
# This script can be run from any repository to install the Claude Code workflow

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
TEMPLATE_REPO="https://github.com/Insajin/claude-workflow-template"
TEMPLATE_BRANCH="main"

echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║     🤖 Claude Code Workflow - One-Click Installer       ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

# Function to check prerequisites
check_prerequisites() {
    echo -e "${BLUE}📋 Checking prerequisites...${NC}"
    
    local missing_tools=()
    
    # Check for git
    if ! command -v git &> /dev/null; then
        missing_tools+=("git")
    fi
    
    # Check for GitHub CLI (optional but recommended)
    if ! command -v gh &> /dev/null; then
        echo -e "${YELLOW}⚠ GitHub CLI (gh) not found - some features will be limited${NC}"
    fi
    
    # Check for curl
    if ! command -v curl &> /dev/null; then
        missing_tools+=("curl")
    fi
    
    if [ ${#missing_tools[@]} -gt 0 ]; then
        echo -e "${RED}❌ Missing required tools: ${missing_tools[*]}${NC}"
        echo "Please install the missing tools and try again."
        exit 1
    fi
    
    echo -e "${GREEN}✓ All prerequisites met${NC}"
}

# Function to download files from template repo
download_template() {
    echo ""
    echo -e "${BLUE}📥 Downloading Claude Code workflow templates...${NC}"
    
    # Create temporary directory
    local temp_dir=$(mktemp -d)
    
    # Clone the template repository (shallow clone for speed)
    git clone --depth 1 --branch "$TEMPLATE_BRANCH" "$TEMPLATE_REPO" "$temp_dir" 2>/dev/null || {
        echo -e "${RED}❌ Failed to download template repository${NC}"
        exit 1
    }
    
    echo -e "${GREEN}✓ Templates downloaded${NC}"
    echo "$temp_dir"
}

# Function to install workflows
install_workflows() {
    local temp_dir=$1
    
    echo ""
    echo -e "${BLUE}📦 Installing workflows...${NC}"
    
    # Create .github directory structure if it doesn't exist
    mkdir -p .github/{workflows,scripts,ISSUE_TEMPLATE}
    
    # Copy core workflows
    if [ -d "$temp_dir/.github/workflows" ]; then
        cp -r "$temp_dir/.github/workflows/"* .github/workflows/ 2>/dev/null || true
        echo -e "${GREEN}✓ Workflows installed${NC}"
    fi
    
    # Copy scripts
    if [ -d "$temp_dir/.github/scripts" ]; then
        cp -r "$temp_dir/.github/scripts/"* .github/scripts/ 2>/dev/null || true
        chmod +x .github/scripts/*.sh
        echo -e "${GREEN}✓ Scripts installed${NC}"
    fi
    
    # Copy issue templates
    if [ -d "$temp_dir/.github/ISSUE_TEMPLATE" ]; then
        cp -r "$temp_dir/.github/ISSUE_TEMPLATE/"* .github/ISSUE_TEMPLATE/ 2>/dev/null || true
        echo -e "${GREEN}✓ Issue templates installed${NC}"
    fi
    
    # Copy Makefile if it doesn't exist
    if [ ! -f "Makefile" ] && [ -f "$temp_dir/Makefile" ]; then
        cp "$temp_dir/Makefile" .
        echo -e "${GREEN}✓ Makefile installed${NC}"
    fi
    
    # Copy or merge CLAUDE.md
    if [ -f "$temp_dir/CLAUDE.md" ]; then
        if [ -f "CLAUDE.md" ]; then
            echo -e "${YELLOW}ℹ CLAUDE.md already exists, creating CLAUDE.md.new${NC}"
            cp "$temp_dir/CLAUDE.md" CLAUDE.md.new
        else
            cp "$temp_dir/CLAUDE.md" .
            echo -e "${GREEN}✓ CLAUDE.md installed${NC}"
        fi
    fi
}

# Function to detect and apply project-specific workflows
apply_project_specific() {
    local temp_dir=$1
    
    echo ""
    echo -e "${BLUE}🔍 Detecting project type...${NC}"
    
    # Run the init-repo script to detect and apply project-specific workflows
    if [ -x "$temp_dir/.github/scripts/init-repo.sh" ]; then
        # Copy templates directory temporarily
        if [ -d "$temp_dir/templates" ]; then
            cp -r "$temp_dir/templates" .github/
        fi
        
        # Run initialization
        bash "$temp_dir/.github/scripts/init-repo.sh"
        
        # Clean up templates directory
        rm -rf .github/templates
    else
        echo -e "${YELLOW}⚠ Project detection script not found${NC}"
    fi
}

# Function to setup GitHub labels
setup_labels() {
    echo ""
    echo -e "${BLUE}🏷️ Setting up GitHub labels...${NC}"
    
    if command -v gh &> /dev/null; then
        if [ -x ".github/scripts/setup-labels.sh" ]; then
            # Try to detect repository
            local repo_url=$(git config --get remote.origin.url 2>/dev/null || echo "")
            if [ -n "$repo_url" ]; then
                bash .github/scripts/setup-labels.sh 2>/dev/null || {
                    echo -e "${YELLOW}⚠ Could not set up labels automatically${NC}"
                    echo "  Run '.github/scripts/setup-labels.sh' manually after pushing to GitHub"
                }
            else
                echo -e "${YELLOW}ℹ No Git remote detected - skipping label setup${NC}"
            fi
        fi
    else
        echo -e "${YELLOW}ℹ GitHub CLI not installed - skipping label setup${NC}"
        echo "  Install 'gh' and run '.github/scripts/setup-labels.sh' to set up labels"
    fi
}

# Function to create initial commit
create_commit() {
    echo ""
    echo -e "${BLUE}📝 Creating git commit...${NC}"
    
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠ Not a git repository. Initializing...${NC}"
        git init
    fi
    
    # Add files
    git add .github/ Makefile CLAUDE.md* 2>/dev/null || true
    
    # Create commit
    if git diff --cached --quiet 2>/dev/null; then
        echo -e "${YELLOW}ℹ No changes to commit${NC}"
    else
        git commit -m "feat: Add Claude Code workflow automation

- Added GitHub Actions workflows for CI/CD
- Added issue templates for standardized reporting
- Added automation scripts for parallel agent execution
- Added daily standup and project management tools
- Configured project-specific workflows

🤖 Installed via Claude Code Workflow Template" || {
            echo -e "${YELLOW}⚠ Could not create commit${NC}"
        }
        echo -e "${GREEN}✓ Changes committed${NC}"
    fi
}

# Function to show next steps
show_next_steps() {
    echo ""
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}✅ Claude Code Workflow installed successfully!${NC}"
    echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "${CYAN}📋 Next Steps:${NC}"
    echo ""
    echo "1. Review the installed files:"
    echo "   ${PURPLE}ls -la .github/${NC}"
    echo ""
    echo "2. Push to GitHub:"
    echo "   ${PURPLE}git push origin main${NC}"
    echo ""
    echo "3. Set up GitHub labels (if not done automatically):"
    echo "   ${PURPLE}./.github/scripts/setup-labels.sh${NC}"
    echo ""
    echo "4. Create a project board:"
    echo "   ${PURPLE}./.github/scripts/setup-project-board.sh${NC}"
    echo ""
    echo -e "${CYAN}🚀 Available Commands:${NC}"
    echo ""
    echo "   ${PURPLE}make help${NC}         - Show all available commands"
    echo "   ${PURPLE}make standup${NC}      - Run daily standup report"
    echo "   ${PURPLE}make parallel${NC}     - Execute parallel agents"
    echo "   ${PURPLE}make status${NC}       - Check workflow status"
    echo ""
    echo -e "${CYAN}📚 Documentation:${NC}"
    echo ""
    echo "   • README.md       - Template documentation"
    echo "   • CLAUDE.md       - Claude Code specific guide"
    echo "   • .github/        - All workflow configurations"
    echo ""
    echo -e "${YELLOW}💡 Tip:${NC} Customize the workflows in .github/workflows/ to match your project needs"
    echo ""
}

# Main installation flow
main() {
    check_prerequisites
    
    # Download template
    local temp_dir=$(download_template)
    
    # Install workflows
    install_workflows "$temp_dir"
    
    # Apply project-specific configurations
    apply_project_specific "$temp_dir"
    
    # Clean up temporary directory
    rm -rf "$temp_dir"
    
    # Setup GitHub labels if possible
    setup_labels
    
    # Create initial commit
    create_commit
    
    # Show next steps
    show_next_steps
}

# Run main installation
main