#!/usr/bin/env bash
set -euo pipefail

# Team installer for agent-kit.
# Syncs (copies) shared skills, subagents, and plugin files into Antigravity
# (~/.gemini/config) and Claude Code (~/.claude) without clobbering personal
# customizations. Copying instead of symlinking ensures skills remain readable
# inside sandboxed workspaces outside this repository.

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -P "${SCRIPT_DIR}/.." && pwd -P)"
PLUGIN_NAME="agent-kit"
MANIFEST_NAME=".agent-kit-manifest"

AGY_CONFIG_DIR="${HOME}/.gemini/config"
CLAUDE_CONFIG_DIR="${HOME}/.claude"

INSTALL_AGY=true
INSTALL_CLAUDE=true
UNINSTALL=false
DRY_RUN=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  --all         Install for both Antigravity and Claude Code (default)
  --agy         Install for Antigravity (~/.gemini/config) only
  --claude      Install for Claude Code (~/.claude) only
  --uninstall   Remove files managed by this repository
  --dry-run     Print planned actions without making changes
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      INSTALL_AGY=true
      INSTALL_CLAUDE=true
      ;;
    --agy)
      INSTALL_AGY=true
      INSTALL_CLAUDE=false
      ;;
    --claude)
      INSTALL_AGY=false
      INSTALL_CLAUDE=true
      ;;
    --uninstall)
      UNINSTALL=true
      ;;
    --dry-run)
      DRY_RUN=true
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

run() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

check_dependencies() {
  echo "Checking dependencies..."
  local missing_required=0

  if command -v git >/dev/null 2>&1; then
    echo "  [ok] git ($(git --version | awk '{print $3}'))"
  else
    echo "  [missing] git (required for syncing updates) — install via: brew install git (macOS) or https://git-scm.com/downloads" >&2
    missing_required=1
  fi

  if command -v python3 >/dev/null 2>&1; then
    echo "  [ok] python3 ($(python3 --version 2>&1 | awk '{print $2}'))"
  else
    echo "  [warn] python3 not found (needed for ./scripts/validate.sh) — install via: brew install python3 (macOS) or your system package manager" >&2
  fi

  if command -v gh >/dev/null 2>&1; then
    echo "  [ok] gh ($(gh --version | head -n 1 | awk '{print $3}'))"
  else
    echo "  [warn] gh (GitHub CLI) not found (needed for create-pr and ship-pr skills) — install via: brew install gh (macOS) or https://cli.github.com/" >&2
  fi

  if command -v shellcheck >/dev/null 2>&1; then
    echo "  [ok] shellcheck ($(shellcheck --version | awk '/^version:/ {print $2}'))"
  else
    echo "  [warn] shellcheck not found (needed to lint scripts/*.sh as in CI) — install via: brew install shellcheck (macOS) or your system package manager" >&2
  fi

  if [[ "$missing_required" -ne 0 ]]; then
    echo "ERROR: Missing required dependencies listed above." >&2
    exit 1
  fi
}

is_in_manifest() {
  local manifest="$1"
  local rel_path="$2"
  [[ -f "$manifest" ]] && grep -Fxq "$rel_path" "$manifest"
}

is_our_legacy_symlink() {
  local dest="$1"
  if [[ -L "$dest" ]]; then
    local target
    target="$(readlink "$dest")"
    [[ "$target" == "${REPO_ROOT}" || "$target" == "${REPO_ROOT}/"* ]]
    return
  fi
  return 1
}

# Safely sync a single file or directory into dest, recording it in manifest.
# Preserves any pre-existing unmanaged file/dir.
sync_item() {
  local src="$1"
  local dest="$2"
  local manifest="$3"
  local key="$4"
  local dest_dir
  dest_dir="$(dirname "$dest")"

  if [[ ! -d "$dest_dir" ]]; then
    run mkdir -p "$dest_dir"
  fi

  if is_our_legacy_symlink "$dest"; then
    echo "  [replace-symlink] $dest"
    run rm "$dest"
  elif [[ -e "$dest" || -L "$dest" ]]; then
    if ! is_in_manifest "$manifest" "$key"; then
      echo "  [skip] $dest already exists and is not managed by ${PLUGIN_NAME} (preserving local file)"
      return 1
    fi
    run rm -rf "$dest"
  fi

  echo "  [sync] $dest"
  if [[ -d "$src" ]]; then
    run cp -R "$src" "$dest"
  else
    run cp "$src" "$dest"
  fi
  return 0
}

