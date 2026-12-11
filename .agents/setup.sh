#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_VERSION="4.7.2-stable"

# Ensure non-interactive shells source PATH additions from ~/.bashrc.
if [ -f "$HOME/.bashrc" ]; then
  sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
fi
touch "$HOME/.bashrc"
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
export PATH="$HOME/.local/bin:$PATH"

mkdir -p "$HOME/.local/bin"

if ! { [ -x "$HOME/.local/bin/godot" ] && "$HOME/.local/bin/godot" --version 2>/dev/null | grep -q '^4\.7\.2\.stable'; }; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64) ARCH_SUFFIX="linux.x86_64" ;;
    aarch64|arm64) ARCH_SUFFIX="linux.arm64" ;;
    *)
      echo "Unsupported architecture for Godot ${GODOT_VERSION}: ${ARCH}" >&2
      exit 1
      ;;
  esac

  INSTALL_DIR="$HOME/.local/opt/godot/$GODOT_VERSION"
  BIN_NAME="Godot_v${GODOT_VERSION}_${ARCH_SUFFIX}"
  ZIP_NAME="${BIN_NAME}.zip"
  URL="https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}/${ZIP_NAME}"

  mkdir -p "$INSTALL_DIR"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT

  curl -fsSL "$URL" -o "$TMP_DIR/$ZIP_NAME"
  unzip -qo "$TMP_DIR/$ZIP_NAME" -d "$TMP_DIR"
  cp "$TMP_DIR/$BIN_NAME" "$INSTALL_DIR/$BIN_NAME"
  chmod +x "$INSTALL_DIR/$BIN_NAME"
  ln -sfn "$INSTALL_DIR/$BIN_NAME" "$HOME/.local/bin/godot"
  ln -sfn "$INSTALL_DIR/$BIN_NAME" "$HOME/.local/bin/godot4"
elif [ ! -e "$HOME/.local/bin/godot4" ]; then
  ln -sfn "$(readlink -f "$HOME/.local/bin/godot")" "$HOME/.local/bin/godot4"
fi

godot --headless --path "$REPO_ROOT" --import
