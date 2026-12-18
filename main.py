import json
import sys
from pathlib import Path

from parser import parse_command, resolve_command
from transformer import transform_text

# Load command configuration
config_path = Path(__file__).with_name("command.json")

# Open JSON file of all the commands
with open("command.json", "r", encoding="utf-8") as file:
    commands = json.load(file)

if len(sys.argv) == 3 and sys.argv[1] == "--list-commands":
    output_path = Path(sys.argv[2])

    output_path.write_text(
        "\n".join(commands),
        encoding="utf-8"
    )

    sys.exit(0)

#Recieve input from arguments or terminal
output_path = None

#Grabs from beside the main.py <input> <output>
if len(sys.argv) == 4 and sys.argv[1] == "--files":
    input_path = Path(sys.argv[2])
    output_path = Path(sys.argv[3])

    user_input = input_path.read_text(encoding="utf-8-sig")

elif(len(sys.argv) > 1):
    user_input = sys.argv[1]

else:
    user_input = input("Enter your command: ")

# Parses the command and text seperately
command, text = parse_command(user_input)

if command is None:
    print("Invalid command format.", file=sys.stderr)
    sys.exit(1)

resolved = resolve_command(command, commands)

if resolved is None:
    print("Unknown or ambiguous command.", file=sys.stderr)
    sys.exit(1)

if resolved != command:
    print(f"Using /{resolved}", file=sys.stderr)

instruction = commands[resolved]
result = transform_text(text, instruction)

if output_path is not None:
    output_path.write_text(result, encoding="utf-8")
else:
    print(result)