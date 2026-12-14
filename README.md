# NetSim Lab

**A browser-based networking simulator with real-world behavior.** Devices start unconfigured, so IP addresses, masks, gateways, VLANs and routes have to be set correctly before traffic flows. Built with vanilla JavaScript and SVG: no build step, works offline.

![Design view](screenshots/01-design-lab1-built.png)

## Features

- **Real device catalog.** Routers, L2/L3 switches, firewalls, access points, servers, laptops and phones with real ports, PoE budgets, OUIs and performance figures.
- **Simulated operating systems.** Windows, Linux, macOS, Cisco IOS, Juniper, MikroTik and pfSense-style shells with real-looking commands, without running real systems behind them.
- **Validation.** "Validate my network" finds duplicate IPs, subnet mismatches, VLAN and trunk mistakes, missing routes and more, and explains the fix.
- **Packet simulation.** Animated packets with per-hop detail, ARP, ICMP, TCP/UDP, NAT, ACLs, DHCP, DNS and routing, plus iperf3-style throughput and link utilization.
- **Guided labs and prebuilt example networks**, including data center, home and branch-office designs, and a company IT-mode view.
- **Security scenarios.** A controlled attack-and-defend sandbox that never leaves the browser.
- **Local AI helper (optional).** Explains topologies and traces using an Ollama model running on your own machine; nothing leaves the network.
- **Realistic visuals.** Per-model SVG front panels with live port LEDs and smooth cabling.

![CLI](screenshots/03-cli-router.png)
![Packet simulation](screenshots/04-simulation-packet-animation.png)
![Data center](screenshots/v2-datacenter-10g.png)

## Run it

~~~bash
python3 server.py        # static site plus the optional AI proxy, default 127.0.0.1:8110
# or simply serve app/ with any static server:  python3 -m http.server -d app 8110
node tests/engine.test.js
~~~

Optional AI helper environment: `NETSIM_OLLAMA_URL`, `NETSIM_AI_MODEL`, `NETSIM_AI_MODELS`.

## Source code

The source code in this repository is encrypted with [git-crypt](https://github.com/AGWA/git-crypt) so it cannot be copied or misused.
The README, documentation, screenshots and user-facing install scripts stay readable.
Access to the source is available on request: open an issue or contact the repository owner [@lildonny901](https://github.com/lildonny901).
Once you have a key file: `git clone <repo-url> && cd <repo> && git-crypt unlock /path/to/key`.

## License

Copyright (c) 2026 Donny Buford. All rights reserved. See [LICENSE](LICENSE).
