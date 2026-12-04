#!/bin/bash
set -euo pipefail

if ! pacman -Q nodejs npm pnpm bun >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm nodejs npm pnpm bun
fi
node --version >/dev/null
npm --version >/dev/null
pnpm --version >/dev/null
bun --version >/dev/null

if command -v serena >/dev/null 2>&1 && [ ! -d "${HOME}/.serena/language_servers/static/TypeScriptLanguageServer" ]; then
    serena download-ls-dependencies typescript </dev/null
fi

if ! command -v wrangler >/dev/null 2>&1; then
    sudo npm install -g wrangler@latest
fi
wrangler --version >/dev/null

printf '%s\n' 'Node.js installation complete.'
