#!/bin/bash

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# --- Pretty Log Functions ---
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1 🚀"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1 ⚠️"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1 ❌"
}

# --- Environment Detection ---
detect_env() {
    log_info "Detecting your setup... let's see what we got!"
    
    # OS Detection
    OS_TYPE=""
    case "$(uname -s)" in
        Linux*)  OS_TYPE="linux";;
        Darwin*) OS_TYPE="macos";;
        CYGWIN*|MINGW*|MSYS*) OS_TYPE="windows";; # Probably not supporting this but good to know
        *)       OS_TYPE="unknown";;
    esac

    # Arch Detection
    ARCH_TYPE="$(uname -m)"

    # Shell Detection
    SHELL_NAME="$(basename "$SHELL")"

    # CI Detection
    IS_CI="no"
    if [ "${CI}" = "true" ] || [ -n "${GITHUB_ACTIONS}" ]; then
        IS_CI="yes"
    fi

    echo "----------------------------------------"
    echo "  DETECTED: ${OS_TYPE} ${ARCH_TYPE}, ${SHELL_NAME}"
    echo "  CI MODE: ${IS_CI}"
    echo "----------------------------------------"

    # Export these for other scripts
    export OS_TYPE ARCH_TYPE SHELL_NAME IS_CI
}

# --- Network check with whichever HTTP client this machine has ---
can_reach() {
    if command -v curl > /dev/null 2>&1; then
        curl -fsS --max-time 10 -o /dev/null "$1"
    elif command -v python3 > /dev/null 2>&1; then
        python3 -c "import sys, urllib.request; urllib.request.urlopen(sys.argv[1], timeout=10)" "$1" > /dev/null 2>&1
    else
        wget -q --timeout=10 -O /dev/null "$1"
    fi
}

# --- Prerequisite Checks ---
check_prereqs() {
    log_info "Checking if your machine is ready for this journey..."

    # Check Network
    # ping is missing from many containers and blocked on some networks, so check the
    # package index the script actually downloads from, over HTTPS
    log_info "Testing internet connection (reaching pypi.org)..."
    if ! can_reach https://pypi.org/simple/; then
        log_error "No internet? I need cat videos and dependencies to survive! Please check your connection."
        exit 1
    fi

    # Check Disk Space (at least 5GB just to be safe)
    log_info "Checking disk space... hope it's not too cluttered!"
    FREE_SPACE=$(df -k . | awk 'NR==2 {print $4}')
    if [ "$FREE_SPACE" -lt 5242880 ]; then
        log_warn "You're running low on space (< 5GB). This might get tight!"
    else
        log_success "Plenty of room for activities!"
    fi

    # Check Permissions
    if [ "$EUID" -eq 0 ]; then
        log_warn "Running as root/sudo? Usually better to run as a normal user, but okay!"
    fi
}
