#!/usr/bin/env bash
# Runs inside the archlinux:latest container on GitHub Actions.
set -euo pipefail
cd /solaireos

pacman-key --init && pacman-key --populate archlinux
pacman -Syu --noconfirm --needed base-devel git sudo archiso

# makepkg refuses to run as root: build AUR packages as a helper user
useradd -m builder 2>/dev/null || true
echo 'builder ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/builder
chown -R builder: /solaireos

sudo -u builder env HOME=/home/builder bash -c 'cd /solaireos && sudo -E SUDO_USER=builder bash ./build.sh'

# hand the output back to the runner user
chmod -R a+rwX /solaireos/out
