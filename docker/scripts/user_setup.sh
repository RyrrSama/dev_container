#!/usr/bin/env bash
set -euo pipefail

if ! id -u user >/dev/null 2>&1; then
	useradd -m -s /bin/bash user
fi

if [ -f /etc/ssh/sshd_config ]; then
	sed -i '1i PasswordAuthentication no\nChallengeResponseAuthentication no\nPermitRootLogin no' /etc/ssh/sshd_config
	mkdir -p /run/sshd
fi
