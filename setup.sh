#!/bin/bash

if [ ! -d "myvenv" ]; then
    python3 -m venv myvenv
else
    echo "Virtual environment 'myvenv' already exists, skipping creation."
fi

source myvenv/bin/activate
if [ -f "requirements.txt" ]; then
    pip install -r requirements.txt
fi

if ! command -v ollama >/dev/null 2>&1; then
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "Ollama is already installed, skipping installation."
fi

sudo sysctl -w net.ipv6.conf.all.disable_ipv6=1
sudo sysctl -w net.ipv6.conf.default.disable_ipv6=1

if ! grep -qFx "104.18.17.170 registry.ollama.ai" /etc/hosts; then
    echo "104.18.17.170 registry.ollama.ai" | sudo tee -a /etc/hosts
else
    echo "registry.ollama.ai already exists, skipping."
fi
getent hosts registry.ollama.ai

if ! grep -qFx "104.18.19.1 dd20bb891979d25aebc8bec07b2b3bbc.r2.cloudflarestorage.com" /etc/hosts; then
    echo "104.18.19.1 dd20bb891979d25aebc8bec07b2b3bbc.r2.cloudflarestorage.com" | sudo tee -a /etc/hosts
else
    echo "Cloudflare storage entry already exists, skipping."
fi
getent hosts dd20bb891979d25aebc8bec07b2b3bbc.r2.cloudflarestorage.com


MODEL="qwen3.5:9b"

if ! curl -fsS http://localhost:11434/api/tags >/dev/null 2>&1; then
    echo "Starting Ollama server..."

    nohup ollama serve > ~/ollama.log 2>&1 &

    for i in {1..30}; do
        if curl -fsS http://localhost:11434/api/tags >/dev/null 2>&1; then
            break
        fi
        sleep 2
    done
fi

if ! curl -fsS http://localhost:11434/api/tags >/dev/null 2>&1; then
    echo "ERROR: Ollama failed to start."
    echo "Check ~/ollama.log"
    exit 1
fi


if ! ollama list | awk 'NR>1 {print $1}' | grep -qxF "$MODEL"; then
    echo "Pulling $MODEL..."
    ollama pull "$MODEL"
else
    echo "$MODEL is already pulled, skipping."
fi

echo "Ollama is ready!"

ALIAS_CMD='alias nova-ai="~/nova_ai/myvenv/bin/python3 ~/nova_ai/nova_ai.py"'

if [[ "$SHELL" == *"zsh"* ]]; then
    RC_FILE="$HOME/.zshrc"
else
    RC_FILE="$HOME/.bashrc"
fi

if ! grep -qFx "$ALIAS_CMD" "$RC_FILE" 2>/dev/null; then
    echo "$ALIAS_CMD" >> "$RC_FILE"
    echo "Alias added to $RC_FILE. Run 'source $RC_FILE' or open a new terminal to use it."
else
    echo "Alias already exists in $RC_FILE, skipping."
fi

sudo systemctl stop ollama

CUDA_VISIBLE_DEVICES=-1 \
ROCR_VISIBLE_DEVICES=-1 \
OLLAMA_VULKAN=0 \

sudo systemctl start ollama
