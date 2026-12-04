#!/bin/bash
set -e

script_dir="$(dirname "$0")"

if [ "${AUTO_INSTALL_GO:-true}" = "true" ]; then
    "${script_dir}/env/go.sh"
fi
if [ "${AUTO_INSTALL_NODE:-true}" = "true" ]; then
    "${script_dir}/env/node.sh"
fi
if [ "${AUTO_INSTALL_PYTHON:-true}" = "true" ]; then
    "${script_dir}/env/python.sh"
fi
if [ "${AUTO_INSTALL_JAVA:-true}" = "true" ]; then
    "${script_dir}/env/java.sh"
fi
if [ "${AUTO_INSTALL_RUST:-true}" = "true" ]; then
    "${script_dir}/env/rust.sh"
fi

"${script_dir}/foxos-config.sh"

if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
    sudo pacman -S --needed --noconfirm openssh

    ssh_port="${SSH_PORT:-2222}"
    sshd_config=/etc/ssh/foxos_sshd_config
    sshd_binary="$(command -v sshd)"
    authorized_keys="${HOME}/.ssh/foxos_authorized_keys"

    install -d -m 700 "${HOME}/.ssh"
    printf '%s\n' "$SSH_PUBLIC_KEY" | install -m 600 /dev/stdin "$authorized_keys"
    ssh-keygen -l -f "$authorized_keys" >/dev/null

    sudo ssh-keygen -A
    sudo "$sshd_binary" -t -f "$sshd_config" -p "$ssh_port"
    sudo "$sshd_binary" -D -e -f "$sshd_config" -p "$ssh_port" </dev/null &
fi

# Start T3 Code after applying the current environment.
if [ "${START_T3CODE:-true}" = "true" ] && command -v t3 >/dev/null 2>&1; then
    echo "Starting T3 Code on ${T3CODE_HOST:-0.0.0.0}:${T3CODE_PORT:-3773}"

    t3 serve \
        --host "${T3CODE_HOST:-0.0.0.0}" \
        --port "${T3CODE_PORT:-3773}" \
        </dev/null &
fi

exec "$@"
