# Security Setup Guide - Gitleaks Integration

> This document explains the complete Gitleaks security setup included in this template.

## 📋 Overview

This template includes a comprehensive security setup using **Gitleaks** to prevent secrets, API keys, and sensitive information from being committed to version control. This is critical for Adobe App Builder projects which use multiple types of credentials.

## 🗂️ Files Included

### Security Configuration Files

| File | Purpose |
|------|---------|
| `.cursor/rules/gitleaks.mdc` | Comprehensive Cursor AI rules including Gitleaks setup documentation |
| `.gitleaks.toml` | Gitleaks configuration with Adobe-specific secret patterns |
| `.gitignore` | Comprehensive ignore rules for secrets and credentials |
| `env.example` | Template showing required environment variables |
| `scripts/setup-gitleaks.sh` | Automated setup script for pre-commit hooks |
| `.github/workflows/security-scan.yml` | CI/CD workflow for automated security scanning |

### What Each File Does

#### `.cursor/rules/gitleaks.mdc`
Contains detailed documentation for:
- Gitleaks installation instructions for all platforms
- Pre-commit hook setup (manual and automatic)
- Configuration examples
- Usage commands
- Recovery procedures if secrets are committed
- Best practices for secret management
- Cursor AI instructions for code generation

#### `.gitleaks.toml`
Custom Gitleaks configuration including:
- Default Gitleaks rules (AWS, GitHub, SSH keys, etc.)
- **Adobe-specific patterns**:
  - Adobe API keys
  - Adobe IMS client secrets
  - Adobe JWT secrets
  - OpenWhisk auth tokens
  - Adobe access tokens
- **Azure OpenAI patterns** (commonly used in App Builder apps)
- **PostgreSQL connection strings**
- **Allowlist configuration** for safe files and patterns
- **False positive handling**

#### `.gitignore`
Comprehensive ignore rules:
- `.env` and all `.env.*` files
- Adobe credential files (`agency.json`, `brand.json`, etc.)
- OpenWhisk configuration (`.wskprops`)
- Certificate files (`.pem`, `.p12`)
- Private keys
- Adobe I/O CLI state (`.aio`)

#### `env.example`
Template showing all environment variables:
- Adobe I/O Runtime configuration
- Adobe IMS credentials
- Azure OpenAI settings
- Database configuration
- Web UI configuration (`AIO_*` variables)
- Custom event configuration

#### `scripts/setup-gitleaks.sh`
Automated setup script that:
- ✅ Checks if you're in a git repository
- ✅ Verifies Gitleaks is installed
- ✅ Creates `.gitleaks.toml` if missing
- ✅ Installs pre-commit hook
- ✅ Makes hook executable
- ✅ Tests the configuration
- ✅ Provides helpful success message

#### `.github/workflows/security-scan.yml`
GitHub Actions workflow that:
- Runs on pushes and PRs to main/develop/staging branches
- Scans entire repository for secrets
- Checks dependencies for vulnerabilities
- Comments on PRs if secrets are detected
- Uploads security reports as artifacts
- Provides security summary

## 🚀 Quick Setup

### 1. Install Gitleaks

**macOS**:
```bash
brew install gitleaks
```

**Linux**:
```bash
wget https://github.com/gitleaks/gitleaks/releases/download/v8.18.1/gitleaks_8.18.1_linux_x64.tar.gz
tar -xzf gitleaks_8.18.1_linux_x64.tar.gz
sudo mv gitleaks /usr/local/bin/
```

**Windows**:
```bash
choco install gitleaks
```

### 2. Run Setup Script

```bash
./scripts/setup-gitleaks.sh
```

This will:
- Verify Gitleaks installation
- Install pre-commit hook
- Test configuration
- Show you what happens next

### 3. Test It Works

Try to commit a fake secret:
```bash
echo 'API_KEY="abc123def456ghi789"' > test-secret.txt
git add test-secret.txt
git commit -m "Test commit"
```

