#!/usr/bin/env bash
# Idempotent bootstrap for Raspberry Pi Linux kernel (rpi-6.12.y) development.
# Installs the aarch64 cross toolchain, kernel build prerequisites and QEMU,
# then generates a default arm64 config so the tree is ready to build.
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

PACKAGES=(
	bc bison flex libssl-dev libelf-dev libncurses-dev
	gcc-aarch64-linux-gnu
	qemu-system-arm
	ccache cpio kmod
)

if ! dpkg -s "${PACKAGES[@]}" >/dev/null 2>&1; then
	sudo apt-get update -qq
	sudo apt-get install -y -qq "${PACKAGES[@]}"
fi

# Keep a bounded ccache to speed up repeated cross builds.
ccache -M 5G >/dev/null 2>&1 || true

# Seed a default arm64 configuration if the tree is unconfigured.
if [ ! -f .config ]; then
	make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- defconfig
fi

echo "Kernel dev environment ready. Build with:"
echo "  make -j\"\$(nproc)\" ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- Image"
