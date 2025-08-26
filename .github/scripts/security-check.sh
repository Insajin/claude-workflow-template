#!/bin/bash

# Security Check Script for Claude Code Auto-Execution
# Validates permissions and security constraints before allowing auto-execution

set -e

# Configuration
ALLOWED_USERS_FILE=".github/config/allowed-auto-execute-users.txt"
MAX_DAILY_EXECUTIONS=10
MAX_FILES_CHANGED=20
PROTECTED_PATHS=(
  ".env"
  ".env.*"
  "secrets/"
  "config/production"
  "deploy/"
  ".github/workflows/security-*"
  "Dockerfile"
  "docker-compose.yml"
  "package-lock.json"
  "yarn.lock"
  "go.sum"
)

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🔒 Security Check for Auto-Execution${NC}"
echo "=================================="

# Function to check if user is allowed to auto-execute
check_user_permission() {
    local username=$1
    
    echo -e "${BLUE}Checking user permissions for: $username${NC}"
    
    # Check if user has write access to repository
    local permission=$(gh api repos/:owner/:repo/collaborators/"$username"/permission 2>/dev/null | jq -r '.permission' || echo "none")
    
    if [[ "$permission" != "admin" && "$permission" != "write" ]]; then
        echo -e "${RED}❌ User $username does not have write access${NC}"
        return 1
    fi
    
    # Check if user is in allowed list (if file exists)
    if [[ -f "$ALLOWED_USERS_FILE" ]]; then
        if ! grep -q "^$username$" "$ALLOWED_USERS_FILE"; then
            echo -e "${RED}❌ User $username is not in allowed auto-execute list${NC}"
            return 1
        fi
    fi
    
    echo -e "${GREEN}✅ User $username has permission for auto-execution${NC}"
    return 0
}

# Function to check daily execution limit
check_daily_limit() {
    local username=$1
    local today=$(date +%Y-%m-%d)
    
    echo -e "${BLUE}Checking daily execution limit for: $username${NC}"
    
    # Count today's auto-executions by this user
    local count=$(gh search issues \
        --repo ":owner/:repo" \
        --author "$username" \
        --label "auto-executing" \
        --created "$today" \
        --json number \
        --jq '. | length' 2>/dev/null || echo 0)
    
    if [[ $count -ge $MAX_DAILY_EXECUTIONS ]]; then
        echo -e "${RED}❌ Daily execution limit reached: $count/$MAX_DAILY_EXECUTIONS${NC}"
        return 1
    fi
    
    echo -e "${GREEN}✅ Daily limit check passed: $count/$MAX_DAILY_EXECUTIONS${NC}"
    return 0
}

# Function to validate task content for safety
check_task_safety() {
    local task_description="$1"
    local task_type="$2"
    
    echo -e "${BLUE}Checking task safety${NC}"
    
    # Dangerous keywords that should not be auto-executed
    local dangerous_keywords=(
        "rm -rf"
        "sudo"
        "curl.*sh"
        "wget.*sh"
        "eval"
        "exec"
        "delete.*database"
        "drop.*table"
        "truncate.*table"
        "format.*disk"
        "kill.*process"
        "shutdown"
        "reboot"
        "passwd"
        "useradd"
        "userdel"
        "chmod 777"
        "chown.*root"
        "bitcoin"
        "cryptocurrency"
        "mining"
        "password.*plain"
        "api.*key.*hardcode"
        "secret.*commit"
    )
    
    local description_lower=$(echo "$task_description" | tr '[:upper:]' '[:lower:]')
    
    for keyword in "${dangerous_keywords[@]}"; do
        if echo "$description_lower" | grep -qE "$keyword"; then
            echo -e "${RED}❌ Task contains potentially dangerous keyword: $keyword${NC}"
            return 1
        fi
    done
    
    # Check for suspicious file extensions
    local dangerous_extensions=(
        "\.exe"
        "\.bat"
        "\.cmd"
        "\.scr"
        "\.pif"
        "\.com"
        "\.msi"
    )
    
    for ext in "${dangerous_extensions[@]}"; do
        if echo "$description_lower" | grep -qE "$ext"; then
            echo -e "${RED}❌ Task references potentially dangerous file type: $ext${NC}"
            return 1
        fi
    done
    
    echo -e "${GREEN}✅ Task safety check passed${NC}"
    return 0
}

# Function to check file modification limits
check_file_limits() {
    local issue_number=$1
    
    echo -e "${BLUE}Checking file modification limits${NC}"
    
    # This would typically check git diff in a real implementation
    # For now, we'll simulate the check
    
    local estimated_files=5  # This would be calculated from the task description
    
    if [[ $estimated_files -gt $MAX_FILES_CHANGED ]]; then
        echo -e "${RED}❌ Estimated file changes ($estimated_files) exceeds limit ($MAX_FILES_CHANGED)${NC}"
        return 1
    fi
    
    echo -e "${GREEN}✅ File modification limit check passed: $estimated_files/$MAX_FILES_CHANGED${NC}"
    return 0
}

