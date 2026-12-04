#!/bin/bash
set -euo pipefail

if ! command -v archlinux-java >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm java-runtime-common
fi
archlinux-java status >/dev/null

if ! pacman -Q liberica-jdk-25-full-bin >/dev/null 2>&1; then
    yay -S --needed --noconfirm liberica-jdk-25-full-bin
fi
sudo archlinux-java set liberica-jdk-25-full
java -version >/dev/null 2>&1
javac -version >/dev/null

printf '%s\n' 'Java installation complete.'
