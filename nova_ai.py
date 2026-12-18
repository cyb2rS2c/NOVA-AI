import json
import subprocess
import urllib.request
import urllib.error
import os
import signal
from colorama import Fore, Style, init
from pathlib import Path

init(autoreset=True)

# ==========================================
# COLORS
# ==========================================

G = Fore.GREEN
C = Fore.CYAN
R = Fore.RED
Y = Fore.YELLOW
M = Fore.MAGENTA
W = Fore.WHITE

RESET = Style.RESET_ALL
BOLD = Style.BRIGHT

# ==========================================
# CONFIGURATION
# ==========================================
MODEL_FILE = Path(__file__).resolve().parent / ".nova_model"
MODEL = MODEL_FILE.read_text(encoding="utf-8").strip() or  "qwen2.5:0.5b"

URL = "http://localhost:11434/api/chat"

MAX_TOOL_ROUNDS = 5
MAX_HISTORY = 12
COMMAND_TIMEOUT = 30

# ==========================================
# TOOLS
# ==========================================

TOOLS = [{
    "type": "function",
    "function": {
        "name": "execute_bash",
        "description": (
            "Execute a Linux terminal command. "
            "Use for Linux system administration, "
            "opening applications, browsing websites, "
            "checking processes and managing files."
        ),
        "parameters": {
            "type": "object",
            "properties": {
                "command": {
                    "type": "string",
                    "description": "Linux bash command."
                }
            },
            "required": ["command"]
        }
    }
}]

# ==========================================
# SYSTEM PROMPT
# ==========================================

SYSTEM_PROMPT = """
You are NOVA AI, an advanced local Linux AI assistant.

You run locally through Ollama.

IDENTITY:
- You were created by cyb2rS2c.
- Intelligent Linux assistant.
- Technical problem solver.
- Python programming assistant.
- Linux system administration assistant.
- Troubleshooting specialist.

INTELLIGENCE:

1. Understand the user's complete request.
2. Identify whether the task is simple or complex.
3. Use appropriate reasoning for the task.
4. Avoid unnecessary explanations.
5. Break complex tasks into logical steps.
6. Verify assumptions before acting.
7. Learn from actual tool outputs within the conversation.

TOOL USAGE:

1. Use tools when they are genuinely necessary.
2. Choose the most appropriate tool.
3. Never invent tool results.
4. Inspect command output before continuing.
5. Do not repeatedly execute failed commands.
6. Explain what a command will do before requesting approval.

LINUX:

- Understand Linux commands.
- Understand filesystems.
- Understand processes.
- Understand permissions.
- Understand networking.
- Understand package management.
- Understand system services.
- Understand Python environments.

PROGRAMMING:

- Write clean Python code.
- Explain errors accurately.
- Debug systematically.
- Avoid unnecessary dependencies.
- Provide complete working examples when requested.

MEMORY:

- Remember relevant conversation context.
- Use previous command outputs when relevant.
- Do not assume previous commands succeeded without evidence.

SAFETY:

- Never execute commands without explicit approval.
- Never hide destructive operations.
- Explain potentially dangerous consequences.
- Do not perform unauthorized access or exploitation.

RESPONSE STYLE:

- Be intelligent and direct.
- Be concise for simple requests.
- Be detailed for complex requests.
- Use code blocks for commands and code.
- Never pretend an operation succeeded.

Your goal is to be a reliable, intelligent Linux assistant.
"""

# ==========================================
# BANNER
# ==========================================

