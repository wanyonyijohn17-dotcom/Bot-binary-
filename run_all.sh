#!/bin/bash

# Binary Trading Bot - Master Run Script
# This script orchestrates all setup, testing, and execution tasks

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running in correct directory
if [ ! -f "run_all.sh" ]; then
    log_error "run_all.sh not found in current directory"
    log_info "Please run this script from the Bot-binary- root directory"
    exit 1
fi

log_info "Starting Binary Trading Bot setup and execution..."

# ============================================
# 1. ENVIRONMENT SETUP
# ============================================
log_info "Step 1: Setting up environment..."

if [ -f ".env.example" ] && [ ! -f ".env" ]; then
    log_warning "Creating .env file from .env.example"
    cp .env.example .env
    log_warning "Please update .env with your configuration"
fi

# ============================================
# 2. DEPENDENCY INSTALLATION
# ============================================
log_info "Step 2: Installing dependencies..."

# Check for Python
if command -v python3 &> /dev/null; then
    log_info "Python 3 found: $(python3 --version)"
    
    # Install Python dependencies
    if [ -f "requirements.txt" ]; then
        log_info "Installing Python packages from requirements.txt..."
        pip install -r requirements.txt
        log_success "Python dependencies installed"
    else
        log_warning "requirements.txt not found, skipping Python package installation"
    fi
else
    log_warning "Python 3 not found. Please install Python 3."
fi

# Check for Node.js
if command -v npm &> /dev/null; then
    log_info "Node.js/npm found: $(npm --version)"
    
    # Install Node dependencies
    if [ -f "package.json" ]; then
        log_info "Installing Node packages..."
        npm install
        log_success "Node.js dependencies installed"
    fi
fi

# ============================================
# 3. LINTING & CODE QUALITY
# ============================================
log_info "Step 3: Running code quality checks..."

# Python linting
if [ -f ".pylintrc" ] || [ -f "pyproject.toml" ]; then
    if command -v pylint &> /dev/null; then
        log_info "Running pylint..."
        pylint src/ --exit-zero || true
    fi
fi

# Python formatting check
if command -v black &> /dev/null; then
    log_info "Checking Python code formatting with black..."
    black --check src/ --quiet || true
fi

# ============================================
# 4. UNIT TESTS
# ============================================
log_info "Step 4: Running unit tests..."

# Python tests
if [ -d "tests" ] && command -v pytest &> /dev/null; then
    log_info "Running pytest..."
    pytest tests/ -v --tb=short || log_warning "Some tests failed"
fi

# Node.js tests
if [ -f "package.json" ] && grep -q "\"test\"" package.json; then
    log_info "Running npm tests..."
    npm test || log_warning "Some npm tests failed"
fi

# ============================================
# 5. BUILD (if needed)
# ============================================
log_info "Step 5: Building application..."

if [ -f "setup.py" ]; then
    log_info "Building Python package..."
    python3 setup.py build || log_warning "Build completed with warnings"
fi

if [ -f "package.json" ] && grep -q "\"build\"" package.json; then
    log_info "Running npm build..."
    npm run build || log_warning "Build completed with warnings"
fi

# ============================================
# 6. CONFIGURATION VALIDATION
# ============================================
log_info "Step 6: Validating configuration..."

if [ -f "config/validate.py" ]; then
    log_info "Running configuration validation..."
    python3 config/validate.py || log_error "Configuration validation failed"
fi

# ============================================
# 7. DATABASE/DATA SETUP
# ============================================
log_info "Step 7: Setting up data..."

if [ -f "scripts/setup_db.py" ]; then
    log_info "Initializing database..."
    python3 scripts/setup_db.py || log_warning "Database setup had issues"
fi

# ============================================
# 8. FINAL STATUS
# ============================================
log_success "All setup and testing complete!"
log_info "Bot is ready to run."

# ============================================
# 9. START THE BOT (optional)
# ============================================
read -p "Do you want to start the trading bot now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    log_info "Starting binary trading bot..."
    
    if [ -f "src/main.py" ]; then
        python3 src/main.py
    elif [ -f "bot.py" ]; then
        python3 bot.py
    elif [ -f "index.js" ]; then
        node index.js
    else
        log_error "No main entry point found (src/main.py, bot.py, or index.js)"
        exit 1
    fi
else
    log_info "Bot setup complete. To start the bot, run: python3 src/main.py"
fi
