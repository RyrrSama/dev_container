#!/usr/bin/env bash
set -euo pipefail

# Ensure script runs as root
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: Please run this script as root or using sudo."
    exit 1
fi

echo ">>> 1. Detecting RHEL version and adding official NVIDIA CUDA repository..."

RHEL_VERSION=$(rpm -E '%{rhel}')
echo "Detected RHEL version: $RHEL_VERSION"

# Set repository based on RHEL version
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

echo "Using CUDA repository: $CUDA_REPO_URL"

# Add NVIDIA official CUDA repository
echo "Adding NVIDIA CUDA repository..."

dnf config-manager --add-repo \
    "$CUDA_REPO_URL/cuda-rhel${RHEL_VERSION}.repo"

# Refresh repository metadata
dnf clean all
dnf makecache

echo "NVIDIA CUDA repository configured successfully!"

echo ">>> 2. Installing CUDA Toolkit and development tools..."

# Limit parallel downloads to avoid CDN connection resets
dnf install -y cuda-toolkit \
    --setopt=max_parallel_downloads=1

# CUDA samples are optional
if ! dnf install -y cuda-samples \
    --setopt=max_parallel_downloads=1; then
    echo "WARNING: cuda-samples unavailable. Continuing..."
fi

echo ">>> 3. Setting up library configuration..."

if [ -d /usr/local/cuda/lib64 ]; then
    echo "/usr/local/cuda/lib64" > /etc/ld.so.conf.d/cuda.conf
    ldconfig
else
    echo "WARNING: CUDA library directory not found."
fi

echo ">>> 4. Cleaning DNF cache to keep Docker image small..."

# Clean DNF metadata and package cache
dnf clean all

# Remove remaining cache files with elevated permissions
find /var/cache/dnf -mindepth 1 -delete 2>/dev/null || true

echo "DNF cache cleanup completed!"

echo ">>> 5. Verifying CUDA installation..."

if [ -x /usr/local/cuda/bin/nvcc ]; then
    /usr/local/cuda/bin/nvcc --version
else
    echo "ERROR: CUDA compiler (nvcc) was not found!"
    exit 1
fi

echo ">>> CUDA installation complete!"