write_manifest() {
  local manifest="$1"
  shift
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] update manifest $manifest"
    return
  fi
  mkdir -p "$(dirname "$manifest")"
  if [[ $# -eq 0 ]]; then
    rm -f "$manifest"
  else
    printf '%s\n' "$@" > "$manifest"
  fi
}

prune_removed() {
  local base_dir="$1"
  local manifest="$2"
  shift 2
  local -a current_keys=("$@")

  [[ -f "$manifest" ]] || return 0
  while IFS= read -r old_key; do
    [[ -n "$old_key" ]] || continue
    local keep=false
    for k in "${current_keys[@]+"${current_keys[@]}"}"; do
      if [[ "$k" == "$old_key" ]]; then
        keep=true
        break
      fi
    done
    if [[ "$keep" == false ]]; then
      local target="${base_dir}/${old_key}"
      if [[ -e "$target" || -L "$target" ]]; then
        echo "  [prune] $target"
        run rm -rf "$target"
      fi
    fi
  done < "$manifest"
}

install_agy() {
  echo "Installing for Antigravity (${AGY_CONFIG_DIR})..."
  local manifest="${AGY_CONFIG_DIR}/${MANIFEST_NAME}"
  local -a managed=()

  # 1. Sync plugin directory (only runtime files, excluding .git/ and scripts/)
  local plugin_dest="${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"
  local plugin_key="plugins/${PLUGIN_NAME}"
  if is_our_legacy_symlink "$plugin_dest"; then
    echo "  [replace-symlink] $plugin_dest"
    run rm "$plugin_dest"
  elif [[ -e "$plugin_dest" || -L "$plugin_dest" ]]; then
    if is_in_manifest "$manifest" "$plugin_key"; then
      run rm -rf "$plugin_dest"
    else
      echo "  [skip] $plugin_dest exists and is not managed by ${PLUGIN_NAME}"
      plugin_dest=""
    fi
  fi

  if [[ -n "$plugin_dest" ]]; then
    echo "  [sync] $plugin_dest"
    run mkdir -p "$plugin_dest"
    run cp "${REPO_ROOT}/plugin.json" "${plugin_dest}/plugin.json"
    for sub in skills agents rules; do
      if [[ -d "${REPO_ROOT}/${sub}" ]]; then
        run cp -R "${REPO_ROOT}/${sub}" "${plugin_dest}/${sub}"
      fi
    done
    managed+=("$plugin_key")
  fi

  # 2. Sync flat subagents into global agents/ for direct /agents discovery
  if [[ -d "${REPO_ROOT}/agents" ]]; then
    for agent_file in "${REPO_ROOT}/agents"/*.md; do
      [[ -f "$agent_file" ]] || continue
      local name
      name="$(basename "$agent_file")"
      local key="agents/${name}"
      if sync_item "$agent_file" "${AGY_CONFIG_DIR}/${key}" "$manifest" "$key"; then
        managed+=("$key")
      fi
    done
  fi

  prune_removed "$AGY_CONFIG_DIR" "$manifest" "${managed[@]+"${managed[@]}"}"
  write_manifest "$manifest" "${managed[@]+"${managed[@]}"}"
}

uninstall_agy() {
  echo "Uninstalling from Antigravity (${AGY_CONFIG_DIR})..."
  local manifest="${AGY_CONFIG_DIR}/${MANIFEST_NAME}"
  if [[ -f "$manifest" ]]; then
    while IFS= read -r key; do
      [[ -n "$key" ]] || continue
      local target="${AGY_CONFIG_DIR}/${key}"
      if [[ -e "$target" || -L "$target" ]]; then
        echo "  [remove] $target"
        run rm -rf "$target"
      fi
    done < "$manifest"
    run rm -f "$manifest"
  fi
  # Also clean up any legacy symlinks from older versions
  if is_our_legacy_symlink "${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"; then
    echo "  [remove] ${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"
    run rm "${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"
  fi
  if [[ -d "${AGY_CONFIG_DIR}/agents" ]]; then
    for entry in "${AGY_CONFIG_DIR}/agents"/*; do
      [[ -e "$entry" || -L "$entry" ]] || continue
      if is_our_legacy_symlink "$entry"; then
        echo "  [remove] $entry"
        run rm "$entry"
      fi
    done
  fi
}

install_claude() {
  echo "Installing for Claude Code (${CLAUDE_CONFIG_DIR})..."
  local manifest="${CLAUDE_CONFIG_DIR}/${MANIFEST_NAME}"
  local -a managed=()

  if [[ -d "${REPO_ROOT}/skills" ]]; then
    for skill_dir in "${REPO_ROOT}/skills"/*; do
      [[ -d "$skill_dir" && -f "${skill_dir}/SKILL.md" ]] || continue
      local name
      name="$(basename "$skill_dir")"
      local key="skills/${name}"
      if sync_item "$skill_dir" "${CLAUDE_CONFIG_DIR}/${key}" "$manifest" "$key"; then
        managed+=("$key")
      fi
    done
  fi

  if [[ -d "${REPO_ROOT}/agents" ]]; then
    for agent_file in "${REPO_ROOT}/agents"/*.md; do
      [[ -f "$agent_file" ]] || continue
      local name
      name="$(basename "$agent_file")"
      local key="agents/${name}"
      if sync_item "$agent_file" "${CLAUDE_CONFIG_DIR}/${key}" "$manifest" "$key"; then
        managed+=("$key")
      fi
    done
  fi

  if [[ -d "${REPO_ROOT}/rules" ]]; then
    for rule_file in "${REPO_ROOT}/rules"/*.md; do
      [[ -f "$rule_file" ]] || continue
      local name
      name="$(basename "$rule_file")"
      local key="rules/${PLUGIN_NAME}-${name}"
      if sync_item "$rule_file" "${CLAUDE_CONFIG_DIR}/${key}" "$manifest" "$key"; then
        managed+=("$key")
      fi
    done
  fi

  prune_removed "$CLAUDE_CONFIG_DIR" "$manifest" "${managed[@]+"${managed[@]}"}"
  write_manifest "$manifest" "${managed[@]+"${managed[@]}"}"
}

uninstall_claude() {
  echo "Uninstalling from Claude Code (${CLAUDE_CONFIG_DIR})..."
  local manifest="${CLAUDE_CONFIG_DIR}/${MANIFEST_NAME}"
  if [[ -f "$manifest" ]]; then
    while IFS= read -r key; do
      [[ -n "$key" ]] || continue
      local target="${CLAUDE_CONFIG_DIR}/${key}"
      if [[ -e "$target" || -L "$target" ]]; then
        echo "  [remove] $target"
        run rm -rf "$target"
      fi
    done < "$manifest"
    run rm -f "$manifest"
  fi
  # Also clean up any legacy symlinks from older versions
  for subdir in skills agents; do
    if [[ -d "${CLAUDE_CONFIG_DIR}/${subdir}" ]]; then
      for entry in "${CLAUDE_CONFIG_DIR}/${subdir}"/*; do
        [[ -e "$entry" || -L "$entry" ]] || continue
        if is_our_legacy_symlink "$entry"; then
          echo "  [remove] $entry"
          run rm "$entry"
        fi
      done
    fi
  done
}

if [[ "$UNINSTALL" == true ]]; then
  [[ "$INSTALL_AGY" == true ]] && uninstall_agy
  [[ "$INSTALL_CLAUDE" == true ]] && uninstall_claude
else
  check_dependencies
  [[ "$INSTALL_AGY" == true ]] && install_agy
  [[ "$INSTALL_CLAUDE" == true ]] && install_claude
fi

echo "Done."
