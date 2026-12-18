
#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PKG_DIR="$ROOT/packages"
VENV_DIR="/opt/ansible/venv"

echo "=================================="
echo "Ansible 2.10.17 Offline Installer"
echo "=================================="

PYVER="$(python3 -c 'import sys; print("%d.%d" % sys.version_info[:2])')"
ARCH="$(uname -m)"

echo "Architecture: $ARCH"
echo "Python: $PYVER"

if [ "$ARCH" != "aarch64" ]; then
    echo "ERROR: ARM64 aarch64 required"
    exit 1
fi

if [ "$PYVER" != "3.6" ]; then
    echo "ERROR: Python 3.6 required"
    exit 1
fi

if [ ! -d "$PKG_DIR" ]; then
    echo "ERROR: packages directory missing"
    exit 1
fi

mkdir -p /opt/ansible

if [ ! -x "$VENV_DIR/bin/python" ]; then
    python3 -m venv "$VENV_DIR"
fi

PYTHON="$VENV_DIR/bin/python"

echo "Installing offline pip tools..."

"$PYTHON" -m pip install \
    --no-index \
    --find-links="$PKG_DIR" \
    pip==21.3.1 \
    setuptools==59.6.0 \
    wheel==0.37.1

echo "Installing dependencies..."

"$PYTHON" -m pip install \
    --no-index \
    --find-links="$PKG_DIR" \
    -r "$ROOT/requirements-offline.txt"

echo "Installing Ansible source package..."

ANSIBLE_SRC=""

for f in "$PKG_DIR"/ansible-base-2.10.17.tar.gz \
         "$PKG_DIR"/ansible_base-2.10.17.tar.gz; do
    if [ -f "$f" ]; then
        ANSIBLE_SRC="$f"
        break
    fi
done

if [ -z "$ANSIBLE_SRC" ]; then
    echo "ERROR: Ansible source archive not found"
    exit 1
fi

"$PYTHON" -m pip install \
    --no-index \
    --no-deps \
    --no-build-isolation \
    "$ANSIBLE_SRC"

echo "Checking installation..."

"$PYTHON" -m pip check
"$VENV_DIR/bin/ansible" --version

echo
echo "Ansible installation completed."
echo "Executable: $VENV_DIR/bin/ansible"
