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
   - CI/CD provider and targets (e.g., GitHub Actions, GitLab CI, Jenkins, none) and whether to include a deploy workflow / `scripts/deploy.sh` (plus hosting/deployment target)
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
   - Executable `scripts/deploy.sh` (`chmod +x`) **when the project has a deploy target**—idempotent, supports `--dry-run` when feasible, checks that the pinned CLI and auth (CI env/OIDC or local login) are present, never hardcodes secrets, and stays macOS Bash 3.2 compatible under `set -euo pipefail` (append optional flags with `CMD+=(...)` rather than expanding potentially empty arrays)
   - CI/CD pipeline config when opted in:
     - **Separate CI from deploy**: run `./scripts/test.sh` on PRs/MRs and branch pushes with read-only permissions and no deploy secrets; gate deploy jobs to the default branch, tags, or manual triggers with concurrency protection and a protected environment
     - **Pin CLI versions**: prefer project-local devDependencies (e.g., `firebase-tools` via `npx`) or explicit pinned versions so local and CI match
     - **Non-interactive CI auth**: prefer keyless OIDC / Workload Identity Federation over long-lived keys or deprecated CLI tokens; fall back to least-privilege environment-scoped secrets/credentials, and call `./scripts/deploy.sh` as the single source of truth
     - **GitHub Actions**: split into `ci.yml` (`permissions: contents: read`) and `deploy.yml` (`main`/tags/`workflow_dispatch`, concurrency group, GitHub Environment). Never reference `secrets.*` inside `if:` expressions (invalid workflow syntax). Store non-secret identifiers (`GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`, project IDs) as GitHub **Variables (`vars.*`)**, and place any variable referenced by a job-level `if:` (e.g., `if: vars.FIREBASE_PROJECT_ID != ''`) at the **repository** level (since `environment:` is not bound until after job-level `if:` is evaluated)
     - **GitLab CI**: configure `.gitlab-ci.yml` with separate `test` and `deploy` stages, `rules:` gating deploy to the default branch/tags/manual triggers, `resource_group` for deploy concurrency, protected `environment:` entries, masked/protected CI/CD variables, and `id_tokens:` for OIDC/WIF
     - **Jenkins**: use a declarative `Jenkinsfile` calling `./scripts/test.sh` on PR/branch builds and gating `./scripts/deploy.sh` with `when { branch 'main' }` (or tag/manual parameter), `disableConcurrentBuilds()` (or `lock`), and least-privilege `withCredentials` bindings (or OIDC plugin if configured)
     - **Firebase WIF checklist**: when deploying to Firebase via OIDC, enable `iam`, `iamcredentials`, `sts`, `firebase`, `serviceusage`, `firebasehosting`, and `firebaserules` APIs, and grant the deploy service account `roles/firebasehosting.admin`, `roles/firebaserules.admin`, `roles/firebase.viewer`, and `roles/serviceusage.serviceUsageConsumer` (plus `roles/iam.workloadIdentityUser` scoped to your repo/project claim—e.g., `attribute.repository/<owner>/<repo>` on GitHub or `project_path` on GitLab)
   - Framework/language config with strict type-checking and linting enabled
   - Minimal working entrypoint with concise, idiomatic doc comments on every public/exported symbol
   - At least one fast smoke/unit test wired to the project's test command
4. **Apply PWA mode (when building a Progressive Web App)**:
   - Configure web app manifest (`name`, `short_name`, `display: standalone`, `theme_color`, `background_color`, and icon entries/placeholders)
   - Configure service worker and offline caching (e.g., `vite-plugin-pwa` for Vite apps) with a clear update strategy; if the app already has a custom `public/sw.js` (e.g., for Web Push), add network-first HTML navigation fallback + stale-while-revalidate static asset caching with cache-version cleanup on `activate` rather than overwriting push handlers
   - Add mobile-first viewport and Apple/installability meta tags (`viewport-fit=cover`, safe-area inset support)
   - Include hosting/backend config stubs (e.g., `firebase.json`, security rules, emulator/test config) **only** if requested
5. **Verify before finishing**:
   - Run `./scripts/setup.sh`, `./scripts/test.sh` (or the project's test/lint/typecheck commands), and the production build
   - If a deploy script was generated, verify its syntax (`bash -n`) and `--dry-run` path both with and without optional flags (never deploy to production during scaffolding)
   - Report the exact commands run and whether each passed
   - If the user opted into git, initialize the repo and create a clean initial commit (never commit secrets or local env files)
6. **Hand off to the workflow loop**: Summarize what was created, call out any manual steps left (e.g., generating final app icons or creating cloud project keys), and suggest `plan-feature` as the next step.

## Guardrails

- Keep the initial scaffold lean—no speculative abstractions, dead demo pages, or unused dependencies.
- Never commit credentials, API keys, or local `.env` files.
- Never overwrite existing files in a non-empty directory without explicit confirmation.
