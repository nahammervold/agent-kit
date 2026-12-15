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
    ├── install.sh               # Team onboarding / symlink installer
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
- **Antigravity (`agy`)**: Links this repo as a global plugin at `~/.gemini/config/plugins/agent-kit` (which automatically loads `skills/` and `rules/AGENTS.md`) and links each `agents/*.md` into `~/.gemini/config/agents/`.
- **Claude Code**: Links each `skills/<name>` into `~/.claude/skills/` and each `agents/<name>.md` into `~/.claude/agents/`. *(Note: `rules/AGENTS.md` is auto-loaded by Antigravity only; for Claude Code, reference or import it in your project's `CLAUDE.md` or `~/.claude/CLAUDE.md` if desired.)*
- Existing personal files and foreign symlinks in `~/.gemini/config/` and `~/.claude/` are never overwritten unless `--force` is passed for symlinks.

### Useful Flags

```bash
./scripts/install.sh --dry-run     # Preview changes without modifying anything
./scripts/install.sh --agy         # Install for Antigravity only
./scripts/install.sh --claude      # Install for Claude Code only
./scripts/install.sh --force       # Replace existing foreign symlinks
./scripts/install.sh --uninstall   # Cleanly remove all symlinks from this repo
```

### Staying Up to Date

```bash
cd ~/git/agent-kit
git pull
./scripts/install.sh               # Picks up newly added skills/agents and prunes removed ones
```

*(Edits to existing skills/agents take effect immediately on `git pull` because they are symlinked.)*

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
