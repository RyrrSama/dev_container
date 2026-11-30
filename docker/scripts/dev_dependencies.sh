#!/usr/bin/env bash
set -euo pipefail

# Enable the repositories needed by native development packages.
case "$(rpm -E '%{rhel}')" in
  8) dnf -y config-manager --set-enabled powertools ;;
  9) dnf -y config-manager --set-enabled crb ;;
  *) echo "ERROR: Unsupported RHEL version" >&2; exit 1 ;;
esac
dnf -y install epel-release

dnf -y groupinstall "Development Tools"

dnf -y --allowerasing install \
  cmake \
  ninja-build \
  pkgconfig \
  python3-devel \
  openssl-devel \
  bzip2-devel \
  libffi-devel \
  zlib-devel \
  xz-devel \
  sqlite-devel \
  readline-devel \
  tk-devel \
  qt5-qtbase-devel \
  qt5-qtdeclarative-devel \
  qt5-qtsvg-devel \
  mesa-libGL-devel \
  mesa-libGLU-devel \
  libX11-devel \
  libXext-devel \
  libXrender-devel \
  libXi-devel \
  libXfixes-devel \
  libXcursor-devel \
  libXrandr-devel

python3 -m pip install --upgrade pip setuptools wheel
dnf clean all
find /var/cache/dnf -mindepth 1 -delete 2>/dev/null || true
