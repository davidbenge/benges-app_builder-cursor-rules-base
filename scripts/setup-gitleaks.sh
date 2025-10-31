#!/bin/bash
#
# Gitleaks Setup Script
# Installs pre-commit hook to prevent secrets from being committed
#

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo ""
echo -e "${BLUE}🔒 Gitleaks Setup for Adobe App Builder${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Check if we're in a git repository
if [ ! -d .git ]; then
    echo -e "${RED}❌ Error: Not in a git repository!${NC}"
    echo "Please run this script from the root of your git repository."
    exit 1
fi

# Check if gitleaks is installed
if ! command -v gitleaks &> /dev/null; then
    echo -e "${YELLOW}⚠️  Gitleaks is not installed!${NC}"
    echo ""
    echo "Please install gitleaks first:"
    echo ""
    echo -e "${GREEN}macOS:${NC}    brew install gitleaks"
    echo -e "${GREEN}Linux:${NC}    wget https://github.com/gitleaks/gitleaks/releases/download/v8.18.1/gitleaks_8.18.1_linux_x64.tar.gz"
    echo "          tar -xzf gitleaks_8.18.1_linux_x64.tar.gz"
    echo "          sudo mv gitleaks /usr/local/bin/"
    echo -e "${GREEN}Windows:${NC}  choco install gitleaks"
    echo ""
    exit 1
fi

# Verify gitleaks version
GITLEAKS_VERSION=$(gitleaks version 2>&1 | head -n 1)
echo -e "${GREEN}✅ Gitleaks detected:${NC} $GITLEAKS_VERSION"
echo ""

# Check if .gitleaks.toml exists
if [ ! -f .gitleaks.toml ]; then
    echo -e "${YELLOW}⚠️  .gitleaks.toml not found!${NC}"
    echo "This template should include .gitleaks.toml with Adobe-specific rules."
    echo "Creating basic configuration..."
    
    cat > .gitleaks.toml << 'EOF'
title = "Adobe App Builder Gitleaks Configuration"

[extend]
useDefault = true

[allowlist]
paths = [
    '''\.cursorrules$''',
    '''\.gitleaks\.toml$''',
    '''^docs/''',
]
EOF
    
    echo -e "${GREEN}✅ Created .gitleaks.toml${NC}"
fi

# Create pre-commit hook
echo -e "${BLUE}📝 Creating pre-commit hook...${NC}"

HOOK_PATH=".git/hooks/pre-commit"

cat > "$HOOK_PATH" << 'EOF'
#!/bin/sh
# Gitleaks pre-commit hook
# Prevents commits containing secrets

echo "🔍 Running Gitleaks scan..."

# Run gitleaks on staged files
gitleaks protect --verbose --redact --staged

if [ $? -eq 1 ]; then
    echo "❌ Gitleaks detected secrets in your staged files!"
    echo "⚠️  Commit rejected. Please remove secrets before committing."
    echo ""
    echo "💡 Tips:"
    echo "   - Move secrets to .env file (already in .gitignore)"
    echo "   - Use Adobe I/O environment configuration"
    echo "   - Configure app.config.yaml to inject secrets at runtime"
    echo ""
    exit 1
fi

echo "✅ No secrets detected. Proceeding with commit."
exit 0
EOF

# Make hook executable
chmod +x "$HOOK_PATH"

echo -e "${GREEN}✅ Pre-commit hook installed successfully!${NC}"
echo ""

# Test the configuration
echo -e "${BLUE}🧪 Testing Gitleaks configuration...${NC}"

if gitleaks detect --no-git --verbose --redact > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Gitleaks configuration is valid!${NC}"
else
    echo -e "${YELLOW}⚠️  Gitleaks found potential issues (this is expected if secrets exist)${NC}"
    echo "Run 'gitleaks detect --verbose --redact' to see details."
fi

echo ""
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Gitleaks setup complete!${NC}"
echo -e "${GREEN}════════════════════════════════════════${NC}"
echo ""
echo "What happens now:"
echo "  • Every time you commit, gitleaks will scan staged files"
echo "  • If secrets are detected, the commit will be blocked"
echo "  • You'll see a helpful error message with instructions"
echo ""
echo "Useful commands:"
echo "  • gitleaks detect                  - Scan entire repo"
echo "  • gitleaks protect --staged        - Scan staged files only"
echo "  • git commit --no-verify           - Skip hook (NOT recommended)"
echo ""
echo "⚠️  IMPORTANT: If you accidentally commit secrets:"
echo "  1. Immediately rotate the compromised credentials"
echo "  2. Remove from git history (see .cursorrules for guide)"
echo "  3. Notify your team"
echo ""
echo -e "${BLUE}📖 For full documentation, see .cursorrules${NC}"
echo ""

