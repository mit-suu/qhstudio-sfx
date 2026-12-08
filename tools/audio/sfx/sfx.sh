#!/usr/bin/env bash
# One entry point for the SFX toolchain (earshot real-sound + sfxwright), so nobody has to remember install paths.
#
#   tools/audio/sfx/sfx.sh doctor                 check that every tool is installed and reachable
#   tools/audio/sfx/sfx.sh cues <job>             data/timeline.json (HyperFrames --silent) -> <job>/out/cues.json
#   tools/audio/sfx/sfx.sh <script> [args]        run a real-sound script with earshot's Python:
#                                                 mix | qa | audit | credits | arrange | analyze | master | variant
#   tools/audio/sfx/sfx.sh mux [args]             real-sound mux.mjs (soundtrack onto the picture, video copied)
#   tools/audio/sfx/sfx.sh avsync [args]          sfxwright avsync (heuristic; see BAI_HOC.md before trusting it)
#   tools/audio/sfx/sfx.sh paths                  print the resolved paths
#
# Run the real-sound scripts from the job folder (they take --root .). Override the interpreter with EARSHOT_PY.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
EPY="${EARSHOT_PY:-${APPDATA:-$HOME/AppData/Roaming}/uv/tools/earshot/Scripts/python.exe}"
RS="$(ls -d "$HOME"/.claude/plugins/cache/earshot/earshot/*/skills/real-sound/scripts 2>/dev/null | sort -V | tail -1 || true)"
SFXPY="$(ls "$HOME"/.claude/plugins/cache/sfxwright/sfxwright/*/skills/sfxwright/scripts/sfx.py 2>/dev/null | sort -V | tail -1 || true)"

need() { [ -n "$2" ] && [ -e "$2" ] || { echo "sfx.sh: $1 not found (run: $0 doctor)" >&2; exit 2; }; }

cmd="${1:-help}"; shift || true
case "$cmd" in
  paths)
    echo "earshot python : $EPY"; echo "real-sound     : ${RS:-MISSING}"; echo "sfxwright      : ${SFXPY:-MISSING}"
    echo "earshot exe    : $(command -v earshot || echo 'not on PATH')" ;;
  doctor)
    ok=0
    chk() { if eval "$2" >/dev/null 2>&1; then echo "  ok    $1"; else echo "  FAIL  $1  -> $3"; ok=1; fi; }
    echo "SFX toolchain check"
    chk "earshot python ($EPY)" "[ -x \"$EPY\" ]" "uv tool install --python 3.12 \"earshot[listen,mcp]\""
    chk "earshot + pyloudnorm importable" "\"$EPY\" -c 'import earshot, pyloudnorm'" "python -m uv pip install --python \"$EPY\" pyloudnorm"
    chk "matplotlib + pillow (earshot sheet)" "\"$EPY\" -c 'import matplotlib, PIL'" "python -m uv pip install --python \"$EPY\" matplotlib pillow"
    chk "real-sound scripts" "[ -d \"$RS\" ]" "claude plugin install earshot@earshot"
    chk "sfxwright sfx.py" "[ -f \"$SFXPY\" ]" "claude plugin install sfxwright@sfxwright"
    chk "earshot on PATH (MCP server needs it)" "command -v earshot" "copy ~/.local/bin/earshot.exe to ~/bin (see BAI_HOC.md)"
    if [ -f "$HOME/bin/earshot.exe" ] && [ -f "$HOME/.local/bin/earshot.exe" ]; then
      chk "~/bin/earshot.exe is the current build" "cmp -s \"$HOME/bin/earshot.exe\" \"$HOME/.local/bin/earshot.exe\"" \
          "cp ~/.local/bin/earshot.exe ~/bin/earshot.exe (earshot was upgraded)"
    fi
    chk "ffmpeg + ffprobe" "command -v ffmpeg && command -v ffprobe" "install ffmpeg"
    chk "node (mux.mjs)" "command -v node" "install Node.js"
    exit $ok ;;
  cues)   python -X utf8 "$HERE/export-cues.py" "$@" ;;
  mux)    need real-sound "$RS"; node "$RS/mux.mjs" "$@" ;;
  avsync) need sfxwright "$SFXPY"; python -X utf8 "$SFXPY" avsync "$@" ;;
  help|-h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//' ;;
  *)      need real-sound "$RS"; need "earshot python" "$EPY"
          [ -f "$RS/$cmd.py" ] || { echo "sfx.sh: no real-sound script '$cmd' (have: $(ls "$RS" | grep '\.py$' | sed 's/\.py$//' | tr '\n' ' '))" >&2; exit 2; }
          "$EPY" -I "$RS/$cmd.py" "$@" ;;
esac
