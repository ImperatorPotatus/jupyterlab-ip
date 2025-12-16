#!/bin/bash
# JupyterLab Development Environment Setup Script
# This script automates the setup of the JupyterLab development environment

set -e  # Exit on error

# Enable debug mode with timestamps
DEBUG=1
debug_log() {
    if [ "$DEBUG" = "1" ]; then
        echo "[DEBUG $(date +%H:%M:%S)] $1"
    fi
}

echo "🚀 Starting JupyterLab Development Environment Setup..."
echo ""

# Check if running in correct directory
debug_log "Checking for required files (package.json, pyproject.toml)..."
if [ ! -f "package.json" ] || [ ! -f "pyproject.toml" ]; then
    echo "❌ Error: This script must be run from the jupyterlab root directory"
    exit 1
fi
debug_log "✓ Required files found"

# Display current environment
debug_log "Current directory: $(pwd)"
debug_log "Python version: $(python --version 2>&1)"
debug_log "Node version: $(node --version 2>&1)"
debug_log "Yarn version: $(yarn --version 2>&1)"

# 1. Install/Update Python dependencies
echo "📦 Step 1/5: Installing Python dependencies..."
debug_log "Running: pip install -e .[dev,test,docs]"
START_TIME=$(date +%s)
pip install -e ".[dev,test,docs]" --quiet || {
    echo "⚠️  Warning: Some Python dependencies may have failed to install"
    debug_log "Python install had warnings but continuing..."
}
END_TIME=$(date +%s)
debug_log "Python dependencies installed in $((END_TIME - START_TIME)) seconds"

# 2. Install Node.js dependencies
echo "📦 Step 2/5: Installing Node.js dependencies..."
debug_log "Running: yarn install"
debug_log "Checking if node_modules exists: $([ -d node_modules ] && echo 'yes' || echo 'no')"
START_TIME=$(date +%s)
yarn install || {
    echo "❌ Error: yarn install failed"
    debug_log "Yarn install failed with exit code $?"
    exit 1
}
END_TIME=$(date +%s)
debug_log "Node.js dependencies installed in $((END_TIME - START_TIME)) seconds"
debug_log "node_modules size: $(du -sh node_modules 2>/dev/null || echo 'unknown')"

# 3. Build JavaScript/TypeScript assets
echo "🔨 Step 3/5: Building JavaScript/TypeScript assets..."
debug_log "Running: yarn run build:dev"
debug_log "Available disk space: $(df -h . | awk 'NR==2 {print $4}')"
START_TIME=$(date +%s)
yarn run build:dev || {
    echo "❌ Error: Build failed"
    debug_log "Build failed with exit code $?"
    debug_log "Check build logs above for details"
    exit 1
}
END_TIME=$(date +%s)
debug_log "Build completed in $((END_TIME - START_TIME)) seconds"

# 4. Install pre-commit hooks
echo "🪝 Step 4/5: Setting up pre-commit hooks..."
debug_log "Running: pre-commit install"
pre-commit install || {
    echo "⚠️  Warning: pre-commit hooks installation failed"
    debug_log "Pre-commit install failed but continuing..."
}
debug_log "Checking .git/hooks/pre-commit: $([ -f .git/hooks/pre-commit ] && echo 'exists' || echo 'missing')"

# 5. Verify installation
echo "✅ Step 5/5: Verifying installation..."
debug_log "Starting verification checks..."

JUPYTER_VERSION=$(jupyter lab --version 2>&1)
debug_log "JupyterLab version: $JUPYTER_VERSION"
echo "   ✓ JupyterLab is installed ($JUPYTER_VERSION)"

PYTEST_VERSION=$(pytest --version 2>&1 | head -1)
debug_log "Pytest version: $PYTEST_VERSION"
echo "   ✓ Pytest is available ($PYTEST_VERSION)"

NODE_VERSION=$(node --version 2>&1)
debug_log "Node.js version: $NODE_VERSION"
echo "   ✓ Node.js is available ($NODE_VERSION)"

YARN_VERSION=$(yarn --version 2>&1)
debug_log "Yarn version: $YARN_VERSION"
echo "   ✓ Yarn is available ($YARN_VERSION)"

debug_log "Checking JupyterLab installation mode..."
pip show jupyterlab | grep -E "Location|Editable" | while read line; do
    debug_log "  $line"
done

echo ""
echo "✨ Setup complete! You can now:"
echo "   • Start JupyterLab: jupyter lab --ip=0.0.0.0 --port=8888 --no-browser"
echo "   • Run tests: pytest"
echo "   • Build assets: yarn run build:dev"
echo "   • Run linters: pre-commit run --all-files"
echo ""
debug_log "Setup script finished successfully"
