#!/usr/bin/env node

/**
 * Mobile Issue Parser for Claude Code Auto-Execution
 * Parses GitHub issues created from mobile devices and extracts execution parameters
 */

const fs = require('fs');
const path = require('path');

class MobileIssueParser {
  constructor() {
    this.agentMap = {
      'backend': 'golang-fiber-backend',
      'frontend': 'nextjs-frontend-engineer', 
      'mobile': 'flutter-flame-game-dev',
      'qa': 'qa-engineer',
      'docs': 'technical-documentation-writer',
      'devops': 'product-manager-orchestrator',
      'auto': 'general-purpose'
    };
    
    this.priorityMap = {
      'critical': 'critical',
      'high': 'high', 
      'medium': 'medium',
      'low': 'low',
      '긴급': 'critical',
      '높음': 'high',
      '보통': 'medium', 
      '낮음': 'low'
    };
    
    this.taskTypeMap = {
      'bug': 'bug',
      'feature': 'feature',
      'refactor': 'refactor',
      'docs': 'docs',
      'test': 'test',
      '버그': 'bug',
      '기능': 'feature',
      '문서': 'docs',
      '테스트': 'test'
    };
  }

  /**
   * Parse issue content and extract execution parameters
   */
  parseIssue(issueTitle, issueBody, labels = []) {
    const result = {
      shouldExecute: false,
      agent: 'general-purpose',
      taskType: 'general',
      priority: 'medium',
      description: '',
      autoOptions: {
        immediateExecution: false,
        autoCreatePR: true,
        autoRunTests: true,
        requireReview: true,
        mergeOnTestPass: false
      },
      triggers: []
    };

    // Check if auto-execution should trigger
    result.shouldExecute = this.shouldAutoExecute(issueTitle, issueBody, labels);
    
    if (!result.shouldExecute) {
      return result;
    }

    // Parse agent from checkboxes or labels
    result.agent = this.parseAgent(issueBody, labels);
    
    // Parse task type
    result.taskType = this.parseTaskType(issueTitle, issueBody, labels);
    
    // Parse priority
    result.priority = this.parsePriority(issueBody, labels);
    
    // Parse description
    result.description = this.parseDescription(issueTitle, issueBody);
    
    // Parse auto options
    result.autoOptions = this.parseAutoOptions(issueBody);
    
    // Identify trigger methods
    result.triggers = this.identifyTriggers(issueTitle, issueBody, labels);

    return result;
  }

  /**
   * Determine if issue should trigger auto-execution
   */
  shouldAutoExecute(title, body, labels) {
    // 1. Has auto-execute label
    if (labels.some(label => label.name === 'auto-execute')) {
      return true;
    }
    
    // 2. Title starts with [AUTO]
    if (title.toLowerCase().startsWith('[auto]')) {
      return true;
    }
    
    // 3. Body contains AUTO-EXECUTE marker
    if (body && body.includes('<!-- AUTO-EXECUTE -->')) {
      return true;
    }
    
    // 4. Contains /claude-do command
    if (body && body.includes('/claude-do')) {
      return true;
    }
    
    // 5. Korean auto keywords
    const koreanAutoKeywords = ['자동실행', '자동 실행', '오토'];
    if (koreanAutoKeywords.some(keyword => 
      title.includes(keyword) || (body && body.includes(keyword))
    )) {
      return true;
    }

    return false;
  }

  /**
   * Parse agent from checkboxes in issue body
   */
  parseAgent(body, labels) {
    if (!body) return this.agentMap.auto;
    
    // Check for agent labels first
    for (const label of labels) {
      if (label.name.startsWith('agent:')) {
        const agentType = label.name.replace('agent:', '');
        return this.agentMap[agentType] || this.agentMap.auto;
      }
    }
    
    // Parse from checkboxes
    const agentPatterns = [
      { regex: /- \[x\] 🔙 백엔드|Backend/i, agent: 'backend' },
      { regex: /- \[x\] 🎨 프론트엔드|Frontend/i, agent: 'frontend' },
      { regex: /- \[x\] 📱 모바일|Mobile/i, agent: 'mobile' },
      { regex: /- \[x\] 🧪 테스트|Testing/i, agent: 'qa' },
      { regex: /- \[x\] 📖 문서|Documentation/i, agent: 'docs' },
      { regex: /- \[x\] 🤖 자동 선택|Auto Select/i, agent: 'auto' }
    ];
    
    for (const pattern of agentPatterns) {
      if (pattern.regex.test(body)) {
        return this.agentMap[pattern.agent];
      }
    }
    
    // Auto-detect based on content
    if (this.containsKeywords(body, ['API', 'backend', 'server', '백엔드', '서버'])) {
      return this.agentMap.backend;
    }
    if (this.containsKeywords(body, ['UI', 'frontend', '프론트엔드', '화면'])) {
      return this.agentMap.frontend;
    }
    if (this.containsKeywords(body, ['mobile', 'app', '모바일', '앱'])) {
      return this.agentMap.mobile;
    }
    if (this.containsKeywords(body, ['test', 'testing', '테스트'])) {
      return this.agentMap.qa;
    }
    if (this.containsKeywords(body, ['docs', 'documentation', '문서'])) {
      return this.agentMap.docs;
    }

    return this.agentMap.auto;
  }

