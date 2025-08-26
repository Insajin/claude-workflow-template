# CLAUDE.md - Claude Code Project Guide

This file provides specific guidance for Claude Code instances working with this repository.

## Project Overview

This repository uses the Claude Code Workflow Template for automated GitHub integration and parallel agent execution. The workflow is designed to maximize efficiency through intelligent task distribution and automation.

## Workflow Commands

### Daily Operations
```bash
# Morning routine
make standup       # Check yesterday's progress and today's tasks
make fetch         # Get new issues from GitHub
make parallel      # Execute parallel agent tasks

# During the day
make status        # Check current progress
make execute       # Generate new parallel execution plan

# End of day
make report        # Generate progress report
make standup-post  # Post standup to GitHub
```

## Agent Assignment Strategy

When working with issues, assign them to the appropriate specialized agent:

| Issue Type | Recommended Agent | Command |
|------------|------------------|---------|
| API Development | `golang-fiber-backend` | Backend implementation |
| UI/Frontend | `nextjs-frontend-engineer` | Frontend development |
| Mobile App | `flutter-flame-game-dev` | Mobile development |
| Testing | `qa-engineer` | Test creation and execution |
| Documentation | `technical-documentation-writer` | Docs and guides |
| Architecture | `product-manager-orchestrator` | High-level planning |
| Code Quality | `code-reviewer` | Review and refactoring |

## Parallel Execution Best Practices

### Efficient Task Distribution
```javascript
// Example: Distribute related tasks to appropriate agents
await Promise.all([
  // Backend task
  Task({
    subagent_type: "golang-fiber-backend",
    prompt: "Implement user authentication endpoint with JWT",
    description: "Backend API"
  }),
  
  // Frontend task
  Task({
    subagent_type: "nextjs-frontend-engineer",
    prompt: "Create login form component with validation",
    description: "Frontend UI"
  }),
  
  // Testing task
  Task({
    subagent_type: "qa-engineer",
    prompt: "Write E2E tests for login flow",
    description: "Testing"
  }),
  
  // Documentation task
  Task({
    subagent_type: "technical-documentation-writer",
    prompt: "Document authentication API endpoints",
    description: "Documentation"
  })
]);
```

### Task Dependencies
When tasks have dependencies, execute them in phases:

```javascript
// Phase 1: Backend implementation
const backendResult = await Task({
  subagent_type: "golang-fiber-backend",
  prompt: "Create CRUD API for products",
  description: "Backend setup"
});

// Phase 2: Parallel frontend and testing
await Promise.all([
  Task({
    subagent_type: "nextjs-frontend-engineer",
    prompt: "Create product listing UI using the API",
    description: "Frontend"
  }),
  Task({
    subagent_type: "qa-engineer",
    prompt: "Test product CRUD operations",
    description: "API Testing"
  })
]);
```

## Issue Management

### Labeling Convention
Always apply appropriate labels to issues:

1. **Priority**: Set based on business impact
   - `priority:critical` - Production issues
   - `priority:high` - Feature blockers
   - `priority:medium` - Standard features
   - `priority:low` - Nice-to-have

2. **Agent**: Assign primary agent
   - Use `agent:multi` when multiple agents needed
   - Be specific when possible

3. **Size**: Estimate effort
   - `size:xs` - < 1 hour
   - `size:s` - 1-2 hours
   - `size:m` - 2-8 hours
   - `size:l` - 8-24 hours
   - `size:xl` - > 24 hours

## Code Standards

### Commit Messages
Follow conventional commits:
```bash
feat: Add user authentication
fix: Resolve memory leak in worker
docs: Update API documentation
test: Add unit tests for auth service
chore: Update dependencies
```

### PR Description Template
```markdown
## Summary
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Performance improvement

## Testing
- [ ] Unit tests pass
- [ ] E2E tests pass
- [ ] Manual testing completed

## Checklist
- [ ] Code follows project standards
- [ ] Documentation updated
- [ ] No console.log statements
- [ ] No hardcoded secrets
```

## Automation Triggers

### Issue Comments Commands
Use these in issue comments:
- `/priority high` - Set priority
- `/agent backend` - Assign to agent
- `/estimate m` - Set size estimate
- `/status in-progress` - Update status

### PR Review Triggers
- `@claude-review` - Trigger detailed review
- `@claude-test` - Run test suite
- `@claude-deploy` - Deploy to staging

## Performance Optimization

### Parallel Execution Limits
- Maximum 5 agents running simultaneously
- Batch related tasks together
- Use `agent:multi` for complex features

### Resource Management
```javascript
// Good: Batched execution
const tasks = issues.map(issue => ({
  subagent_type: detectAgent(issue),
  prompt: `Work on issue #${issue.number}`,
  description: issue.title
}));
await Promise.all(tasks.slice(0, 5)); // Limit to 5 parallel

// Bad: Sequential execution
for (const issue of issues) {
  await Task({...}); // Slow!
}
```

## Debugging

### Check Workflow Status
```bash
# View all running workflows
gh workflow list

# View specific workflow runs
gh run list --workflow=claude-review.yml

# View workflow logs
gh run view [run-id] --log
```

### Common Issues

1. **Labels not applying**
   - Check GitHub token permissions
   - Run `make labels` manually

2. **Parallel execution failing**
   - Check issue formatting
   - Verify agent availability
   - Review error logs

3. **Standup not posting**
   - Verify GitHub CLI authentication
   - Check repository permissions

## Best Practices

1. **Start each day with standup**
   - Review yesterday's work
   - Plan today's tasks
   - Identify blockers early

2. **Use parallel execution for independent tasks**
   - UI and API development
   - Documentation and testing
   - Multiple bug fixes

3. **Keep issues atomic**
   - One feature per issue
   - Clear acceptance criteria
   - Proper labeling

4. **Regular status checks**
   - Monitor agent progress
   - Update issue status
   - Communicate blockers

## Project-Specific Configuration

### Environment Variables
```bash
# Optional: Set default repository
export REPO="owner/name"

# Optional: Set priority filter
export PRIORITY="high"

# Optional: Set issue limit
export LIMIT=10
```

### Custom Workflows
Add project-specific workflows to:
- `.github/workflows/custom-*.yml`
- `templates/[type]/custom-*.yml`

## Quick Reference

### Essential Commands
```bash
make help          # Show all commands
make daily         # Complete daily workflow
make quick-fix     # Priority issue resolution
make env-check     # Verify environment
```

### Agent Selection Matrix
| Task | Primary Agent | Support Agent |
|------|--------------|---------------|
| REST API | `golang-fiber-backend` | `qa-engineer` |
| GraphQL | `golang-fiber-backend` | `technical-documentation-writer` |
| React UI | `nextjs-frontend-engineer` | `qa-engineer` |
| Mobile UI | `flutter-flame-game-dev` | `qa-engineer` |
| Database | `golang-fiber-backend` | `technical-documentation-writer` |
| DevOps | `product-manager-orchestrator` | `technical-documentation-writer` |
| Docs | `technical-documentation-writer` | - |
| Testing | `qa-engineer` | - |
| Review | `code-reviewer` | - |

## Updates and Maintenance

To update workflows from template:
```bash
make update
```

To contribute improvements:
1. Fork the template repository
2. Make improvements
3. Submit PR with description
4. Update version in `project-config.json`

---

Remember: The goal is efficient, parallel execution with proper task distribution. When in doubt, check the standup report and execute in parallel!