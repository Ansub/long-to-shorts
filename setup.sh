#!/usr/bin/env bash
# Native macOS/Linux setup. Safe to rerun; existing tools and model are reused.
set -euo pipefail
SK=$(cd "$(dirname "$0")" && pwd)
CACHE="${LONG_TO_SHORTS_CACHE:-$HOME/.cache/long-to-shorts}"
VENV="$CACHE/venv"
export LONG_TO_SHORTS_CACHE="$CACHE"
export PATH="$CACHE/bin:$PATH"
OS=$(uname -s)
case "$OS" in Darwin|Linux) ;; *) echo "Use setup.ps1 on Windows."; exit 1 ;; esac

# Use existing executables only, including a private whisper-cli from older installs.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:/home/linuxbrew/.linuxbrew/bin"
missing=()
for tool in ffmpeg ffprobe whisper-cli python3; do
  command -v "$tool" >/dev/null || missing+=("$tool")
done
if [ "${#missing[@]}" -gt 0 ]; then
  echo "Missing tools: ${missing[*]}. See Prerequisites in README.md, then rerun setup." >&2
  exit 1
fi
PYTHON=$(command -v python3)
if [ ! -x "$VENV/bin/python" ]; then "$PYTHON" -m venv "$VENV"; fi
# Also repairs an existing, partly installed venv; never changes system Python packages.
"$VENV/bin/python" -m pip install --quiet pillow cairosvg
"$VENV/bin/python" "$SK/scripts/check_setup.py"
"$VENV/bin/python" -c 'import sys; sys.path.insert(0, sys.argv[1]); from platform_tools import download_model; download_model()' "$SK/scripts"
mkdir -p "$HOME/.config/long-to-shorts/fonts"
echo "long-to-shorts is ready. In Claude Code, type /long-to-shorts"
