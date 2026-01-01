#!/bin/bash
# Claude Code TTS Hook for macOS/Linux
# Uses native 'say' command on macOS, espeak on Linux

# Read JSON from stdin
INPUT=$(cat)

# Parse JSON using Python (available on macOS by default)
TOOL=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('tool',''))" 2>/dev/null)
TOOL_INPUT=$(echo "$INPUT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(json.dumps(d.get('toolInput',{})))" 2>/dev/null)

# Build speech text based on tool type
case "$TOOL" in
  Bash)
    CMD=$(echo "$TOOL_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('command','')[:50])" 2>/dev/null)
    SPEECH="Run: $CMD"
    ;;
  Write)
    FILE=$(echo "$TOOL_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('file_path','').split('/')[-1])" 2>/dev/null)
    SPEECH="Create $FILE"
    ;;
  Edit)
    FILE=$(echo "$TOOL_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('file_path','').split('/')[-1])" 2>/dev/null)
    SPEECH="Edit $FILE"
    ;;
  *)
    SPEECH="Approve $TOOL?"
    ;;
esac

# Speak using native TTS
if [[ "$OSTYPE" == "darwin"* ]]; then
  say "$SPEECH" &
elif command -v espeak &> /dev/null; then
  espeak "$SPEECH" &
elif command -v spd-say &> /dev/null; then
  spd-say "$SPEECH" &
fi

exit 0
