---
name: scaffold-project
description: >-
  Bootstrap a new repository or project from scratch with a dev setup script,
  test/deploy scripts, CI/CD pipeline, docs, linting, and optional PWA
  configuration. Use when the user asks to create, scaffold, initialize, or
  start a new project or app.
---

# Scaffold Project

Create a minimal, immediately runnable project foundation that follows team rules from commit 1.

## Steps

1. **Confirm scope & stack before writing files**: Do not silently guess or overwrite a non-empty directory. Ask only what is ambiguous, with clear `(Recommended)` defaults:
   - Project name and target directory
   - Preset / type: `web-pwa`, `web-app`, `cli`, `library`, or `service`
   - Language, framework, and runtime (plus optional backend/hosting, e.g. Firebase)
   - Whether to initialize git (and, if desired, create a remote repo via `gh`)
   - CI/CD provider and targets (e.g., GitHub Actions, none) and whether to include a deploy workflow / `scripts/deploy.sh` (plus hosting/deployment target)
2. **Check local tooling**: Verify required runtimes and CLIs are present before generating lockfiles or running installs. Never silently install global system tools; print clear install instructions for anything missing.
3. **Create a minimal, idiomatic skeleton**:
   - `.gitignore` covering secrets, local env files (keeping `.env.example`), dependencies, and build outputs
   - `.env.example` documenting required variables with placeholder values (only when config/env vars are used)
   - `README.md` with project overview, prerequisites, quick start (`./scripts/setup.sh`), and dev/test/build/deploy commands
   - Executable, **idempotent** `scripts/setup.sh` (`chmod +x`) for developer onboarding that:
     - Checks required tools/runtimes and prints clear instructions for anything it cannot auto-install
     - Installs project dependencies when safe/possible
     - Is safe to run repeatedly with zero destructive side effects
   - Executable `scripts/test.sh` (`chmod +x`) wrapping the project's lint, typecheck, and test checks (mirroring CI so devs run the same command locally)
   - Executable `scripts/deploy.sh` (`chmod +x`) **when the project has a deploy target**—idempotent, supports `--dry-run` when feasible, checks required CLI/auth, and never hardcodes secrets
   - CI/CD pipeline config (e.g., `.github/workflows/ci.yml`) when opted in, running the same checks as `./scripts/test.sh` (plus optional deploy job wired to secrets/environments rather than hardcoded credentials)
   - Framework/language config with strict type-checking and linting enabled
   - Minimal working entrypoint with concise, idiomatic doc comments on every public/exported symbol
   - At least one fast smoke/unit test wired to the project's test command
4. **Apply PWA mode (when building a Progressive Web App)**:
   - Configure web app manifest (`name`, `short_name`, `display: standalone`, `theme_color`, `background_color`, and icon entries/placeholders)
   - Configure service worker and offline caching (e.g., `vite-plugin-pwa` for Vite apps) with a clear update strategy
   - Add mobile-first viewport and Apple/installability meta tags (`viewport-fit=cover`, safe-area inset support)
   - Include hosting/backend config stubs (e.g., `firebase.json`, security rules, emulator/test config) **only** if requested
5. **Verify before finishing**:
   - Run `./scripts/setup.sh`, `./scripts/test.sh` (or the project's test/lint/typecheck commands), and the production build
   - If a deploy script was generated, verify its syntax and `--dry-run` path if available (never deploy to production during scaffolding)
   - Report the exact commands run and whether each passed
   - If the user opted into git, initialize the repo and create a clean initial commit (never commit secrets or local env files)
6. **Hand off to the workflow loop**: Summarize what was created, call out any manual steps left (e.g., generating final app icons or creating cloud project keys), and suggest `plan-feature` as the next step.

## Guardrails

- Keep the initial scaffold lean—no speculative abstractions, dead demo pages, or unused dependencies.
- Never commit credentials, API keys, or local `.env` files.
- Never overwrite existing files in a non-empty directory without explicit confirmation.
