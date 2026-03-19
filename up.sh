#!/usr/bin/env bash
# One command: install + launch. Installs on first run, then starts OpenClaw.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Install first if not done yet
if ! command -v openclaw &>/dev/null || ! command -v ollama &>/dev/null; then
    echo "  Running first-time install..."
    "$SCRIPT_DIR/install.sh"
fi

# Launch
exec "$SCRIPT_DIR/launch.sh"
