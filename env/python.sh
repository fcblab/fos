#!/bin/bash
set -euo pipefail

if ! pacman -Q python python-pip uv >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm python python-pip uv
fi
python --version >/dev/null
python -m pip --version >/dev/null
uv --version >/dev/null

printf '%s\n' 'Python installation complete.'
