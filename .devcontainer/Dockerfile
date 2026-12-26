FROM mcr.microsoft.com/devcontainers/base:2-bookworm

ARG DEBIAN_FRONTEND=noninteractive

# GitHub CLI from its signed apt repo, plus everyday tools.
RUN install -m 0755 -d /etc/apt/keyrings \
 && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends gh jq ripgrep shellcheck tree less vim \
 && rm -rf /var/lib/apt/lists/*

# zoxide and fzf from their GitHub releases: bookworm's versions are too old to work together.
# When bumping a version, update its checksums from the digests on the GitHub release page.
ARG ZOXIDE_VERSION=0.10.0
ARG FZF_VERSION=0.74.5
RUN arch=$(dpkg --print-architecture) \
 && case "$arch" in \
      amd64) zoxide_sha256=975880c327a8bf4e31e8596313243a4ae342f16afa9bb7d78a6e641bd8cc9dba; \
             fzf_sha256=0f9f693c12eeabf776c05430e082bda62dac8207fdc85ae3d1b06ac27daedec7 ;; \
      arm64) zoxide_sha256=f4799bcf1a4f43c0197b75fd4876fcef79d502280e236e327cb154a6fedf1e40; \
             fzf_sha256=a5063ad3eb0eb184fabbc07c9929dd14e77eb9c1586de19afb37c4686f855426 ;; \
      *) echo "no pinned checksums for $arch" >&2; exit 1 ;; \
    esac \
 && curl -fsSL -o /tmp/zoxide.deb "https://github.com/ajeetdsouza/zoxide/releases/download/v${ZOXIDE_VERSION}/zoxide_${ZOXIDE_VERSION}-1_${arch}.deb" \
 && curl -fsSL -o /tmp/fzf.deb "https://github.com/junegunn/fzf/releases/download/v${FZF_VERSION}/fzf_${FZF_VERSION}_${arch}.deb" \
 && echo "${zoxide_sha256}  /tmp/zoxide.deb" | sha256sum -c - \
 && echo "${fzf_sha256}  /tmp/fzf.deb" | sha256sum -c - \
 && dpkg -i /tmp/zoxide.deb /tmp/fzf.deb \
 && rm /tmp/zoxide.deb /tmp/fzf.deb

# Pin GitHub's SSH host keys from its HTTPS API (no trust-on-first-use).
RUN curl -fsSL https://api.github.com/meta \
      | jq -r '.ssh_keys[] | "github.com " + .' > /etc/ssh/ssh_known_hosts \
 && test -s /etc/ssh/ssh_known_hosts

# Let git use gh's login for HTTPS remotes.
RUN git config --system credential.https://github.com.helper '!/usr/bin/gh auth git-credential'

# Mount points for the volumes, so fresh ones start out owned by vscode.
RUN install -d -o vscode -g vscode /home/vscode/.claude /home/vscode/.config /home/vscode/.config/gh

USER vscode
RUN curl -fsSL https://claude.ai/install.sh | bash
ENV PATH=/home/vscode/.local/bin:$PATH

# zoxide's init must come last.
RUN printf '%s\n' '' 'source <(fzf --zsh)' 'eval "$(zoxide init zsh)"' >> ~/.zshrc
