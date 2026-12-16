NetSim Lab 8.2.0 — desktop app
================================

NetSim Lab is a network simulator: drag real router, switch, firewall, AP and
host models onto the canvas, cable them, configure them through real-style
CLIs (Cisco IOS, NX-OS, Juniper, MikroTik, pfSense, FortiOS, Windows, Linux,
macOS), and watch every frame hop by hop. This package runs it in its own
desktop window on your computer. It needs no server and no Internet.

INSTALL — Kali / Debian / Ubuntu (no sudo)
  cd ~/Downloads && unzip -o NetSim-Desktop.zip && cd NetSim-Desktop && ./install-kali.sh --run
  - Installs to ~/.local/share/netsim-lab/ and adds "NetSim Lab" to the app menu
    and the command  netsim-lab
  - First install downloads PySide6 + Qt WebEngine (about 300 MB) into a private
    environment. If that isn't possible, NetSim Lab opens in a Chromium app window
    instead. If it prints an "apt install" line, run it once and start again.
  - Uninstall: ./install-kali.sh --uninstall   (add --purge to delete your networks too)

INSTALL — Windows 10/11 (no admin)
  Unzip, then double-click Install-NetSim.bat. It needs Python 3.9+ (python.org or
  "winget install Python.Python.3.12"). It creates Start menu and desktop shortcuts.

UPDATE
  See UPDATE.txt. Short version: unzip the newer zip and run ./update-kali.sh
  (Windows: Update-NetSim.bat). Your networks and settings are kept and the old
  program files are backed up first.

RUN WITHOUT INSTALLING
  Kali: ./run-linux.sh      Windows: run-windows.bat

WHERE THINGS ARE
  Your data (saved networks, library, settings): ~/.local/share/netsim-lab/data/
    state.json holds everything the app saves; state.json.bak is the previous copy.
    networks/ is the default folder for File → Save network as file.
  Windows: %APPDATA%\NetSim Lab\

WINDOW MENUS
  File        New, Open network file (Ctrl+O), Save network as file (Ctrl+Shift+S),
              Save/Open in the built-in library, Example networks, Open data folder
  Tools       Net Tools workbench (Ctrl+Shift+T) and each tool directly, Mini
              desktops (Ctrl+Shift+M), Validate,
              Speed test, Device catalog
  Simulation  Design (Ctrl+1) / Simulation (Ctrl+2), advance the clock 5 minutes
  View        Zoom, Device icon size, Fit to window (Ctrl+F), Full screen (F11), Reload (F5)
  Help        Help & legend (F1), Keyboard shortcuts, About

ICON SIZE
  Device icons start at 70% of the old size. Change them with the "Icon size" bar at
  the bottom-left of the map (S / M / L / XL, slider 40%-150%, ↺ = default), the same
  control in the Devices palette, View -> Device icon size, or Ctrl+Shift+- / Ctrl+Shift+=.
  The choice is remembered and is not stored inside your saved networks.

MINI DESKTOPS (double-click a PC/laptop/server, or Ctrl+Shift+M)
  Each host gets its own floating desktop window over the map; open several at
  once. Drag by the title bar, resize from the corner, — minimizes to the dock at
  the bottom of the map, ▢ or double-click the title maximizes, ✕ closes.
  Windows: Command Prompt and PowerShell on the taskbar; Settings → Network &
  internet (or 🪟 Adapter IPv4 properties) to set IP / mask / gateway / DNS.
  Linux: terminal (sudo for changes), Settings → Network for the same fields.
  Examples:
    netsh interface ip set address "Ethernet" static 10.10.10.50 255.255.255.0 10.10.10.1
    netsh interface ip set dns "Ethernet" static 8.8.8.8
    New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 10.10.10.61 -PrefixLength 24 -DefaultGateway 10.10.10.1
    sudo ip addr add 10.10.20.77/24 dev enp0s31f6 ; sudo ip route add default via 10.10.20.1
    sudo nmcli con mod <name> ipv4.addresses 10.10.20.30/24 ipv4.gateway 10.10.20.1 ipv4.method manual ; sudo nmcli con up <name>

NET TOOLS (Ctrl+Shift+T, or right-click a device → Net Tools)
  Live network: Packet path, Route lookup, ACL tester, ARP & MAC tables,
                VLANs & trunks, DHCP (DORA), DNS lookup, NAT / PAT table, Interfaces
  Address math: Subnet / CIDR, VLSM planner, Route summary, Range → wildcard,
                IPv6 (+EUI-64), MAC address
  Reference:    Bandwidth & transfer, Ports & protocols
  Every tool has a "How it works" panel that walks through the idea one step at a time.

COLLABORATE (👥 Collaborate, File → Collaborate, Ctrl+Shift+L)
  Work on one network with a friend; everyone sees every change live.
  Host (needs this desktop app):
    1. Collaborate → Host. Type your name, pick who can join:
         My network and Tailscale  = computers on your Wi-Fi/LAN or your tailnet
         Only this computer        = a second window or browser on this PC
    2. Start sharing. Give your friend the join code and one address:
         Same Wi-Fi / LAN   http://<your LAN IP>:47110/
         Tailscale          http://<your 100.x.y.z>:47110/
  Friend:
    - In NetSim Lab: Collaborate → Join, paste the address and the code.
      Tick "Add my network to theirs" to bring their own network along.
    - Without NetSim Lab: open the address in Chrome, Edge or Firefox, type a
      name and the code.
  Try it alone: host with "Only this computer", then open http://127.0.0.1:47110/
  in a browser on the same PC and type the code. That is a second person.
  Live updates: adds, moves, cables, deletes and settings reach everyone in about
  0.25 s. The 👥 Live tab shows who is here, what each person is working on, the
  activity feed, and networks people sent (Add next to ours / Open instead).
  Send a network: Collaborate → Send a network. Offline, use Export to save a
  .json and "Add a friend's network file" on the other side.
  Safety: off until you start it; every request needs the join code; it stays on
  your LAN / tailnet; no router port forwarding, nothing on the internet. Windows
  asks once to allow NetSim Lab through the firewall: allow Private networks only.
  Stop sharing in the Collaborate window or the Live tab (closing the app stops it too).

AI HELPER
  The 🤖 AI Helper uses Ollama on this computer (http://127.0.0.1:11434) if it's
  running. Any installed model can be picked. Without Ollama, everything else works.
  Change with NETSIM_OLLAMA_URL / NETSIM_AI_MODEL environment variables.

LIMITS
  Everything is simulated in software. No real packets are sent and no real
  devices are touched. Performance numbers are estimates.
  Live sessions: up to 8 people; when two people edit the same device at the
  same moment the later edit wins (different devices merge fine). Friends must
  reach your computer directly (same LAN or tailnet); there is no internet relay.
  The session lives while the host's app is open; each person keeps a copy.

NEW IN 8.2.0 - FLOWSCOPE EVENTS
  NetSim Lab now writes metadata-only activity events for FlowScope (same pattern as Bulwark):
    Linux    ~/.local/share/netsim-lab/data/flowscope-events.jsonl
    Windows  %APPDATA%\NetSim Lab\flowscope-events.jsonl
  Live sessions started / stopped (port, local or network), people joining (name and address), wrong join codes and
  addresses blocked after 8 wrong codes, networks sent (device and link counts), saves (at most one per 5 minutes) and
  local-AI requests (model only). Never join codes, network files or prompt text. FlowScope Desktop 1.11+ shows them in
  SIEM (sourcetype=netsim); FlowScope Network Analyzer 1.5+ under App Events. Off: set FLOWSCOPE_EVENTS_OFF=1.
