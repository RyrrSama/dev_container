#!/usr/bin/env bash
set -euo pipefail

if ! id -u developer >/dev/null 2>&1; then
	useradd -m -s /bin/bash developer
fi

printf 'developer ALL=(ALL) NOPASSWD: ALL\n' > /etc/sudoers.d/developer
chmod 0440 /etc/sudoers.d/developer
visudo -cf /etc/sudoers.d/developer
