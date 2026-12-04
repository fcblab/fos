#!/bin/bash
set -euo pipefail

sudo pacman -S --needed --noconfirm nodejs

serena_state_dir="${HOME}/.local/state/foxos"
if command -v serena >/dev/null 2>&1 && [ ! -f "${serena_state_dir}/typescript-installed" ]; then
    serena download-ls-dependencies typescript </dev/null
    mkdir -p "${serena_state_dir}"
    touch "${serena_state_dir}/typescript-installed"
fi

if ! command -v wrangler >/dev/null 2>&1; then
    sudo npm install -g wrangler@latest
fi
