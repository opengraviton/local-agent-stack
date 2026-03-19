#!/usr/bin/env bash
# Local Agent Stack — start OpenClaw

set -e

export OLLAMA_API_KEY="ollama-local"

# Is Ollama running?
if ! curl -s http://127.0.0.1:11434/api/tags &>/dev/null; then
    echo "  Starting Ollama..."
    (ollama serve &) 2>/dev/null
    sleep 3
fi

echo "  Starting OpenClaw..."
if command -v openclaw &>/dev/null; then
    exec openclaw
else
    npx openclaw@latest
fi
