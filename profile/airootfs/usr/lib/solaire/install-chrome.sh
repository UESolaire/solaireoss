#!/usr/bin/env bash
# Installs Google Chrome from the AUR package, which downloads the official
# build from Google. Chrome is not bundled in the ISO (Google's licence does
# not allow redistribution). Must run as root; builds as a throwaway user.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
pacman -Q google-chrome &>/dev/null && { echo "Google Chrome already installed"; exit 0; }

BUILDER=solaire-build
id "$BUILDER" &>/dev/null || useradd -m -r -s /bin/bash "$BUILDER"
trap 'userdel -r "$BUILDER" &>/dev/null || true' EXIT

sudo -u "$BUILDER" bash -c '
  set -e
  cd ~
  rm -rf google-chrome
  git clone --depth 1 https://aur.archlinux.org/google-chrome.git
  cd google-chrome
  makepkg --noconfirm --nodeps
'
pacman -U --noconfirm --needed /home/"$BUILDER"/google-chrome/google-chrome-*.pkg.tar.zst

# Make Chrome the default browser for new users
install -d /etc/xdg
cat > /etc/xdg/mimeapps.list <<'EOF'
[Default Applications]
text/html=google-chrome.desktop
x-scheme-handler/http=google-chrome.desktop
x-scheme-handler/https=google-chrome.desktop
EOF
echo "Google Chrome installed"
