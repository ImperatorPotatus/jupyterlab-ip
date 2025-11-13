#!/bin/bash
# JupyterLab Development Environment Setup Script
# This script automates the setup of the JupyterLab development environment

set -e  # Exit on error

echo "🚀 Starting JupyterLab Development Environment Setup..."
echo ""

# Check if running in correct directory
if [ ! -f "package.json" ] || [ ! -f "pyproject.toml" ]; then
    echo "❌ Error: This script must be run from the jupyterlab root directory"
    exit 1
fi

# 1. Install/Update Python dependencies
echo "📦 Step 1/5: Installing Python dependencies..."
pip install -e ".[dev,test,docs]" --quiet || {
    echo "⚠️  Warning: Some Python dependencies may have failed to install"
}

# 2. Install Node.js dependencies
echo "📦 Step 2/5: Installing Node.js dependencies..."
yarn install || {
    echo "❌ Error: yarn install failed"
    exit 1
}

# 3. Build JavaScript/TypeScript assets
echo "🔨 Step 3/5: Building JavaScript/TypeScript assets..."
yarn run build:dev || {
    echo "❌ Error: Build failed"
    exit 1
}

# 4. Install pre-commit hooks
echo "🪝 Step 4/5: Setting up pre-commit hooks..."
pre-commit install || {
    echo "⚠️  Warning: pre-commit hooks installation failed"
}

# 5. Verify installation
echo "✅ Step 5/5: Verifying installation..."
jupyter lab --version && echo "   ✓ JupyterLab is installed"
pytest --version && echo "   ✓ Pytest is available"
node --version && echo "   ✓ Node.js is available"
yarn --version && echo "   ✓ Yarn is available"

echo ""
echo "✨ Setup complete! You can now:"
echo "   • Start JupyterLab: jupyter lab"
echo "   • Run tests: pytest"
echo "   • Build assets: yarn run build:dev"
echo "   • Run linters: pre-commit run --all-files"
echo ""
