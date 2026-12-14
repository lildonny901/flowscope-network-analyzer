#!/usr/bin/env bash
# FlowScope - Network Data-Flow Analyzer
# User-local installer for Fedora and Kali/Debian. Never uses sudo.
#   ./install.sh            install + start as a systemd --user service (127.0.0.1:8113)
#   ./install.sh --run      run in the foreground instead (no service)
#   ./install.sh --uninstall
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="${FLOWSCOPE_HOME:-$HOME/net-analyzer}"
DATA="$HOME/.local/share/net-analyzer"
PORT="${NETAN_PORT:-8113}"
UNIT="$HOME/.config/systemd/user/net-analyzer.service"

MISSING=""
for c in python3 ping ip ss dig; do command -v "$c" >/dev/null 2>&1 || MISSING="$MISSING $c"; done
for c in mtr tracepath tailscale; do command -v "$c" >/dev/null 2>&1 || echo "note: optional tool '$c' not found (some views will have less detail)"; done
if [ -n "$MISSING" ]; then
  echo "Missing required tools:$MISSING"
  echo "Install them with your package manager, then rerun (type your own sudo password):"
  echo "  Fedora: sudo dnf install -y python3 iputils iproute bind-utils mtr"
  echo "  Kali:   sudo apt install -y python3 iputils-ping iproute2 dnsutils mtr-tiny"
  exit 1
fi

if [ "${1:-}" = "--uninstall" ]; then
  systemctl --user disable --now net-analyzer.service 2>/dev/null || true
  rm -f "$UNIT" "$HOME/.local/share/applications/flowscope.desktop" "$HOME/.local/bin/flowscope"
  systemctl --user daemon-reload 2>/dev/null || true
  echo "FlowScope removed (data kept in $DATA)."; exit 0
fi

mkdir -p "$DEST" "$DATA" "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/icons"
if [ "$SRC" != "$DEST" ]; then
  if [ -d "$DEST/netan" ]; then tar -czf "$DATA/backup-$(date +%Y%m%d-%H%M%S).tar.gz" -C "$DEST" . 2>/dev/null || true; fi
  cp -a "$SRC/netan" "$SRC/web" "$SRC/tests" "$SRC/packaging" "$SRC/README.md" "$SRC/install.sh" "$DEST/"
fi
# Dedicated copy of tcpdump for the optional Packet capture mode (inactive until you grant it capabilities yourself)
mkdir -p "$DEST/bin"
TCPD="$(command -v tcpdump || true)"
if [ -n "$TCPD" ] && [ ! -e "$DEST/bin/netan-capture" ]; then cp "$TCPD" "$DEST/bin/netan-capture"; fi

cat > "$HOME/.local/bin/flowscope" <<EOF
#!/usr/bin/env bash
# Open FlowScope in the default browser (starts the service if needed)
systemctl --user start net-analyzer.service 2>/dev/null || true
xdg-open "\${FLOWSCOPE_URL:-http://127.0.0.1:$PORT/}" >/dev/null 2>&1 &
EOF
chmod +x "$HOME/.local/bin/flowscope"
cp "$DEST/packaging/flowscope.svg" "$HOME/.local/share/icons/flowscope.svg" 2>/dev/null || true
cat > "$HOME/.local/share/applications/flowscope.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=FlowScope
GenericName=Network Data-Flow Analyzer
Comment=Map devices, trace how data travels and find network issues
Exec=$HOME/.local/bin/flowscope
Icon=$HOME/.local/share/icons/flowscope.svg
Terminal=false
Categories=Network;System;Monitor;
EOF

if [ "${1:-}" = "--run" ]; then
  cd "$DEST" && NETAN_PORT="$PORT" NETAN_DATA="$DATA" exec python3 -m netan.server
fi

mkdir -p "$(dirname "$UNIT")"
cat > "$UNIT" <<EOF
[Unit]
Description=FlowScope - network data-flow analyzer (light, rate-limited probes; 127.0.0.1:$PORT)
After=network-online.target

[Service]
WorkingDirectory=$DEST
ExecStart=/usr/bin/env python3 -m netan.server
Environment=NETAN_PORT=$PORT NETAN_BIND=127.0.0.1 NETAN_DATA=$DATA PYTHONUNBUFFERED=1
Restart=on-failure
RestartSec=5
MemoryMax=256M
CPUQuota=40%
Nice=10

[Install]
WantedBy=default.target
EOF
systemctl --user daemon-reload
systemctl --user enable --now net-analyzer.service
sleep 2
systemctl --user --no-pager --lines=3 status net-analyzer.service || true
echo
echo "FlowScope is running at http://127.0.0.1:$PORT/"
echo "Desktop launcher: FlowScope (app menu) or run: flowscope"
echo "Optional HTTPS on your tailnet:  tailscale serve --bg --https=8451 http://127.0.0.1:$PORT"
