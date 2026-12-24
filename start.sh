#!/usr/bin/env bash
set -euo pipefail

mkdir -p /root/.ssh /run/sshd /workspace
chmod 700 /root/.ssh

KEY_CONTENT="${PUBLIC_KEY:-${SSH_PUBLIC_KEY:-}}"
if [ -n "$KEY_CONTENT" ]; then
    echo "$KEY_CONTENT" > /root/.ssh/authorized_keys
    chmod 600 /root/.ssh/authorized_keys
fi

ssh-keygen -A
exec /usr/sbin/sshd -D -e
