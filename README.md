#  Dev-Env Bootstrapper

Hey there! Welcome to the project. Setting up a dev environment can be a total pain, so I wrote this script to handle everything for you. It's safe to run again: each step skips what's already done.

##  What it does
1. **Detects your system:** (macOS, Linux, etc.)
2. **Checks prerequisites:** network (an HTTPS request to pypi.org), disk space, and whether you're root.
3. **Installs System Libs:** `cmake`, `openssl`, and friends.
4. **Sets up Python:** Creates a `.venv` (3.10+ required).
5. **Installs Deps:** Everything in `requirements.txt`.
6. **Configures Tools:** Adds a basic pre-commit hook, unless you already have one.
7. **Environment Settings:** Creates a `.env` file for your secrets and config.
8. **Verifies:** Runs a smoke test to make sure you're ready to go.

##  What's with the `.env` file?
Great question! The `.env` file is where you keep things that should stay on **your** machine and not go on GitHub. 
*   **API Keys:** Don't let the internet steal your credits!
*   **Database URLs:** Point to your local DB or a dev server.
*   **Debug Flags:** Toggle features on/off without changing code.
The bootstrapper copies `.env.example` to `.env` so you have a starting point without breaking anything.

## Zero-Config Fork Workflow
This project is designed so that anyone can **fork** the repo and start coding immediately. **No code changes or environment configuration required!** The bootstrapper handles the setup of `.env`, `.venv`, and system dependencies automatically.

##  Seamless Start
To get this up and running in one second, just copy-paste this:

```bash
git clone https://github.com/0xzcr/dev-env-bootstrapper && cd dev-env-bootstrapper && ./bootstrap.sh
```

**That's it.** The script will handle the heavy lifting. Once it's done, just run:
```bash
source .venv/bin/activate
```
And you're officially in development mode! 

##  How to use it
Just run this in your terminal:

```bash
./bootstrap.sh
```

### Optional Flags
* `--docs`: Install Sphinx for documentation.
* `--lint`: Install Black, Flake8, and iSort for pretty code.

## Failure Behavior
If something breaks, the script stops immediately and tells you why. No half-baked setups here!

## Tests

`tests/docker_test.sh` runs the bootstrapper in clean Linux containers. Nothing is installed on your machine. It checks:

- a fresh run on Python 3.12, as root, with no `ping`, `sudo` or `bc`;
- a second run started from another directory, which keeps a pre-commit hook you already had;
- that Python 3.9 is rejected before a `.venv` is made.

```bash
tests/docker_test.sh
```

## Tips
* Don't run this as sudo! It will ask for permissions if it needs them. (As root, in a container or CI, it skips `sudo`.)
* Make sure you have Homebrew (macOS) or apt (Ubuntu).
* If it fails, read the error message—I tried to make them actually helpful.

Happy coding!
