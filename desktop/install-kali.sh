#!/usr/bin/env bash
# NetSim Lab desktop installer for Kali / Debian / Ubuntu (user level, no root, no sudo).
#   ./install-kali.sh                install (if it's already installed this runs the updater instead)
#   ./install-kali.sh --run          launch after installing
#   ./install-kali.sh --browser-mode skip the Qt window engine; use a Chromium app window
#   ./install-kali.sh --uninstall    remove the program (keeps your networks; add --purge to delete them too)
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SRC/lib/netsim-common.sh"
RUN=0; BROWSER_MODE=0; UNINSTALL=0; PURGE=0
for a in "$@"; do case "$a" in
  --run) RUN=1 ;; --browser-mode) BROWSER_MODE=1 ;; --uninstall) UNINSTALL=1 ;; --purge) PURGE=1 ;;
  -h|--help) sed -n '2,7p' "$0"; exit 0 ;; *) die "Unknown option: $a" ;; esac; done
not_root

if [ "$UNINSTALL" = "1" ]; then
  say "Removing $APP_NAME"
  rm -rf "$PROG" "$VENV" "$LAUNCHER" "$DESKTOP_FILE" "$ICON_PNG" "$ICON_SVG"
  if [ "$PURGE" = "1" ]; then rm -rf "$BASE"; say "Your saved networks and settings were deleted too."; else echo "${c_dim}Your networks and settings are kept in $DATA (use --uninstall --purge to delete them).${c_off}"; fi
  exit 0
fi

src_ok
if [ -n "$(installed_version)" ]; then
  say "$APP_NAME $(installed_version) is already installed — running the updater instead"
  args=(); [ "$RUN" = "1" ] && args+=(--run); [ "$BROWSER_MODE" = "1" ] && args+=(--browser-mode)
  exec bash "$SRC/update-kali.sh" "${args[@]}"
fi

NEW="$(package_version)"
say "Installing $APP_NAME $NEW for $(id -un)"
find_python
say "Using $("$PY" --version) at $PY"
mkdir -p "$BASE" "$DATA" "$BACKUPS"
copy_program "$PROG"
ensure_venv || BROWSER_MODE=1
[ -x "$VENV/bin/python" ] && link_program
write_launcher
check_qt_libs
GOT="$(self_check || true)"
[ "$GOT" = "$APP_NAME $NEW" ] || die "Self-check failed (got '$GOT'). Nothing else was changed; re-run this installer."
echo
say "Installed: $GOT"
echo "    Window:   $(window_mode)"
echo "    Program:  $PROG"
echo "    Your data (networks, settings): $DATA"
echo "    Start it: app menu → NetSim Lab, or run  netsim-lab"
echo "    Update later: unzip the newer NetSim-Desktop.zip and run  ./update-kali.sh"
[ "$RUN" = "1" ] && { nohup "$LAUNCHER" >/dev/null 2>&1 & disown || true; say "Launched."; }
exit 0