You should see:
```
🔍 Running Gitleaks scan...
❌ Gitleaks detected secrets in your staged files!
⚠️  Commit rejected. Please remove secrets before committing.
```

Clean up:
```bash
rm test-secret.txt
git reset
```

## 🔍 How It Works

### Pre-commit Flow

```
Developer runs: git commit
         ↓
Pre-commit hook executes
         ↓
Gitleaks scans staged files
         ↓
    ┌────┴────┐
    ↓         ↓
No secrets  Secrets found
    ↓         ↓
Commit OK   Commit blocked
            + Error message
            + Helpful tips
```

### What Gets Scanned

Gitleaks uses **regex patterns** to detect:

1. **Generic Secrets**:
   - AWS Access Keys
   - GitHub Tokens
   - Private SSH Keys
   - JWT Tokens
   - Generic API Keys

2. **Adobe-Specific** (custom rules):
   - Adobe API Keys (`x-api-key`)
   - Adobe IMS Client Secrets
   - Adobe JWT Secrets
   - OpenWhisk Auth Tokens (`__OW_API_KEY`)
   - Adobe Access Tokens (JWT format)

3. **Third-Party**:
   - Azure OpenAI API Keys
   - Database Connection Strings
   - OAuth Tokens
   - Slack Tokens
   - Stripe API Keys

### Allowlist (False Positives)

The `.gitleaks.toml` includes allowlists for:

**Safe Paths**:
- `.cursor/rules/*.mdc` - Cursor AI rules documentation
- `docs/` - Documentation files
- `test/**/mock*.ts` - Test mock files
- `test/**/fixture*.json` - Test fixtures

**Safe Patterns**:
- `example.com` - Example domains
- `your-api-key-here` - Placeholder text
- `xxx+` - Redacted values
- `PLACEHOLDER` - Placeholder text
- `dummy-*` - Dummy values
- `${API_KEY}` - Environment variable references

## 🎯 Usage Examples

### Scan Entire Repository
```bash
gitleaks detect --verbose --redact
```

### Scan Only Staged Files (Before Commit)
```bash
gitleaks protect --staged
```

### Scan Specific File
```bash
gitleaks detect --source . --log-opts="src/actions/my-action.ts"
```

### Scan with Custom Config
```bash
gitleaks detect --config .gitleaks.toml --verbose
```

### Generate Report
```bash
gitleaks detect --report-path=gitleaks-report.json
```

## 🛠️ Customization

### Add Custom Secret Pattern

Edit `.gitleaks.toml`:

```toml
[[rules]]
id = "my-custom-secret"
description = "My Custom API Key Pattern"
regex = '''(?i)my[_-]?secret[_-]?key\s*[:=]\s*['"]?[a-f0-9]{32}['"]?'''
tags = ["custom", "api-key"]
```

### Add Path to Allowlist

Edit `.gitleaks.toml`:

```toml
[allowlist]
paths = [
    '''path/to/safe/file\.ts$''',
    '''^safe-directory/'''
]
```

### Add Regex to Allowlist

Edit `.gitleaks.toml`:

```toml
[allowlist]
regexes = [
    '''my-safe-pattern-.*'''
]
```

### Inline Allowlist Comment

In your code:

```typescript
const testKey = "not-a-real-key-12345"; // gitleaks:allow
```

## 🚨 Emergency: If Secrets Are Committed

### Immediate Actions

1. **Rotate the compromised credentials IMMEDIATELY**
   - Change passwords
   - Regenerate API keys
   - Revoke tokens
   - Update Adobe I/O Console credentials

2. **Remove from Git history**:

Using `git-filter-repo` (recommended):
```bash
pip install git-filter-repo
git filter-repo --invert-paths --path path/to/secret-file.txt
```

