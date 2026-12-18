#!/bin/bash

echo "[1/3] Checking existing Ollama installation..."

OLLAMA_BIN="$(command -v ollama 2>/dev/null || true)"

# Check common installation locations if PATH lookup fails
if [[ -z "$OLLAMA_BIN" ]]; then
    for FILE in \
        /usr/local/bin/ollama \
        /usr/bin/ollama \
        /bin/ollama \
        /opt/ollama/bin/ollama
    do
        if sudo test -x "$FILE"; then
            OLLAMA_BIN="$FILE"
            break
        fi
    done
fi

if [[ -n "$OLLAMA_BIN" ]]; then

    echo "[+] Ollama is already installed: $OLLAMA_BIN"
    echo "[+] Preserving existing installation."

else

    echo "[!] Ollama executable not found."
    echo "[!] Checking existing installation files..."

    if sudo test -f /etc/systemd/system/ollama.service \
       || sudo test -f /usr/lib/systemd/system/ollama.service \
       || sudo test -f /lib/systemd/system/ollama.service; then

        echo "[!] Existing Ollama service detected."
        echo "[!] Installation may be incomplete."
    fi

    if sudo test -d /usr/local/lib/ollama \
       || sudo test -d /usr/lib/ollama \
       || sudo test -d /usr/share/ollama; then

        echo "[!] Existing Ollama files detected."
        echo "[!] Installation may be incomplete."
    fi

    echo "[!] No executable found."
    echo "[!] Nothing will be deleted."
    echo "[!] Please repair or install Ollama manually."

    exit 1

fi

echo "[+] Ollama installation check completed."


echo "[2/3] Ensuring ollama.service exists and applying CPU-only override..."

# ------------------------------------------
# CHECK EXISTING OLLAMA SERVICE
# ------------------------------------------

if ! systemctl cat ollama.service >/dev/null 2>&1; then

    echo "[!] Ollama service not found. Creating service..."

    if ! command -v ollama >/dev/null 2>&1; then
        echo "[!] Ollama executable not found. Install Ollama first."
        exit 1
    fi

    OLLAMA_BIN="$(command -v ollama)"

    # Create service account only if missing
    if ! id ollama >/dev/null 2>&1; then
        sudo useradd -r -s /usr/sbin/nologin \
            -U -m -d /usr/share/ollama ollama
    fi

    # Add current user to Ollama group
    sudo usermod -aG ollama "$(whoami)" 2>/dev/null || true

    # Create service only if it does not exist
    sudo tee /etc/systemd/system/ollama.service >/dev/null <<EOF
[Unit]
Description=Ollama Service
After=network-online.target
Wants=network-online.target

[Service]
ExecStart=$OLLAMA_BIN serve
User=ollama
Group=ollama
Restart=always
RestartSec=3
Environment="PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"

[Install]
WantedBy=default.target
EOF

else
    echo "[+] Existing Ollama service detected. Preserving it."
fi

# ------------------------------------------
# CPU-ONLY CONFIGURATION
# ------------------------------------------

OVERRIDE_DIR="/etc/systemd/system/ollama.service.d"
OVERRIDE_FILE="$OVERRIDE_DIR/override.conf"

sudo mkdir -p "$OVERRIDE_DIR" || exit 1

sudo tee "$OVERRIDE_FILE" >/dev/null <<'EOF'
[Service]
Environment="CUDA_VISIBLE_DEVICES=-1"
Environment="ROCR_VISIBLE_DEVICES=-1"
Environment="OLLAMA_VULKAN=0"
Environment="OLLAMA_HOST=127.0.0.1:11434"
EOF

if [ $? -ne 0 ]; then
    echo "[!] Failed to configure Ollama."
    exit 1
fi

# ------------------------------------------
# RELOAD AND START SERVICE
# ------------------------------------------

echo "[3/3] Reloading and starting ollama.service..."

sudo systemctl daemon-reload || exit 1

sudo systemctl enable ollama || exit 1

if ! sudo systemctl restart ollama; then
    echo "[!] Failed to restart Ollama."
    sudo systemctl status ollama --no-pager
    exit 1
fi

echo "[+] Ollama service configured successfully."
echo "[+] CPU-only mode enabled."
echo "[+] Ollama service is running."
chmod +x ./.bootstrap.sh; source .bootstrap.sh
