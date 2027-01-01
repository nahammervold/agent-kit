# agent-kit

Shared team skills, subagents, and rules designed to work across **multiple repositories** and both **Antigravity (`agy`)** and **Claude Code**.

## Structure

```text
agent-kit/
├── plugin.json                  # Antigravity plugin manifest
├── .claude-plugin/
│   └── plugin.json              # Claude Code plugin manifest
├── skills/
│   └── <skill-name>/
│       └── SKILL.md             # Shared SKILL.md standard
├── agents/
│   └── <agent-name>.md          # Shared flat subagent definitions
├── rules/
│   └── AGENTS.md                # Shared team rules
└── scripts/
    ├── install.sh               # Team onboarding / sync installer
    └── validate.sh              # Local & CI portability validator
```

## Team Onboarding

Clone this repo anywhere on your machine (for example `~/git/agent-kit`) and run the installer:

```bash
git clone https://github.com/nahammervold/agent-kit.git ~/git/agent-kit
cd ~/git/agent-kit
./scripts/install.sh
```

What `./scripts/install.sh` does:
- **Antigravity (`agy`)**: Copies the plugin files (`plugin.json`, `skills/`, `agents/`, `rules/`) into `~/.gemini/config/plugins/agent-kit` (which automatically loads `skills/` and `rules/AGENTS.md`) and copies each `agents/*.md` into `~/.gemini/config/agents/`.
- **Claude Code**: Copies each `skills/<name>` into `~/.claude/skills/`, each `agents/<name>.md` into `~/.claude/agents/`, and each `rules/*.md` into `~/.claude/rules/agent-kit-<name>.md` (auto-loaded globally without modifying your personal `~/.claude/CLAUDE.md`).
- Files are **copied rather than symlinked** so sandboxed sessions in other workspaces can read `SKILL.md` directly without hitting outside-workspace symlink restrictions.
- Managed files are tracked in `.agent-kit-manifest` so personal (unmanaged) files are never overwritten and removed items are pruned on re-install.

### Useful Flags

```bash
./scripts/install.sh --dry-run     # Preview changes without modifying anything
./scripts/install.sh --agy         # Install for Antigravity only
./scripts/install.sh --claude      # Install for Claude Code only
./scripts/install.sh --uninstall   # Cleanly remove all files managed by this repo
```

### Staying Up to Date

```bash
cd ~/git/agent-kit
git pull && ./scripts/install.sh
```

## Included Workflow Catalog

Built around a full **Scaffold → Plan → TDD → Review → Fix → Draft PR → Ship** loop:

### Skills
| Skill | Purpose |
| :--- | :--- |
| `scaffold-project` | Bootstraps a new repo or PWA with `scripts/setup.sh`, `scripts/test.sh`, optional `scripts/deploy.sh`, CI/CD, docs, and linting |
| `plan-feature` | Explores the codebase and produces a minimal, TDD-ready implementation plan |
| `tdd-implement` | Implements a plan step-by-step using strict Red → Green → Refactor cycles |
| `pr-review` | 3-pass diff audit (security, concurrency, memory, upgrades, performance, simplification, tests) |
| `address-review` | Triages review findings, adds regression tests, applies fixes, and re-verifies |
| `create-pr` | Runs pre-flight checks, pushes branch, and opens a **Draft PR** via `gh` |
| `ship-pr` | Marks PR ready, assigns reviewers, verifies CI/approvals, and confirms merge (defaults to rebase + delete branch) |
| `debug-issue` | Evidence-driven debugging loop (reproduce → isolate root cause → regression test → minimal fix) |
| `refactor-code` | Behavior-preserving refactoring with safety-net tests, before/after benchmarks, small reversible steps, and strict scope control |

### Subagents
| Subagent | Role |
| :--- | :--- |
| `planner` | Read-only codebase exploration & TDD architecture planner |
| `test-engineer` | TDD & edge-case/regression test design specialist |
| `code-reviewer` | Rigorous multi-pass read-only code reviewer |
| `debugger` | Read-only root-cause investigation specialist for bugs, flaky tests, and regressions |

## Example Workflow (Antigravity & Claude Code)

Natural-language prompts auto-activate the right skill in **both** tools. If you prefer explicit invocation, `/<skill-name>` slash commands work in both Claude Code and Antigravity (`agy`), or you can name the skill/subagent directly in your prompt.

