# Claude Code TTS Hook for Windows
# Uses native Windows Speech Synthesis

# Read JSON from stdin
$input = [Console]::In.ReadToEnd()

try {
    $data = $input | ConvertFrom-Json
    $tool = $data.tool
    $toolInput = $data.toolInput

    # Build speech text based on tool type
    switch ($tool) {
        "Bash" {
            $cmd = $toolInput.command
            if ($cmd.Length -gt 50) { $cmd = $cmd.Substring(0, 50) }
            $speech = "Run: $cmd"
        }
        "Write" {
            $file = Split-Path $toolInput.file_path -Leaf
            $speech = "Create $file"
        }
        "Edit" {
            $file = Split-Path $toolInput.file_path -Leaf
            $speech = "Edit $file"
        }
        default {
            $speech = "Approve $tool?"
        }
    }

    # Speak using Windows native TTS (async)
    Add-Type -AssemblyName System.Speech
    $synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
    $synth.SpeakAsync($speech) | Out-Null
}
catch {
    # Silently fail - don't block Claude Code
}

exit 0
