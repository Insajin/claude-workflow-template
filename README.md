# 🤖 Claude Code Workflow Template

[![GitHub Template](https://img.shields.io/badge/GitHub-Template-blue?logo=github)](https://github.com/Insajin/claude-workflow-template)
[![Claude Code](https://img.shields.io/badge/Claude-Code-purple)](https://claude.ai/code)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Supercharge your development workflow with Claude Code integration! This template provides automated GitHub workflows, parallel agent execution, and intelligent project management - all optimized for Claude Code.

## ✨ Features

### 🚀 One-Click Installation
```bash
curl -sSL https://raw.githubusercontent.com/Insajin/claude-workflow-template/main/setup.sh | bash
```

### 📱 **NEW: Mobile Auto-Execution**
Create GitHub issues on mobile and let Claude Code work automatically:
- **Auto-Execute Template**: Mobile-optimized issue template
- **Quick Commands**: `/claude-do fix login bug` in comments
- **Emoji Commands**: Just comment 🚀 for instant execution
- **Real-time Notifications**: Get updates on your phone

### 🎯 Smart Project Detection
Automatically detects your project type and applies appropriate workflows:
- **Mobile**: Flutter, React Native, iOS, Android
- **Web**: Next.js, Nuxt, React, Vue
- **Backend**: Go, Python, Node.js, Java
- **And more!**

### 🤝 GitHub Integration
- **Issue Templates**: Standardized templates for features, bugs, docs, **+ auto-execution**
- **Automated Labels**: 30+ pre-configured labels for organization
- **Project Boards**: Kanban-style project management
- **PR Reviews**: Automated Claude Code reviews on pull requests
- **Mobile Commands**: Korean + English command support

### 🏃‍♂️ Parallel Agent Execution
Run multiple Claude Code agents simultaneously:
```bash
./parallel-agents.sh execute
```

### 📊 Daily Standups
Automated daily reports with metrics and insights:
```bash
./daily-standup.sh
```

### 🔒 Security Controls
- **Permission Checks**: Only authorized users can auto-execute
- **Daily Limits**: Rate limiting for safety
- **Content Filtering**: Dangerous commands blocked
- **Audit Logging**: Full execution tracking

## 🚀 Quick Start

### Option 1: Use as GitHub Template

1. Click "Use this template" button above
2. Create your new repository
3. Clone and start coding!

### Option 2: Install in Existing Project

```bash
# One-line installation
curl -sSL https://raw.githubusercontent.com/Insajin/claude-workflow-template/main/setup.sh | bash

# Or clone and run locally
git clone https://github.com/Insajin/claude-workflow-template
cd claude-workflow-template
./setup.sh
```

### Option 3: Manual Installation

```bash
# Download specific components
mkdir -p .github
curl -L https://github.com/Insajin/claude-workflow-template/archive/main.tar.gz | tar xz
cp -r claude-workflow-template-main/.github/* .github/
```

## 📱 Mobile Auto-Execution

### Quick Mobile Commands
From any GitHub issue comment on your phone:

```bash
/claude-do fix login button bug
/수정 로그인 버튼 오류  
🚀  # Just an emoji for instant execution
```

### Auto-Execute Issue Template
1. Open GitHub mobile app
2. Create new issue
3. Select "🤖 Auto Execute Task" template
4. Check boxes for task type, agent, priority
5. Submit - Claude Code does the rest!

### Mobile Commands Reference
| English | 한국어 | Action |
|---------|--------|---------|
| `/claude-do [task]` | `/실행 [작업]` | Execute any task |
| `/fix [bug]` | `/수정 [버그]` | Fix a bug |
| `/implement [feature]` | `/구현 [기능]` | Add feature |
| `/backend [task]` | `/백엔드 [작업]` | Backend work |
| `/mobile [task]` | `/모바일 [작업]` | Mobile work |
| `🚀` | `🚀` | Quick execute |
| `🔧` | `🔧` | Quick fix |

**📖 Full Mobile Guide**: [MOBILE_GUIDE.md](MOBILE_GUIDE.md)

## 📁 Project Structure

```
.github/
├── ISSUE_TEMPLATE/       # GitHub issue templates
│   ├── feature_request.md
│   ├── bug_report.md
│   ├── documentation.md
│   └── devops.md
├── workflows/            # GitHub Actions workflows
│   ├── claude-review.yml # Automated PR reviews
│   ├── issue-automation.yml
│   └── [project-specific].yml
└── scripts/              # Automation scripts
    ├── setup-labels.sh   # GitHub label setup
    ├── parallel-agents.sh # Parallel execution
    ├── daily-standup.sh  # Daily reports
    └── init-repo.sh      # Project initialization

templates/                # Project-type specific workflows
├── mobile/              # Flutter, React Native, iOS, Android
├── backend/             # Go, Python, Node.js, Java
└── web/                 # Next.js, Nuxt, React, Vue
```

## 🎮 Usage

### Setting Up Labels
```bash
# Automatically create 30+ GitHub labels
./.github/scripts/setup-labels.sh
```

### Managing Issues with Parallel Agents
```bash
# Fetch and categorize open issues
./parallel-agents.sh fetch

# Auto-assign to appropriate agents
./parallel-agents.sh assign

# Generate parallel execution code for Claude
./parallel-agents.sh execute

# Check status
./parallel-agents.sh status

# Generate progress report
./parallel-agents.sh report
```

### Daily Workflow
```bash
# Morning standup
make standup

# Execute parallel tasks
make parallel

# Check status
make status

# End of day report
make report
```

## 🏷️ Label System

| Category | Labels | Purpose |
|----------|--------|---------|
| **Priority** | `critical`, `high`, `medium`, `low` | Task prioritization |
| **Status** | `todo`, `in-progress`, `review`, `testing`, `blocked`, `done` | Workflow tracking |
| **Type** | `feature`, `bug`, `docs`, `devops`, `refactor`, `test` | Issue categorization |
| **Agent** | `backend`, `frontend`, `qa`, `docs`, `devops`, `multi` | Claude agent assignment |
| **Size** | `xs`, `s`, `m`, `l`, `xl` | Effort estimation |

## 🤖 Claude Code Integration

### Parallel Agent Execution
```javascript
// Generated by parallel-agents.sh execute
await Promise.all([
  Task({
    subagent_type: "golang-fiber-backend",
    prompt: "Work on issue #123: Implement auth API",
    description: "Backend task"
  }),
  Task({
    subagent_type: "nextjs-frontend-engineer",
    prompt: "Work on issue #124: Create login UI",
    description: "Frontend task"
  }),
  Task({
    subagent_type: "qa-engineer",
    prompt: "Work on issue #125: Write E2E tests",
    description: "Testing task"
  })
]);
```

### Available Agents
- `golang-fiber-backend` - Go backend development
- `nextjs-frontend-engineer` - Next.js frontend
- `flutter-flame-game-dev` - Flutter mobile apps
- `qa-engineer` - Testing and QA
- `technical-documentation-writer` - Documentation
- `product-manager-orchestrator` - Project coordination
- `code-reviewer` - Code review and analysis

## 📋 Makefile Commands

```bash
make help        # Show all available commands
make standup     # Run daily standup
make parallel    # Execute parallel agents
make status      # Check workflow status
make report      # Generate progress report
make labels      # Setup GitHub labels
make project     # Create project board
```

## 🔧 Configuration

### Customizing for Your Project

1. **Edit workflows**: Modify `.github/workflows/` files
2. **Update templates**: Customize `.github/ISSUE_TEMPLATE/`
3. **Configure scripts**: Adjust `.github/scripts/` for your needs
4. **Add project-specific workflows**: Place in `templates/` directory

### Environment Variables
```bash
# Optional configuration
export REPO="owner/name"  # GitHub repository
export PRIORITY="high"     # Default priority filter
export LIMIT=20           # Issue fetch limit
```

## 📊 Metrics & Reporting

Daily standup reports include:
- Yesterday's accomplishments
- Today's focus areas
- Blockers and concerns
- Agent workload distribution
- Key performance metrics
- Recommended actions

## 🚢 CI/CD Workflows

### Mobile Apps
- **Flutter**: Build, test, and deploy for iOS/Android/Web
- **React Native**: E2E testing with Detox, multi-platform builds

### Web Applications
- **Next.js**: SSR/SSG optimization, Lighthouse CI, Vercel deployment
- **Nuxt**: Universal app builds, performance monitoring

### Backend Services
- **Go**: Multi-architecture builds, Docker images, security scanning
- **Python**: Testing, linting, dependency management

## 🔒 Security

- Automated security scanning with Trivy
- Dependency vulnerability checks
- Code quality analysis with language-specific linters
- Secret scanning prevention

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing`)
5. Open a Pull Request

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details

## 🙏 Acknowledgments

- [Claude Code](https://claude.ai/code) by Anthropic
- GitHub Actions community
- Open source contributors

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/Insajin/claude-workflow-template/issues)
- **Discussions**: [GitHub Discussions](https://github.com/Insajin/claude-workflow-template/discussions)
- **Documentation**: [Wiki](https://github.com/Insajin/claude-workflow-template/wiki)

---

<div align="center">
  <strong>Built with ❤️ for Claude Code developers</strong>
  <br>
  <em>Making AI-assisted development more efficient, one workflow at a time</em>
</div>