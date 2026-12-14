# FlowScope Network Analyzer

**See exactly how data flows through your network.** FlowScope maps every device on your LAN and tailnet, shows hop by hop how traffic leaves your network (including every NAT layer), watches live flows in real time, and ranks problems per device with a suggested fix. It runs entirely user-local with no root, as a small Python service with a web UI.

![Overview](screenshots/dashboard.png)

## Features

- **Overview.** Live KPI tiles and charts over Server-Sent Events: issues by severity, interface throughput, latency, jitter, packet loss, DNS response times, top talkers, protocol and port mix.
- **Device Map.** Interactive topology with devices grouped behind their router and NAT layer, Tailscale peers drawn as tunnels, and a **live trace** mode that animates every active flow along its path. Drag, lock, auto-layout and group devices into zones.
- **Data Path.** Hop-by-hop MTR stats from the server to the internet with RTT and loss per hop, NAT badges and a plain-language guide to each layer.
- **Issues and spikes.** Offline devices, loss, latency, jitter, DNS failures, lost services, IP and MAC changes, triple NAT, subnet overlap, DERP relaying, traffic spikes against a learned baseline, each with a suggested fix.
- **Devices.** Fingerprinting (IEEE OUI vendor, services, hostname), uptime and latency history, per-device Task Manager with the FlowScope Agent, right-click actions (ping, traceroute, port check, rename, trust, watch, Wake-on-LAN with confirmation).
- **Traffic and Analysis.** Per-host and per-port traffic, protocol mix, top talkers, conversation matrix, DNS log, flow search and PCAP export. Optional packet capture.
- **Tracers.** Continuous multi-hop tracing with per-hop ASN and owner.
- **Threats.** Network-level detection of exposed services, scans and suspicious flows, with optional ClamAV scans through the agent.
- **Routers.** Inventory and guarded management (Cisco SSH, UPnP IGD, SNMP read) with plan, explicit confirmation, backup, rollback and audit log. Nothing changes automatically.
- **Data Tools and Data Explorer.** Ping, traceroute, DNS, TCP port check, HTTP/TLS check, CIDR, MAC vendor and ASN lookups; sortable tables with CSV/JSON export.
- **TriKey Live.** Metadata-only view of packets crossing a TriKey relay: layer breakdown, frame layout, counters and latency. No payload is ever stored or shown.

![Device map](screenshots/map.png)
![Data path](screenshots/path.png)
![Issues](screenshots/issues.png)
![Traffic](screenshots/traffic.png)
![Threats](screenshots/threats.png)

## Install (Linux, no sudo)

Requirements: Python 3.9+, ping, iproute2 (ss), dig; optional mtr, tracepath, tailscale.

~~~bash
./install.sh            # installs and starts a systemd --user service on 127.0.0.1:8113
./install.sh --run      # or run in the foreground
./install.sh --uninstall
~~~

Publish it privately on your tailnet with tailscale serve (HTTPS). Install the FlowScope Agent on other machines with agent/install-agent.sh or agent/install-agent.ps1 for per-device process and performance data. A native desktop client is available in the companion repository flowscope-desktop.

Screenshots in this repository were captured against a seeded test network with placeholder names and addresses.

## Source code

The source code in this repository is encrypted with [git-crypt](https://github.com/AGWA/git-crypt) so it cannot be copied or misused.
The README, documentation, screenshots and user-facing install scripts stay readable.
Access to the source is available on request: open an issue or contact the repository owner [@lildonny901](https://github.com/lildonny901).
Once you have a key file: `git clone <repo-url> && cd <repo> && git-crypt unlock /path/to/key`.

## License

Copyright (c) 2026 Buford. All rights reserved. See [LICENSE](LICENSE).
