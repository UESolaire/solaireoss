#!/usr/bin/env bash
# Downloads third-party gaming add-ons into the ISO at build time:
#   * wine-discord-ipc-bridge  (Discord activity for Windows games via Proton)
#   * Decky Loader             (plugin loader for Steam's Game Mode UI)
#   * ProtonDB Badges plugin   (ProtonDB rating on every game page)
# Anything that fails to download is skipped with a warning; the ISO still
# builds, and the missing piece can be installed later from inside SolaireOS.
# Usage: tools/fetch-vendor.sh <destination dir>
set -uo pipefail
DEST="${1:?destination dir}"
mkdir -p "$DEST"
warn() { echo "  warning: $*" >&2; }
get() { curl -fsSL --retry 3 --connect-timeout 20 -o "$2" "$1"; }

latest_asset() { # repo  name-regex  -> download URL of the newest matching release asset
  curl -fsSL --retry 3 "https://api.github.com/repos/$1/releases/latest" \
    | python3 -c '
import json, re, sys
rx = re.compile(sys.argv[1])
for a in json.load(sys.stdin).get("assets", []):
    if rx.search(a["name"]):
        print(a["browser_download_url"]); break
' "$2"
}

echo "==> Discord IPC bridge (wine-discord-ipc-bridge)"
url="$(latest_asset 0e4ef622/wine-discord-ipc-bridge '^winediscordipcbridge\.exe$')"
url="${url:-https://github.com/0e4ef622/wine-discord-ipc-bridge/releases/latest/download/winediscordipcbridge.exe}"
get "$url" "$DEST/winediscordipcbridge.exe" || warn "Discord bridge not downloaded"

echo "==> Decky Loader"
url="$(latest_asset SteamDeckHomebrew/decky-loader '^PluginLoader$')"
url="${url:-https://github.com/SteamDeckHomebrew/decky-loader/releases/latest/download/PluginLoader}"
if get "$url" "$DEST/PluginLoader"; then chmod 755 "$DEST/PluginLoader"; else warn "Decky Loader not downloaded"; fi

echo "==> ProtonDB Badges (from the Decky plugin store)"
hash="$(curl -fsSL --retry 3 https://plugins.deckbrew.xyz/plugins | python3 -c '
import json, sys
for p in json.load(sys.stdin):
    if p.get("name", "").lower() == "protondb badges" and p.get("versions"):
        print(p["versions"][0]["hash"]); break
' 2>/dev/null)"
if [[ -n $hash ]] && get "https://cdn.tzatzikiweeb.moe/file/steam-deck-homebrew/versions/$hash.zip" "$DEST/protondb-badges.zip"; then
  :
else
  warn "ProtonDB Badges not downloaded (install it from the Decky store in Game Mode: one click)"
fi
ls -la "$DEST"
exit 0
