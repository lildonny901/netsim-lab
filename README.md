# NetSim Lab

**A network simulator with real-world behavior, now as a desktop app.** Devices start unconfigured, so IP addresses, masks, gateways, VLANs and routes have to be set correctly before traffic flows. NetSim Lab runs in its own window on Windows 10/11, Kali, Debian and Ubuntu. It needs no server and no Internet, and nothing it does sends a real packet.

![Mini desktops: a Windows PC and an Ubuntu PC side by side](screenshots/10-mini-desktops-windows-and-linux.png)

## What's new in 8.2.0

- **Collaborate live.** Work on one network together with a friend. The host starts sharing and gets a join code; the friend joins from NetSim Lab or from Chrome, Edge or Firefox. Adding, moving, cabling and changing devices shows up for everyone in about a quarter second, and a Live tab shows who is connected and what they changed. Sharing is off until the host starts it, needs the join code (8 wrong codes = 1 minute lockout), stays on your LAN or tailnet and never opens router ports.
- **Send a network.** Put your network in everyone's Live tab, or add it next to the shared one so the two can be cabled together.
- **FlowScope events.** NetSim Lab writes metadata-only activity events (sessions started and stopped, joins, wrong join codes, blocked addresses, saves) to flowscope-events.jsonl. FlowScope Desktop 1.11+ shows them in its SIEM and FlowScope Network Analyzer 1.5+ under App Events. Join codes, network files and prompts are never written. Off: FLOWSCOPE_EVENTS_OFF=1.

## Earlier in 8.1.x

- **Desktop app.** NetSim Lab opens in its own native window with a File / Tools / Simulation / View menu, full screen, keyboard shortcuts, a Start-menu or app-menu launcher, and saved networks that survive updates.
- **Net Tools workbench.** Packet path tracer, route lookup (longest prefix match), ACL tester, ARP and MAC aging, DHCP DORA walkthrough, VLSM planner and NAT table, all working on the network you built.
- **Mini desktops.** Double-click any PC, laptop or server to open a small floating desktop for that machine: a Windows 11 desktop with Command Prompt and PowerShell, or an Ubuntu desktop with a terminal. Open several side by side, move, resize, minimize, maximize or make one full screen.
- **Full screen mini desktops.** Each mini desktop has a Full screen button on its title bar. It fills the whole screen, and Esc or the same button returns it to its previous size.
- **Real commands that change the machine.** Windows: `ipconfig /all`, `netsh interface ip set address`, `New-NetIPAddress`, `ping`, `tracert`. Linux: `ip a`, `ip addr add`, `ip route`, `nmcli`, `ping`, `traceroute`. Setting an IP, gateway or DNS from the command line really changes the simulated machine, so a ping succeeds or fails for the real reason: a wrong mask, a missing gateway, a downed link.
- **One-step updater.** The same zip is also the update package: it backs up the program files, keeps your saved networks, self-checks the new version and rolls back automatically if it will not start.

![Windows ipconfig in a mini desktop](screenshots/11-mini-windows-ipconfig-all.png)
![Linux ip a in a mini desktop](screenshots/12-mini-linux-ip-a.png)
![Setting an IP address from the command line](screenshots/13-mini-set-ip-command-line.png)
![Ping succeeds after the change](screenshots/14-mini-ping-after-change.png)
![Ping fails because the gateway is missing](screenshots/15-mini-ping-fails-no-gateway.png)
![Windows Command Prompt in a full screen mini desktop](screenshots/16-mini-fullscreen-windows-cmd.png)
![Ubuntu terminal in a full screen mini desktop](screenshots/17-mini-fullscreen-linux-terminal.png)

## Features

- **Real device catalog.** Routers, L2/L3 switches, firewalls, access points, servers, laptops and phones with real ports, PoE budgets, OUIs and performance figures.
- **Simulated operating systems.** Windows, Linux, macOS, Cisco IOS, Juniper, MikroTik and pfSense-style shells with real-looking commands, without running real systems behind them.
- **Validation.** "Validate my network" finds duplicate IPs, subnet mismatches, VLAN and trunk mistakes, missing routes and more, and explains the fix.
- **Packet simulation.** Animated packets with per-hop detail, ARP, ICMP, TCP/UDP, NAT, ACLs, DHCP, DNS and routing, plus iperf3-style throughput and link utilization.
- **Guided labs and prebuilt example networks**, including data center, home and branch-office designs, and a company IT-mode view.
- **Security scenarios.** A controlled attack-and-defend sandbox that never leaves the app.
- **Local AI helper (optional).** Explains topologies and traces using an Ollama model running on your own machine; nothing leaves the network.

![Net Tools packet path](screenshots/02-desktop-net-tools-packet-path.png)

## Install

The desktop package is not attached here, because that zip contains readable source code. The source in this repository stays encrypted with git-crypt. The install and update scripts below are the ones that ship inside the package.

| Platform | Steps |
|---|---|
| Kali / Debian / Ubuntu | `unzip NetSim-Desktop.zip && cd NetSim-Desktop && ./install-kali.sh --run` (user-local, no sudo) |
| Windows 10/11 | Unzip, then double-click `Install-NetSim.bat` (needs Python 3.9+, no administrator rights) |
| Run without installing | `./run-linux.sh` or `run-windows.bat` |

To update, unzip the newer package and run `./update-kali.sh` (Windows: `Update-NetSim.bat`). Add `--rollback` to go back to the previous version. See [desktop/UPDATE.txt](desktop/UPDATE.txt) and [desktop/README.txt](desktop/README.txt).

## Source code

The source code in this repository is encrypted with [git-crypt](https://github.com/AGWA/git-crypt) so it cannot be copied or misused.
The README, documentation, screenshots and user-facing install and update scripts stay readable.
Access to the source is available on request: open an issue or contact the repository owner [@lildonny901](https://github.com/lildonny901).
Once you have a key file: `git clone <repo-url> && cd <repo> && git-crypt unlock /path/to/key`.

## License

Copyright (c) 2026 Donny Buford. All rights reserved. See [LICENSE](LICENSE).