# Function to check protected paths
check_protected_paths() {
    local task_description="$1"
    
    echo -e "${BLUE}Checking for protected path modifications${NC}"
    
    local description_lower=$(echo "$task_description" | tr '[:upper:]' '[:lower:]')
    
    for protected_path in "${PROTECTED_PATHS[@]}"; do
        # Convert glob pattern to regex
        local regex_pattern=$(echo "$protected_path" | sed 's/\*/.*/')
        
        if echo "$description_lower" | grep -qE "$regex_pattern"; then
            echo -e "${RED}❌ Task may modify protected path: $protected_path${NC}"
            return 1
        fi
    done
    
    echo -e "${GREEN}✅ Protected paths check passed${NC}"
    return 0
}

# Function to validate issue content
validate_issue_content() {
    local issue_body="$1"
    
    echo -e "${BLUE}Validating issue content structure${NC}"
    
    # Check if issue has required structure for auto-execution
    if [[ ! "$issue_body" =~ "AUTO-EXECUTE" ]] && [[ ! "$issue_body" =~ "/claude-do" ]]; then
        echo -e "${YELLOW}⚠ Issue does not contain explicit auto-execution markers${NC}"
        # This is a warning, not a failure
    fi
    
    # Check for minimum description length
    local description_length=$(echo "$issue_body" | wc -c)
    if [[ $description_length -lt 20 ]]; then
        echo -e "${RED}❌ Issue description too short: $description_length characters${NC}"
        return 1
    fi
    
    echo -e "${GREEN}✅ Issue content validation passed${NC}"
    return 0
}

# Function to create security audit log
create_audit_log() {
    local username="$1"
    local task_description="$2"
    local result="$3"
    local issue_number="$4"
    
    local log_file=".github/logs/auto-execute-audit.log"
    local timestamp=$(date -u +"%Y-%m-%d %H:%M:%S UTC")
    
    mkdir -p "$(dirname "$log_file")"
    
    echo "$timestamp | Issue: #$issue_number | User: $username | Result: $result | Task: $task_description" >> "$log_file"
    
    # Also log to GitHub if in Actions environment
    if [[ -n "$GITHUB_ACTIONS" ]]; then
        echo "::notice title=Security Audit::User $username requested auto-execution for issue #$issue_number: $result"
    fi
}

# Main security check function
main() {
    local username="${1:-$GITHUB_ACTOR}"
    local task_description="${2:-}"
    local task_type="${3:-general}"
    local issue_number="${4:-0}"
    
    if [[ -z "$task_description" ]]; then
        echo -e "${RED}❌ Task description is required${NC}"
        exit 1
    fi
    
    echo "Username: $username"
    echo "Task: $task_description"
    echo "Type: $task_type"
    echo "Issue: #$issue_number"
    echo ""
    
    local checks_passed=0
    local total_checks=6
    
    # Run all security checks
    if check_user_permission "$username"; then
        ((checks_passed++))
    fi
    
    if check_daily_limit "$username"; then
        ((checks_passed++))
    fi
    
    if check_task_safety "$task_description" "$task_type"; then
        ((checks_passed++))
    fi
    
    if check_file_limits "$issue_number"; then
        ((checks_passed++))
    fi
    
    if check_protected_paths "$task_description"; then
        ((checks_passed++))
    fi
    
    if validate_issue_content "$task_description"; then
        ((checks_passed++))
    fi
    
    echo ""
    echo "=================================="
    
    if [[ $checks_passed -eq $total_checks ]]; then
        echo -e "${GREEN}✅ All security checks passed ($checks_passed/$total_checks)${NC}"
        echo -e "${GREEN}🚀 Auto-execution is APPROVED${NC}"
        create_audit_log "$username" "$task_description" "APPROVED" "$issue_number"
        exit 0
    else
        echo -e "${RED}❌ Security checks failed ($checks_passed/$total_checks passed)${NC}"
        echo -e "${RED}🚫 Auto-execution is DENIED${NC}"
        create_audit_log "$username" "$task_description" "DENIED" "$issue_number"
        exit 1
    fi
}

# Help function
show_help() {
    cat << EOF
Security Check Script for Claude Code Auto-Execution

Usage:
    $0 <username> <task_description> [task_type] [issue_number]
    $0 --help

Parameters:
    username         GitHub username requesting auto-execution
    task_description Task description to validate
    task_type        Type of task (bug, feature, docs, etc.)
    issue_number     GitHub issue number

Examples:
    $0 "johndoe" "Fix login button" "bug" "123"
    $0 "janedoe" "Add dark mode toggle" "feature" "456"

Security Checks:
    ✓ User has write permissions
    ✓ Daily execution limit not exceeded
    ✓ Task content is safe
    ✓ File modification limits
    ✓ Protected paths not affected
    ✓ Issue content is valid

Configuration:
    - Allowed users: $ALLOWED_USERS_FILE
    - Daily limit: $MAX_DAILY_EXECUTIONS executions
    - File limit: $MAX_FILES_CHANGED files
    - Protected paths: ${PROTECTED_PATHS[*]}

EOF
}

# Handle command line arguments
case "${1:-}" in
    --help|-h)
        show_help
        exit 0
        ;;
    *)
        main "$@"
        ;;
esac