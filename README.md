# ⚡ NOVA AI (v2.0.0)
> **Local AI-Powered Linux Terminal Assistant**
<p align="left">
  <img src="Images/nova2.png" alt="NOVA AI Terminal" width="850">
</p>

<p align="center">
  <strong>Think. Execute. Analyze.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-Linux-blue?style=for-the-badge&logo=linux&logoColor=white">
  <img src="https://img.shields.io/badge/AI-Ollama-black?style=for-the-badge&logo=ollama&logoColor=white">
  <img src="https://img.shields.io/badge/Language-Python-yellow?style=for-the-badge&logo=python&logoColor=white">
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge">
</p>

---

## 🧠 Overview

**NOVA AI** is a locally running AI-powered Linux terminal assistant built with Python and [Ollama](https://ollama.com/).

It combines conversational AI with interactive Bash command execution, allowing users to communicate with their Linux system through an intelligent terminal-based agent.

NOVA understands technical requests, generates Linux commands, requests user approval, executes authorized commands, analyzes terminal output, and determines the next appropriate action.

Unlike traditional terminal assistants, NOVA supports a multi-step agent workflow, allowing the AI to interact with the terminal, inspect results, and continue reasoning based on actual command output.

---

## 🚀 What's New in This Release?

This version introduces **Dynamic AI Model Selection**, allowing users to choose which Ollama model powers NOVA AI instead of being restricted to one predefined model.

### Major Improvements

| Feature | Previous Version | New Version |
|---|---|---|
| AI Model | Fixed model | Dynamically selectable |
| Model Selection | Hardcoded configuration | Interactive selection menu |
| Custom Models | Not supported | Enter your own Ollama model |
| Model Configuration | Static Python variable | Automatically loaded from `.nova_model` |
| Installation | Fixed model setup | Model selection during setup |
| Ollama Installation | Basic installation | Improved installation checks |
| Service Configuration | Basic configuration | CPU-only systemd configuration support |
| Model Flexibility | Limited | Multiple model families supported |

### 🎯 Dynamic Model Selection

Users can now select their preferred AI model during installation.

Available predefined models:

| Option | Model | Description | Recommended Use |
|:---:|---|---|---|
| 1 | `qwen2.5:0.5b` | Lightweight model | Basic tasks and limited hardware |
| 2 | `qwen3:4b` | Balanced reasoning | Everyday tasks and coding |
| 3 | `qwen3:8b` | Advanced capabilities | Programming and complex tasks |
| 4 | `deepseek-r1:7b` | Reasoning-focused model | Problem solving and analysis |
| 5 | `qwen3:14b` | Larger model | Advanced reasoning and programming |
| 6 | Exit | Cancel selection | — |
| 7 | Custom Model | Enter your own Ollama model | Advanced users |

### Custom Model Support

Users are not restricted to predefined models. They can enter any compatible Ollama model name.

Browse available models:

https://ollama.com/search?c=local

Example:

```bash
llama3.1:8b
```

### ⚙️ How Dynamic Model Loading Works

NOVA stores the selected model in a hidden configuration file:

```text
.nova_model
```

The Python application automatically reads the selected model:

```python
MODEL_FILE = Path(__file__).resolve().parent / ".nova_model"

MODEL = MODEL_FILE.read_text(encoding="utf-8").strip() or "qwen2.5:0.5b"
```

This allows users to change models without manually modifying the Python source code.

---

## ✨ Features

| Feature | Description |
|---|---|
| 🧠 Local AI Processing | Runs locally through Ollama. |
| 🔄 Dynamic Model Selection | Choose from multiple predefined or custom models. |
| 💻 Bash Command Execution | Generates and executes Linux commands through an AI tool. |
| 🔐 User Approval System | Requests approval before executing proposed commands. |
| ✏️ Custom Command Input | Allows users to modify proposed commands. |
| 📡 Streaming Responses | Processes real-time responses from Ollama. |
| 🛠️ Tool Calling | Enables AI interaction with the Linux terminal. |
| 🔁 Multi-Step Agent Workflow | Supports multiple AI and tool execution rounds. |
| 🧠 Conversation Memory | Maintains recent conversation history. |
| ⏱️ Command Timeout Protection | Stops commands exceeding the configured timeout. |
| ⚙️ Process Management | Handles interrupted commands and terminates process groups. |
| 🎨 Colored Terminal Interface | Provides a customized terminal experience. |
| 🔧 Automated Installation | Installs dependencies and configures the environment. |
| 🛡️ Error Handling | Handles connection errors, invalid arguments, and execution failures. |

---

## 🏗️ Architecture

NOVA uses a Python-based agent connected to the Ollama API.

```text
                  USER
                    |
                    v
           +------------------+
           |     NOVA AI      |
           |   Python Agent   |
           +------------------+
                    |
                    v
           +------------------+
           |  Model Selector  |
           |   .nova_model    |
           +------------------+
                    |
                    v
           +------------------+
           |      Ollama      |
           |    Local API     |
           +------------------+
                    |
                    v
           +------------------+
           |  Selected Model  |
           | Qwen / DeepSeek  |
           |   Custom Model   |
           +------------------+
                    |
                    v
           +------------------+
           |     Tool Call    |
           |   execute_bash   |
           +------------------+
                    |
                    v
           +------------------+
           |  User Approval   |
           +------------------+
                    |
                    v
           +------------------+
           |    Linux Bash    |
           |  Command Execute |
           +------------------+
                    |
                    v
           +------------------+
           | Terminal Output  |
           +------------------+
                    |
                    v
           +------------------+
           |   AI Analysis    |
           +------------------+
                    |
                    v
              FINAL RESPONSE
```

---

## 📋 Requirements

| Requirement | Details |
|---|---|
| Operating System | Linux |
| Python | 3.10 or newer |
| AI Runtime | Ollama |
| RAM | Depends on the selected model |
| Storage | Depends on the selected model |
| Internet | Required for initial installation and model downloads |

**Note:** Larger models require more available RAM or VRAM. Choose a model appropriate for your hardware.

---

## 📥 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/cyb2rS2c/NOVA-AI.git
cd NOVA-AI
```

### 2. Make the Installation Script Executable

```bash
chmod +x install.sh
```

### 3. Install and Configure NOVA AI

```bash
source install.sh && x=$(basename "$SHELL"); if [ "$x" = "zsh" ]; then source ~/.zshrc && nova-ai; elif [ "$x" = "bash" ]; then source ~/.bashrc && nova-ai; else python3 nova_ai.py; fi
```

The setup process handles the installation and configuration of the required components, including:

- Python virtual environment.
- Python dependencies.
- Ollama installation checks.
- Ollama service configuration.
- AI model selection.
- Model download.
- NOVA AI command alias configuration.

### 4. Select Your AI Model

During installation, the model selection menu will appear.

Choose one of the predefined models or select the custom model option to enter your own Ollama model.

The selected model is saved automatically in `.nova_model`.

---

## 💻 Usage

Start NOVA AI:

```bash
nova-ai || python3 nova_ai.py
```

After initialization, enter your requests directly into the terminal.

### Example Requests

**🐧 Linux System Administration**

```text
Show me system information.
Check available disk space.
List running processes.
Show active system services.
```

**📁 File Management**

```text
Find large files in my home directory.
Show files in the current directory.
Find files modified in the last 24 hours.
```

**🌐 Networking**

```text
Check network connectivity.
Show my network interfaces.
Check active network connections.
```

**🐍 Python Programming**

```text
Write a Python script that monitors CPU usage.
Debug this Python application.
Explain this Python error.
```

**🔧 Troubleshooting**

```text
Check why a Linux service is failing.
Analyze system logs.
Investigate high memory usage.
```

---

## 🔐 Command Approval System

Before executing a Bash command, NOVA AI displays the proposed command and requests user approval.

Example:

```text
[!] PROPOSED COMMAND

root@nova-ai:~# df -h

[?] EXECUTE COMMAND? [y] [n] [custom] >>
```

| Input | Action |
|---|---|
| `y` | Approve and execute the proposed command. |
| `n` | Reject the proposed command. |
| Custom input | Replace the proposed command with your own. |

After execution, NOVA receives the actual terminal output and can use it to determine the next step.

---

## 📂 Project Structure

```text
NOVA-AI/
│
├── install.sh
├── .bootstrap.sh
├── model_selection.sh
├── nova_ai.py
├── requirements.txt
├── README.md
│
├── .nova_model
│
└── Images/
    ├── nova1.png
    └── nova2.png
```

### Configuration Files

| File | Purpose |
|---|---|
| `.nova_model` | Stores the selected Ollama model. |
| `model_selection.sh` | Provides the interactive model selection menu. |
| `bootstrap.sh` | Handles Ollama installation and configuration. |
| `setup.sh` | Coordinates installation and setup. |
| `nova_ai.py` | Main Python AI agent. |

---

## 🛡️ Security

NOVA AI includes an interactive command approval mechanism.

Important security considerations:

- Review commands before approving them.
- Avoid running NOVA AI with root privileges unless necessary.
- Do not execute commands you do not understand.
- Be careful with commands that modify or delete files.
- Keep Ollama accessible only to trusted local applications.
- Remember that AI-generated commands can be incorrect or potentially dangerous.

**Important:** User approval is an interactive safeguard, not a complete security sandbox.

Bash commands run with the privileges of the Python process. Commands using `sudo`, shell operators, or background processes may have additional effects.

---

## ⚠️ Limitations

- Requires Ollama to be installed and running.
- Performance depends on available CPU, RAM, and GPU resources.
- Different models have different reasoning and tool-calling capabilities.
- Not every Ollama model supports tool calling or thinking features.
- Model responses may contain incorrect information.
- Tool execution is limited by the configured number of agent rounds.
- Conversation history is maintained in memory and is not persistent across restarts.
- Commands inherit the privileges of the running process.

---

## 📸 Screenshots

- [NOVA AI Main Interface](https://github.com/cyb2rS2c/NOVA-AI/blob/main/Images/nova1.png)

- [NOVA AI Example](https://github.com/cyb2rS2c/NOVA-AI/blob/main/Images/nova2.png)

---

## 👨‍💻 Author

[**cyb2rS2c**](https://github.com/cyb2rS2c)

---

## 📜 License

This project is licensed under the MIT License.

See the [LICENSE](LICENSE) file for details.

---

## ⚖️ Disclaimer

NOVA AI is an experimental local AI assistant intended for Linux administration, programming, troubleshooting, and authorized security learning.

The developer is not responsible for damage, data loss, or system issues resulting from commands executed through this software.

Always review AI-generated commands before execution.

---

<p align="center">
  <strong>⚡ NOVA AI - THINK. EXECUTE. ANALYZE. ⚡</strong>
</p>

<p align="center">
  Built for Linux. Powered by Local AI.
</p>
