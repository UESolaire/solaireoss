# shellcheck shell=sh
# SolaireOS: Discord activity ("Playing …") for Windows games running through
# Proton. Proton starts the bridge next to each game; the bridge forwards the
# game's Discord messages to the Discord app. Native Linux games don't need it.
# Turn off in Game Mode Settings (or set DISCORD_BRIDGE=0 in
# ~/.config/solaire/gamemode.conf).
_solaire_bridge="${XDG_DATA_HOME:-$HOME/.local/share}/solaire/winediscordipcbridge.exe"
_solaire_conf="${XDG_CONFIG_HOME:-$HOME/.config}/solaire/gamemode.conf"
if [ -f /usr/share/solaire/vendor/winediscordipcbridge.exe ] \
   && ! grep -qs '^DISCORD_BRIDGE=0' "$_solaire_conf"; then
  export PROTON_REMOTE_DEBUG_CMD="$_solaire_bridge"
  export PRESSURE_VESSEL_FILESYSTEMS_RW="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/discord-ipc-0${PRESSURE_VESSEL_FILESYSTEMS_RW:+:$PRESSURE_VESSEL_FILESYSTEMS_RW}"
fi
unset _solaire_bridge _solaire_conf
