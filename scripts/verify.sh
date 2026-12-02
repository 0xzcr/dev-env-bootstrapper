#!/bin/bash

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

run_verification() {
    log_info "Running final checks... fingers crossed!"

    if [ ! -d ".venv" ]; then
        log_error "Wait, where is the .venv folder? Something went wrong during installation!"
        exit 1
    fi

    log_info "Testing Python environment and imports..."
    if .venv/bin/python3 -c "import sys; print(f'Python {sys.version} is alive!')" > /dev/null 2>&1; then
        log_success "Python is working perfectly!"
    else
        log_error "Python in the venv is broken."
        exit 1
    fi

    if [ -f "main.py" ]; then
        log_info "Running a quick smoke test on main.py..."
        if .venv/bin/python3 main.py > /dev/null 2>&1; then
            log_success "Smoke test passed! Your app actually runs!"
        else
            log_error "main.py failed to run."
            exit 1
        fi
    fi

    echo ""
    echo "****************************************"
    echo "*                                      *"
    echo "*        ENVIRONMENT READY!!!          *"
    echo "*                                      *"
    echo "****************************************"
    echo "To get started, run: source .venv/bin/activate"
}
