#!/bin/bash

set -Eeuo pipefail

# ==========================================
# NOVA AI MODEL SELECTION
# ==========================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODEL_FILE="$SCRIPT_DIR/.nova_model"

# ==========================================
# CLEANUP HANDLER
# ==========================================

cleanup() {
    local status=$?

    trap - EXIT INT TERM

    if [[ "$status" -ne 0 ]]; then
        : > "$MODEL_FILE"
        echo "" >&2
        echo "[!] Selection interrupted or cancelled." >&2
        echo "[!] .nova_model has been cleared." >&2
    fi

    exit "$status"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# ==========================================
# COLORS
# ==========================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
GRAY='\033[0;90m'
BOLD='\033[1m'
RESET='\033[0m'

# ==========================================
# NOVA AI MODEL MENU
# ==========================================

echo "" >&2
echo -e "${RED}${BOLD}==================================================${RESET}" >&2
echo -e "${CYAN}${BOLD}              NOVA AI MODEL SELECTION${RESET}" >&2
echo -e "${RED}${BOLD}==================================================${RESET}" >&2
echo "" >&2

echo -e "${WHITE}${BOLD} Select an AI model for NOVA:${RESET}" >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[1]${RESET} ${WHITE}Qwen2.5 0.5B${RESET}" >&2
echo -e "     ${GRAY}Lightweight${RESET} ${CYAN}-${RESET} Basic tasks, low memory usage." >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[2]${RESET} ${WHITE}Qwen3 4B${RESET}" >&2
echo -e "     ${BLUE}Balanced${RESET} ${CYAN}-${RESET} Reasoning, coding and daily tasks." >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[3]${RESET} ${WHITE}Qwen3 8B${RESET}" >&2
echo -e "     ${MAGENTA}Advanced${RESET} ${CYAN}-${RESET} Better reasoning and programming." >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[4]${RESET} ${WHITE}DeepSeek-R1 7B${RESET}" >&2
echo -e "     ${YELLOW}Reasoning${RESET} ${CYAN}-${RESET} Complex problem solving." >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[5]${RESET} ${WHITE}Qwen3 14B${RESET}" >&2
echo -e "     ${RED}Powerful${RESET} ${CYAN}-${RESET} Advanced reasoning and coding." >&2
echo "" >&2

echo -e " ${RED}${BOLD}[6]${RESET} ${RED}Exit${RESET}" >&2
echo "" >&2

echo -e " ${GREEN}${BOLD}[7]${RESET} ${WHITE}Custom model${RESET}" >&2
echo -e "     ${GRAY}Enter your own Ollama model name.${RESET}" >&2
echo "" >&2

echo -e "${RED}${BOLD}==================================================${RESET}" >&2
echo -e "${CYAN} Model library: ${BLUE}${BOLD}https://ollama.com/search?c=local${RESET}" >&2
echo -e "${RED}${BOLD}==================================================${RESET}" >&2
echo "" >&2

# ==========================================
# MODEL SELECTION
# ==========================================

while true; do

    read -rp "NOVA >> Select model [1-7]: " choice

    case "$choice" in

        1) MODEL="qwen2.5:0.5b"; break ;;
        2) MODEL="qwen3:4b"; break ;;
        3) MODEL="qwen3:8b"; break ;;
        4) MODEL="deepseek-r1:7b"; break ;;
        5) MODEL="qwen3:14b"; break ;;

        6)
            exit 1
            ;;

        7)
            echo "" >&2
            echo "Enter your Ollama model name." >&2
            echo "Example: llama3.1:8b" >&2
            echo "" >&2

            read -rp "Model name: " MODEL

            MODEL="${MODEL//[[:space:]]/}"

            if [[ -z "$MODEL" || ! "$MODEL" =~ ^[a-zA-Z0-9._:/-]+$ ]]; then
                echo "[!] Invalid model name." >&2
                continue
            fi

            break
            ;;

        *)
            echo "[!] Invalid selection. Choose 1-7." >&2
            ;;

    esac

done

# ==========================================
# RETURN SELECTED MODEL
# ==========================================

echo "" >&2
echo "[+] Selected model: $MODEL" >&2
echo "[+] Ready for Ollama download." >&2

# Disable cleanup because selection succeeded.
trap - EXIT INT TERM

printf '%s\n' "$MODEL"
