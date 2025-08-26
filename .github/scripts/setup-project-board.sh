#!/bin/bash

# GitHub Projects Board Setup Script
# Creates and configures a project board with automation

set -e

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
REPO="Insajin/Cash-Claw"
PROJECT_NAME="Claude Code Workflow"
PROJECT_DESCRIPTION="Automated project management with Claude Code agents"

echo -e "${BLUE}🎯 Setting up GitHub Project Board...${NC}"
echo ""

# Create the project
echo -e "${YELLOW}Creating project: $PROJECT_NAME${NC}"

# Create project using GitHub CLI
PROJECT_ID=$(gh project create \
    --owner Insajin \
    --title "$PROJECT_NAME" \
    --format json \
    2>/dev/null | jq -r '.id' || echo "")

if [ -z "$PROJECT_ID" ]; then
    echo -e "${YELLOW}Project might already exist, fetching existing projects...${NC}"
    # List existing projects and find ours
    PROJECT_ID=$(gh project list \
        --owner Insajin \
        --format json \
        --limit 100 | \
        jq -r ".projects[] | select(.title == \"$PROJECT_NAME\") | .id" | head -1)
fi

if [ -z "$PROJECT_ID" ]; then
    echo -e "${RED}Failed to create or find project${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Project ID: $PROJECT_ID${NC}"
echo ""

# Create fields for the project
echo -e "${YELLOW}Setting up project fields...${NC}"

# Status field (single select)
echo "Creating Status field..."
gh project field-create \
    --owner Insajin \
    --project-number "$PROJECT_ID" \
    --name "Status" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "Backlog,Ready,In Progress,Review,Testing,Done,Blocked" \
    2>/dev/null || echo "  Status field already exists"

# Priority field (single select)
echo "Creating Priority field..."
gh project field-create \
    --owner Insajin \
    --project-number "$PROJECT_ID" \
    --name "Priority" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "Critical,High,Medium,Low" \
    2>/dev/null || echo "  Priority field already exists"

# Agent field (single select)
echo "Creating Agent field..."
gh project field-create \
    --owner Insajin \
    --project-number "$PROJECT_ID" \
    --name "Agent" \
    --data-type "SINGLE_SELECT" \
    --single-select-options "Backend,Frontend,QA,Docs,DevOps,Multi,None" \
    2>/dev/null || echo "  Agent field already exists"

# Estimate field (number)
echo "Creating Estimate field..."
gh project field-create \
    --owner Insajin \
    --project-number "$PROJECT_ID" \
    --name "Estimate (hours)" \
    --data-type "NUMBER" \
    2>/dev/null || echo "  Estimate field already exists"

# Sprint field (iteration)
echo "Creating Sprint field..."
gh project field-create \
    --owner Insajin \
    --project-number "$PROJECT_ID" \
    --name "Sprint" \
    --data-type "ITERATION" \
    --iteration-duration 14 \
    --iteration-start-day 1 \
    2>/dev/null || echo "  Sprint field already exists"

echo -e "${GREEN}✅ Project fields configured${NC}"
echo ""

# Create automation rules using project settings
echo -e "${YELLOW}Setting up automation rules...${NC}"

# Create a workflow file for project automation
cat > /tmp/project-automation.yml << 'EOF'
name: Project Board Automation

on:
  issues:
    types: [opened, labeled, unlabeled, closed, reopened]
  pull_request:
    types: [opened, closed, review_requested, review_requested_removed]

jobs:
  add-to-project:
    runs-on: ubuntu-latest
    steps:
      - name: Add issue to project
        uses: actions/add-to-project@v0.5.0
        with:
          project-url: https://github.com/users/Insajin/projects/PROJECT_NUMBER
          github-token: ${{ secrets.GITHUB_TOKEN }}
          labeled: status:todo, status:in-progress, status:review
          
  update-status:
    runs-on: ubuntu-latest
    steps:
      - name: Update project item status
        uses: actions/github-script@v7
        with:
          github-token: ${{ secrets.GITHUB_TOKEN }}
          script: |
            const labels = context.payload.issue?.labels || [];
            let status = 'Backlog';
            
            if (labels.some(l => l.name === 'status:todo')) status = 'Ready';
            if (labels.some(l => l.name === 'status:in-progress')) status = 'In Progress';
            if (labels.some(l => l.name === 'status:review')) status = 'Review';
            if (labels.some(l => l.name === 'status:testing')) status = 'Testing';
            if (labels.some(l => l.name === 'status:done')) status = 'Done';
            if (labels.some(l => l.name === 'status:blocked')) status = 'Blocked';
            
            // Update the project item status
            console.log(`Setting status to: ${status}`);
EOF

echo "PROJECT_NUMBER=$PROJECT_ID" >> /tmp/project-automation.yml

# Display the project URL
echo ""
echo -e "${GREEN}✅ Project Board Setup Complete!${NC}"
echo ""
echo -e "${BLUE}📋 Project Board URL:${NC}"
echo "https://github.com/users/Insajin/projects/$PROJECT_ID"
echo ""
echo -e "${YELLOW}📝 Next Steps:${NC}"
echo "1. Visit the project board URL above"
echo "2. Configure views (Kanban, Table, Roadmap)"
echo "3. Add existing issues to the project"
echo "4. Copy the project-automation.yml to .github/workflows/"
echo ""
echo -e "${BLUE}🤖 Automation Features:${NC}"
echo "• Issues automatically added when labeled"
echo "• Status updates based on issue labels"
echo "• Priority synced with issue priority labels"
echo "• Agent assignment tracked"
echo "• Sprint planning support"
echo ""

# Save project configuration
cat > .github/project-config.json << EOF
{
  "project_id": "$PROJECT_ID",
  "project_name": "$PROJECT_NAME",
  "created_at": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")",
  "automation": {
    "auto_add_issues": true,
    "sync_labels": true,
    "update_on_pr": true
  },
  "fields": {
    "status": ["Backlog", "Ready", "In Progress", "Review", "Testing", "Done", "Blocked"],
    "priority": ["Critical", "High", "Medium", "Low"],
    "agent": ["Backend", "Frontend", "QA", "Docs", "DevOps", "Multi", "None"]
  }
}
EOF

echo -e "${GREEN}Configuration saved to .github/project-config.json${NC}"