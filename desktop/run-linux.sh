#!/usr/bin/env bash
# Run NetSim Lab straight from this folder without installing (uses the installed window engine if there is one).
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PY="${XDG_DATA_HOME:-$HOME/.local/share}/netsim-lab/venv/bin/python"; [ -x "$PY" ] || PY="$(command -v python3)"
cd "$SRC" && exec env PYTHONPATH="$SRC" "$PY" -m netsim_desktop "$@"
