#!/bin/bash
set -e

# Migrate root-owned data from older containers in the Compose mounts.
for mount_dir in \
    /home/fox/.codex/{sessions,archived_sessions} \
    /home/fox/.claude/{projects,file-history,plans,tasks,agent-memory} \
    /home/fox/.omp/agent/{sessions,blobs} \
    /home/fox/.t3/{userdata,projects,worktrees}; do
    if mountpoint -q -- "$mount_dir"; then
        sudo find "$mount_dir" -xdev -uid 0 -exec chown -h --from=0 fox:fox -- {} +
    fi
done

script_dir="$(dirname "$0")"

if [ "${AUTO_INSTALL_GO:-}" = "true" ]; then
    "${script_dir}/env/go.sh"
fi
if [ "${AUTO_INSTALL_NODE:-}" = "true" ]; then
    "${script_dir}/env/node.sh"
fi
if [ "${AUTO_INSTALL_PYTHON:-}" = "true" ]; then
    "${script_dir}/env/python.sh"
fi
if [ "${AUTO_INSTALL_JAVA:-}" = "true" ]; then
    "${script_dir}/env/java.sh"
fi
if [ "${AUTO_INSTALL_RUST:-}" = "true" ]; then
    "${script_dir}/env/rust.sh"
fi

"${script_dir}/foxos-config.sh"

if [ -n "${SSH_PUBLIC_KEY:-}" ]; then
    # Package installation hooks use the container's machine ID for tmpfiles specifiers.
    if ! systemd-id128 machine-id >/dev/null 2>&1; then
        machine_id="$(systemd-id128 new)"
        printf '%s\n' "$machine_id" | sudo tee /etc/machine-id >/dev/null
    fi

    # The container starts services directly without a systemd manager.
    sudo install -d /etc/pacman.d/hooks
    sudo ln -sfn /dev/null /etc/pacman.d/hooks/30-systemd-daemon-reload-system.hook
    sudo ln -sfn /dev/null /etc/pacman.d/hooks/30-systemd-daemon-reload-user.hook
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
