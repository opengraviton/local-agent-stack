#!/usr/bin/env bash
# Local Agent Stack — one-command install
# OpenClaw + Ollama + local model. Zero cost.

set -e

MODEL="${MODEL:-qwen2.5:14b}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo ""
echo "  Local Agent Stack — OpenClaw + Ollama"
echo "  Model: $MODEL"
echo ""

# 1. Node.js check
if ! command -v node &>/dev/null; then
    echo "  [ERROR] Node.js 22+ required. Install: https://nodejs.org"
    echo "  macOS: brew install node"
    exit 1
fi
NODE_VER=$(node -v | sed 's/v//' | cut -d. -f1)
if [ "$NODE_VER" -lt 22 ]; then
    echo "  [ERROR] Node.js 22+ required (current: $(node -v))"
    exit 1
fi
echo "  [OK] Node.js $(node -v)"

# 2. Ollama install
if ! command -v ollama &>/dev/null; then
    echo "  [1/4] Installing Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "  [OK] Ollama already installed"
fi

# 3. Start Ollama service
echo "  [2/4] Starting Ollama..."
if ! pgrep -x ollama &>/dev/null; then
    (ollama serve &) 2>/dev/null || true
    sleep 3
fi
if ! curl -s http://127.0.0.1:11434/api/tags &>/dev/null; then
    echo "  [WARN] Ollama did not start. Manual: ollama serve"
    echo "  Then run again: ./install.sh"
fi

# 4. Download model
echo "  [3/4] Downloading model: $MODEL"
ollama pull "$MODEL" || {
    echo "  [WARN] Model download failed. Fallback: ollama pull qwen2.5:7b"
    MODEL="qwen2.5:7b"
    ollama pull "$MODEL" || true
}

# 5. OpenClaw install
echo "  [4/4] Installing OpenClaw..."
npm install -g openclaw@latest 2>/dev/null || npx openclaw@latest --version &>/dev/null || true

# 6. Config
mkdir -p ~/.openclaw
OLLAMA_MODEL="ollama/$MODEL"
if [ -f "$SCRIPT_DIR/config/openclaw.json" ]; then
    cp "$SCRIPT_DIR/config/openclaw.json" ~/.openclaw/openclaw.json
else
    # Create config when run via curl
    cat > ~/.openclaw/openclaw.json << EOF
{
  "agents": {
    "defaults": {
      "model": {
        "primary": "$OLLAMA_MODEL",
        "fallbacks": ["ollama/glm-4.7-flash", "ollama/llama3.3", "ollama/qwen2.5:7b"]
      }
    }
  }
}
EOF
fi
if [ -f ~/.openclaw/openclaw.json ] && grep -q "__MODEL__" ~/.openclaw/openclaw.json 2>/dev/null; then
    if [[ "$OSTYPE" == "darwin"* ]]; then
        sed -i '' "s|ollama/__MODEL__|$OLLAMA_MODEL|g" ~/.openclaw/openclaw.json
    else
        sed -i "s|ollama/__MODEL__|$OLLAMA_MODEL|g" ~/.openclaw/openclaw.json
    fi
fi
export OLLAMA_API_KEY="ollama-local"

# 7. Daemon (optional — continue on error)
if command -v openclaw &>/dev/null; then
    echo ""
    echo "  Installing OpenClaw daemon..."
    openclaw onboard --install-daemon --non-interactive --auth-choice ollama --accept-risk 2>/dev/null || true
fi

echo ""
echo "  Installation complete."
echo ""
echo "  To start:"
echo "    ./launch.sh"
echo "  or:"
echo "    openclaw"
echo ""
echo "  No API key required. Cost: 0."
echo ""
