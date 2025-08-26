#!/bin/bash

# Claude Code Workflow - Repository Initialization Script
# Automatically detects project type and applies appropriate workflows

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
TEMPLATE_REPO="Insajin/claude-workflow-template"
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${CYAN}🤖 Claude Code Workflow Initializer${NC}"
echo "======================================"
echo ""

# Function to detect project type
detect_project_type() {
    echo -e "${BLUE}🔍 Detecting project type...${NC}"
    
    local project_type="general"
    
    # Flutter detection
    if [ -f "pubspec.yaml" ]; then
        project_type="flutter"
        echo -e "${GREEN}✓ Flutter project detected${NC}"
    # React Native detection
    elif [ -f "package.json" ]; then
        if grep -q "react-native" package.json 2>/dev/null; then
            project_type="react-native"
            echo -e "${GREEN}✓ React Native project detected${NC}"
        elif grep -q "next" package.json 2>/dev/null; then
            project_type="nextjs"
            echo -e "${GREEN}✓ Next.js project detected${NC}"
        elif grep -q "@nuxtjs" package.json 2>/dev/null || grep -q "nuxt" package.json 2>/dev/null; then
            project_type="nuxt"
            echo -e "${GREEN}✓ Nuxt.js project detected${NC}"
        elif grep -q "vue" package.json 2>/dev/null; then
            project_type="vue"
            echo -e "${GREEN}✓ Vue.js project detected${NC}"
        elif grep -q "react" package.json 2>/dev/null; then
            project_type="react"
            echo -e "${GREEN}✓ React project detected${NC}"
        else
            project_type="node"
            echo -e "${GREEN}✓ Node.js project detected${NC}"
        fi
    # iOS detection
    elif [ -f "Podfile" ] || [ -d "*.xcodeproj" ] || [ -d "*.xcworkspace" ]; then
        project_type="ios"
        echo -e "${GREEN}✓ iOS project detected${NC}"
    # Android detection
    elif [ -f "build.gradle" ] || [ -f "settings.gradle" ]; then
        project_type="android"
        echo -e "${GREEN}✓ Android project detected${NC}"
    # Go detection
    elif [ -f "go.mod" ]; then
        project_type="go"
        echo -e "${GREEN}✓ Go project detected${NC}"
    # Python detection
    elif [ -f "requirements.txt" ] || [ -f "setup.py" ] || [ -f "Pipfile" ]; then
        project_type="python"
        echo -e "${GREEN}✓ Python project detected${NC}"
    # Rust detection
    elif [ -f "Cargo.toml" ]; then
        project_type="rust"
        echo -e "${GREEN}✓ Rust project detected${NC}"
    # Java/Spring detection
    elif [ -f "pom.xml" ] || [ -f "build.gradle.kts" ]; then
        project_type="java"
        echo -e "${GREEN}✓ Java project detected${NC}"
    else
        echo -e "${YELLOW}⚠ No specific project type detected, using general template${NC}"
    fi
    
    echo "$project_type"
}

# Function to get repository info
get_repo_info() {
    local repo_url=$(git config --get remote.origin.url 2>/dev/null || echo "")
    
    if [ -n "$repo_url" ]; then
        # Extract owner/repo from URL
        if [[ "$repo_url" =~ github.com[:/]([^/]+)/([^/.]+)(\.git)?$ ]]; then
            echo "${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
        else
            echo ""
        fi
    else
        echo ""
    fi
}

# Function to apply mobile-specific workflows
apply_mobile_workflows() {
    local project_type=$1
    
    echo -e "${BLUE}📱 Applying mobile-specific workflows...${NC}"
    
    case $project_type in
        flutter)
            if [ -f "$SCRIPT_DIR/../templates/mobile/flutter-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/mobile/flutter-workflow.yml" ".github/workflows/flutter-ci.yml"
                echo -e "${GREEN}✓ Flutter CI/CD workflow added${NC}"
            fi
            ;;
        react-native)
            if [ -f "$SCRIPT_DIR/../templates/mobile/react-native-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/mobile/react-native-workflow.yml" ".github/workflows/react-native-ci.yml"
                echo -e "${GREEN}✓ React Native CI/CD workflow added${NC}"
            fi
            ;;
        ios)
            if [ -f "$SCRIPT_DIR/../templates/mobile/ios-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/mobile/ios-workflow.yml" ".github/workflows/ios-ci.yml"
                echo -e "${GREEN}✓ iOS CI/CD workflow added${NC}"
            fi
            ;;
        android)
            if [ -f "$SCRIPT_DIR/../templates/mobile/android-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/mobile/android-workflow.yml" ".github/workflows/android-ci.yml"
                echo -e "${GREEN}✓ Android CI/CD workflow added${NC}"
            fi
            ;;
    esac
}

