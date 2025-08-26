#!/bin/bash

# GitHub Label Setup Script for Claude Code Workflow
# This script creates all necessary labels for the issue management system

echo "🏷️  Setting up GitHub labels for Claude Code workflow..."

REPO="Insajin/Cash-Claw"

# Colors
COLOR_PRIORITY_HIGH="d73a4a"  # Red
COLOR_PRIORITY_MED="fbca04"   # Yellow
COLOR_PRIORITY_LOW="0e8a16"   # Green
COLOR_STATUS="1d76db"         # Blue
COLOR_TYPE="5319e7"           # Purple
COLOR_AGENT="f9d0c4"          # Pink
COLOR_SIZE="c5def5"           # Light Blue

# Function to create or update label
create_label() {
    local name=$1
    local color=$2
    local description=$3
    
    echo "Creating label: $name"
    gh label create "$name" \
        --repo "$REPO" \
        --color "$color" \
        --description "$description" \
        --force 2>/dev/null || \
    gh label edit "$name" \
        --repo "$REPO" \
        --color "$color" \
        --description "$description"
}

# Priority Labels
create_label "priority:critical" "$COLOR_PRIORITY_HIGH" "Immediate attention required"
create_label "priority:high" "$COLOR_PRIORITY_HIGH" "High priority issue"
create_label "priority:medium" "$COLOR_PRIORITY_MED" "Medium priority issue"
create_label "priority:low" "$COLOR_PRIORITY_LOW" "Low priority issue"

# Status Labels
create_label "status:todo" "$COLOR_STATUS" "Ready to be worked on"
create_label "status:in-progress" "$COLOR_STATUS" "Currently being worked on"
create_label "status:review" "$COLOR_STATUS" "In code review"
create_label "status:testing" "$COLOR_STATUS" "Being tested"
create_label "status:blocked" "$COLOR_STATUS" "Blocked by dependencies"
create_label "status:done" "$COLOR_STATUS" "Completed"

# Type Labels
create_label "type:feature" "$COLOR_TYPE" "New feature or enhancement"
create_label "type:bug" "$COLOR_TYPE" "Something isn't working"
create_label "type:docs" "$COLOR_TYPE" "Documentation improvements"
create_label "type:devops" "$COLOR_TYPE" "CI/CD or infrastructure"
create_label "type:refactor" "$COLOR_TYPE" "Code refactoring"
create_label "type:test" "$COLOR_TYPE" "Testing improvements"

# Agent Assignment Labels
create_label "agent:backend" "$COLOR_AGENT" "Backend agent task"
create_label "agent:frontend" "$COLOR_AGENT" "Frontend agent task"
create_label "agent:qa" "$COLOR_AGENT" "QA agent task"
create_label "agent:docs" "$COLOR_AGENT" "Documentation agent task"
create_label "agent:devops" "$COLOR_AGENT" "DevOps agent task"
create_label "agent:game-director" "$COLOR_AGENT" "Game director coordination"
create_label "agent:product-manager" "$COLOR_AGENT" "Product manager orchestration"
create_label "agent:multi" "$COLOR_AGENT" "Multiple agents required"

# Size Labels
create_label "size:xs" "$COLOR_SIZE" "Extra small: < 1 hour"
create_label "size:s" "$COLOR_SIZE" "Small: 1-2 hours"
create_label "size:m" "$COLOR_SIZE" "Medium: 2-8 hours"
create_label "size:l" "$COLOR_SIZE" "Large: 8-24 hours"
create_label "size:xl" "$COLOR_SIZE" "Extra large: > 24 hours"

# Special Labels
create_label "needs-triage" "ffffff" "Needs prioritization and assignment"
create_label "good-first-issue" "7057ff" "Good for newcomers"
create_label "help-wanted" "008672" "Extra attention is needed"
create_label "wontfix" "ffffff" "This will not be worked on"

echo "✅ Label setup complete!"
echo ""
echo "📊 Label Usage Guide:"
echo "  - Priority: Assign one priority label to each issue"
echo "  - Status: Automatically managed by workflow"
echo "  - Type: Categorize the work type"
echo "  - Agent: Assign to appropriate Claude Code agent"
echo "  - Size: Estimate the effort required"