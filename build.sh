#!/usr/bin/env bash
# SolaireOS 1.0 ISO builder.
# Run on an up-to-date Arch Linux system (or an Arch live USB with enough RAM/disk):
#   sudo ./build.sh
# Output: out/solaireos-1.0-<date>-x86_64.iso
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="${WORK:-$HERE/work}"
OUT="${OUT:-$HERE/out}"
PROFILE="$WORK/profile"
LOCALREPO="$WORK/localrepo"
AUR_PKGS=(ckbcomp calamares)   # built from the AUR into a local repo (not in Arch's official repos)

die() { echo "error: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "run with sudo"
[[ -f /etc/arch-release ]] || die "this must be run on Arch Linux"
BUILD_USER="${SUDO_USER:-}"
[[ -n "$BUILD_USER" && "$BUILD_USER" != root ]] || die "run via sudo from a normal user (makepkg can't run as root)"

echo "==> Installing build tools"
pacman -Syu --needed --noconfirm archiso base-devel git curl python

mkdir -p "$WORK" "$OUT" "$LOCALREPO"
chown "$BUILD_USER": "$WORK" "$LOCALREPO"

echo "==> Building AUR packages: ${AUR_PKGS[*]}"
for pkg in "${AUR_PKGS[@]}"; do
  # calamares needs ckbcomp installed on the build machine
  if [[ $pkg == calamares ]]; then
    pacman -U --noconfirm --needed "$LOCALREPO"/ckbcomp-*.pkg.tar.zst
  fi
  if compgen -G "$LOCALREPO/${pkg}-[0-9]*.pkg.tar.zst" >/dev/null; then
    echo "    $pkg already built, skipping"; continue
  fi
  sudo -u "$BUILD_USER" bash -c "
    set -e
    cd '$WORK'
    rm -rf 'aur-$pkg'
    git clone --depth 1 'https://aur.archlinux.org/$pkg.git' 'aur-$pkg'
    cd 'aur-$pkg'
    makepkg -s --noconfirm --needed
    cp ./*.pkg.tar.zst '$LOCALREPO/'
  "
done
repo-add -q "$LOCALREPO/solaire-local.db.tar.gz" "$LOCALREPO"/*.pkg.tar.zst

echo "==> Preparing archiso profile (releng base + SolaireOS overlay)"
rm -rf "$PROFILE"
cp -r /usr/share/archiso/configs/releng "$PROFILE"
cp -rT "$HERE/profile/airootfs" "$PROFILE/airootfs"

# Gaming add-ons downloaded at build time (Discord bridge, Decky Loader, ProtonDB Badges)
bash "$HERE/tools/fetch-vendor.sh" "$PROFILE/airootfs/usr/share/solaire/vendor"

# Package list: releng's + ours, de-duplicated
cat "$HERE/profile/packages.solaire" >> "$PROFILE/packages.x86_64"
grep -v '^\s*#' "$PROFILE/packages.x86_64" | sed '/^\s*$/d' | sort -u > "$PROFILE/packages.tmp"
mv "$PROFILE/packages.tmp" "$PROFILE/packages.x86_64"

# Build-time pacman.conf: multilib (Steam) + the local AUR repo
cp "$HERE/profile/airootfs/etc/pacman.conf" "$PROFILE/pacman.conf"
cat >> "$PROFILE/pacman.conf" <<EOF

[solaire-local]
SigLevel = Optional TrustAll
Server = file://$LOCALREPO
EOF

# Identity + permissions for our scripts
sed -i \
  -e 's/^iso_name=.*/iso_name="solaireos"/' \
  -e 's/^iso_label=.*/iso_label="SOLAIRE_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"/' \
  -e 's/^iso_publisher=.*/iso_publisher="SolaireOS"/' \
  -e 's/^iso_application=.*/iso_application="SolaireOS 1.0 installer"/' \
  -e 's/^iso_version=.*/iso_version="1.0-$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"/' \
  "$PROFILE/profiledef.sh"
cat "$HERE/profile/profiledef.append" >> "$PROFILE/profiledef.sh"

# Boot menu titles
grep -rl 'Arch Linux' "$PROFILE"/{grub,syslinux,efiboot} 2>/dev/null \
  | xargs -r sed -i 's/Arch Linux install medium/SolaireOS 1.0 installer/g; s/Arch Linux/SolaireOS/g'

echo "==> Building ISO (this takes a while)"
mkarchiso -v -w "$WORK/mkarchiso" -o "$OUT" "$PROFILE"
chown -R "$BUILD_USER": "$OUT"
echo "==> Done:"; ls -lh "$OUT"/*.iso
