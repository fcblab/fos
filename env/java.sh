#!/bin/bash
set -euo pipefail

java_state_dir="${HOME}/.local/state/foxos"
if [ -f "${java_state_dir}/java-installed" ] && pacman -Q liberica-jdk-25-full-bin >/dev/null 2>&1; then
    exit 0
fi

sudo pacman -S --needed --noconfirm java-runtime-common
yay -S --needed --noconfirm liberica-jdk-25-full-bin
sudo archlinux-java set liberica-jdk-25-full
archlinux-java status
java -version
javac -version
mkdir -p "${java_state_dir}"
touch "${java_state_dir}/java-installed"