# Function to apply backend-specific workflows
apply_backend_workflows() {
    local project_type=$1
    
    echo -e "${BLUE}⚙️ Applying backend-specific workflows...${NC}"
    
    case $project_type in
        go)
            if [ -f "$SCRIPT_DIR/../templates/backend/go-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/backend/go-workflow.yml" ".github/workflows/go-ci.yml"
                echo -e "${GREEN}✓ Go CI/CD workflow added${NC}"
            fi
            ;;
        python)
            if [ -f "$SCRIPT_DIR/../templates/backend/python-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/backend/python-workflow.yml" ".github/workflows/python-ci.yml"
                echo -e "${GREEN}✓ Python CI/CD workflow added${NC}"
            fi
            ;;
        node)
            if [ -f "$SCRIPT_DIR/../templates/backend/node-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/backend/node-workflow.yml" ".github/workflows/node-ci.yml"
                echo -e "${GREEN}✓ Node.js CI/CD workflow added${NC}"
            fi
            ;;
    esac
}

# Function to apply web-specific workflows
apply_web_workflows() {
    local project_type=$1
    
    echo -e "${BLUE}🌐 Applying web-specific workflows...${NC}"
    
    case $project_type in
        nextjs)
            if [ -f "$SCRIPT_DIR/../templates/web/nextjs-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/web/nextjs-workflow.yml" ".github/workflows/nextjs-ci.yml"
                echo -e "${GREEN}✓ Next.js CI/CD workflow added${NC}"
            fi
            ;;
        nuxt)
            if [ -f "$SCRIPT_DIR/../templates/web/nuxt-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/web/nuxt-workflow.yml" ".github/workflows/nuxt-ci.yml"
                echo -e "${GREEN}✓ Nuxt.js CI/CD workflow added${NC}"
            fi
            ;;
        react|vue)
            if [ -f "$SCRIPT_DIR/../templates/web/spa-workflow.yml" ]; then
                cp "$SCRIPT_DIR/../templates/web/spa-workflow.yml" ".github/workflows/spa-ci.yml"
                echo -e "${GREEN}✓ SPA CI/CD workflow added${NC}"
            fi
            ;;
    esac
}

# Main initialization function
initialize_repo() {
    # Check if we're in a git repository
    if ! git rev-parse --git-dir > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠ Not a git repository. Initializing...${NC}"
        git init
    fi
    
    # Get repository info
    local repo_info=$(get_repo_info)
    if [ -z "$repo_info" ]; then
        echo -e "${YELLOW}ℹ No GitHub remote detected${NC}"
        read -p "Enter GitHub repository (owner/name) or press Enter to skip: " repo_info
    fi
    
    # Detect project type
    local project_type=$(detect_project_type)
    
    # Apply workflows based on project type
    if [[ "$project_type" =~ ^(flutter|react-native|ios|android)$ ]]; then
        apply_mobile_workflows "$project_type"
    elif [[ "$project_type" =~ ^(go|python|node|java|rust)$ ]]; then
        apply_backend_workflows "$project_type"
    elif [[ "$project_type" =~ ^(nextjs|nuxt|react|vue)$ ]]; then
        apply_web_workflows "$project_type"
    fi
    
    # Setup labels if repository info is available
    if [ -n "$repo_info" ]; then
        echo ""
        echo -e "${BLUE}🏷️ Setting up GitHub labels...${NC}"
        export REPO="$repo_info"
        if [ -x "$SCRIPT_DIR/setup-labels.sh" ]; then
            "$SCRIPT_DIR/setup-labels.sh"
        else
            echo -e "${YELLOW}⚠ Label setup script not found${NC}"
        fi
    fi
    
    # Create project-specific configuration
    echo ""
    echo -e "${BLUE}📝 Creating project configuration...${NC}"
    
    cat > .github/project-config.json << EOF
{
  "project_type": "$project_type",
  "initialized_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "repository": "$repo_info",
  "claude_workflow_version": "1.0.0",
  "features": {
    "auto_review": true,
    "parallel_agents": true,
    "daily_standup": true,
    "issue_automation": true
  }
}
EOF
    
    echo -e "${GREEN}✓ Configuration created${NC}"
    
    # Final message
    echo ""
    echo -e "${GREEN}✅ Claude Code Workflow initialized successfully!${NC}"
    echo ""
    echo -e "${CYAN}📋 Next steps:${NC}"
    echo "  1. Review the generated workflows in .github/workflows/"
    echo "  2. Customize configurations as needed"
    echo "  3. Commit and push changes:"
    echo ""
    echo "     git add ."
    echo "     git commit -m \"feat: Initialize Claude Code workflow\""
    echo "     git push origin main"
    echo ""
    echo -e "${CYAN}🚀 Available commands:${NC}"
    echo "  • make standup      - Run daily standup"
    echo "  • make parallel     - Execute parallel agents"
    echo "  • make status       - Check workflow status"
    echo "  • make help         - Show all commands"
    echo ""
}

# Run initialization
initialize_repo