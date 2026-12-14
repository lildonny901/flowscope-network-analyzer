# FlowScope Wireless Sensor

The wireless sensor feeds the **Wireless** view in FlowScope: access points, clients, Bluetooth / BLE devices and wireless alerts. Run it on any Linux machine with a Wi-Fi card (Kali, Debian, Ubuntu, Fedora). It is one Python file with no third-party dependencies.

It sends **metadata only**: MAC addresses, SSIDs, channels, security type, signal strength, probe-request SSIDs and frame counters. Payloads are never captured or sent. Reports go to `POST /api/agent/wireless` with the same agent token model as the FlowScope agent (Bearer token plus agent ID, tailnet only).

## 1. Create a token

FlowScope → **Wireless** → **Sensors** → *Add a wireless sensor* → **Create token**. The page shows the install command with your server, agent ID and token (the token is shown once).

## 2. Install (run it yourself with sudo)

Unzip the bundle on the sensor machine, then:

```bash
cd flowscope-wireless-sensor
sudo bash wireless-sensor-setup.sh --server https://YOUR-SERVER:8451 --agent-id AGENT_ID --token TOKEN
```

Add `--monitor` for monitor mode (clients, probe requests, data counters, deauthentication detection):

```bash
sudo bash wireless-sensor-setup.sh --server https://YOUR-SERVER:8451 --agent-id AGENT_ID --token TOKEN --monitor
```

Other options: `--iface wlan1` (pick the Wi-Fi interface), `--no-bluetooth`, `--status`, `--uninstall`.

What the script does:

| Step | Detail |
|---|---|
| Packages | installs `iw`, `tcpdump`, `bluez` only if missing |
| Files | `/opt/flowscope-sensor/flowscope_wireless_sensor.py`, `/etc/flowscope-sensor/config.json` (mode 0640, holds the token) |
| User | system user `flowscope-sensor` (no shell, no home), added to the `bluetooth` group |
| Service | `flowscope-wireless-sensor.service` with only `CAP_NET_ADMIN` and `CAP_NET_RAW`, `NoNewPrivileges`, `ProtectSystem=strict`, `ProtectHome` |
| Monitor mode | adds a separate monitor interface `fsmon0` on the same radio when the service starts and removes it when it stops. Your normal Wi-Fi connection stays up. |

## Modes

| Mode | Needs | Sees |
|---|---|---|
| managed (default) | nothing special | access points (SSID, hidden, BSSID, vendor, channel, band, security, signal), Bluetooth LE devices |
| monitor | a card that supports monitor mode | everything above plus clients, randomized-MAC flags, associated AP, probe requests, packet and byte counters, deauth / disassoc frames |

While the normal Wi-Fi interface is connected, most drivers keep the monitor interface on that connection's channel, so clients on other channels are not seen. The sensor detects this, stops hopping and keeps capturing on the current channel; managed scans still list access points on every channel.

## Check and troubleshoot

```bash
sudo bash wireless-sensor-setup.sh --status
journalctl -u flowscope-wireless-sensor -f
python3 flowscope_wireless_sensor.py --mode managed --once --dry-run      # one scan, printed, nothing sent
python3 flowscope_wireless_sensor.py --pcap capture.pcap --dry-run        # parse a recorded radiotap capture
```

## Remove

```bash
sudo bash wireless-sensor-setup.sh --uninstall
```

This stops the service, deletes the monitor interface, the files and the system user. Wi-Fi and Bluetooth settings are not changed.
