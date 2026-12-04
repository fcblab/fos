# syntax=docker/dockerfile:1

FROM archlinux:base-devel

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV LANG=C.UTF-8 \
    TZ=America/Los_Angeles \
    JAVA_HOME="/usr/lib/jvm/default" \
    NPM_CONFIG_AUDIT=false \
    NPM_CONFIG_FUND=false

# The container starts services directly without a systemd manager or journal.
RUN install -d /etc/pacman.d/hooks /etc/tmpfiles.d \
    && ln -sfn /dev/null /etc/pacman.d/hooks/30-systemd-daemon-reload-system.hook \
    && ln -sfn /dev/null /etc/pacman.d/hooks/30-systemd-daemon-reload-user.hook \
    && ln -sfn /dev/null /etc/tmpfiles.d/journal-nocow.conf

RUN --mount=type=cache,target=/var/cache/pacman/pkg,sharing=locked \
    pacman -Syu --noconfirm --needed \
        tzdata curl wget git unzip sudo \
        jq go-yq ripgrep fd tree \
        npm pnpm bun uv

# Create the runtime user and install yay as that user.
RUN groupadd --gid 1000 fox \
    && useradd --uid 1000 --gid fox --create-home --shell /bin/bash fox \
    && printf '%s\n' 'fox ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/fox \
    && chmod 0440 /etc/sudoers.d/fox \
    && visudo -cf /etc/sudoers \
    && sudo -iu fox git clone --depth=1 https://aur.archlinux.org/yay-bin.git \
    && sudo -iu fox bash -c 'cd yay-bin && makepkg --syncdeps --install --needed --noconfirm' \
    && rm -rf /home/fox/yay-bin \
    && sudo -iu fox yay --version

# Configure timezone
RUN ln -snf "/usr/share/zoneinfo/${TZ}" /etc/localtime

# ---------------- AI Agent ----------------

ENV DO_NOT_TRACK=1 \
    OTEL_SDK_DISABLED=true \
    DISABLE_AUTOUPDATER=1 \
    CODEX_NON_INTERACTIVE=1 \
    START_T3CODE=true \
    T3CODE_HOST=0.0.0.0 \
    T3CODE_PORT=3773 \
    T3CODE_TELEMETRY_ENABLE=false \
    T3CODE_OTEL_SDK_DISABLED=true \
    CTX7_TELEMETRY_DISABLED=1 \
    RTK_TELEMETRY_DISABLED=1 \
    CAVEMAN_TELEMETRY=0 \
    SERENA_USAGE_REPORTING=false

# Install Codex
RUN --mount=type=cache,target=/root/.npm \
    npm install -g @openai/codex@latest \
    && codex --version

# Install integrations at build time without stdin.
RUN --mount=type=cache,target=/root/.npm \
    npm install -g ctx7@latest \
    && ctx7 -v

USER fox
ENV HOME=/home/fox
ENV PATH="${HOME}/.local/bin:${HOME}/.local/share/pnpm/bin:${HOME}/.bun/bin:${HOME}/go/bin:${HOME}/.cargo/bin:${PATH}:/usr/lib/rustup/bin" \
    BUN_INSTALL="${HOME}/.bun"
WORKDIR /home/fox

RUN mkdir -p .bun/install .cache .local/share/pnpm

# Install Claude Code
RUN curl -fsSL https://claude.ai/install.sh | bash \
    && claude --version

# Install Oh My Pi
RUN --mount=type=cache,target=/home/fox/.bun/install/cache,uid=1000,gid=1000 \
    bun install -g @oh-my-pi/pi-coding-agent@latest \
    && omp --version

# Install T3 Code
RUN curl -fsSL https://t3.codes/install.sh | sh \
    && t3 --version

# Install agent configurations
RUN --mount=type=bind,source=config,target=/tmp/config \
    install -Dm644 /tmp/config/codex.toml "${HOME}/.codex/config.toml" \
    && install -Dm644 /tmp/config/AGENTS.md "${HOME}/.codex/AGENTS.md" \
    && install -Dm644 /tmp/config/claude.json "${HOME}/.claude/settings.json" \
    && install -Dm644 /tmp/config/AGENTS.md "${HOME}/.claude/CLAUDE.md" \
    && install -Dm644 /tmp/config/omp-config.yml "${HOME}/.omp/agent/config.yml" \
    && install -Dm644 /tmp/config/omp-models.yml "${HOME}/.omp/agent/models.yml" \
    && install -Dm644 /tmp/config/AGENTS.md "${HOME}/.omp/agent/AGENTS.md" \
    && install -Dm644 /tmp/config/t3.json "${HOME}/.config/foxos/t3.json"

COPY --chmod=755 skills.sh /usr/local/bin/foxos-skills.sh

RUN --mount=type=cache,target=/home/fox/.cache/pnpm,uid=1000,gid=1000 \
    --mount=type=cache,target=/home/fox/.local/share/pnpm/store,uid=1000,gid=1000 \
    /usr/local/bin/foxos-skills.sh

# https://www.rtk-ai.app/docs/getting-started/installation/ AGENTS.md + Hook
RUN curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/master/install.sh | sh \
    && rtk init -g --codex </dev/null \
    && rtk init -g --auto-patch </dev/null \
    && rtk init -g --agent omp --auto-patch </dev/null

# https://github.com/JuliusBrussee/caveman/blob/main/INSTALL.md Skill (Codex) / Plugin (Claude + OMP)
RUN --mount=type=cache,target=/home/fox/.npm,uid=1000,gid=1000 \
    --mount=type=cache,target=/home/fox/.bun/install/cache,uid=1000,gid=1000 \
    npx --allow-git=root -y github:JuliusBrussee/caveman -- --only codex --non-interactive </dev/null \
    && claude plugin marketplace add JuliusBrussee/caveman </dev/null \
    && claude plugin install caveman@caveman </dev/null \
    && npx --allow-git=root -y github:JuliusBrussee/caveman -- --only omp --non-interactive </dev/null

# https://oraios.github.io/serena/02-usage/010_installation.html MCP
RUN --mount=type=cache,target=/home/fox/.cache/uv,uid=1000,gid=1000 \
    --mount=type=cache,target=/home/fox/.npm,uid=1000,gid=1000 \
    UV_LINK_MODE=copy uv tool install -p 3.13 serena-agent \
    && serena init </dev/null \
    && serena setup codex </dev/null \
    && serena setup claude-code </dev/null

# Entrypoint
COPY --chmod=644 config/sshd_config /etc/ssh/foxos_sshd_config
COPY --chmod=755 config.sh /usr/local/bin/foxos-config.sh
COPY --chmod=755 env/ /usr/local/bin/env/
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/docker-entrypoint.sh

EXPOSE 3773

WORKDIR /home/fox/.t3/projects

ENTRYPOINT ["/usr/local/bin/docker-entrypoint.sh"]

CMD ["/bin/bash"]
