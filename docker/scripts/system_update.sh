#!/usr/bin/env bash
set -euo pipefail

# Update Rocky and install the common non-development runtime dependencies.
# Retry on transient mirror/network errors.
update_ok=0
for attempt in 1 2 3 4 5; do
  if dnf -y update; then
    update_ok=1
    break
  fi
  echo "dnf update failed (attempt ${attempt}/5). Retrying in 10s..."
  sleep 10
done
if [ "${update_ok}" -ne 1 ]; then
  echo "dnf update failed after 5 attempts."
  exit 1
fi

install_ok=0
for attempt in 1 2 3 4 5; do
  if dnf -y --allowerasing install \
    ca-certificates \
    tar \
    unzip \
    which \
    git \
    wget \
    curl \
    dnf-plugins-core \
    sudo \
    openssh-server \
    iproute \
    procps-ng \
    psmisc \
    python3 \
    python3-pip
  then
    install_ok=1
    break
  fi
  echo "dnf install failed (attempt ${attempt}/5). Retrying in 10s..."
  sleep 10
done
if [ "${install_ok}" -ne 1 ]; then
  echo "dnf install failed after 5 attempts."
  exit 1
fi

dnf clean all
rm -rf /var/cache/dnf