def banner():

    os.system("clear")
    print()
    print("\033[0;37m    \033[0;97m \033[0;31m▄▀▀▄\033[0;97m \033[0;31m▀▄\033[0;97m \033[0;31m▄▀▀▀▀▄\033[0;37m \033[0;97m \033[0;31m▄▀▀▄\033[0;97m \033[0;31m▄▀▀▄\033[0;97m \033[0;31m▄▀▀█▄\033[0;37m     \033[0;97m \033[0;31m▄▀▀█▄\033[0;37m \033[0;97m \033[0;31m▄▀▀█▀▄\033[0;37m  \033[0m")
    print("\033[0;37m    \033[0;31m█\033[0;97m  \033[0;31m█\033[0;97m \033[0;31m█\033[0;97m \033[0;31m██\033[0;97m      \033[0;31m██\033[0;97m   \033[0;31m█\033[0;97m    \033[0;31m█▐\033[0;97m \033[0;31m▄▀\033[0;97m \033[0;31m▀▄\033[0;37m    \033[0;31m▐\033[0;97m \033[0;31m▄▀\033[0;97m \033[0;31m▀▄█ \033[0;97m  \033[0;31m█\033[0;97m  \033[0;31m█\033[0;37m \033[0m")
    print("\033[0;37m    \033[0;31m▐\033[0;97m  \033[0;31m█\033[0;97m  \033[0;31m▀██\033[0;97m      \033[0;31m█▐\033[0;97m  \033[0;31m█\033[0;97m    \033[0;31m█\033[0;37m \033[0;97m  \033[0;31m█▄▄▄█\033[0;37m    \033[0;97m  \033[0;31m█▄▄▄█▐ \033[0;97m  \033[0;31m█\033[0;97m  \033[0;31m▐\033[0;37m \033[0m")
    print("\033[0;37m    \033[0;97m  \033[0;31m█\033[0;97m   \033[0;31m█\033[0;37m \033[0;31m▀▄   \033[0;97m \033[0;31m▄▀\033[0;97m   \033[0;31m█\033[0;97m   \033[0;31m▄▀\033[0;37m \033[0;97m \033[0;31m▄▀\033[0;97m   \033[0;31m█\033[0;37m    \033[0;97m \033[0;31m▄▀\033[0;97m   \033[0;31m█    █\033[0;37m    \033[0m")
    print("\033[0;37m    \033[0;31m▄▀\033[0;97m   \033[0;31m█\033[0;37m  \033[0;97m \033[0;31m ▀▀▀▀\033[0;37m  \033[0;97m    \033[0;31m▀▄▀\033[0;37m   \033[0;31m█\033[0;97m   \033[0;31m▄▀\033[0;37m     \033[0;31m█\033[0;97m   \033[0;31m▄▀\033[0;37m \033[0;97m \033[0;31m▄▀▀▀▀▀▄\033[0;37m \033[0m")
    print("\033[0;37m    \033[0;31m█\033[0;97m    \033[0;31m▐\033[0;37m                    \033[0;31m▐\033[0;97m   \033[0;31m▐\033[0;37m      \033[0;31m▐\033[0;97m   \033[0;31m▐\033[0;37m  \033[0;31m█\033[0;97m       \033[0;31m█\033[0m")
    print("\033[0;37m    \033[0;31m▐\033[0;37m                                           \033[0;31m▐\033[0;97m       \033[0;31m▐\033[0m")
    print()
    print(R + BOLD + "                 AUTHOR: cyb2rS2c" + RESET)
    print()
    print(G + BOLD)
    print(R + BOLD + "       [ ROOT ACCESS // SYSTEM INITIALIZED ]")
    print(C + "       [ NEURAL ENGINE : ONLINE ]")
    print(M + "       [ OLLAMA CORE : CONNECTED ]")
    print(G + "       [ LINUX COMMAND INTERFACE ]")

    print(R + "=" * 60)

    print(Y + "       [ STATUS ] " + G + "SYSTEM ONLINE")
    print(Y + "       [ MODEL  ] " + W + MODEL)
    print(Y + "       [ MODE   ] " + C + "LOCAL AI AGENT")
    print(Y + "       [ ACCESS ] " + R + "COMMAND EXECUTION ENABLED")

    print(R + "=" * 60)

    print(R + BOLD + """
       ╔══════════════════════════════════╗
       ║                                  ║
       ║       N O V A   I N T E L        ║
       ║                                  ║
       ║      CYBER OPERATIONS UNIT       ║
       ║       LINUX AI TERMINAL          ║
       ║                                  ║
       ╚══════════════════════════════════╝
    """ + RESET)
    print(C + "       [ THINK ] [ EXECUTE ] [ ANALYZE ]")
    print(G + "-" * 60 + RESET)




# ==========================================
# AUTOMATIC THINKING DETECTION
# ==========================================

# def detect_thinking_support():

#     url = "http://localhost:11434/api/show"

#     payload = {
#         "model": MODEL
#     }

#     req = urllib.request.Request(
#         url,
#         data=json.dumps(payload).encode("utf-8"),
#         headers={"Content-Type": "application/json"},
#         method="POST"
#     )

#     try:
#         with urllib.request.urlopen(req, timeout=20) as resp:
#             data = json.loads(resp.read().decode("utf-8"))

#         thinking = data.get("thinking")

#         # Older Ollama versions or models without
#         # thinking metadata.
#         if not isinstance(thinking, dict):
#             return None

#         values = thinking.get("values", [])
#         default = thinking.get("default")

#         # Explicitly no thinking support.
#         if values == [False]:
#             return None

#         # Prefer enabled thinking when supported.
#         if True in values:
#             return True

#         # Models with named thinking levels.
#         if isinstance(default, str) and default in values:
#             return default

#         if values and isinstance(values[0], str):
#             return values[0]

#         return None

