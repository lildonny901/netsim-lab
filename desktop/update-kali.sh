#!/usr/bin/env bash
# NetSim Lab UPDATE PACKAGE for Kali / Debian / Ubuntu (user level, no sudo).
# Upgrades an installed copy in place from this folder:
#   1. checks the installed version and this package's version (no accidental downgrades)
#   2. backs up the current program files to ~/.local/share/netsim-lab/backups/
#   3. replaces the program files; your networks, settings and window engine are kept
#   4. runs a self-check and prints old → new version
#   ./update-kali.sh             update
#   ./update-kali.sh --force     allow reinstalling the same or an older version, or updating while the app is open
#   ./update-kali.sh --rollback  put the most recent backup back
#   ./update-kali.sh --run       launch after updating
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$SRC/lib/netsim-common.sh"
FORCE=0; ROLLBACK=0; RUN=0; BROWSER_MODE=0
for a in "$@"; do case "$a" in
  --force) FORCE=1 ;; --rollback) ROLLBACK=1 ;; --run) RUN=1 ;; --browser-mode) BROWSER_MODE=1 ;;
  -h|--help) sed -n '2,12p' "$0"; exit 0 ;; *) die "Unknown option: $a" ;; esac; done
not_root

if pgrep -u "$(id -u)" -f "netsim_desktop" >/dev/null 2>&1 && [ "$FORCE" != "1" ]; then
  die "NetSim Lab is open. Close it first (File → Quit) so your latest changes are saved, then run this again."
fi

if [ "$ROLLBACK" = "1" ]; then
  last="$(ls -1t "$BACKUPS"/program-*.tar.gz 2>/dev/null | head -1 || true)"
  [ -n "$last" ] || die "No backups found in $BACKUPS"
  OLD="$(installed_version)"
  say "Rolling back to $(basename "$last")"
  rm -rf "$PROG.rollback" && mkdir -p "$PROG.rollback"
  tar xzf "$last" -C "$PROG.rollback" --strip-components=1
  rm -rf "$PROG.old"; [ -d "$PROG" ] && mv "$PROG" "$PROG.old"; mv "$PROG.rollback" "$PROG"; rm -rf "$PROG.old"
  [ -x "$VENV/bin/python" ] && link_program
  say "Rolled back: $APP_NAME ${OLD:-?} → $(installed_version). Your data was not touched."
  exit 0
fi

src_ok
OLD="$(installed_version)"
NEW="$(package_version)"
if [ -z "$OLD" ]; then
  warn "No installed copy found — running a fresh install."
  exec bash "$SRC/install-kali.sh" $([ "$RUN" = "1" ] && echo --run)
fi
echo "    Installed version: $OLD"
echo "    Package version:   $NEW"
if [ "$OLD" = "$NEW" ] && [ "$FORCE" != "1" ]; then say "Already up to date ($NEW). Use --force to reinstall the same version."; exit 0; fi
if ! newer_or_same "$OLD" "$NEW" && [ "$FORCE" != "1" ]; then die "This package ($NEW) is older than what's installed ($OLD). Use --force to downgrade."; fi

find_python
mkdir -p "$BACKUPS" "$DATA"
STAMP="$(date +%Y%m%d-%H%M%S)"
BK="$BACKUPS/program-$OLD-$STAMP.tar.gz"
say "Backing up the current program files → $BK"
tar czf "$BK" -C "$BASE" program
[ -f "$DATA/state.json" ] && cp -f "$DATA/state.json" "$BACKUPS/state-$OLD-$STAMP.json"
ls -1t "$BACKUPS"/program-*.tar.gz 2>/dev/null | tail -n +6 | xargs -r rm -f       # keep the 5 newest
ls -1t "$BACKUPS"/state-*.json 2>/dev/null | tail -n +6 | xargs -r rm -f

OLDREQ="$(sha256sum "$PROG/requirements.txt" 2>/dev/null | cut -d' ' -f1 || true)"
say "Installing $NEW"
rm -rf "$PROG.new"; copy_program "$PROG.new"
rm -rf "$PROG.old"; mv "$PROG" "$PROG.old"; mv "$PROG.new" "$PROG"
NEWREQ="$(sha256sum "$PROG/requirements.txt" | cut -d' ' -f1)"
if [ "$OLDREQ" != "$NEWREQ" ] || [ ! -x "$VENV/bin/python" ] || ! "$VENV/bin/python" -c 'import PySide6.QtWebEngineWidgets' 2>/dev/null; then
  [ "$OLDREQ" != "$NEWREQ" ] && FORCE_PIP=1
  ensure_venv || true
fi
[ -x "$VENV/bin/python" ] && link_program
write_launcher
GOT="$(self_check || true)"
if [ "$GOT" != "$APP_NAME $NEW" ]; then
  warn "Self-check failed (got '$GOT'). Restoring $OLD…"
  rm -rf "$PROG"; mv "$PROG.old" "$PROG"
  die "Update undone; $APP_NAME $OLD is still installed. Backup kept at $BK"
fi
rm -rf "$PROG.old"
check_qt_libs
echo
say "Updated $APP_NAME: $OLD → $NEW"
echo "    Kept:     your networks and settings in $DATA"
echo "    Backup:   $BK   (undo with ./update-kali.sh --rollback)"
echo "    Window:   $(window_mode)"
[ "$RUN" = "1" ] && { nohup "$LAUNCHER" >/dev/null 2>&1 & disown || true; say "Launched."; }
exit 0
