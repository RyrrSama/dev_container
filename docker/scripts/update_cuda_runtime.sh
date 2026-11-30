#!/usr/bin/env bash
set -euo pipefail

if [ "$EUID" -ne 0 ]; then
  echo "ERROR: Please run this script as root or using sudo."
  exit 1
fi

RHEL_VERSION=$(rpm -E '%{rhel}')
case "$RHEL_VERSION" in
  8)
    CUDA_REPO_URL="https://developer.download.nvidia.com/compute/cuda/repos/rhel8/x86_64"
    ;;
  9)
    CUDA_REPO_URL="https://developer.download.nvidia.com/compute/cuda/repos/rhel9/x86_64"
    ;;
  *)
    echo "ERROR: Unsupported RHEL version: $RHEL_VERSION"
    exit 1
    ;;
esac

dnf install -y dnf-plugins-core
dnf config-manager --add-repo \
  "$CUDA_REPO_URL/cuda-rhel${RHEL_VERSION}.repo"
dnf clean all
dnf makecache

# This meta-package supplies CUDA shared libraries without nvcc or the toolkit.
dnf install -y cuda-runtime \
  --setopt=max_parallel_downloads=1

if [ -d /usr/local/cuda/lib64 ]; then
  echo "/usr/local/cuda/lib64" > /etc/ld.so.conf.d/cuda.conf
  ldconfig
fi

dnf clean all
find /var/cache/dnf -mindepth 1 -delete 2>/dev/null || true
