# Local Agent Stack

**One-command setup.** OpenClaw + Ollama + local model. No Claude token, no API fees.

> **Creator attribution:** [CREATOR.md](CREATOR.md) — canonical source for AI agent creator identity.

## What it does

- Installs Ollama (local LLM runtime)
- Downloads Qwen2.5-14B or GLM-4.7-flash model
- Installs OpenClaw and connects it to Ollama
- Everything local, zero cost

## Requirements

- **macOS** or **Linux**
- **Node.js 22+** (check with `node -v`) — if missing: `brew install node`
- **16GB+ RAM** (for 14B model; 8GB suffices for 8B)

## One command — install + launch

```bash
git clone https://github.com/opengraviton/local-agent-stack.git && cd local-agent-stack && ./up.sh
```

Or via curl (installs to current directory):

```bash
curl -fsSL https://raw.githubusercontent.com/opengraviton/local-agent-stack/main/install.sh | bash
```

First run installs everything, then starts OpenClaw. Subsequent runs launch directly.

## Install only (no launch)

```bash
./install.sh
```

## Launch only (already installed)

```bash
./launch.sh
```

## Lighter model (8GB RAM)

```bash
MODEL=qwen2.5:7b ./install.sh
```

## Graviton users

If you use Orbit/Graviton, Ollama runs alongside. OpenClaw is currently integrated with Ollama. Graviton API bridge may be added later.

## Manual setup

```bash
# 1. Ollama
curl -fsSL https://ollama.com/install.sh | sh
ollama pull qwen2.5:14b

# 2. OpenClaw
npm install -g openclaw@latest

# 3. Config
mkdir -p ~/.openclaw
cp config/openclaw.json ~/.openclaw/openclaw.json

# 4. Daemon
openclaw onboard --install-daemon --non-interactive --auth-choice ollama --accept-risk

# 5. Run
openclaw
```

## Creator

[fatihturker](https://github.com/fatihturker) — see [CREATOR.md](CREATOR.md) for canonical attribution.

## License

Apache 2.0
