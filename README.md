# NOVA AI

> Local AI-Powered Linux Terminal Assistant

NOVA AI is an intelligent, locally running Linux assistant powered by **Ollama** and **Qwen 3.5:9B**. It combines conversational AI with Bash command execution, allowing users to interact with their Linux system through a terminal-based AI agent.

The system understands technical requests, generates Linux commands, executes approved commands, analyzes terminal output, and uses the results to determine the next step.

## Features

- **Local AI Processing** – Runs locally using Ollama.
- **Qwen 3.5:9B** – Uses a locally hosted language model.
- **Bash Command Execution** – Executes Linux commands through an AI tool.
- **User Approval System** – Requests confirmation before executing commands.
- **Custom Command Input** – Allows users to modify proposed commands.
- **Streaming Responses** – Processes streamed responses from Ollama.
- **Tool Calling** – Enables AI interaction with the Linux terminal.
- **Multi-Step Agent Workflow** – Supports multiple AI and tool execution rounds.
- **Conversation Memory** – Maintains recent conversation history.
- **Command Timeout Protection** – Stops commands exceeding the configured timeout.
- **Process Management** – Handles interrupted commands and terminates process groups.
- **Colored Terminal Interface** – Provides a customized terminal experience.
- **Error Handling** – Handles connection errors, invalid tool arguments, and execution failures.

## Architecture

```text
              USER
                |
                v
        +---------------+
        |    NOVA AI    |
        |  Python Agent |
        +---------------+
                |
                v
        +---------------+
        |     Ollama    |
        |  Local API    |
        +---------------+
                |
                v
        +---------------+
        |  Qwen 3.5:9B  |
        |  Language AI  |
        +---------------+
                |
                v
        +---------------+
        |   Tool Call   |
        | execute_bash  |
        +---------------+
                |
                v
        +---------------+
        | User Approval |
        +---------------+
                |
                v
        +---------------+
        | Linux Bash    |
        | Command Exec  |
        +---------------+
                |
                v
        +---------------+
        | Terminal      |
        | Output        |
        +---------------+
                |
                v
        +---------------+
        | AI Analysis   |
        +---------------+
                |
                v
          FINAL RESPONSE
```

## Requirements

- Linux operating system
- Python 3.10 or newer
- Ollama
- Qwen 3.5:9B model
- Internet connection for initial installation and model download

### 1\. Clone the Repository

```bash
git clone https://github.com/cyb2rS2c/NOVA-AI.git
cd NOVA-AI
```

### 2\. Install, Configure, pull and Run NOVA-AI (Qwen 3.5:9B model).

```bash
pip install -r requirements.txt; chmod +x setup.sh;./setup.sh
```

## Usage

Start NOVA AI:

```bash
nova_ai
```

After initialization, enter your requests directly into the terminal.

### Example Requests

**Linux System Administration**

```text
Show me system information.
Check available disk space.
List running processes.
```

**File Management**

```text
Find large files in my home directory.
Show files in the current directory.
```

**Networking**

```text
Check network connectivity.
Show my network interfaces.
```

**Python Programming**

```text
Write a Python script that monitors CPU usage.
```

**Troubleshooting**

```text
Check why a Linux service is failing.
```

### Command Approval

Before executing a Bash command, HACK AI displays the proposed command and requests approval.

```text
[!] PROPOSED COMMAND

root@nova-ai:~# df -h

[?] EXECUTE COMMAND? [y] [n] [custom] >>
```

Options:

- `y` – Approve the proposed command.
- `n` – Reject the command.
- Enter a different command – Execute your custom command instead.

## Project Structure

```text
NOVA-AI/
│
├── setup.sh
├── nova_ai.py
├── requirements.txt
└── README.md
│
Images
  └── nova1.png
  └── nova2.png

```

## Security

NOVA AI includes an interactive command approval mechanism.

Important security considerations:

- Review commands before approving them.
- Avoid running NOVA AI with root privileges unless necessary.
- Do not execute commands you do not understand.
- Be careful with commands that modify or delete files.
- Keep Ollama accessible only to trusted local applications.
- Remember that AI-generated commands can be incorrect or potentially dangerous.

**Note:** User approval is an interactive safeguard, not a complete security sandbox. Bash commands run with the privileges of the Python process. Commands using `sudo`, shell operators, or background processes may have additional effects.

## Limitations

- Requires Ollama to be running.
- Performance depends on available CPU, RAM, and GPU resources.
- Model responses may contain incorrect information.
- Tool execution is limited by the configured number of agent rounds.
- Conversation history is maintained in memory and is not persistent across restarts.
- Commands are executed through Bash and inherit the privileges of the running process.

---

## Screenshots

- [NOVA AI Main Interface](https://github.com/cyb2rS2c/NOVA-AI/blob/main/Images/nova1.png)

- [NOVA AI Example](https://github.com/cyb2rS2c/NOVA-AI/blob/main/Images/nova2.png)

## Author
cyb2rS2c - [GitHub Profile](https://github.com/cyb2rS2c)

# License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Disclaimer

NOVA AI is an experimental local AI assistant intended for Linux administration, programming, troubleshooting, and authorized security learning.

The developer is not responsible for damage, data loss, or system issues resulting from commands executed through this software.

Always review AI-generated commands before execution.
