# Shared by install-kali.sh and update-kali.sh. Never runs sudo.
APP_ID="netsim-lab"
APP_NAME="NetSim Lab"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
BASE="$DATA_HOME/$APP_ID"
PROG="$BASE/program"
VENV="$BASE/venv"
DATA="$BASE/data"
BACKUPS="$BASE/backups"
BIN="$HOME/.local/bin"
LAUNCHER="$BIN/$APP_ID"
DESKTOP_FILE="$DATA_HOME/applications/$APP_ID.desktop"
ICON_PNG="$DATA_HOME/icons/hicolor/256x256/apps/$APP_ID.png"
ICON_SVG="$DATA_HOME/icons/hicolor/scalable/apps/$APP_ID.svg"

c_ok=$'\e[32m'; c_warn=$'\e[33m'; c_err=$'\e[31m'; c_dim=$'\e[2m'; c_off=$'\e[0m'
say()  { printf '%s==>%s %s\n' "$c_ok" "$c_off" "$*"; }
warn() { printf '%s[!]%s %s\n' "$c_warn" "$c_off" "$*"; }
die()  { printf '%s[x]%s %s\n' "$c_err" "$c_off" "$*"; exit 1; }

not_root() { [ "$(id -u)" != "0" ] || die "Run this as your normal user (for example youruser), not root or sudo. It installs into your home folder."; }
src_ok() { [ -d "$SRC/netsim_desktop" ] && [ -f "$SRC/web/index.html" ] && [ -f "$SRC/VERSION" ] || die "Run this from the unzipped NetSim-Desktop folder (netsim_desktop/ and web/ must be next to it)."; }
installed_version() { cat "$PROG/VERSION" 2>/dev/null || echo ""; }
package_version() { cat "$SRC/VERSION"; }
newer_or_same() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1)" = "$2" ]; }   # true if $2 >= $1

find_python() {
  PY="$(command -v python3 || true)"
  [ -n "$PY" ] || die "python3 not found. Run:  sudo apt install -y python3 python3-venv   then run this again."
  "$PY" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' || die "Python 3.9 or newer is needed."
}

copy_program() {   # $1 = destination folder
  mkdir -p "$1"
  cp -a "$SRC/netsim_desktop" "$SRC/web" "$SRC/icons" "$SRC/VERSION" "$SRC/requirements.txt" "$1/"
  find "$1" -name '__pycache__' -type d -prune -exec rm -rf {} + 2>/dev/null || true
}

venv_python() { if [ -x "$VENV/bin/python" ]; then echo "$VENV/bin/python"; else command -v python3; fi; }

ensure_venv() {   # creates the venv and installs Qt WebEngine (PySide6) unless --browser-mode
  if [ ! -x "$VENV/bin/python" ]; then
    say "Creating a private Python environment in $VENV"
    "$PY" -m venv "$VENV" 2>/dev/null || { warn "python3-venv is missing. Run:  sudo apt install -y python3-venv   (or re-run with --browser-mode)"; return 1; }
  fi
  if [ "${BROWSER_MODE:-0}" = "1" ]; then return 0; fi
  if "$VENV/bin/python" -c 'import PySide6.QtWebEngineWidgets' 2>/dev/null && [ "${FORCE_PIP:-0}" != "1" ]; then return 0; fi
  say "Installing the desktop window engine (PySide6 + Qt WebEngine, about 300 MB, one time only)"
  "$VENV/bin/python" -m pip install --upgrade --quiet pip >/dev/null 2>&1 || true
  if ! "$VENV/bin/python" -m pip install --quiet -r "$PROG/requirements.txt"; then
    warn "Could not install PySide6 (offline?). NetSim Lab will open in a Chromium/Edge app window instead. Run update-kali.sh again later to get the built-in window."
    return 0
  fi
}

link_program() {   # makes the venv see the program folder (no PYTHONPATH needed)
  local sp
  sp="$("$VENV/bin/python" -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])' 2>/dev/null || true)"
  [ -n "$sp" ] && echo "$PROG" > "$sp/netsim-lab.pth"
}

check_qt_libs() {
  "$(venv_python)" -c 'import PySide6.QtWebEngineWidgets' 2>/dev/null || return 0
  command -v dpkg-query >/dev/null 2>&1 || return 0
  local need=() pair pkg
  for pair in libxcb-cursor0 libxkbcommon-x11-0 libxcb-icccm4 libxcb-keysyms1 libxcb-image0 libxcb-render-util0 libxcb-shape0 libegl1 libgl1 libnss3 libxcomposite1 libxdamage1 libxrandr2 libxtst6 libxkbfile1; do
    pkg="$pair"; dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" || need+=("$pkg")
  done
  if dpkg-query -W -f='${Status}' libasound2t64 2>/dev/null | grep -q "install ok installed" || dpkg-query -W -f='${Status}' libasound2 2>/dev/null | grep -q "install ok installed"; then :; else need+=("libasound2t64"); fi
  if [ ${#need[@]} -gt 0 ]; then
    warn "The built-in window needs a few system libraries that aren't installed. Run this once (it needs your password):"
    echo "    sudo apt install -y ${need[*]}"
    echo "  Until then NetSim Lab falls back to a Chromium/Edge app window automatically."
  fi
}

write_launcher() {
  mkdir -p "$BIN" "$(dirname "$DESKTOP_FILE")" "$(dirname "$ICON_PNG")" "$(dirname "$ICON_SVG")"
  cat > "$LAUNCHER" <<EOF
#!/usr/bin/env bash
# NetSim Lab launcher (installed by install-kali.sh)
PY="$VENV/bin/python"; [ -x "\$PY" ] || PY="\$(command -v python3)"
cd "$PROG" || exit 1
exec env PYTHONPATH="$PROG" "\$PY" -m netsim_desktop "\$@"
EOF
  chmod +x "$LAUNCHER"
  cp -f "$PROG/icons/netsim-lab.png" "$ICON_PNG"; cp -f "$PROG/icons/netsim-lab.svg" "$ICON_SVG"
  cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Type=Application
Name=NetSim Lab
GenericName=Network Simulator
Comment=Build, configure and troubleshoot networks with real device models
Exec=$LAUNCHER %f
Icon=$APP_ID
Terminal=false
Categories=Network;Development;
Keywords=network;simulator;cisco;subnet;vlan;routing;
MimeType=application/json;
StartupWMClass=NetSim Lab
EOF
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$DATA_HOME/applications" >/dev/null 2>&1 || true
  command -v gtk-update-icon-cache >/dev/null 2>&1 && gtk-update-icon-cache -q -t "$DATA_HOME/icons/hicolor" >/dev/null 2>&1 || true
  for k in kbuildsycoca6 kbuildsycoca5; do command -v "$k" >/dev/null 2>&1 && { "$k" >/dev/null 2>&1 || true; break; }; done
  case ":$PATH:" in *":$BIN:"*) ;; *) warn "$BIN is not on your PATH. Start NetSim Lab from the app menu, or run: $LAUNCHER";; esac
}

self_check() {   # prints the installed version as the program reports it
  PYTHONPATH="$PROG" "$(venv_python)" -m netsim_desktop --version 2>/dev/null
}

window_mode() {
  if "$(venv_python)" -c 'import PySide6.QtWebEngineWidgets' 2>/dev/null; then echo "built-in desktop window (Qt WebEngine)"; else echo "Chromium/Edge app window (built-in window engine not installed)"; fi
}
