#!/bin/bash

# run from the repo root wherever the script is called from, so scripts/ and .venv resolve
cd "$(dirname "$0")"

source "scripts/common.sh"
source "scripts/install_macos.sh"
source "scripts/install_linux.sh"
source "scripts/verify.sh"
INSTALL_DOCS=false
INSTALL_LINT=false

for arg in "$@"; do
    case $arg in
        --docs) INSTALL_DOCS=true ;;
        --lint) INSTALL_LINT=true ;;
        *) log_warn "Unknown flag: $arg" ;;
    esac
done
detect_env

check_prereqs

if [ "$OS_TYPE" == "macos" ]; then
    install_macos_deps
elif [ "$OS_TYPE" == "linux" ]; then
    install_linux_deps
else
    log_error "I don't officially support $OS_TYPE yet."
    exit 1
fi


log_info "Setting up the Python playground..."

REQUIRED_PYTHON="3.10"
if ! command -v python3 > /dev/null 2>&1; then
    log_error "Python 3 is missing! Please install Python $REQUIRED_PYTHON or higher."
    exit 1
fi
PYTHON_VERSION=$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')
log_info "Found Python $PYTHON_VERSION"

# compare as version tuples: as decimals (the old bc check) 3.9 looks bigger than 3.10
if ! python3 -c 'import sys; sys.exit(sys.version_info < (3, 10))'; then
    log_error "Your Python is too old ($PYTHON_VERSION). We need at least 3.10."
    exit 1
fi

if [ ! -d ".venv" ]; then
    log_info "Creating a fresh virtual environment in .venv..."
    python3 -m venv .venv
else
    log_info ".venv already exists. skipping creation."
fi
log_info "Installing project dependencies..."
.venv/bin/pip install --upgrade pip
if [ -f "requirements.txt" ]; then
    .venv/bin/pip install -r requirements.txt
else
    log_warn "No requirements.txt found."
fi
if [ "$INSTALL_DOCS" = true ]; then
    log_info "Installing documentation tools..."
    .venv/bin/pip install sphinx sphinx-rtd-theme
fi
if [ "$INSTALL_LINT" = true ]; then
    log_info "Installing linting & formatting tools..."
    .venv/bin/pip install flake8 black isort
fi
log_info "Setting up pre-commit hooks..."
if HOOKS_DIR=$(git rev-parse --git-path hooks 2>/dev/null); then
    if [ -e "$HOOKS_DIR/pre-commit" ]; then
        # never overwrite a hook someone already set up
        log_info "A pre-commit hook already exists. leaving it alone."
    else
        mkdir -p "$HOOKS_DIR"
        echo "#!/bin/sh" > "$HOOKS_DIR/pre-commit"
        echo "echo 'Checking your code before you commit!'" >> "$HOOKS_DIR/pre-commit"
        chmod +x "$HOOKS_DIR/pre-commit"
        log_success "Basic git hook installed."
    fi
else
    log_warn "Not a git repo. Skipping hooks!"
fi

log_info "Setting up your .env file..."
if [ ! -f ".env" ]; then
    if [ -f ".env.example" ]; then
        cp .env.example .env
        log_success "Created .env from .env.example"
    else
        echo "DEBUG=True" > .env
        echo "SECRET_KEY=secret_123" >> .env
        log_success "Created a default .env file."
    fi
else
    log_info ".env already exists."
fi

run_verification
