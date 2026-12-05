#!/bin/bash
set -euo pipefail

cargo_home="${CARGO_HOME:-$HOME/.cargo}"
if [ -f "${cargo_home}/.foxos-installed" ] && pacman -Q rustup >/dev/null 2>&1; then
    exit 0
fi

sudo pacman -S --needed --noconfirm rustup
rustup set profile minimal
rustup toolchain install stable --component rustfmt,clippy,rust-analyzer,rust-src
rustup default stable
rustc --version
cargo --version
rust-analyzer --version
mkdir -p "${cargo_home}"
touch "${cargo_home}/.foxos-installed"
