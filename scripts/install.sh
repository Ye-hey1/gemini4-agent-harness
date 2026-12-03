#!/usr/bin/env bash
set -euo pipefail

PLUGIN_NAME="gemini4-agent-harness"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_BASE="${HOME}/.gemini/config/plugins"
UNINSTALL=0

usage() {
  cat <<EOF
Usage: $(basename "$0") [--project <repo-dir>] [--uninstall]

Options:
  --project <dir>  Install/uninstall inside <dir>/.agents/plugins instead of global ~/.gemini/config/plugins
  --uninstall      Remove the installed plugin cleanly
  -h, --help       Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      [[ $# -ge 2 ]] || { echo "Error: --project requires a directory path" >&2; exit 1; }
      TARGET_BASE="${2%/}/.agents/plugins"
      shift 2
      ;;
    --uninstall)
      UNINSTALL=1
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

TARGET_DIR="${TARGET_BASE}/${PLUGIN_NAME}"

if [[ "$UNINSTALL" -eq 1 ]]; then
  if [[ -d "$TARGET_DIR" ]]; then
    rm -rf "$TARGET_DIR"
    echo "Removed plugin: ${TARGET_DIR}"
  else
    echo "Plugin not found at: ${TARGET_DIR}"
  fi
  exit 0
fi

mkdir -p "$TARGET_BASE"
rm -rf "$TARGET_DIR"
mkdir -p "$TARGET_DIR"

for item in plugin.json README.md LICENSE assets rules agents skills; do
  if [[ -e "${SRC_DIR}/${item}" ]]; then
    cp -R "${SRC_DIR}/${item}" "${TARGET_DIR}/${item}"
  fi
done

echo "Installed ${PLUGIN_NAME} -> ${TARGET_DIR}"
echo "Ready immediately on next turn in Antigravity App (or run '/skills reload' in agy CLI)."
echo "Toggle on/off anytime in Customizations -> Installed -> Gemini 4 Agent Harness."