  /**
   * Parse task type from title and body
   */
  parseTaskType(title, body, labels) {
    // Check labels first
    for (const label of labels) {
      if (label.name.startsWith('type:')) {
        const type = label.name.replace('type:', '');
        return this.taskTypeMap[type] || 'general';
      }
    }
    
    // Parse from checkboxes
    if (body) {
      const typePatterns = [
        { regex: /- \[x\] 🐛 버그|Bug Fix/i, type: 'bug' },
        { regex: /- \[x\] ✨ 새 기능|New Feature/i, type: 'feature' },
        { regex: /- \[x\] 🔧 리팩토링|Refactoring/i, type: 'refactor' },
        { regex: /- \[x\] 📚 문서화|Documentation/i, type: 'docs' },
        { regex: /- \[x\] 🧪 테스트|Testing/i, type: 'test' }
      ];
      
      for (const pattern of typePatterns) {
        if (pattern.regex.test(body)) {
          return pattern.type;
        }
      }
    }
    
    // Auto-detect from title
    const titleLower = title.toLowerCase();
    if (this.containsKeywords(titleLower, ['fix', 'bug', '버그', '수정'])) {
      return 'bug';
    }
    if (this.containsKeywords(titleLower, ['add', 'feature', 'implement', '추가', '기능'])) {
      return 'feature';
    }
    if (this.containsKeywords(titleLower, ['refactor', '리팩터', '개선'])) {
      return 'refactor';
    }
    if (this.containsKeywords(titleLower, ['docs', 'documentation', '문서'])) {
      return 'docs';
    }
    if (this.containsKeywords(titleLower, ['test', '테스트'])) {
      return 'test';
    }

    return 'general';
  }

  /**
   * Parse priority from checkboxes or labels
   */
  parsePriority(body, labels) {
    // Check labels first
    for (const label of labels) {
      if (label.name.startsWith('priority:')) {
        const priority = label.name.replace('priority:', '');
        return this.priorityMap[priority] || 'medium';
      }
    }
    
    if (!body) return 'medium';
    
    // Parse from checkboxes
    const priorityPatterns = [
      { regex: /- \[x\] 🚨 긴급|Critical/i, priority: 'critical' },
      { regex: /- \[x\] 🔴 높음|High/i, priority: 'high' },
      { regex: /- \[x\] 🟡 보통|Medium/i, priority: 'medium' },
      { regex: /- \[x\] 🟢 낮음|Low/i, priority: 'low' }
    ];
    
    for (const pattern of priorityPatterns) {
      if (pattern.regex.test(body)) {
        return pattern.priority;
      }
    }

    return 'medium';
  }

