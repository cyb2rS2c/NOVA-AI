#!/bin/bash
set -e

echo "[1/6] Stopping and purging existing Ollama files..."
sudo systemctl stop ollama 2>/dev/null || true
sudo systemctl disable ollama 2>/dev/null || true
sudo rm -f /etc/systemd/system/ollama.service
sudo rm -rf /usr/local/bin/ollama /usr/local/lib/ollama /usr/bin/ollama /usr/lib/ollama /usr/share/ollama
sudo systemctl daemon-reload

echo "[2/6] Running official Ollama installer..."
curl -fsSL https://ollama.com/install.sh | sh

echo "[3/6] Applying permanent CPU-only systemd override..."
sudo mkdir -p /etc/systemd/system/ollama.service.d
cat <<EOF | sudo tee /etc/systemd/system/ollama.service.d/override.conf >/dev/null
[Service]
Environment="CUDA_VISIBLE_DEVICES=-1"
Environment="ROCR_VISIBLE_DEVICES=-1"
Environment="OLLAMA_VULKAN=0"
Environment="OLLAMA_HOST=127.0.0.1:11434"
EOF

echo "[4/6] Reloading and starting ollama.service..."
sudo systemctl daemon-reload
sudo systemctl enable --now ollama
sudo systemctl restart ollama

echo "[5/6] Running setup.sh..."
./setup.sh
echo "[6/6] Pulling the model..."
ollama pull qwen3.5:9b
