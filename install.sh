#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_NAME="opencode-orchestrator"
AGY_PLUGINS_DIR="${HOME}/.gemini/config/plugins"
AGENTS_SKILLS_DIR="${HOME}/.agents/skills"

CORE_SKILLS=("opencode-setup" "opencode-orchestrate" "opencode-review")
EXTRA_SKILLS=("opencode-design" "opencode-roblox" "opencode-debug" "opencode-council" "opencode-test")
ALL_SKILLS=("${CORE_SKILLS[@]}" "${EXTRA_SKILLS[@]}")

INSTALL_AGY=false
INSTALL_AGENTS_SKILLS=false
USE_SYMLINK=false
UNINSTALL=false
CORE_ONLY=false
CUSTOM_EXTRAS=""

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Install or uninstall ${PLUGIN_NAME} for Antigravity, Codex CLI / Codex app, and DeepSeek Harness (dsh).

Targets:
  --all                 Install for Antigravity and ~/.agents/skills (Codex + DeepSeek Harness) [default]
  --antigravity         Install Antigravity plugin (~/.gemini/config/plugins/${PLUGIN_NAME})
  --codex               Install skills for Codex CLI / Codex app (~/.agents/skills/*)
  --deepseek, --dsh     Install skills for DeepSeek Harness (~/.agents/skills/*)

Skill selection (for ~/.agents/skills):
  --core                Install only core skills (setup, orchestrate, review)
  --skills <csv>        Install core skills + comma-separated extras:
                        design, roblox, debug, council, test (e.g., --skills design,roblox)

Mode:
  --symlink             Create symlinks instead of copying (recommended for development)
  --uninstall           Remove installed plugin and skill links/copies
  -h, --help            Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --all)
      INSTALL_AGY=true
      INSTALL_AGENTS_SKILLS=true
      shift
      ;;
    --antigravity)
      INSTALL_AGY=true
      shift
      ;;
    --codex|--deepseek|--dsh)
      INSTALL_AGENTS_SKILLS=true
      shift
      ;;
    --core)
      CORE_ONLY=true
      shift
      ;;
    --skills)
      if [[ $# -lt 2 ]]; then
        echo "Error: --skills requires a comma-separated value" >&2
        exit 1
      fi
      CUSTOM_EXTRAS="$2"
      shift 2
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

if [[ "$INSTALL_AGY" == false && "$INSTALL_AGENTS_SKILLS" == false ]]; then
  INSTALL_AGY=true
  INSTALL_AGENTS_SKILLS=true
fi

SELECTED_SKILLS=("${CORE_SKILLS[@]}")
if [[ "$CORE_ONLY" == true ]]; then
  SELECTED_SKILLS=("${CORE_SKILLS[@]}")
elif [[ -n "$CUSTOM_EXTRAS" ]]; then
  IFS=',' read -r -a requested <<< "$CUSTOM_EXTRAS"
  for item in "${requested[@]}"; do
    item="${item// /}"
    [[ -z "$item" ]] && continue
    case "$item" in
      design|opencode-design) SELECTED_SKILLS+=("opencode-design") ;;
      roblox|opencode-roblox) SELECTED_SKILLS+=("opencode-roblox") ;;
      debug|opencode-debug) SELECTED_SKILLS+=("opencode-debug") ;;
      council|opencode-council) SELECTED_SKILLS+=("opencode-council") ;;
      test|opencode-test) SELECTED_SKILLS+=("opencode-test") ;;
      setup|opencode-setup|orchestrate|opencode-orchestrate|review|opencode-review) ;;
      *)
        echo "Unknown extra skill: $item" >&2
        exit 1
        ;;
    esac
  done
else
  SELECTED_SKILLS=("${ALL_SKILLS[@]}")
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
  if [[ "$INSTALL_AGENTS_SKILLS" == true ]]; then
    for skill in "${ALL_SKILLS[@]}"; do
      uninstall_item "${AGENTS_SKILLS_DIR}/${skill}"
    done
  fi
  echo "Uninstall complete. User config at ~/.config/${PLUGIN_NAME}/config.json was preserved."
  exit 0
fi

if [[ "$INSTALL_AGY" == true ]]; then
  install_item "$REPO_DIR" "${AGY_PLUGINS_DIR}/${PLUGIN_NAME}"
fi

if [[ "$INSTALL_AGENTS_SKILLS" == true ]]; then
  for skill in "${SELECTED_SKILLS[@]}"; do
    install_item "${REPO_DIR}/skills/${skill}" "${AGENTS_SKILLS_DIR}/${skill}"
  done
fi

echo ""
echo "Done! Next step:"
echo "  Ask your agent to run the 'opencode-setup' skill to detect your OpenCode models and save your profile."
