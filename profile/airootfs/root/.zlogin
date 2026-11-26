# SolaireOS live medium: run Arch's automated boot script, then start the
# full-screen installer on the first console (no desktop, to keep it light).
~/.automated_script.sh

if [[ "$(tty)" == /dev/tty1 && -z "${SOLAIRE_NO_INSTALLER:-}" ]]; then
  exec /usr/local/bin/solaire-live-installer
fi
