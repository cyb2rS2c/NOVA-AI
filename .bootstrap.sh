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

# ==========================================
# OLLAMA INSTALLATION CHECK
# ==========================================

if command -v ollama >/dev/null 2>&1; then

    echo "[+] Ollama is already installed: $(command -v ollama)"

else

    echo "[!] Ollama not found. Installing..."

    curl -fsSL https://ollama.com/install.sh | sh

    hash -r

    if ! command -v ollama >/dev/null 2>&1; then
        echo "[!] Ollama installation failed."
        return 1 2>/dev/null || exit 1
    fi

    echo "[+] Ollama installed successfully."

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

clear

# ==========================================
# MODEL SELECTION
# ==========================================

MODEL=$(bash ./model_selection.sh) # MODEL="qwen2.5:0.5b"

if [ -z "$MODEL" ]; then
    echo "[!] No model selected. Exiting."
    exit 1
fi

echo "[+] Selected model: $MODEL"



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

# ==========================================
# NOVA AI ALIAS
# ==========================================

# Save model for nova_ai.py
echo "$MODEL" > .nova_model

x="$PWD"

ALIAS_CMD="alias nova-ai='$x/myvenv/bin/python3 $x/nova_ai.py'"

if [[ "${SHELL:-}" == *"zsh"* ]]; then
    RC_FILE="$HOME/.zshrc"
else
    RC_FILE="$HOME/.bashrc"
fi

touch "$RC_FILE"

if ! grep -qF "$ALIAS_CMD" "$RC_FILE" 2>/dev/null; then
    printf '%s\n' "$ALIAS_CMD" >> "$RC_FILE"
    echo "[+] Alias added to $RC_FILE."
else
    echo "[+] Alias already exists in $RC_FILE, skipping."
fi

# Load alias immediately
if [[ -n "${ZSH_VERSION:-}" || -n "${BASH_VERSION:-}" ]]; then
    eval "$ALIAS_CMD"
    echo "[+] nova-ai command is now available."
fi

echo "[+] Alias configured: nova-ai"
clear
echo -e "\033[0;32m[+] Run 'source $RC_FILE' in your terminal to load it.\033[0m"
nova-ai
