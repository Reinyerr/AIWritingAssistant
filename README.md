# AI Writing Assistant

A local AI-powered writing assistant that runs in the background on Windows. It allows users to transform text across supported applications using customizable slash commands and keyboard shortcuts.

## Features

- Local AI processing using Ollama
- Customizable rewriting commands
- Prefix matching and fuzzy spelling correction
- Live command autocomplete
- Keyboard navigation and Tab completion
- Automatic text replacement
- Clipboard preservation
- Automatic Windows startup

## Technologies

- Python
- AutoHotkey v2
- Ollama
- Qwen 2.5 3B
- JSON

## Requirements

- Windows
- Python
- AutoHotkey v2
- Ollama

## Installation

1. Clone or download the repository.
2. Create a Python virtual environment named `.venv`.
3. Activate the virtual environment.
4. Install the dependencies using `pip install -r requirements.txt`.
5. Download the AI model using `ollama pull qwen2.5:3b`.
6. Launch `listener.ahk`.

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| Ctrl + Shift + Enter | Transform text |
| Ctrl + Alt + U | Toggle autocomplete |
| Ctrl + Alt + I | Identify active application |
| Tab | Complete selected command |
| Arrow keys | Navigate command suggestions |

## Available Commands

- `/medieval` — Medieval-style English
- `/fancy` — Sophisticated vocabulary
- `/professional` — Professional tone
- `/grammar` — Grammar and spelling correction
- `/casual` — Casual tone
- `/shorten` — Concise text
- `/pirate` — Pirate-style English

Additional commands can be added through `command.json`. Reload the AutoHotkey script after modifying the configuration.

## Limitations

Currently developed for Windows. Application compatibility may vary. Live autocomplete is restricted to configured applications.

Text replacement uses keyboard shortcuts and the clipboard. Temporary files are used for communication between AutoHotkey and Python and are cleaned up during normal execution.

## Future Development

- macOS and Android support
- Graphical settings interface
- Configurable AI models
- Improved application compatibility

## Author

Rainier Jorge Jorda