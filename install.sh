#!/usr/bin/env bash
set -euo pipefail

CONFTEST_VERSION="0.56.0"
INSTALL_DIR="$HOME/.local/bin"

case "$(uname -s)" in
  Darwin) OS="Darwin" ;;
  Linux)  OS="Linux"  ;;
  *) echo "Système non supporté" && exit 1 ;;
esac

case "$(uname -m)" in
  arm64|aarch64) ARCH="arm64" ;;
  *)             ARCH="x86_64" ;;
esac

mkdir -p "$INSTALL_DIR"

curl -sLo conftest.tar.gz \
  "https://github.com/open-policy-agent/conftest/releases/download/v${CONFTEST_VERSION}/conftest_${CONFTEST_VERSION}_${OS}_${ARCH}.tar.gz"
tar xzf conftest.tar.gz conftest
chmod +x conftest && mv conftest "$INSTALL_DIR/"
rm conftest.tar.gz

# Ajout au PATH si absent
if ! echo "$PATH" | grep -q "$INSTALL_DIR"; then
    echo "export PATH=\"\$HOME/.local/bin:\$PATH\"" >> ~/.bashrc
    export PATH="$INSTALL_DIR:$PATH"
fi

echo "Installé : $(conftest --version)"
