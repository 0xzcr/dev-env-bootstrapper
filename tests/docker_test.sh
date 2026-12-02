#!/bin/bash
# Runs bootstrap.sh in clean Linux containers (as root, with no ping, sudo or bc installed)
# and checks what it leaves behind. Needs Docker; nothing is installed on the host.
set -e
cd "$(dirname "$0")/.."

# Python 3.12: a fresh run, then a second run from another directory with a custom hook in place
docker run --rm -v "$PWD":/src:ro python:3.12-slim bash -c '
    set -e
    apt-get update -qq > /dev/null && apt-get install -y -qq git > /dev/null
    cp -r /src /repo && cd /repo && rm -rf .git .venv .env && git init -q

    ./bootstrap.sh > first.log 2>&1 || { tail -20 first.log; exit 1; }
    grep -q "ENVIRONMENT READY" first.log
    test -x .venv/bin/python3
    test -f .env
    grep -q "Checking your code" .git/hooks/pre-commit

    printf "#!/bin/sh\necho my own hook\n" > .git/hooks/pre-commit
    cd / && /repo/bootstrap.sh > /repo/second.log 2>&1 || { tail -20 /repo/second.log; exit 1; }
    grep -q "already exists. leaving it alone" /repo/second.log
    grep -q "my own hook" /repo/.git/hooks/pre-commit
    echo "PASS python 3.12: fresh run, rerun from another directory, existing hook kept"
'

# Python 3.9: must stop at the version check (the old bc comparison let 3.9 through)
docker run --rm -v "$PWD":/src:ro python:3.9-slim bash -c '
    cp -r /src /repo && cd /repo && rm -rf .venv .env
    if ./bootstrap.sh > run.log 2>&1; then echo "FAIL: python 3.9 was accepted"; exit 1; fi
    grep -q "too old (3.9)" run.log || { tail -5 run.log; exit 1; }
    test ! -d .venv
    echo "PASS python 3.9: rejected before creating .venv"
'
