# Claude Code Workflow - Makefile
# Convenience commands for workflow management

.PHONY: help standup parallel status report labels project init clean test

# Default target
help:
	@echo "🤖 Claude Code Workflow Commands"
	@echo "================================="
	@echo ""
	@echo "Daily Workflow:"
	@echo "  make standup      - Run daily standup report"
	@echo "  make parallel     - Execute parallel agent tasks"
	@echo "  make status       - Check current workflow status"
	@echo "  make report       - Generate progress report"
	@echo ""
	@echo "Setup & Configuration:"
	@echo "  make init         - Initialize repository with workflows"
	@echo "  make labels       - Set up GitHub labels"
	@echo "  make project      - Create GitHub project board"
	@echo ""
	@echo "Issue Management:"
	@echo "  make fetch        - Fetch and categorize open issues"
	@echo "  make assign       - Auto-assign issues to agents"
	@echo "  make execute      - Generate parallel execution plan"
	@echo ""
	@echo "Utilities:"
	@echo "  make test         - Test all scripts"
	@echo "  make clean        - Clean temporary files"
	@echo "  make update       - Update workflows from template"
	@echo ""

# Daily workflow commands
standup:
	@echo "📅 Running daily standup..."
	@bash .github/scripts/daily-standup.sh

standup-post:
	@echo "📅 Running daily standup and posting to GitHub..."
	@bash .github/scripts/daily-standup.sh console --post-to-github

parallel:
	@echo "🚀 Executing parallel agent tasks..."
	@bash .github/scripts/parallel-agents.sh execute

status:
	@echo "📊 Checking workflow status..."
	@bash .github/scripts/parallel-agents.sh status

report:
	@echo "📈 Generating progress report..."
	@bash .github/scripts/parallel-agents.sh report

# Setup commands
init:
	@echo "🔧 Initializing repository..."
	@bash .github/scripts/init-repo.sh

labels:
	@echo "🏷️ Setting up GitHub labels..."
	@bash .github/scripts/setup-labels.sh

project:
	@echo "📋 Creating GitHub project board..."
	@bash .github/scripts/setup-project-board.sh

# Issue management
fetch:
	@echo "📥 Fetching open issues..."
	@bash .github/scripts/parallel-agents.sh fetch

assign:
	@echo "🤖 Assigning issues to agents..."
	@bash .github/scripts/parallel-agents.sh assign

execute:
	@echo "⚡ Generating parallel execution plan..."
	@bash .github/scripts/parallel-agents.sh execute

# Advanced options with parameters
fetch-priority:
	@echo "📥 Fetching high priority issues..."
	@bash .github/scripts/parallel-agents.sh fetch --priority high

fetch-limit:
	@echo "📥 Fetching limited issues..."
	@bash .github/scripts/parallel-agents.sh fetch --limit 5

# Utility commands
test:
	@echo "🧪 Testing all scripts..."
	@for script in .github/scripts/*.sh; do \
		echo "Testing $$script..."; \
		bash -n $$script || exit 1; \
	done
	@echo "✅ All scripts valid"

clean:
	@echo "🧹 Cleaning temporary files..."
	@rm -f /tmp/agent_*.txt
	@rm -f daily-standup-*.md
	@rm -f /tmp/standup.md
	@rm -f /tmp/project-automation.yml
	@echo "✅ Cleaned"

update:
	@echo "🔄 Updating workflows from template..."
	@curl -sSL https://raw.githubusercontent.com/Insajin/claude-workflow-template/main/setup.sh | bash

# Git shortcuts
commit-workflow:
	@git add .github/
	@git commit -m "chore: Update Claude Code workflows" || echo "No changes to commit"

push:
	@git push origin $$(git branch --show-current)

# Docker commands (if applicable)
docker-build:
	@echo "🐳 Building Docker image..."
	@docker build -t claude-workflow .

docker-run:
	@echo "🐳 Running Docker container..."
	@docker run -it --rm claude-workflow

# Environment setup
env-check:
	@echo "🔍 Checking environment..."
	@echo "Git: $$(git --version)"
	@echo "GitHub CLI: $$(gh --version | head -1)"
	@echo "Current repo: $$(git remote get-url origin 2>/dev/null || echo 'Not set')"
	@echo "Current branch: $$(git branch --show-current)"

# Quick actions
quick-fix:
	@echo "🔧 Quick fix workflow:"
	@make fetch-priority
	@make assign
	@make parallel

daily:
	@echo "☀️ Starting daily workflow..."
	@make standup
	@make status
	@make fetch
	@echo "Ready to work! Run 'make parallel' to execute tasks."

# Installation helpers
install-gh:
	@echo "📦 Installing GitHub CLI..."
	@if [ "$$(uname)" = "Darwin" ]; then \
		brew install gh; \
	elif [ "$$(uname)" = "Linux" ]; then \
		curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg; \
		echo "deb [arch=$$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null; \
		sudo apt update && sudo apt install gh; \
	else \
		echo "Please install GitHub CLI manually from https://cli.github.com"; \
	fi

# Help for specific features
help-agents:
	@echo "🤖 Available Claude Code Agents:"
	@echo "  • golang-fiber-backend      - Go backend development"
	@echo "  • nextjs-frontend-engineer  - Next.js frontend"
	@echo "  • flutter-flame-game-dev    - Flutter mobile apps"
	@echo "  • qa-engineer               - Testing and QA"
	@echo "  • technical-documentation-writer - Documentation"
	@echo "  • product-manager-orchestrator - Project coordination"
	@echo "  • code-reviewer             - Code review and analysis"

help-labels:
	@echo "🏷️ GitHub Label Categories:"
	@echo "  Priority: critical, high, medium, low"
	@echo "  Status:   todo, in-progress, review, testing, blocked, done"
	@echo "  Type:     feature, bug, docs, devops, refactor, test"
	@echo "  Agent:    backend, frontend, qa, docs, devops, multi"
	@echo "  Size:     xs, s, m, l, xl"