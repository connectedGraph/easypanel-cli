#!/usr/bin/env bash
# Idempotent installer: venv in ~/.local/share, symlink into ~/.local/bin
set -euo pipefail
cd "$(dirname "$0")"

VENV="${EPANEL_VENV:-$HOME/.local/share/easypanel-cli/venv}"
BIN_DIR="${EPANEL_BIN_DIR:-$HOME/.local/bin}"

need() { command -v "$1" >/dev/null || { echo "missing: $1" >&2; exit 1; }; }
need python3

if [ ! -x "$VENV/bin/pip" ]; then
  echo "==> creating venv: $VENV"
  python3 -m venv "$VENV"
fi

echo "==> installing easypanel-cli"
"$VENV/bin/pip" -q install --upgrade pip
"$VENV/bin/pip" -q install "${EPANEL_PIP_ARGS:-.}"

mkdir -p "$BIN_DIR"
ln -sf "$VENV/bin/epanel" "$BIN_DIR/epanel"
echo "==> $BIN_DIR/epanel -> $VENV/bin/epanel"
"$BIN_DIR/epanel" --help >/dev/null && echo "ok"
