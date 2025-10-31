# Gitleaks Quick Reference Card

> Quick command reference for Gitleaks security scanning

## 🚀 Initial Setup

```bash
# 1. Install Gitleaks (choose your platform)
brew install gitleaks              # macOS
choco install gitleaks             # Windows
# See .cursor/rules/gitleaks.mdc for Linux instructions

# 2. Run setup script
./scripts/setup-gitleaks.sh

# 3. Verify installation
gitleaks version
```

## 🔍 Common Commands

### Scan Everything
```bash
gitleaks detect --verbose --redact
```

### Scan Before Commit
```bash
gitleaks protect --staged
```

### Scan Specific File
```bash
gitleaks detect --source . --log-opts="path/to/file.ts"
```

### Generate JSON Report
```bash
gitleaks detect --report-path=gitleaks-report.json --report-format=json
```

### Scan Without Git
```bash
gitleaks detect --no-git --source=/path/to/directory
```

## ⚙️ Configuration

### Test Configuration
```bash
gitleaks detect --config .gitleaks.toml --verbose
```

### Use Custom Config
```bash
gitleaks protect --config=custom-config.toml
```

## 🛠️ Pre-commit Hook

### Install Hook
```bash
./scripts/setup-gitleaks.sh
```

### Manual Install
```bash
# Copy hook content from .cursor/rules/gitleaks.mdc to:
.git/hooks/pre-commit

# Make executable
chmod +x .git/hooks/pre-commit
```

### Test Hook
```bash
echo 'SECRET="abc123"' > test.txt
git add test.txt
git commit -m "test"  # Should be blocked!
rm test.txt
git reset
```

### Skip Hook (Emergency Only!)
```bash
git commit --no-verify -m "Emergency fix"
# ⚠️ Run manual scan immediately after!
```

## 🎯 Allowlist (False Positives)

### Inline Comment
```typescript
const testKey = "not-real-12345"; // gitleaks:allow
```

### Add Path to Config
Edit `.gitleaks.toml`:
```toml
[allowlist]
paths = [
    '''path/to/safe/file\.ts$'''
]
```

### Add Regex Pattern
Edit `.gitleaks.toml`:
```toml
[allowlist]
regexes = [
    '''test-.*-key'''
]
```

## 🚨 If Secrets Are Committed

### 1. Rotate Credentials IMMEDIATELY
```bash
# Change all compromised:
# - Passwords
# - API keys
# - Tokens
# - Certificates
```

### 2. Remove from History
```bash
# Using git-filter-repo (recommended)
pip install git-filter-repo
git filter-repo --invert-paths --path secret-file.txt

# Using BFG
java -jar bfg.jar --delete-files secret-file.txt
```

### 3. Force Push
```bash
git push origin --force --all
git push origin --force --tags
```

### 4. Notify Team
Team members should:
```bash
rm -rf project-directory
git clone <repository-url>
```

## 📋 Files That Should NEVER Be Committed

```
.env                    # Environment variables
agency.json            # Adobe I/O credentials
brand.json             # Adobe I/O credentials
*.json (credentials)   # Any credential files
.wskprops              # OpenWhisk config
console.json           # Adobe I/O Console
private.key            # Private keys
*.pem, *.p12          # Certificates
```

All of these are in `.gitignore` ✅

## ✅ Best Practices

### DO
- ✅ Run `gitleaks protect --staged` before commits
- ✅ Use `.env` for local secrets (in `.gitignore`)
- ✅ Pass secrets via `app.config.yaml` to actions
- ✅ Rotate credentials regularly
- ✅ Use pre-commit hook (automatic)

### DON'T
- ❌ Hardcode secrets in code
- ❌ Commit `.env` files
- ❌ Use `--no-verify` (except emergencies)
- ❌ Store secrets in comments
- ❌ Commit credential JSON files

## 🔑 Adobe App Builder Secrets

### Actions (Serverless)
```typescript
// ✅ CORRECT: Via app.config.yaml
async function main(params: { CLIENT_SECRET: string }) {
  const secret = params.CLIENT_SECRET;
}
```

### Web UI (Browser)
```typescript
// ✅ CORRECT: Only AIO_* variables
const apiUrl = process.env.AIO_API_BASE_URL;
```

### Never Do This
```typescript
// ❌ WRONG: Hardcoded secret
const secret = "abc123def456";
```

## 📊 CI/CD Integration

### GitHub Actions
Included in `.github/workflows/security-scan.yml`:
- Runs on push/PR to main/develop/staging
- Scans entire history
- Comments on PRs if secrets found
- Uploads reports as artifacts

### View Results
1. Go to **Actions** tab in GitHub
2. Click **Security Scan** workflow
3. View results and download reports

## 🆘 Troubleshooting

### Command Not Found
```bash
which gitleaks          # Check if installed
gitleaks version        # Verify version
brew reinstall gitleaks # Reinstall (macOS)
```

### Hook Not Running
```bash
ls -la .git/hooks/pre-commit  # Check if exists
chmod +x .git/hooks/pre-commit # Make executable
cat .git/hooks/pre-commit      # Verify content
```

### False Positives
```bash
# Add to .gitleaks.toml allowlist
# Or use inline comment: // gitleaks:allow
```

## 📚 More Information

- **Comprehensive Guide**: `docs/cursor/SECURITY_SETUP.md`
- **Cursor AI Rules**: `.cursor/rules/gitleaks.mdc`
- **Configuration**: `.gitleaks.toml`
- **Official Docs**: https://github.com/gitleaks/gitleaks

---

**🔒 Keep it secret, keep it safe!** 🔒

Need help? Check the comprehensive guide: `docs/cursor/SECURITY_SETUP.md`

