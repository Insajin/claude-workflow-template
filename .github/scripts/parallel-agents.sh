#!/bin/bash

# Parallel Claude Code Agent Execution Script
# This script helps coordinate multiple Claude Code agents working on different issues simultaneously

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

# Function to display usage
usage() {
    echo "Usage: $0 [command] [options]"
    echo ""
    echo "Commands:"
    echo "  fetch    - Fetch open issues from GitHub and categorize by agent"
    echo "  assign   - Assign issues to appropriate agents"
    echo "  execute  - Execute parallel agent tasks"
    echo "  status   - Check status of all agent tasks"
    echo "  report   - Generate progress report"
    echo ""
    echo "Options:"
    echo "  --repo OWNER/REPO  - Specify GitHub repository (default: from git remote)"
    echo "  --limit N          - Limit number of issues to process (default: 10)"
    echo "  --priority LEVEL   - Filter by priority (critical/high/medium/low)"
    echo "  --dry-run          - Show what would be done without executing"
    echo ""
    exit 1
}

# Get repository from git remote or command line
get_repo() {
    if [ -n "$REPO" ]; then
        echo "$REPO"
    else
        git remote get-url origin 2>/dev/null | sed 's/.*github.com[:/]\(.*\)\.git/\1/' || echo "Insajin/Cash-Claw"
    fi
}

# Fetch and categorize issues
fetch_issues() {
    local repo=$(get_repo)
    local limit=${LIMIT:-10}
    local priority_filter=""
    
    if [ -n "$PRIORITY" ]; then
        priority_filter="--label priority:$PRIORITY"
    fi
    
    echo -e "${BLUE}📋 Fetching open issues from $repo...${NC}"
    echo ""
    
    # Create temporary files for each agent type
    > /tmp/agent_backend.txt
    > /tmp/agent_frontend.txt
    > /tmp/agent_qa.txt
    > /tmp/agent_docs.txt
    > /tmp/agent_devops.txt
    > /tmp/agent_multi.txt
    > /tmp/agent_none.txt
    
    # Fetch issues and categorize by agent label
    gh issue list \
        --repo "$repo" \
        --state open \
        --label "status:todo" \
        $priority_filter \
        --limit "$limit" \
        --json number,title,labels,assignees \
        --jq '.[] | "\(.number)|\(.title)|\(.labels | map(.name) | join(","))"' | \
    while IFS='|' read -r number title labels; do
        # Determine which agent should handle this
        if echo "$labels" | grep -q "agent:backend"; then
            echo "$number|$title" >> /tmp/agent_backend.txt
        elif echo "$labels" | grep -q "agent:frontend"; then
            echo "$number|$title" >> /tmp/agent_frontend.txt
        elif echo "$labels" | grep -q "agent:qa"; then
            echo "$number|$title" >> /tmp/agent_qa.txt
        elif echo "$labels" | grep -q "agent:docs"; then
            echo "$number|$title" >> /tmp/agent_docs.txt
        elif echo "$labels" | grep -q "agent:devops"; then
            echo "$number|$title" >> /tmp/agent_devops.txt
        elif echo "$labels" | grep -q "agent:multi"; then
            echo "$number|$title" >> /tmp/agent_multi.txt
        else
            echo "$number|$title" >> /tmp/agent_none.txt
        fi
    done
    
    # Display categorized issues
    echo -e "${GREEN}✅ Issue Categorization Complete${NC}"
    echo ""
    
    for agent in backend frontend qa docs devops multi none; do
        count=$(wc -l < /tmp/agent_$agent.txt | tr -d ' ')
        if [ "$count" -gt 0 ]; then
            echo -e "${YELLOW}Agent: $agent (${count} issues)${NC}"
            while IFS='|' read -r number title; do
                [ -n "$number" ] && echo "  #$number: $title"
            done < /tmp/agent_$agent.txt
            echo ""
        fi
    done
}

# Assign issues to agents with proper labels
assign_issues() {
    local repo=$(get_repo)
    
    echo -e "${BLUE}🤖 Assigning issues to agents...${NC}"
    echo ""
    
    for agent in backend frontend qa docs devops; do
        if [ -f "/tmp/agent_$agent.txt" ] && [ -s "/tmp/agent_$agent.txt" ]; then
            while IFS='|' read -r number title; do
                if [ -n "$number" ]; then
                    echo -e "${GREEN}Assigning #$number to agent:$agent${NC}"
                    if [ "$DRY_RUN" != "true" ]; then
                        # Update issue status to in-progress
                        gh issue edit "$number" \
                            --repo "$repo" \
                            --add-label "status:in-progress" \
                            --remove-label "status:todo" 2>/dev/null || true
                        
                        # Add comment about agent assignment
                        gh issue comment "$number" \
                            --repo "$repo" \
                            --body "🤖 **Claude Code Agent Assigned**: \`$agent\`

This issue is now being processed by the $agent agent.
Status will be updated automatically as work progresses." 2>/dev/null || true
                    fi
                fi
            done < /tmp/agent_$agent.txt
        fi
    done
    
    echo ""
    echo -e "${GREEN}✅ Assignment complete${NC}"
}

