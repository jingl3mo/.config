#!/bin/sh
set -e
# Homelab Ansible controller
sudo apt-get install -y ansible-core openssh-client

HOMELAB_DIR="$HOME/homelab"

if [ -d "$HOMELAB_DIR" ]; then
    echo "Fulfiling homelab Ansible requirements."
    ansible-galaxy collection install -r "$HOMELAB_DIR/ansible/requirements.yml"
else
    echo "Skipping fulfiling homelab Ansible requirements."
    sh -c "$(curl -fsSL https://opencode.ai/install)" "" --unattended
fi

# Proton Pass to setup SSH agent
case "$(uname -m)" in
    x86_64|amd64) PASS_CLI_ARCH="x86_64" ;;
    aarch64|arm64) PASS_CLI_ARCH="aarch64" ;;
    *) echo "Unsupported architecture: $(uname -m)"; exit 1 ;;
esac

PASS_CLI_DIR="$HOME/.local/bin"

if [ -x "$PASS_CLI_DIR/pass-cli" ]; then
    echo "Proton Pass CLI is already installed, skipping."
else
    echo "Installing Proton Pass CLI..."
    PASS_CLI_MANIFEST="$(curl -fsSL https://proton.me/download/pass-cli/versions.json)"
    PASS_CLI_URL="$(printf '%s' "$PASS_CLI_MANIFEST" |
        jq -er --arg arch "$PASS_CLI_ARCH" '.passCliVersions.urls.linux[$arch].url')"
    PASS_CLI_SHA256="$(printf '%s' "$PASS_CLI_MANIFEST" |
        jq -er --arg arch "$PASS_CLI_ARCH" '.passCliVersions.urls.linux[$arch].hash')"

    PASS_CLI_TMPDIR="$(mktemp -d)"
    curl -fsSL "$PASS_CLI_URL" -o "$PASS_CLI_TMPDIR/pass-cli"
    printf '%s  %s\n' "$PASS_CLI_SHA256" "$PASS_CLI_TMPDIR/pass-cli" | sha256sum -c -
    mkdir -p "$PASS_CLI_DIR"
    install -m 755 "$PASS_CLI_TMPDIR/pass-cli" "$PASS_CLI_DIR/pass-cli"
    rm -rf "$PASS_CLI_TMPDIR"
fi
