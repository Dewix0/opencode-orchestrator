#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_NAME="opencode-orchestrator"
AGY_PLUGINS_DIR="${HOME}/.gemini/config/plugins"
AGENTS_SKILLS_DIR="${HOME}/.agents/skills"
SKILLS=("opencode-setup" "opencode-orchestrate" "opencode-review")

INSTALL_AGY=false
INSTALL_CODEX=false
USE_SYMLINK=false
UNINSTALL=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install or uninstall ${PLUGIN_NAME} for Antigravity and Codex CLI / Codex app.

Options:
  --all           Install for both Antigravity and Codex (default if no target flag is set)
  --antigravity   Install Antigravity plugin (~/.gemini/config/plugins/${PLUGIN_NAME})
  --codex         Install skills for Codex CLI / Codex app (~/.agents/skills/*)
  --symlink       Create symlinks instead of copying (recommended for development)
  --uninstall     Remove installed plugin and skill links/copies
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      INSTALL_AGY=true
      INSTALL_CODEX=true
      shift
      ;;
    --antigravity)
      INSTALL_AGY=true
      shift
      ;;
    --codex)
      INSTALL_CODEX=true
      shift
      ;;
    --symlink)
      USE_SYMLINK=true
      shift
      ;;
    --uninstall)
      UNINSTALL=true
      shift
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
done

if [[ "$INSTALL_AGY" == false && "$INSTALL_CODEX" == false ]]; then
  INSTALL_AGY=true
  INSTALL_CODEX=true
fi

install_item() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L "$dst" || -e "$dst" ]]; then
    rm -rf "$dst"
  fi
  if [[ "$USE_SYMLINK" == true ]]; then
    ln -s "$src" "$dst"
    echo "Linked: $dst -> $src"
  else
    cp -R "$src" "$dst"
    echo "Copied: $src -> $dst"
  fi
}

uninstall_item() {
  local dst="$1"
  if [[ -L "$dst" || -e "$dst" ]]; then
    rm -rf "$dst"
    echo "Removed: $dst"
  fi
}

if [[ "$UNINSTALL" == true ]]; then
  if [[ "$INSTALL_AGY" == true ]]; then
    uninstall_item "${AGY_PLUGINS_DIR}/${PLUGIN_NAME}"
  fi
  if [[ "$INSTALL_CODEX" == true ]]; then
    for skill in "${SKILLS[@]}"; do
      uninstall_item "${AGENTS_SKILLS_DIR}/${skill}"
    done
  fi
  echo "Uninstall complete. User config at ~/.config/${PLUGIN_NAME}/config.json was preserved."
  exit 0
fi

if [[ "$INSTALL_AGY" == true ]]; then
  install_item "$REPO_DIR" "${AGY_PLUGINS_DIR}/${PLUGIN_NAME}"
fi

if [[ "$INSTALL_CODEX" == true ]]; then
  for skill in "${SKILLS[@]}"; do
    install_item "${REPO_DIR}/skills/${skill}" "${AGENTS_SKILLS_DIR}/${skill}"
  done
fi

echo ""
echo "Done! Next step:"
echo "  Ask your agent to run the 'opencode-setup' skill to detect your OpenCode models and save your profile."
