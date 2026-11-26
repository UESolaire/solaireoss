#!/usr/bin/env bash
# Sets up Decky Loader (plugin loader for Steam's Game Mode UI) with the
# ProtonDB Badges plugin for one user, from files bundled in the ISO.
#   sudo /usr/lib/solaire/install-decky.sh [username]
# Without bundled files it falls back to Decky's official online installer.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run as root" >&2; exit 1; }
USER_NAME="${1:-$(getent passwd 1000 | cut -d: -f1)}"
[[ -n $USER_NAME ]] || { echo "no user found" >&2; exit 1; }
HOME_DIR="$(getent passwd "$USER_NAME" | cut -d: -f6)"
GROUP="$(id -gn "$USER_NAME")"
VENDOR=/usr/share/solaire/vendor
HB="$HOME_DIR/homebrew"

if [[ ! -f $VENDOR/PluginLoader ]]; then
  echo "Bundled Decky Loader not found; using the official installer (needs internet)"
  curl -fsSL https://github.com/SteamDeckHomebrew/decky-installer/releases/latest/download/install_release.sh | sh
  exit $?
fi

install -d -o "$USER_NAME" -g "$GROUP" "$HB" "$HB/services" "$HB/plugins" "$HB/settings" "$HB/data" "$HB/logs" "$HB/themes"
install -m 755 "$VENDOR/PluginLoader" "$HB/services/PluginLoader"
echo "SolaireOS bundled" > "$HB/services/.loader.version"

if [[ ! -f $VENDOR/protondb-badges.zip ]]; then
  # Not bundled: try the Decky plugin store directly
  hash="$(curl -fsSL --retry 2 https://plugins.deckbrew.xyz/plugins 2>/dev/null | python3 -c '
import json, sys
for p in json.load(sys.stdin):
    if p.get("name", "").lower() == "protondb badges" and p.get("versions"):
        print(p["versions"][0]["hash"]); break
' 2>/dev/null || true)"
  if [[ -n $hash ]]; then
    curl -fsSL -o /tmp/protondb-badges.zip "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/$hash.zip" \
      && VENDOR=/tmp && echo "Downloaded ProtonDB Badges"
  fi
fi
if [[ -f $VENDOR/protondb-badges.zip ]]; then
  if command -v unzip >/dev/null; then
    unzip -oq "$VENDOR/protondb-badges.zip" -d "$HB/plugins"
  else
    bsdtar -xf "$VENDOR/protondb-badges.zip" -C "$HB/plugins"
  fi
fi
chown -R "$USER_NAME:$GROUP" "$HB"

# Steam must expose its UI debugging port for Decky to attach
for d in "$HOME_DIR/.local/share/Steam" "$HOME_DIR/.steam/steam"; do
  install -d -o "$USER_NAME" -g "$GROUP" "$d"
  touch "$d/.cef-enable-remote-debugging" && chown "$USER_NAME:$GROUP" "$d/.cef-enable-remote-debugging"
done

cat > /etc/systemd/system/plugin_loader.service <<EOF
[Unit]
Description=Decky Loader (Steam Game Mode plugins)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
Restart=always
ExecStart=$HB/services/PluginLoader
WorkingDirectory=$HB/services
KillSignal=SIGKILL
Environment=PLUGIN_PATH=$HB/plugins
Environment=LOG_LEVEL=INFO

[Install]
WantedBy=multi-user.target
EOF
systemctl enable plugin_loader.service
echo "Decky Loader set up for $USER_NAME"
