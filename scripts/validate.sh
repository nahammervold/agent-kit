#!/usr/bin/env bash
set -euo pipefail

# Validates manifests, skills, and subagents for cross-tool compatibility
# between Antigravity (agy) and Claude Code.

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -P "${SCRIPT_DIR}/.." && pwd -P)"

echo "Validating ${REPO_ROOT}..."

python3 - "$REPO_ROOT" <<'PY'
from __future__ import annotations

import json
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])
errors = 0
warnings = 0


def err(msg: str) -> None:
    global errors
    print(f"ERROR: {msg}", file=sys.stderr)
    errors += 1


def warn(msg: str) -> None:
    global warnings
    print(f"WARN:  {msg}", file=sys.stderr)
    warnings += 1


def parse_frontmatter(path: pathlib.Path) -> dict[str, str] | None:
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        err(f"{path}: missing opening '---' YAML frontmatter delimiter")
        return None

    closing_idx = None
    for idx in range(1, len(lines)):
        if lines[idx].strip() == "---":
            closing_idx = idx
            break

    if closing_idx is None:
        err(f"{path}: unclosed YAML frontmatter (missing closing '---')")
        return None

    fm_lines = lines[1:closing_idx]
    fields: dict[str, str] = {}
    i = 0
    while i < len(fm_lines):
        line = fm_lines[i]
        m = re.match(r"^([A-Za-z0-9_-]+):[ \t]*(.*)$", line)
        if not m:
            i += 1
            continue
        key, raw_val = m.group(1), m.group(2).strip()
        if raw_val in (">", ">-", "|", "|-"):
            block_lines: list[str] = []
            i += 1
            while i < len(fm_lines) and (
                fm_lines[i].startswith(" ")
                or fm_lines[i].startswith("\t")
                or fm_lines[i].strip() == ""
            ):
                if fm_lines[i].strip():
                    block_lines.append(fm_lines[i].strip())
                i += 1
            fields[key] = " ".join(block_lines).strip()
        else:
            fields[key] = raw_val.strip("\"'")
            i += 1
    return fields


# 1. Validate JSON manifests
manifests = [root / "plugin.json", root / ".claude-plugin" / "plugin.json"]
manifest_names: list[str] = []
manifest_descs: list[str] = []
for path in manifests:
    if not path.exists():
        err(f"Missing manifest: {path}")
        continue
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        err(f"Invalid JSON in {path}: {exc}")
        continue
    if not isinstance(data, dict):
        err(f"Manifest {path} must be a JSON object")
        continue
    name = data.get("name")
    if not isinstance(name, str) or not name.strip():
        err(f"Missing or invalid 'name' field in {path}")
        continue
    manifest_names.append(name.strip())
    desc = data.get("description")
    if isinstance(desc, str) and desc.strip():
        manifest_descs.append(desc.strip())

if len(set(manifest_names)) > 1:
    err(f"Plugin names mismatch across manifests: {manifest_names}")
if len(set(manifest_descs)) > 1:
    err(f"Plugin descriptions mismatch across manifests: {manifest_descs}")

# 2. Validate skills/
skills_dir = root / "skills"
if skills_dir.exists():
    for entry in sorted(skills_dir.iterdir()):
        if entry.name.startswith("."):
            continue
        if not entry.is_dir():
            err(f"Unexpected non-directory in skills/: {entry}")
            continue
        skill_file = entry / "SKILL.md"
        if not skill_file.is_file():
            err(f"Skill directory '{entry.name}' is missing SKILL.md")
            continue
        fm = parse_frontmatter(skill_file)
        if fm is None:
            continue
        name = fm.get("name", "")
        desc = fm.get("description", "")
        if not name:
            err(f"{skill_file}: frontmatter 'name' is missing or empty")
        elif name != entry.name:
            err(f"{skill_file}: frontmatter name '{name}' does not match directory '{entry.name}'")
        if not desc:
            err(f"{skill_file}: frontmatter 'description' is missing or empty")

# 3. Validate agents/
agents_dir = root / "agents"
seen_agent_names: dict[str, pathlib.Path] = {}
if agents_dir.exists():
    for entry in sorted(agents_dir.iterdir()):
        if entry.name.startswith("."):
            continue
        if entry.is_dir():
            err(f"Nested directory in agents/ is not portable across agy and Claude Code: {entry}")
            continue
        if entry.suffix != ".md":
            err(f"Unexpected non-markdown file in agents/: {entry}")
            continue
        fm = parse_frontmatter(entry)
        if fm is None:
            continue
        name = fm.get("name", "")
        desc = fm.get("description", "")
        if not name:
            err(f"{entry}: frontmatter 'name' is missing or empty")
        else:
            if name != entry.stem:
                err(f"{entry}: frontmatter name '{name}' does not match filename stem '{entry.stem}'")
            if name in seen_agent_names:
                err(f"{entry}: duplicate agent name '{name}' (already defined in {seen_agent_names[name]})")
            else:
                seen_agent_names[name] = entry
        if not desc:
            err(f"{entry}: frontmatter 'description' is missing or empty")
        if "tools" in fm or "model" in fm:
            warn(f"{entry}: contains 'tools' or 'model' frontmatter — tool/model names differ between agy and Claude Code")

# 4. Validate rules/
rules_dir = root / "rules"
if rules_dir.exists():
    for entry in sorted(rules_dir.iterdir()):
        if entry.name.startswith(".") or not entry.is_file() or entry.suffix != ".md":
            continue
        first_line = entry.read_text(encoding="utf-8").splitlines()[:1]
        if entry.name not in ("AGENTS.md", "GEMINI.md"):
            warn(f"{entry}: non-AGENTS.md/GEMINI.md rule file requires 'trigger' frontmatter in agy; consolidate into rules/AGENTS.md for cross-tool portability")
        elif first_line and first_line[0].strip() == "---":
            warn(f"{entry}: contains YAML frontmatter — rule frontmatter schemas differ between agy and Claude Code; prefer plain Markdown for shared rules")

print(f"Validation complete: {errors} error(s), {warnings} warning(s).")
sys.exit(0 if errors == 0 else 1)
PY

# 5. Lint shell scripts locally when shellcheck is available (matches CI)
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck "${REPO_ROOT}"/scripts/*.sh
else
  echo "WARN:  shellcheck not found — skipping shell lint (install via: brew install shellcheck)" >&2
fi
