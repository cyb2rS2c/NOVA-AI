#!/bin/bash
python3 -m venv myvenv; source myvenv/bin/activate; pip install -r requirements.txt; curl -fsSL https://ollama.com/install.sh | sh

sudo sysctl -w net.ipv6.conf.all.disable_ipv6=1
sudo sysctl -w net.ipv6.conf.default.disable_ipv6=1

echo "104.18.17.170 registry.ollama.ai" | sudo tee -a /etc/hosts
getent hosts registry.ollama.ai

echo "104.18.19.1 dd20bb891979d25aebc8bec07b2b3bbc.r2.cloudflarestorage.com" | sudo tee -a /etc/hosts
getent hosts dd20bb891979d25aebc8bec07b2b3bbc.r2.cloudflarestorage.com

ollama pull qwen3.5:9b

echo 'alias nova_ai="~/nova_ai/myagent/myvenv/bin/python3 ~/nova_ai/myagent/nova_ai.py"' >> ~/.zshrc
source ~/.zshrc

sudo systemctl start ollama
CUDA_VISIBLE_DEVICES=-1 \
ROCR_VISIBLE_DEVICES=-1 \
OLLAMA_VULKAN=0 \
ollama serve
clear
nova_ai