# Generate task execution plan for Claude Code
execute_parallel() {
    echo -e "${PURPLE}🚀 Parallel Agent Execution Plan${NC}"
    echo ""
    echo "Copy and paste the following into Claude Code to execute tasks in parallel:"
    echo ""
    echo '```javascript'
    echo '// Parallel Agent Execution'
    echo 'const tasks = [];'
    echo ''
    
    for agent in backend frontend qa docs devops; do
        if [ -f "/tmp/agent_$agent.txt" ] && [ -s "/tmp/agent_$agent.txt" ]; then
            while IFS='|' read -r number title; do
                if [ -n "$number" ]; then
                    case $agent in
                        backend)
                            agent_type="golang-fiber-backend"
                            ;;
                        frontend)
                            agent_type="nextjs-frontend-engineer"
                            ;;
                        qa)
                            agent_type="qa-engineer"
                            ;;
                        docs)
                            agent_type="technical-documentation-writer"
                            ;;
                        devops)
                            agent_type="product-manager-orchestrator"
                            ;;
                    esac
                    
                    echo "tasks.push({"
                    echo "  issue: $number,"
                    echo "  title: \"$title\","
                    echo "  agent: \"$agent_type\","
                    echo "  prompt: \"Work on GitHub issue #$number: $title. Fetch the issue details, implement the solution, and create a PR.\""
                    echo "});"
                    echo ""
                fi
            done < /tmp/agent_$agent.txt
        fi
    done
    
    echo '// Execute all tasks in parallel'
    echo 'await Promise.all(tasks.map(task => '
    echo '  Task({'
    echo '    subagent_type: task.agent,'
    echo '    prompt: task.prompt,'
    echo '    description: `Issue #${task.issue}`'
    echo '  })'
    echo '));'
    echo '```'
}

# Check status of all in-progress issues
check_status() {
    local repo=$(get_repo)
    
    echo -e "${BLUE}📊 Checking status of all agent tasks...${NC}"
    echo ""
    
    # In Progress issues
    echo -e "${YELLOW}🔄 In Progress:${NC}"
    gh issue list \
        --repo "$repo" \
        --state open \
        --label "status:in-progress" \
        --json number,title,labels,updatedAt \
        --jq '.[] | "  #\(.number): \(.title) (Updated: \(.updatedAt | fromdate | strftime("%Y-%m-%d %H:%M")))"'
    
    echo ""
    
    # In Review issues
    echo -e "${PURPLE}👀 In Review:${NC}"
    gh issue list \
        --repo "$repo" \
        --state open \
        --label "status:review" \
        --json number,title,labels \
        --jq '.[] | "  #\(.number): \(.title)"'
    
    echo ""
    
    # Recently completed
    echo -e "${GREEN}✅ Recently Completed:${NC}"
    gh issue list \
        --repo "$repo" \
        --state closed \
        --limit 5 \
        --json number,title,closedAt \
        --jq '.[] | "  #\(.number): \(.title) (Closed: \(.closedAt | fromdate | strftime("%Y-%m-%d")))"'
}

# Generate progress report
generate_report() {
    local repo=$(get_repo)
    
    echo -e "${BLUE}📈 Generating Progress Report...${NC}"
    echo ""
    echo "================== AGENT WORKFLOW REPORT =================="
    echo "Repository: $repo"
    echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "==========================================================="
    echo ""
    
    # Count issues by status
    local todo_count=$(gh issue list --repo "$repo" --state open --label "status:todo" --json number --jq '. | length')
    local progress_count=$(gh issue list --repo "$repo" --state open --label "status:in-progress" --json number --jq '. | length')
    local review_count=$(gh issue list --repo "$repo" --state open --label "status:review" --json number --jq '. | length')
    local blocked_count=$(gh issue list --repo "$repo" --state open --label "status:blocked" --json number --jq '. | length')
    
    echo "📊 Issue Status Summary:"
    echo "  • Todo:        $todo_count"
    echo "  • In Progress: $progress_count"
    echo "  • In Review:   $review_count"
    echo "  • Blocked:     $blocked_count"
    echo ""
    
    # Count by agent assignment
    echo "🤖 Agent Assignments:"
    for agent in backend frontend qa docs devops multi; do
        count=$(gh issue list --repo "$repo" --state open --label "agent:$agent" --json number --jq '. | length')
        [ "$count" -gt 0 ] && echo "  • $agent: $count issues"
    done
    echo ""
    
    # Recent activity
    echo "🕐 Recent Activity (last 24 hours):"
    gh issue list \
        --repo "$repo" \
        --state all \
        --json number,title,state,updatedAt \
        --jq '.[] | select((.updatedAt | fromdate) > (now - 86400)) | "  • #\(.number): \(.title) [\(.state)]"' | head -10
    echo ""
    
    echo "==========================================================="
}

# Parse command line arguments
COMMAND=""
REPO=""
LIMIT=""
PRIORITY=""
DRY_RUN="false"

while [[ $# -gt 0 ]]; do
    case $1 in
        fetch|assign|execute|status|report)
            COMMAND=$1
            shift
            ;;
        --repo)
            REPO=$2
            shift 2
            ;;
        --limit)
            LIMIT=$2
            shift 2
            ;;
        --priority)
            PRIORITY=$2
            shift 2
            ;;
        --dry-run)
            DRY_RUN="true"
            shift
            ;;
        --help|-h)
            usage
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
done

# Execute the requested command
case $COMMAND in
    fetch)
        fetch_issues
        ;;
    assign)
        fetch_issues
        assign_issues
        ;;
    execute)
        fetch_issues
        execute_parallel
        ;;
    status)
        check_status
        ;;
    report)
        generate_report
        ;;
    *)
        usage
        ;;
esac