  /**
   * Parse description from title and body
   */
  parseDescription(title, body) {
    // Remove [AUTO] prefix from title
    let description = title.replace(/^\[AUTO\]\s*/i, '');
    
    // Extract /claude-do command if present
    if (body && body.includes('/claude-do')) {
      const match = body.match(/\/claude-do\s+(.+)/m);
      if (match) {
        return match[1].trim();
      }
    }
    
    // Extract main description from body
    if (body) {
      const descriptionMatch = body.match(/## 📝 작업 설명\s*\n[^#]*?(.+?)(?=\n##|\n---|\n$)/s);
      if (descriptionMatch) {
        const extracted = descriptionMatch[1].trim().replace(/<!--.*?-->/gs, '').trim();
        if (extracted && extracted !== '예:' && !extracted.startsWith('예:')) {
          return extracted;
        }
      }
    }

    return description;
  }

  /**
   * Parse auto options from checkboxes
   */
  parseAutoOptions(body) {
    const options = {
      immediateExecution: false,
      autoCreatePR: true,
      autoRunTests: true,
      requireReview: true,
      mergeOnTestPass: false
    };

    if (!body) return options;

    const optionPatterns = [
      { regex: /- \[x\] ✅ 즉시 실행|Execute immediately/i, key: 'immediateExecution' },
      { regex: /- \[x\] 🔄 PR 자동 생성|Auto create PR/i, key: 'autoCreatePR' },
      { regex: /- \[x\] 🧪 테스트 자동 실행|Auto run tests/i, key: 'autoRunTests' },
      { regex: /- \[x\] ✅ 리뷰 후 병합|Require review/i, key: 'requireReview' },
      { regex: /- \[x\] 🔒 테스트 통과 시만|Merge only if tests pass/i, key: 'mergeOnTestPass' }
    ];

    for (const pattern of optionPatterns) {
      if (pattern.regex.test(body)) {
        options[pattern.key] = true;
      }
    }

    return options;
  }

  /**
   * Identify what triggered the auto-execution
   */
  identifyTriggers(title, body, labels) {
    const triggers = [];
    
    if (labels.some(label => label.name === 'auto-execute')) {
      triggers.push('auto-execute-label');
    }
    
    if (title.toLowerCase().startsWith('[auto]')) {
      triggers.push('auto-title-prefix');
    }
    
    if (body && body.includes('<!-- AUTO-EXECUTE -->')) {
      triggers.push('template-marker');
    }
    
    if (body && body.includes('/claude-do')) {
      triggers.push('claude-do-command');
    }

    return triggers;
  }

  /**
   * Check if text contains any of the keywords
   */
  containsKeywords(text, keywords) {
    return keywords.some(keyword => 
      text.toLowerCase().includes(keyword.toLowerCase())
    );
  }

  /**
   * Generate Claude Code execution command
   */
  generateExecutionCommand(parseResult) {
    const command = {
      subagent_type: parseResult.agent,
      prompt: this.buildPrompt(parseResult),
      description: `Auto-execute: ${parseResult.description}`,
      metadata: {
        taskType: parseResult.taskType,
        priority: parseResult.priority,
        autoOptions: parseResult.autoOptions,
        triggers: parseResult.triggers
      }
    };

    return command;
  }

  /**
   * Build appropriate prompt for the agent
   */
  buildPrompt(parseResult) {
    const { taskType, description, agent } = parseResult;
    
    const basePrompts = {
      bug: `Fix the following bug: ${description}. 
            1. Analyze the codebase to identify the root cause
            2. Implement a robust fix
            3. Add regression tests to prevent future occurrences
            4. Update documentation if needed`,
      
      feature: `Implement the following feature: ${description}.
               1. Plan the implementation approach following best practices
               2. Write clean, maintainable code
               3. Add comprehensive tests
               4. Update documentation and examples`,
      
      refactor: `Refactor the code: ${description}.
                1. Analyze current implementation for improvements
                2. Implement cleaner, more efficient solution
                3. Ensure backward compatibility
                4. Verify all existing tests pass`,
      
      docs: `Update documentation: ${description}.
            1. Review existing documentation for accuracy
            2. Make necessary improvements and additions
            3. Ensure consistency with current codebase
            4. Add examples where helpful`,
      
      test: `Add tests for: ${description}.
            1. Identify areas needing test coverage
            2. Write comprehensive unit and integration tests
            3. Ensure tests are maintainable and reliable
            4. Document test scenarios`,
      
      general: `Complete the following task: ${description}.
               Analyze the requirements and implement an appropriate solution following best practices.`
    };

    let prompt = basePrompts[taskType] || basePrompts.general;
    
    // Add agent-specific instructions
    const agentInstructions = {
      'golang-fiber-backend': 'Focus on Go backend development using Fiber framework. Ensure proper error handling, validation, and API design.',
      'nextjs-frontend-engineer': 'Focus on React/Next.js frontend development. Ensure responsive design, accessibility, and optimal performance.',
      'flutter-flame-game-dev': 'Focus on Flutter mobile development. Ensure cross-platform compatibility and smooth user experience.',
      'qa-engineer': 'Focus on comprehensive testing. Include unit tests, integration tests, and E2E scenarios.',
      'technical-documentation-writer': 'Focus on clear, comprehensive documentation with examples and best practices.'
    };

    if (agentInstructions[agent]) {
      prompt += `\n\nSpecialized instructions: ${agentInstructions[agent]}`;
    }

    return prompt;
  }
}

// CLI interface
if (require.main === module) {
  const args = process.argv.slice(2);
  
  if (args.length < 2) {
    console.error('Usage: node mobile-issue-parser.js <title> <body> [labels...]');
    process.exit(1);
  }

  const [title, body, ...labelStrings] = args;
  const labels = labelStrings.map(name => ({ name }));
  
  const parser = new MobileIssueParser();
  const result = parser.parseIssue(title, body, labels);
  
  console.log(JSON.stringify(result, null, 2));
  
  if (result.shouldExecute) {
    const command = parser.generateExecutionCommand(result);
    console.log('\nGenerated Claude Code command:');
    console.log(JSON.stringify(command, null, 2));
  }
}

module.exports = MobileIssueParser;