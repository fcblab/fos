#!/bin/bash
set -euo pipefail

if ! pacman -Q go go-tools >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm go go-tools
fi
go version >/dev/null
goimports </dev/null >/dev/null

if ! gopls_binary="$(command -v gopls)"; then
    go_bin="$(go env GOBIN)"
    if [ -z "$go_bin" ]; then
        go_path="$(go env GOPATH)"
        go_bin="${go_path%%:*}/bin"
    fi
    gopls_binary="${go_bin}/gopls"
    if [ ! -x "$gopls_binary" ]; then
        go install golang.org/x/tools/gopls@latest
    fi
fi
"$gopls_binary" version >/dev/null

printf '%s\n' 'Go installation complete.'
