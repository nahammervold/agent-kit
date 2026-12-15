#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

# Team installer for agent-kit.
# Links shared skills, subagents, and plugin manifests into Antigravity (agy)
# and Claude Code without clobbering personal customizations.

SCRIPT_DIR="$(cd -P "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
REPO_ROOT="$(cd -P "${SCRIPT_DIR}/.." && pwd -P)"
PLUGIN_NAME="agent-kit"

AGY_CONFIG_DIR="${AGY_CONFIG_DIR:-${HOME}/.gemini/config}"
CLAUDE_CONFIG_DIR="${CLAUDE_CONFIG_DIR:-${HOME}/.claude}"

TARGET_SPECIFIED=false
INSTALL_AGY=false
INSTALL_CLAUDE=false
UNINSTALL=false
DRY_RUN=false
FORCE=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  --all         Install for both Antigravity and Claude Code (default)
  --agy         Install for Antigravity (${AGY_CONFIG_DIR})
  --claude      Install for Claude Code (${CLAUDE_CONFIG_DIR})
  --uninstall   Remove symlinks pointing into this repository
  --force       Overwrite existing foreign symlinks (never overwrites regular files)
  --dry-run     Print planned actions without making changes
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      TARGET_SPECIFIED=true
      INSTALL_AGY=true
      INSTALL_CLAUDE=true
      ;;
    --agy)
      TARGET_SPECIFIED=true
      INSTALL_AGY=true
      ;;
    --claude)
      TARGET_SPECIFIED=true
      INSTALL_CLAUDE=true
      ;;
    --uninstall)
      UNINSTALL=true
      ;;
    --force)
      FORCE=true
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

if [[ "$TARGET_SPECIFIED" == false ]]; then
  INSTALL_AGY=true
  INSTALL_CLAUDE=true
fi

run() {
  if [[ "$DRY_RUN" == true ]]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

is_our_target() {
  local target="$1"
  [[ "$target" == "${REPO_ROOT}" || "$target" == "${REPO_ROOT}/"* ]]
}

link_item() {
  local src="$1"
  local dest="$2"
  local dest_dir
  dest_dir="$(dirname "$dest")"

  if [[ ! -d "$dest_dir" ]]; then
    run mkdir -p "$dest_dir"
  fi

  if [[ -L "$dest" ]]; then
    local current_target
    current_target="$(readlink "$dest")"
    if [[ "$current_target" == "$src" ]]; then
      echo "  [ok] $dest -> $src"
      return
    fi
    if is_our_target "$current_target" || [[ ! -e "$dest" ]] || [[ "$FORCE" == true ]]; then
      echo "  [update] $dest -> $src (was $current_target)"
      run rm "$dest"
      run ln -s "$src" "$dest"
    else
      echo "  [skip] $dest points to foreign symlink $current_target (use --force to replace)"
    fi
  elif [[ -e "$dest" ]]; then
    echo "  [skip] $dest already exists and is not a symlink (preserving local file)"
  else
    echo "  [link] $dest -> $src"
    run ln -s "$src" "$dest"
  fi
}

unlink_if_ours() {
  local dest="$1"
  if [[ -L "$dest" ]]; then
    local target
    target="$(readlink "$dest")"
    if is_our_target "$target"; then
      echo "  [remove] $dest"
      run rm "$dest"
    fi
  fi
}

cleanup_stale_links() {
  local dir="$1"
  [[ -d "$dir" ]] || return 0
  local entry
  for entry in "$dir"/*; do
    [[ -L "$entry" ]] || continue
    local target
    target="$(readlink "$entry")"
    if is_our_target "$target" && [[ ! -e "$target" ]]; then
      echo "  [prune] $entry (target removed from repo)"
      run rm "$entry"
    fi
  done
}

install_agy() {
  echo "Installing for Antigravity (${AGY_CONFIG_DIR})..."
  # Link entire repo as a native Antigravity plugin (loads skills/, rules/, etc.)
  link_item "${REPO_ROOT}" "${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"

  # Also link flat subagents into global agents/ for direct /agents discovery
  if [[ -d "${REPO_ROOT}/agents" ]]; then
    local agent_file
    for agent_file in "${REPO_ROOT}/agents"/*.md; do
      [[ -f "$agent_file" ]] || continue
      link_item "$agent_file" "${AGY_CONFIG_DIR}/agents/$(basename "$agent_file")"
    done
  fi
  cleanup_stale_links "${AGY_CONFIG_DIR}/agents"
}

uninstall_agy() {
  echo "Uninstalling from Antigravity (${AGY_CONFIG_DIR})..."
  unlink_if_ours "${AGY_CONFIG_DIR}/plugins/${PLUGIN_NAME}"
  if [[ -d "${AGY_CONFIG_DIR}/agents" ]]; then
    local entry
    for entry in "${AGY_CONFIG_DIR}/agents"/*; do
      unlink_if_ours "$entry"
    done
  fi
}

install_claude() {
  echo "Installing for Claude Code (${CLAUDE_CONFIG_DIR})..."
  if [[ -d "${REPO_ROOT}/skills" ]]; then
    local skill_dir
    for skill_dir in "${REPO_ROOT}/skills"/*; do
      [[ -d "$skill_dir" && -f "${skill_dir}/SKILL.md" ]] || continue
      link_item "$skill_dir" "${CLAUDE_CONFIG_DIR}/skills/$(basename "$skill_dir")"
    done
  fi
  cleanup_stale_links "${CLAUDE_CONFIG_DIR}/skills"

  if [[ -d "${REPO_ROOT}/agents" ]]; then
    local agent_file
    for agent_file in "${REPO_ROOT}/agents"/*.md; do
      [[ -f "$agent_file" ]] || continue
      link_item "$agent_file" "${CLAUDE_CONFIG_DIR}/agents/$(basename "$agent_file")"
    done
  fi
  cleanup_stale_links "${CLAUDE_CONFIG_DIR}/agents"
}

uninstall_claude() {
  echo "Uninstalling from Claude Code (${CLAUDE_CONFIG_DIR})..."
  local subdir entry
  for subdir in skills agents; do
    if [[ -d "${CLAUDE_CONFIG_DIR}/${subdir}" ]]; then
      for entry in "${CLAUDE_CONFIG_DIR}/${subdir}"/*; do
        unlink_if_ours "$entry"
      done
    fi
  done
}

if [[ "$UNINSTALL" == true ]]; then
  if [[ "$INSTALL_AGY" == true ]]; then
    uninstall_agy
  fi
  if [[ "$INSTALL_CLAUDE" == true ]]; then
    uninstall_claude
  fi
else
  if [[ "$INSTALL_AGY" == true ]]; then
    install_agy
  fi
  if [[ "$INSTALL_CLAUDE" == true ]]; then
    install_claude
  fi
fi

echo "Done."
