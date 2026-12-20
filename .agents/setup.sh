#!/usr/bin/env bash
# Cloud / container agent environment setup script (headless Linux).
# Human contributors developing locally should install Godot 4.7.2-stable directly
# from https://godotengine.org/download rather than running this script.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_VERSION="4.7.2-stable"
GODOT_SHA512_X86_64="9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65"
GODOT_SHA512_ARM64="dd59918da086bd49bde2f5450b5e567ff8650cbde9abbd7b8f4ca1197ff8c609baa38834666d032deafb47099078d7822279e2a0e06e5665745468f26533e7e2"

# Only adjust ~/.bashrc inside headless cloud/container environments so running this
# accidentally on a developer workstation never mutates their shell configuration.
if [ -f "/.dockerenv" ] || [ -n "${CODESPACES:-}" ] || [ "${USER:-}" = "antigravity" ] || [ -n "${AGENT_CLOUD_ENV:-}" ]; then
  if [ -f "$HOME/.bashrc" ]; then
    sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
  fi
  touch "$HOME/.bashrc"
  grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi
export PATH="$HOME/.local/bin:$PATH"

mkdir -p "$HOME/.local/bin"

if ! { [ -x "$HOME/.local/bin/godot" ] && "$HOME/.local/bin/godot" --version 2>/dev/null | grep -q '^4\.7\.2\.stable'; }; then
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64)
      ARCH_SUFFIX="linux.x86_64"
      EXPECTED_SHA512="$GODOT_SHA512_X86_64"
      ;;
    aarch64|arm64)
      ARCH_SUFFIX="linux.arm64"
      EXPECTED_SHA512="$GODOT_SHA512_ARM64"
      ;;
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
  echo "${EXPECTED_SHA512}  $TMP_DIR/$ZIP_NAME" | sha512sum -c -
  unzip -qo "$TMP_DIR/$ZIP_NAME" -d "$TMP_DIR"
  cp "$TMP_DIR/$BIN_NAME" "$INSTALL_DIR/$BIN_NAME"
  chmod +x "$INSTALL_DIR/$BIN_NAME"
  ln -sfn "$INSTALL_DIR/$BIN_NAME" "$HOME/.local/bin/godot"
  ln -sfn "$INSTALL_DIR/$BIN_NAME" "$HOME/.local/bin/godot4"
elif [ ! -e "$HOME/.local/bin/godot4" ]; then
  ln -sfn "$(readlink -f "$HOME/.local/bin/godot")" "$HOME/.local/bin/godot4"
fi

godot --headless --path "$REPO_ROOT" --import