| Stage | Antigravity (`agy`) Prompt | Claude Code Prompt | What Happens |
| :--- | :--- | :--- | :--- |
| **0. Scaffold** | `Use scaffold-project to bootstrap a new Vite + TypeScript PWA.` | `/scaffold-project bootstrap a new Vite + TypeScript PWA` | Confirms stack & CI/CD targets, generates `.gitignore`, `README.md`, `scripts/setup.sh`, `scripts/test.sh`, optional `scripts/deploy.sh`/CI workflow, strict config, smoke test, and optional PWA setup, then verifies build & tests. |
| **1. Plan** | `Use plan-feature to plan adding rate limiting to the /api/search endpoint.` | `/plan-feature add rate limiting to the /api/search endpoint` | Explores codebase first (can delegate to `planner`), interviews you to resolve ambiguous design branches (scope, contracts, edge cases, failure modes, existing patterns), then outputs a **Decision Brief** and ordered TDD plan. |
| **2. Implement (TDD)** | `Implement the approved plan using tdd-implement.` | `/tdd-implement` | Runs strict **Red → Green → Refactor** per slice, extends existing tests first, follows the fast CI test pyramid (**Unit** complete, **Integration** lean, **E2E** minimal), and evaluates whether existing patterns should be refactored while green. |
| **3. Agent Review** | `Run pr-review on this branch.` *(or delegate via `/agents` → `code-reviewer`)* | `/pr-review` *(or `Use the code-reviewer agent to review this branch`)* | Runs a 3-pass audit covering security, concurrency, memory, upgrade/downgrade safety, performance, simplification, design patterns, setup scripts, and test coverage. |
| **4. Address Issues** | `Use address-review to fix the review findings.` | `/address-review` | Triages `Blocker`/`High`/`Suggestion` findings, adds regression tests at the lowest test-pyramid tier first, applies minimal fixes, and re-verifies tests & linters. |
| **5. Create Draft PR** | `Use create-pr to open a draft PR.` | `/create-pr` | Runs pre-flight checks, pushes branch, and opens a **Draft PR** via `gh pr create --draft` with summary, test plan, and rollout/rollback notes. |
| **6. Manual Review → Assign → Merge** | *(Review the Draft PR yourself on GitHub, then:)*<br>`Use ship-pr to mark ready and assign @teammate.`<br>*(Once approved:)*<br>`Use ship-pr to merge this PR.` | *(Review the Draft PR yourself on GitHub, then:)*<br>`/ship-pr mark ready and assign @teammate`<br>*(Once approved:)*<br>`/ship-pr merge` | Marks ready (`gh pr ready`), assigns reviewers (`gh pr edit --add-reviewer`), verifies CI + approvals + no conflicts, and **asks to confirm before merging** (recommending **Rebase and merge + delete branch**). |
| **Ad-hoc: Debug** | `Use debug-issue to investigate why <test/error> is failing.` *(or delegate to `debugger`)* | `/debug-issue investigate why <test/error> is failing` *(or `Use the debugger agent`)* | Gathers evidence, reproduces deterministically at the lowest test-pyramid tier, isolates root cause, and applies a minimal fix with a regression test. |
| **Ad-hoc: Refactor** | `Use refactor-code to simplify <module/file>.` | `/refactor-code simplify <module/file>` | Confirms scope and baseline green tests/benchmarks, adds characterization tests where needed, refactors in small behavior-preserving steps, compares after-refactor benchmarks (prompting before proceeding on regressions), and re-verifies callers and tests. |

> **Tip:** You can also just describe what you want in plain English in either tool (e.g., *"Plan this feature"*, *"Implement using TDD"*, *"Review my diff"*, *"Open a draft PR"*, *"Assign @alice and mark ready"*)—both `agy` and Claude Code match the skill `description` automatically.

## Authoring Guidelines

### Adding a Skill
Create `skills/<skill-name>/SKILL.md` with YAML frontmatter:

```markdown
---
name: my-skill
description: >-
  Clear description of what this skill does and when to activate it.
---

# My Skill

Step-by-step instructions...
```

### Adding a Subagent
Create `agents/<agent-name>.md` (keep it flat so both `agy` and Claude Code discover it):

```markdown
---
name: my-agent
description: Concise description of the subagent's role.
---

System prompt instructions...
```

> **Cross-tool portability:** Keep subagent frontmatter to `name` and `description`. Avoid hardcoding `tools:` or `model:` in shared agents, because tool names (`read_file` vs `Read`) and model names differ between Antigravity and Claude Code.

### Validation
Run before opening a PR (and wire into CI):

```bash
./scripts/validate.sh
```
