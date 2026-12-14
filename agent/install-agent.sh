#!/usr/bin/env bash
# FlowScope Agent installer for Linux (Kali, Fedora, Debian, Ubuntu, Raspberry Pi OS). User-level: no sudo.
#   ./install-agent.sh --server https://your-server.your-tailnet.ts.net:8451 --agent-id ag-xxxx --token XXXX
#   ./install-agent.sh --uninstall
set -euo pipefail
SERVER="" AID="" TOKEN="" UNINSTALL=0
while [ $# -gt 0 ]; do
  case "$1" in
    --server) SERVER="$2"; shift 2;;
    --agent-id) AID="$2"; shift 2;;
    --token) TOKEN="$2"; shift 2;;
    --uninstall) UNINSTALL=1; shift;;
    *) echo "unknown option $1"; exit 2;;
  esac
done
DEST="$HOME/.local/share/flowscope-agent"
UNIT="$HOME/.config/systemd/user/flowscope-agent.service"
if [ "$UNINSTALL" = 1 ]; then
  systemctl --user disable --now flowscope-agent.service 2>/dev/null || true
  rm -f "$UNIT"; systemctl --user daemon-reload 2>/dev/null || true
  (crontab -l 2>/dev/null | grep -v flowscope_agent.py) | crontab - 2>/dev/null || true
  rm -rf "$DEST" "$HOME/.config/flowscope-agent"
  echo "FlowScope Agent removed."; exit 0
fi
[ -n "$SERVER" ] && [ -n "$AID" ] && [ -n "$TOKEN" ] || { echo "usage: $0 --server URL --agent-id ID --token TOKEN"; exit 2; }
command -v python3 >/dev/null || { echo "python3 is required"; exit 1; }
HERE="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$DEST"
install -m 0755 "$HERE/flowscope_agent.py" "$DEST/flowscope_agent.py"
python3 "$DEST/flowscope_agent.py" --server "$SERVER" --agent-id "$AID" --token "$TOKEN" --once
python3 -c "import psutil" 2>/dev/null && echo "psutil found: detailed process data enabled." || echo "psutil not installed: using /proc (works fine; install python3-psutil for more detail)."
command -v clamscan >/dev/null && echo "ClamAV found: on-demand scans available." || echo "ClamAV not installed: scans run the heuristic checks only."
if systemctl --user show-environment >/dev/null 2>&1; then
  mkdir -p "$(dirname "$UNIT")"
  cat > "$UNIT" <<EOF
[Unit]
Description=FlowScope Agent (user-level device telemetry)
After=network-online.target

[Service]
ExecStart=/usr/bin/env python3 $DEST/flowscope_agent.py
Restart=always
RestartSec=20
Nice=10
CPUQuota=5%
MemoryMax=150M

[Install]
WantedBy=default.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable --now flowscope-agent.service
  echo "Installed as user service: systemctl --user status flowscope-agent"
  loginctl show-user "$USER" -p Linger 2>/dev/null | grep -q yes || echo "Tip: 'loginctl enable-linger $USER' keeps it running when you are logged out."
else
  (crontab -l 2>/dev/null | grep -v flowscope_agent.py; echo "@reboot nohup nice -n 10 python3 $DEST/flowscope_agent.py >/dev/null 2>&1 &") | crontab -
  nohup nice -n 10 python3 "$DEST/flowscope_agent.py" >/dev/null 2>&1 &
  echo "Installed with a @reboot crontab entry (no systemd user session found)."
fi
