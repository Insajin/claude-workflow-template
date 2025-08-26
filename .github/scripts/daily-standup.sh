#!/bin/bash

# Daily Standup Automation Script
# Generates a comprehensive daily report for Claude Code workflow

set -e

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

# Configuration
REPO=${REPO:-"Insajin/Cash-Claw"}
OUTPUT_FORMAT=${1:-"console"} # console, markdown, or slack

# Header
print_header() {
    local date=$(date '+%Y-%m-%d')
    local time=$(date '+%H:%M')
    
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "# 🌅 Daily Standup Report"
        echo "**Date:** $date | **Time:** $time | **Repository:** $REPO"
        echo "---"
    else
        echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║${NC}          ${YELLOW}🌅 DAILY STANDUP REPORT${NC}                        ${CYAN}║${NC}"
        echo -e "${CYAN}║${NC}  Date: $date  Time: $time                     ${CYAN}║${NC}"
        echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
    fi
    echo ""
}

# Yesterday's accomplishments
print_yesterday() {
    local yesterday=$(date -v-1d '+%Y-%m-%d' 2>/dev/null || date -d 'yesterday' '+%Y-%m-%d')
    
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 📅 Yesterday's Accomplishments"
    else
        echo -e "${GREEN}📅 YESTERDAY'S ACCOMPLISHMENTS${NC}"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    fi
    
    # Issues closed yesterday
    local closed_issues=$(gh issue list \
        --repo "$REPO" \
        --state closed \
        --search "closed:>=$yesterday" \
        --json number,title,closedAt,labels \
        --jq '.[] | select((.closedAt | fromdate) >= (now - 86400))')
    
    if [ -n "$closed_issues" ]; then
        echo "$closed_issues" | jq -r '"  ✅ #\(.number): \(.title)"'
    else
        echo "  No issues closed yesterday"
    fi
    
    # PRs merged yesterday
    echo ""
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "### 🔀 Merged Pull Requests"
    else
        echo -e "${GREEN}Merged PRs:${NC}"
    fi
    
    gh pr list \
        --repo "$REPO" \
        --state merged \
        --search "merged:>=$yesterday" \
        --json number,title,mergedAt \
        --jq '.[] | select((.mergedAt | fromdate) >= (now - 86400)) | "  🔀 #\(.number): \(.title)"' || echo "  No PRs merged yesterday"
    
    echo ""
}

# Today's focus
print_today() {
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 🎯 Today's Focus"
    else
        echo -e "${BLUE}🎯 TODAY'S FOCUS${NC}"
        echo "━━━━━━━━━━━━━━━━"
    fi
    
    # In-progress issues
    echo ""
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "### 🔄 In Progress"
    else
        echo -e "${YELLOW}In Progress:${NC}"
    fi
    
    gh issue list \
        --repo "$REPO" \
        --state open \
        --label "status:in-progress" \
        --json number,title,assignees,labels \
        --jq '.[] | "  🔄 #\(.number): \(.title) \(if .assignees | length > 0 then "(@" + (.assignees | map(.login) | join(", @")) + ")" else "" end)"' || echo "  No issues in progress"
    
    # Ready to start
    echo ""
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "### 📋 Ready to Start"
    else
        echo -e "${YELLOW}Ready to Start:${NC}"
    fi
    
    gh issue list \
        --repo "$REPO" \
        --state open \
        --label "status:todo" \
        --label "priority:high" \
        --json number,title,labels \
        --jq '.[:3] | .[] | "  📋 #\(.number): \(.title)"' || echo "  No high-priority issues ready"
    
    echo ""
}

# Blockers and concerns
print_blockers() {
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 🚧 Blockers & Concerns"
    else
        echo -e "${RED}🚧 BLOCKERS & CONCERNS${NC}"
        echo "━━━━━━━━━━━━━━━━━━━━━"
    fi
    
    # Blocked issues
    local blocked=$(gh issue list \
        --repo "$REPO" \
        --state open \
        --label "status:blocked" \
        --json number,title,body \
        --jq '.[] | "  ⛔ #\(.number): \(.title)"')
    
    if [ -n "$blocked" ]; then
        echo "$blocked"
    else
        echo "  ✅ No blockers"
    fi
    
    # Stale PRs (open for more than 3 days)
    echo ""
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "### 📌 Stale Pull Requests"
    else
        echo -e "${RED}Stale PRs (>3 days):${NC}"
    fi
    
    gh pr list \
        --repo "$REPO" \
        --state open \
        --json number,title,createdAt \
        --jq '.[] | select((.createdAt | fromdate) < (now - 259200)) | "  ⏰ #\(.number): \(.title) (opened \((now - (.createdAt | fromdate)) / 86400 | floor) days ago)"' || echo "  No stale PRs"
    
    echo ""
}

# Agent workload
print_agent_workload() {
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 🤖 Agent Workload Distribution"
    else
        echo -e "${PURPLE}🤖 AGENT WORKLOAD DISTRIBUTION${NC}"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    fi
    echo ""
    
    for agent in backend frontend qa docs devops multi; do
        local count=$(gh issue list \
            --repo "$REPO" \
            --state open \
            --label "agent:$agent" \
            --json number \
            --jq '. | length')
        
        if [ "$count" -gt 0 ]; then
            # Create a simple bar chart
            local bar=""
            for ((i=0; i<$count && i<20; i++)); do
                bar="${bar}█"
            done
            
            printf "  %-10s: %2d %s\n" "$agent" "$count" "$bar"
        fi
    done
    
    echo ""
}

