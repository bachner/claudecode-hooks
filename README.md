# Claude Code TTS Hook

Speaks Claude Code permission requests aloud using native text-to-speech.

When Claude Code asks for permission to run a command, edit a file, etc., you'll hear it spoken - useful for hands-free awareness.

## Installation

### macOS / Linux

```bash
git clone https://github.com/bachner/claudecode-hooks.git
cd claude-hooks
./install.sh
```

### Windows

```powershell
git clone https://github.com/bachner/claudecode-hooks.git
cd claude-hooks
.\install.ps1
```

Restart Claude Code after installation.

## What it does

| Action | You'll hear |
|--------|-------------|
| Bash command | "Run: git status..." |
| Create file | "Create filename.js" |
| Edit file | "Edit filename.js" |
| Other tools | "Approve ToolName?" |

## Requirements

- **macOS**: None (uses built-in `say` command)
- **Linux**: `espeak` or `spd-say` (optional, install via package manager)
- **Windows**: None (uses built-in Windows Speech)

## Uninstall

Remove the hook from `~/.claude/settings.json` (or `%USERPROFILE%\.claude\settings.json` on Windows).

## License

MIT
