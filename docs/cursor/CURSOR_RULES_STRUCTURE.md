# Cursor Rules Structure

> This document explains the modular Cursor rules structure used in this template.

## 📁 File Organization

This template uses the **modern modular approach** with separate `.mdc` (Markdown Cursor) files instead of a single `.cursorrules` file.

### Structure

```
.cursor/
└── rules/
    ├── gitleaks.mdc              # Gitleaks security scanning
    ├── secrets.mdc               # Runtime secret handling & sanitization
    ├── typescript-rules.mdc      # TypeScript configuration patterns
    ├── app-builder-actions.mdc   # Adobe App Builder action patterns
    ├── react-spectrum.mdc        # React Spectrum UI components
    ├── env-usage.mdc             # Environment variable handling
    ├── testing.mdc               # Testing patterns
    ├── cloudevents-structure.mdc # CloudEvents patterns
    └── docs-structure.mdc        # Documentation organization
```

## ✅ Why Modular Rules?

### Benefits

1. **Separation of Concerns**
   - Each rule file handles a specific domain
   - Easy to understand and maintain
   - No monolithic files to wade through

2. **Selective Application**
   - Each file has `alwaysApply: true/false` metadata
   - Cursor applies rules contextually
   - Better performance and relevance

3. **Easy Maintenance**
   - Update one rule without affecting others
   - Add new rules without modifying existing ones
   - Remove rules by simply deleting files

4. **Team Collaboration**
   - Different team members can own different rule files
   - Easier to review changes in PRs
   - Less merge conflicts

5. **Modern Cursor Feature**
   - Supports latest Cursor capabilities
   - Better IDE integration
   - Recommended approach by Cursor team

## 📋 Rule File Breakdown

### Core Security Rules

#### `gitleaks.mdc` (Always Applied)
- **Purpose**: Pre-commit security scanning
- **Content**:
  - Gitleaks installation for all platforms
  - Pre-commit hook setup
  - Usage commands
  - Adobe-specific secret patterns
  - Emergency recovery procedures
  - Code generation rules (never hardcode secrets)

#### `secrets.mdc` (Contextual)
- **Purpose**: Runtime secret handling
- **Content**:
  - Event sanitization before logging
  - Sensitive field detection patterns
  - Redaction strategies
  - Recursive sanitization utilities
  - Shared secret security (never expose in APIs/UI)

### TypeScript & Build Rules

#### `typescript-rules.mdc`
- **Purpose**: TypeScript configuration patterns
- **Content**:
  - Dual config setup (actions vs web)
  - Module interop patterns
  - Strict typing enforcement
  - Import boundaries

#### `env-usage.mdc`
- **Purpose**: Environment variable handling
- **Content**:
  - Actions: params only (not process.env)
  - Web UI: AIO_* variables only
  - Webpack DefinePlugin rules
  - app.config.yaml patterns

### Adobe App Builder Rules

#### `app-builder-actions.mdc`
- **Purpose**: OpenWhisk action patterns
- **Content**:
  - Action structure
  - Input/output patterns
  - Error handling
  - Logging best practices
  - Storage (State Store, Binary Store)
  - Custom Events (CloudEvents)

#### `react-spectrum.mdc`
- **Purpose**: React Spectrum UI patterns
- **Content**:
  - Component usage
  - Provider setup
  - Theme configuration
  - Accessibility guidelines
  - Adobe design system best practices

#### `cloudevents-structure.mdc`
- **Purpose**: CloudEvents patterns
- **Content**:
  - Event schema
  - Publishing patterns
  - Subscription patterns
  - Adobe Events integration

### Project Organization Rules

#### `testing.mdc`
- **Purpose**: Testing patterns
- **Content**:
  - Test file location (root `test/` dir)
  - Jest configuration
  - Mock patterns
  - Test structure