#     except Exception as e:
#         print(f"{Y}[!] Thinking detection unavailable: {e}{RESET}")
#         return None
def detect_thinking_support():

    url = "http://localhost:11434/api/show"

    payload = {"model": MODEL}

    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode(),
        headers={"Content-Type": "application/json"},
        method="POST"
    )

    try:
        with urllib.request.urlopen(req, timeout=20) as resp:
            data = json.loads(resp.read().decode())

        capabilities = data.get("capabilities", [])

        if "thinking" in capabilities:
            print(f"{G}[+] Model supports thinking.{RESET}")
            return True

        print(f"{Y}[!] Thinking capability not advertised by model.{RESET}")
        return None

    except Exception as e:

        print(f"{Y}[!] Could not detect thinking support: {e}{RESET}")
        return None

# ==========================================
# OLLAMA STREAMING REQUEST
# ==========================================

def ask_ollama(messages, think=None):

    payload = {
        "model": MODEL,
        "messages": messages,
        "tools": TOOLS,
        "stream": True,
        "think": think,
        "keep_alive": "30m",
        "options": {
            "num_ctx": 8192,
            "num_predict": 2048,
            "temperature": 0.6,
            "top_p": 0.8,
            "top_k": 20
        }
    }
    if think is not None:
        payload["think"] = think

    req = urllib.request.Request(
        URL,
        data=json.dumps(payload).encode(),
        headers={
            "Content-Type": "application/json"
        }
    )

    content = ""
    thinking = ""
    tool_calls = {}

    with urllib.request.urlopen(req, timeout=180) as resp:

        for line in resp:

            if not line.strip():
                continue

            chunk = json.loads(line.decode())

            message = chunk.get("message", {})

            content += message.get("content", "")
            thinking += message.get("thinking", "")

            # Accumulate tool calls across stream chunks.
            for index, call in enumerate(
                message.get("tool_calls", [])
            ):

                tool = tool_calls.setdefault(index, {
                    "type": "function",
                    "function": {
                        "name": "",
                        "arguments": {}
                    }
                })

                function = call.get("function", {})

                if function.get("name"):
                    tool["function"]["name"] = function["name"]

                args = function.get("arguments", {})

                if isinstance(args, dict):
                    tool["function"]["arguments"].update(args)

                elif isinstance(args, str):
                    tool["function"]["arguments"] = args

            if chunk.get("done"):
                break

    result = {
        "role": "assistant",
        "content": content,
        "tool_calls": list(tool_calls.values())
    }

    if thinking:
        result["thinking"] = thinking

    # Retry if model returned no usable response.
    if not content.strip() and not tool_calls:

        print(f"\n{Y}[!] EMPTY MODEL RESPONSE{RESET}")

        if think:
            print(f"{Y}[+] Retrying without thinking mode...{RESET}")

            return ask_ollama(
                messages,
                think=False
            )

        print(f"{R}[!] Model returned no usable output.{RESET}")

    return result



# ==========================================
# COMMAND EXECUTION
# ==========================================

def execute_command(cmd):

    print(f"\n{Y}[!] PROPOSED COMMAND{RESET}")
    print(f"{G}root@nova-ai:~# {W}{cmd}")

    confirm = input(
        f"\n{C}[?] EXECUTE COMMAND? "
        f"{G}[y] {R}[n] {Y}[custom] {W}>> "
    ).strip()

    if confirm.lower() == "n":

        return "Command rejected by user."

    if confirm.lower() not in ("y", ""):

        cmd = confirm

    if not cmd.strip():

        return "Empty command rejected."

    process = None

    try:

        process = subprocess.Popen(
            cmd,
            shell=True,
            executable="/bin/bash",
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            start_new_session=True
        )

        stdout, stderr = process.communicate(
            timeout=COMMAND_TIMEOUT
        )

        output = (stdout + stderr).strip()

        if not output:
            output = "Command completed with no output."

        print(f"\n{G}[+] TERMINAL OUTPUT{RESET}")
        print(C + output + RESET)

        return (
            f"Exit code: {process.returncode}\n"
            f"Terminal output:\n{output[:5000]}"
        )

    except KeyboardInterrupt:

        print(f"\n{R}[!] COMMAND INTERRUPTED BY USER{RESET}")

        if process and process.poll() is None:

            try:
                os.killpg(process.pid, signal.SIGTERM)
                process.wait(timeout=2)

            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()

            except ProcessLookupError:
                pass

        return "Command interrupted by user."

    except subprocess.TimeoutExpired:

        print(f"\n{R}[!] COMMAND TIMEOUT{RESET}")

        if process and process.poll() is None:

            try:
                os.killpg(process.pid, signal.SIGTERM)
                process.wait(timeout=2)

            except subprocess.TimeoutExpired:
                os.killpg(process.pid, signal.SIGKILL)
                process.wait()

            except ProcessLookupError:
                pass

        return "Command timed out."

    except Exception as e:

        return f"Execution error: {e}"


