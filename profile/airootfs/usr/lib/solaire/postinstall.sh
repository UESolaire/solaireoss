#!/usr/bin/env bash
# Runs inside the newly installed system (chroot) near the end of installation.
set -uo pipefail
log() { echo "[solaire-postinstall] $*"; }

log "Removing live-medium leftovers"
rm -f /root/.zlogin /root/.automated_script.sh /usr/local/bin/solaire-live-installer /usr/local/bin/solaire-installer-helper
rm -f /etc/mkinitcpio.conf.d/archiso.conf
rm -rf /etc/systemd/system/getty@tty1.service.d
rm -f /etc/systemd/system/multi-user.target.wants/{iwd,reflector,systemd-networkd,systemd-resolved,pacman-init,choose-mirror}.service 2>/dev/null
for p in calamares ckbcomp cage archinstall; do
  pacman -Q "$p" &>/dev/null && pacman -Rdd --noconfirm "$p" >/dev/null && log "removed $p"
done
rm -rf /etc/calamares

log "Identity"
rm -f /etc/os-release && cp /usr/share/solaire/os-release /etc/os-release

log "pacman keyring (the live medium's keyring isn't copied)"
pacman-key --init && pacman-key --populate archlinux

log "Standard kernel preset (replaces the live medium's)"
cat > /etc/mkinitcpio.d/linux.preset <<'EOF'
ALL_kver="/boot/vmlinuz-linux"
PRESETS=('default' 'fallback')
default_image="/boot/initramfs-linux.img"
fallback_image="/boot/initramfs-linux-fallback.img"
fallback_options="-S autodetect"
EOF

log "mkinitcpio: NVIDIA modules early, standard hooks"
cat > /etc/mkinitcpio.conf.d/10-solaire.conf <<'EOF'
MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
HOOKS=(base systemd autodetect microcode modconf keyboard sd-vconsole block filesystems fsck)
EOF

log "Gaming defaults"
install -d /etc/solaire
[[ -f /etc/solaire/gamemode.conf ]] || cp /usr/share/solaire/gamemode.conf.default /etc/solaire/gamemode.conf

log "Decky Loader + ProtonDB Badges (ProtonDB rating on game pages in Game Mode)"
/usr/lib/solaire/install-decky.sh || log "Decky setup failed; run 'sudo /usr/lib/solaire/install-decky.sh' after first boot"

log "ProtonUp-Qt (install GE-Proton and other Proton versions)"
if flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo \
   && flatpak install --system --noninteractive flathub net.davidotek.pupgui2; then
  log "ProtonUp-Qt installed"
else
  log "ProtonUp-Qt install failed; run 'flatpak install flathub net.davidotek.pupgui2' after first boot"
fi

log "Google Chrome (downloaded from Google and packaged locally)"
/usr/lib/solaire/install-chrome.sh || log "Chrome install failed; run 'sudo /usr/lib/solaire/install-chrome.sh' after first boot"

log "Done"
exit 0