Using BFG Repo-Cleaner:
```bash
java -jar bfg.jar --delete-files secret-file.txt
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

3. **Force push** (coordinate with team):
```bash
git push origin --force --all
git push origin --force --tags
```

4. **Notify team members** to re-clone the repository

### Prevention Checklist

- [ ] Gitleaks installed
- [ ] Pre-commit hook installed
- [ ] `.gitleaks.toml` configured
- [ ] `.gitignore` includes all credential files
- [ ] `env.example` created (no real secrets)
- [ ] Team trained on security practices
- [ ] GitHub Actions security workflow enabled
- [ ] Regular security audits scheduled

## 🔐 Adobe App Builder Specific Security

### Files That Must NEVER Be Committed

```
.env                      # All environment variables
agency.json              # Adobe I/O workspace credentials
brand.json               # Adobe I/O workspace credentials
workspace.json           # Any workspace configuration
.wskprops                # OpenWhisk credentials
console.json             # Adobe I/O Console export
config.json              # AIO CLI configuration
private.key              # JWT private keys
*.pem                    # Certificate files
*.p12                    # PKCS12 certificates
.aio                     # AIO CLI state directory
```

### Proper Secret Management

#### ❌ WRONG - Hardcoded in Code
```typescript
const clientSecret = "1234567890abcdef";  // NEVER DO THIS!
```

#### ✅ CORRECT - Via Environment (Actions)
```typescript
// app.config.yaml
actions:
  my-action:
    inputs:
      CLIENT_SECRET: $CLIENT_SECRET

// src/actions/my-action/index.ts
async function main(params: { CLIENT_SECRET: string }) {
  const clientSecret = params.CLIENT_SECRET;  // ✅ Good
}
```

#### ✅ CORRECT - Via Environment (Web UI)
```typescript
// Only AIO_* prefixed variables are available
const apiUrl = process.env.AIO_API_BASE_URL;  // ✅ Good
```

## 📊 GitHub Actions Integration

The included workflow (`.github/workflows/security-scan.yml`) provides:

### Features
- ✅ Runs on all pushes and pull requests
- ✅ Scans entire git history
- ✅ Checks dependencies for vulnerabilities
- ✅ Comments on PRs with helpful guidance
- ✅ Uploads security reports as artifacts
- ✅ Provides security summary

### Setup

1. Workflow is automatically enabled when you push to GitHub
2. No additional configuration needed
3. Optional: Add `GITLEAKS_LICENSE` secret for premium features

### Viewing Results

1. Go to **Actions** tab in your GitHub repository
2. Click on the **Security Scan** workflow
3. View results for each run
4. Download artifacts for detailed reports

## 🤖 Cursor AI Integration

The `.cursor/rules/gitleaks.mdc` file includes instructions for Cursor AI:

### When Generating Code
- ✅ Never hardcode secrets
- ✅ Always use environment variables
- ✅ Reference `app.config.yaml` for actions
- ✅ Only use `AIO_*` variables in web UI
- ✅ Suggest running gitleaks before commits

### When User Mentions Committing
Cursor AI will:
1. Ask if gitleaks scan was run
2. Remind about pre-commit hook
3. Verify no secrets in generated code
4. Suggest manual scan as double-check

## 📚 Additional Resources

- [Gitleaks Documentation](https://github.com/gitleaks/gitleaks)
- [Gitleaks Configuration Reference](https://github.com/gitleaks/gitleaks#configuration)
- [Adobe App Builder Security](https://developer.adobe.com/app-builder/docs/guides/security/)
- [CloudEvents Specification](https://cloudevents.io/)

## ✅ Verification Checklist

Use this checklist to verify your setup:

- [ ] Gitleaks installed (`gitleaks version` works)
- [ ] Pre-commit hook installed (`.git/hooks/pre-commit` exists and is executable)
- [ ] `.gitleaks.toml` exists with Adobe patterns
- [ ] `.gitignore` includes all credential files
- [ ] `env.example` created (copy of `.env` with dummy values)
- [ ] Test commit with fake secret blocked
- [ ] GitHub Actions workflow enabled
- [ ] Team members trained on security practices
- [ ] Documentation reviewed (this file!)

---

**🔒 Security is not optional. Protect your credentials. Use Gitleaks.** 🔒

