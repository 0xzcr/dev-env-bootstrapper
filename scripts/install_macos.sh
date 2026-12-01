#!/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

install_macos_deps() {
    log_info "MacOS detected! Time to brew some magic!"

    if ! command -v brew > /dev/null 2>&1; then
        log_error "Wait, you don't have Homebrew? You gotta install it first: https://brew.sh"
        log_info "Once you have 'brew', run this script again!"
        exit 1
    fi

    log_success "Homebrew is here! Let's get to work."

    DEPS=(
        "cmake"
        "openssl@3"
        "pkg-config"
        "libffi"
    )

    log_info "Installing system libs: ${DEPS[*]}"
    
    for dep in "${DEPS[@]}"; do
        if brew list "$dep" > /dev/null 2>&1; then
            log_info "$dep is already here. skipping..."
        else
            log_info "Installing $dep..."
            brew install "$dep"
        fi
    done

    log_success "MacOS system-level dependencies are all set!"
}
