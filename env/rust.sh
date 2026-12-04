#!/bin/bash
set -euo pipefail

if ! pacman -Q rustup >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm rustup
fi

installed_components="$(rustup component list --toolchain stable --installed 2>/dev/null || true)"
for component in rustfmt clippy rust-analyzer rust-src; do
    if ! grep -Eq "^${component}(-[^[:space:]]+)?$" <<< "$installed_components"; then
        rustup set profile minimal
        rustup toolchain install stable --component rustfmt,clippy,rust-analyzer,rust-src
        break
    fi
done
rustup default stable >/dev/null 2>&1
rustup run stable rustc --version >/dev/null
rustup run stable cargo --version >/dev/null
rustup run stable rustfmt --version >/dev/null
rustup run stable cargo clippy --version >/dev/null
rustup run stable rust-analyzer --version >/dev/null

printf '%s\n' 'Rust installation complete.'
