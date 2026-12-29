# Shared Team Agent Guidelines

- Prefer minimal, well-tested changes that match the surrounding codebase conventions.
- Never commit secrets, credentials, or local environment files.
- When running tests or linters, report the exact command run and whether it passed.
- Every runnable project/repository must have an idempotent setup/install script (e.g., `scripts/setup.sh` or `scripts/install.sh`) that checks all required tools and dependencies, installs them when safe/possible, and prints clear installation instructions for anything it cannot auto-install. Keep this script updated whenever a new tool, runtime, or dependency is added.
- Keep project documentation (`README.md`, API/architecture docs, runbooks, config/env examples) up to date whenever user-facing behavior, setup, configuration, or public interfaces change.
- Document every public/exported class, type, interface, function, and method with concise, idiomatic doc comments (e.g., Go doc comments, JSDoc/TSDoc, Python docstrings, Rust `///`, Javadoc) covering purpose, key parameters/returns, and notable error or edge-case behavior.