#### `docs-structure.mdc`
- **Purpose**: Documentation organization
- **Content**:
  - All docs in `docs/` directory
  - Cursor notes in `docs/cursor/`
  - No root-level markdowns (except README)
  - Documentation standards

## 🎯 How Cursor Uses These Rules

### Always Applied Rules
Rules with `alwaysApply: true` are loaded for every AI interaction:
- `gitleaks.mdc` - Always enforce security
- Other rules as configured

### Contextual Rules
Rules with `alwaysApply: false` are applied when relevant:
- `secrets.mdc` - When working with sensitive data
- `typescript-rules.mdc` - When working with TypeScript files
- `react-spectrum.mdc` - When working with UI components

### Rule Priority
1. Cursor reads all `.mdc` files in `.cursor/rules/`
2. Applies `alwaysApply: true` rules globally
3. Applies contextual rules based on file type and content
4. Combines rules when multiple apply

## 🔄 Migration from `.cursorrules`

If you have an old `.cursorrules` file:

1. **Backup** the existing file
2. **Split** content into logical domains
3. **Create** separate `.mdc` files in `.cursor/rules/`
4. **Add metadata** to each file:
   ```markdown
   ---
   alwaysApply: true/false
   ---
   ```
5. **Test** that Cursor still follows the rules
6. **Delete** old `.cursorrules` file

## ✏️ Creating New Rules

### Template

Create a new file in `.cursor/rules/your-rule-name.mdc`:

```markdown
---
alwaysApply: false
---

# Your Rule Name

## Purpose
Brief description of what this rule covers.

## Patterns

### ✅ DO
- Best practice 1
- Best practice 2

### ❌ DON'T
- Anti-pattern 1
- Anti-pattern 2

## Examples

### Good Example
\`\`\`typescript
// Good code example
\`\`\`

### Bad Example
\`\`\`typescript
// Bad code example
\`\`\`

## References
- Links to documentation
```

### When to Create a New Rule File

Create a new rule file when:
- ✅ Introducing a new technology or pattern
- ✅ Rule covers a distinct domain (>50 lines)
- ✅ Multiple team members need different rules
- ✅ Rule has different application context

Add to existing file when:
- ✅ Small addition to existing domain
- ✅ Related to current rule's purpose
- ✅ Would fragment too much otherwise

## 🔍 Troubleshooting

### Rules Not Being Applied

1. **Check file location**: Must be in `.cursor/rules/`
2. **Check file extension**: Must be `.mdc`
3. **Check metadata**: Needs frontmatter with `alwaysApply`
4. **Reload Cursor**: Sometimes needs restart to pick up new rules

### Conflicting Rules

If rules conflict:
1. More specific rule wins
2. Newer file (by modification date) takes precedence
3. Explicitly state priority in rule content

### Performance Issues

If Cursor is slow:
1. Set `alwaysApply: false` for contextual rules
2. Split overly large rule files (>500 lines)
3. Remove unused rule files
4. Simplify complex patterns

## 📚 Best Practices

### File Naming
- Use kebab-case: `my-rule-name.mdc`
- Be descriptive: `gitleaks.mdc` not `security.mdc`
- Group related: `typescript-*.mdc` for TypeScript rules

### Content Organization
- **Start with overview** - What this rule covers
- **Include examples** - Both good and bad
- **Add references** - Links to docs
- **Keep focused** - One domain per file

### Metadata Usage
- **`alwaysApply: true`** - Security, core patterns
- **`alwaysApply: false`** - Specific technologies, optional patterns

### Maintenance
- Review rules quarterly
- Remove outdated patterns
- Update examples with current best practices
- Keep in sync with official docs

## 🔗 Related Documentation

- **Gitleaks Setup**: `docs/cursor/SECURITY_SETUP.md`
- **Security Quick Reference**: `docs/GITLEAKS_QUICK_REF.md`
- **Files Created**: `docs/cursor/FILES_CREATED.md`

---

**💡 Tip**: The modular approach makes rules easier to understand, maintain, and share across projects!

