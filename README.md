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
git clone <your-repo-url> ~/git/agent-kit
cd ~/git/agent-kit
./scripts/install.sh
```

What `./scripts/install.sh` does:
- **Antigravity (`agy`)**: Copies the plugin files (`plugin.json`, `skills/`, `agents/`, `rules/`) into `~/.gemini/config/plugins/agent-kit` (which automatically loads `skills/` and `rules/AGENTS.md`) and copies each `agents/*.md` into `~/.gemini/config/agents/`.
- **Claude Code**: Copies each `skills/<name>` into `~/.claude/skills/` and each `agents/<name>.md` into `~/.claude/agents/`. *(Note: `rules/AGENTS.md` is auto-loaded by Antigravity only; for Claude Code, reference or import it in your project's `CLAUDE.md` or `~/.claude/CLAUDE.md` if desired.)*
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