# Metrics
print_metrics() {
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 📊 Key Metrics"
    else
        echo -e "${CYAN}📊 KEY METRICS${NC}"
        echo "━━━━━━━━━━━━━━"
    fi
    echo ""
    
    # Calculate metrics
    local total_open=$(gh issue list --repo "$REPO" --state open --json number --jq '. | length')
    local todo=$(gh issue list --repo "$REPO" --state open --label "status:todo" --json number --jq '. | length')
    local in_progress=$(gh issue list --repo "$REPO" --state open --label "status:in-progress" --json number --jq '. | length')
    local in_review=$(gh issue list --repo "$REPO" --state open --label "status:review" --json number --jq '. | length')
    local blocked=$(gh issue list --repo "$REPO" --state open --label "status:blocked" --json number --jq '. | length')
    
    # This week's velocity
    local week_start=$(date -v-7d '+%Y-%m-%d' 2>/dev/null || date -d '7 days ago' '+%Y-%m-%d')
    local closed_this_week=$(gh issue list \
        --repo "$REPO" \
        --state closed \
        --search "closed:>=$week_start" \
        --json number \
        --jq '. | length')
    
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "| Metric | Value |"
        echo "|--------|-------|"
        echo "| Total Open Issues | $total_open |"
        echo "| Todo | $todo |"
        echo "| In Progress | $in_progress |"
        echo "| In Review | $in_review |"
        echo "| Blocked | $blocked |"
        echo "| Weekly Velocity | $closed_this_week issues/week |"
    else
        echo "  📈 Total Open Issues: $total_open"
        echo "     • Todo:        $todo"
        echo "     • In Progress: $in_progress"
        echo "     • In Review:   $in_review"
        echo "     • Blocked:     $blocked"
        echo ""
        echo "  ⚡ Weekly Velocity: $closed_this_week issues closed"
    fi
    
    # Calculate completion rate
    if [ "$total_open" -gt 0 ]; then
        local completion_rate=$((closed_this_week * 100 / (total_open + closed_this_week)))
        echo ""
        echo "  📊 Completion Rate: ${completion_rate}% this week"
    fi
    
    echo ""
}

# Action items
print_actions() {
    if [ "$OUTPUT_FORMAT" = "markdown" ]; then
        echo "## 🎬 Recommended Actions"
    else
        echo -e "${GREEN}🎬 RECOMMENDED ACTIONS${NC}"
        echo "━━━━━━━━━━━━━━━━━━━━━"
    fi
    echo ""
    
    # Check for issues needing triage
    local needs_triage=$(gh issue list \
        --repo "$REPO" \
        --state open \
        --label "needs-triage" \
        --json number \
        --jq '. | length')
    
    if [ "$needs_triage" -gt 0 ]; then
        echo "  1. ⚠️  Triage $needs_triage new issue(s)"
    fi
    
    # Check for PRs needing review
    local needs_review=$(gh pr list \
        --repo "$REPO" \
        --state open \
        --json number,isDraft \
        --jq '[.[] | select(.isDraft == false)] | length')
    
    if [ "$needs_review" -gt 0 ]; then
        echo "  2. 👀 Review $needs_review open PR(s)"
    fi
    
    # Check agent balance
    echo "  3. 🤖 Run parallel agent execution: ./parallel-agents.sh execute"
    echo "  4. 📝 Update project documentation"
    
    echo ""
}

# Generate report based on format
generate_report() {
    case "$OUTPUT_FORMAT" in
        markdown)
            {
                print_header
                print_yesterday
                print_today
                print_blockers
                print_agent_workload
                print_metrics
                print_actions
                echo "---"
                echo "*Generated by Claude Code Daily Standup Bot*"
            } > daily-standup-$(date +%Y%m%d).md
            echo "Report saved to daily-standup-$(date +%Y%m%d).md"
            ;;
        slack)
            # Format for Slack webhook
            {
                echo '{"text": "Daily Standup Report", "blocks": ['
                echo '{"type": "header", "text": {"type": "plain_text", "text": "🌅 Daily Standup Report"}},'
                echo '{"type": "section", "text": {"type": "mrkdwn", "text": "'
                print_yesterday | sed 's/"/\\"/g' | tr '\n' ' '
                echo '"}}]}'
            }
            ;;
        *)
            # Console output (default)
            print_header
            print_yesterday
            print_today
            print_blockers
            print_agent_workload
            print_metrics
            print_actions
            
            echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
            echo -e "${CYAN}║${NC}           ${GREEN}✅ Standup Complete${NC}                           ${CYAN}║${NC}"
            echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
            ;;
    esac
}

# Main execution
generate_report

# Optional: Post to GitHub issue as a comment
if [ "$2" = "--post-to-github" ]; then
    echo ""
    echo "Posting standup to GitHub..."
    
    # Create or find standup issue
    STANDUP_ISSUE=$(gh issue list \
        --repo "$REPO" \
        --state open \
        --label "standup" \
        --json number \
        --jq '.[0].number')
    
    if [ -z "$STANDUP_ISSUE" ]; then
        STANDUP_ISSUE=$(gh issue create \
            --repo "$REPO" \
            --title "Daily Standup Reports" \
            --body "This issue contains daily standup reports." \
            --label "standup")
    fi
    
    # Post today's standup as a comment
    ./daily-standup.sh markdown > /tmp/standup.md
    gh issue comment "$STANDUP_ISSUE" \
        --repo "$REPO" \
        --body-file /tmp/standup.md
    
    echo "Posted to issue #$STANDUP_ISSUE"
fi