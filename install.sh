#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PKG_DIR="$ROOT/packages"
VENV_DIR="/opt/ansible/venv"

if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: python3 not found"
  exit 1
fi

PYVER="$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
ARCH="$(uname -m)"

echo "Detected architecture: $ARCH"
echo "Detected Python: $PYVER"

if [ "$ARCH" != "aarch64" ]; then
  echo "ERROR: This bundle targets Linux aarch64, not $ARCH"
  exit 1
fi

if [ "$PYVER" != "3.6" ]; then
  echo "ERROR: This bundle targets Python 3.6.x, not $PYVER"
  exit 1
fi

if [ ! -d "$PKG_DIR" ]; then
  echo "ERROR: packages directory not found: $PKG_DIR"
  exit 1
fi

mkdir -p /opt/ansible

if [ ! -x "$VENV_DIR/bin/python" ]; then
  python3 -m venv "$VENV_DIR"
fi

"$VENV_DIR/bin/python" -m pip install \
  --no-index --find-links="$PKG_DIR" \
  "pip==21.3.1" "setuptools==59.6.0" "wheel==0.37.1"

"$VENV_DIR/bin/python" -m pip install \
  --no-index --find-links="$PKG_DIR" \
  --no-build-isolation \
  -r "$ROOT/requirements-offline.txt"

echo
echo "Installation finished."
echo "Run: $VENV_DIR/bin/ansible --version"
