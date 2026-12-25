#!/usr/bin/env bash
set -euo pipefail
mkdir -p build
echo "Exporting LEGEND XI (Windows 64-bit)..."
godot4 --headless --path . --export-release "Windows Desktop" "build/LEGEND_XI.exe"
echo "Done: build/LEGEND_XI.exe"
