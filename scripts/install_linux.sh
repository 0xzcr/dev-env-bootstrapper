#!/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

install_linux_deps() {
    log_info "Linux detected! Penguins unite!"

    if ! command -v apt-get > /dev/null 2>&1; then
        log_warn "I couldn't find 'apt'. If you're on Arch or Fedora, you might need to install these manually!"
        log_warn "Required: build-essential, cmake, libssl-dev, libffi-dev"
        return
    fi

    # root (containers, CI) has no sudo and does not need it
    SUDO="sudo"
    if [ "$EUID" -eq 0 ]; then
        SUDO=""
    fi

    log_info "Updating apt packages... (might ask for sudo)"
    $SUDO apt-get update -y

    DEPS=(
        "build-essential"
        "cmake"
        "libssl-dev"
        "libffi-dev"
        "python3-dev"
        "python3-venv"
    )

    log_info "Installing system libs via apt: ${DEPS[*]}"
    
    for dep in "${DEPS[@]}"; do
        if dpkg -s "$dep" > /dev/null 2>&1; then
            log_info "$dep is already installed. nice!"
        else
            log_info "Installing $dep..."
            $SUDO apt-get install -y "$dep"
        fi
    done

    log_success "Linux system-level dependencies are all set!"
}
