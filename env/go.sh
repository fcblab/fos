#!/bin/bash
set -euo pipefail

sudo pacman -S --needed --noconfirm go go-tools

if command -v serena >/dev/null 2>&1 && ! command -v gopls >/dev/null 2>&1; then
    go install golang.org/x/tools/gopls@latest
fi