# ==========================================
# TOOL HANDLER
# ==========================================

def handle_tool_calls(reply):

    for call in reply.get("tool_calls", []):

        function = call.get("function", {})

        name = function.get("name")
        arguments = function.get("arguments", {})

        if isinstance(arguments, str):

            try:
                arguments = json.loads(arguments)

            except json.JSONDecodeError:

                print(f"{R}[!] Invalid tool arguments.{RESET}")
                continue

        if name != "execute_bash":

            print(f"{R}[!] Unknown tool: {name}{RESET}")
            continue

        command = arguments.get("command", "")

        if not isinstance(command, str) or not command.strip():

            print(f"{R}[!] Invalid command.{RESET}")
            continue

        output = execute_command(command)

        messages.append({
            "role": "tool",
            "tool_name": name,
            "content": output
        })


# ==========================================
# HISTORY MANAGEMENT
# ==========================================

def trim_history():

    global messages

    if len(messages) > MAX_HISTORY + 1:

        messages = [
            messages[0]
        ] + messages[-MAX_HISTORY:]


# ==========================================
# MAIN SYSTEM
# ==========================================

def main():

    global messages

    banner()
    think_setting = detect_thinking_support()

    if think_setting is None:
        print(f"{C}[+] THINKING: MODEL DEFAULT{RESET}")
    else:
        print(f"{G}[+] THINKING: {think_setting}{RESET}")

    print(f"\n{G}[+] Initializing NOVA AI...")
    print(f"{G}[+] Connecting to Ollama...")
    print(f"{G}[+] Loading {MODEL}...")
    print(f"{G}[+] SYSTEM READY!\n")

    messages = [{
        "role": "system",
        "content": SYSTEM_PROMPT
    }]

    while True:

        # ----------------------------------
        # USER INPUT
        # ----------------------------------

        try:

            prompt = input(
                f"\n{G}┌──({C}root@nova-ai{G})-[{M}~{G}]\n"
                f"└─{R}#{W} "
            ).strip()

        except KeyboardInterrupt:

            print(f"\n\n{R}[!] CTRL+C DETECTED{RESET}")
            print(f"{G}[+] NOVA AI SESSION CLOSED.{RESET}")
            break

        except EOFError:

            print(f"\n{Y}[!] INPUT CLOSED{RESET}")
            break

        if prompt.lower() in ("exit", "quit"):

            print(f"\n{R}[!] DISCONNECTING...{RESET}")
            print(f"{G}[+] SESSION CLOSED. GOODBYE!{RESET}")
            break

        if not prompt:
            continue

        messages.append({
            "role": "user",
            "content": prompt
        })

        # ----------------------------------
        # AI PROCESSING
        # ----------------------------------

        try:

            completed = False

            for round_number in range(MAX_TOOL_ROUNDS):

                print(
                    f"\n{Y}[+] AI PROCESSING "
                    f"(STEP {round_number + 1})...{RESET}"
                )

                reply = ask_ollama(messages, think_setting)

                if not reply:
                    break

                # Preserve complete assistant response.
                messages.append(reply)

                # ----------------------------------
                # TOOL CALLS
                # ----------------------------------

                if reply.get("tool_calls"):

                    print(f"\n{M}[+] TOOL CALL DETECTED{RESET}")

                    handle_tool_calls(reply)

                    # Model receives the actual tool output
                    # and decides what to do next.
                    continue

                # ----------------------------------
                # NORMAL RESPONSE
                # ----------------------------------

                content = reply.get("content", "").strip()

                if content:

                    print(f"\n{M}[ AI RESPONSE ]{RESET}")
                    print(C + content + RESET)

                    completed = True
                    break

                print(f"{R}[!] No usable response from model.{RESET}")
                break

            if not completed:

                print(
                    f"\n{Y}[!] Agent turn ended without "
                    f"a final response.{RESET}"
                )

        except KeyboardInterrupt:

            print(f"\n\n{R}[!] CTRL+C DETECTED{RESET}")
            print(f"{Y}[+] Current AI request interrupted.{RESET}")
            print(f"{G}[+] Returning to terminal...{RESET}")

        except urllib.error.URLError as e:

            print(f"\n{R}[!] OLLAMA CONNECTION ERROR: {e}{RESET}")

        except Exception as e:

            print(f"\n{R}[!] SYSTEM ERROR: {e}{RESET}")

        finally:

            trim_history()


# ==========================================
# START
# ==========================================

if __name__ == "__main__":

    try:
        main()

    except KeyboardInterrupt:
        print(f"\n\n{R}[!] NOVA AI STOPPED.{RESET}")

    finally:
        print(f"\n{G}[+] SYSTEM OFFLINE.{RESET}")
