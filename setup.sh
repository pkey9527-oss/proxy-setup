#!/bin/bash
# Dante SOCKS5 Proxy — One-Command Setup
# Usage: bash setup.sh [username] [password] [port]
# Default: proxyuser / auto-generated / 1080

set -e

USERNAME="${1:-proxyuser}"
PASSWORD="${2:-$(openssl rand -base64 12)}"
PORT="${3:-1080}"

echo "============================================"
echo "  Dante SOCKS5 Proxy Setup"
echo "============================================"
echo ""

# Detect OS
if [ -f /etc/os-release ]; then
  . /etc/os-release
  echo "[*] OS: $NAME $VERSION_ID"
else
  echo "[!] Unsupported OS"; exit 1
fi

# Check country
COUNTRY=$(curl -s http://ip-api.com/json/ | python3 -c "import sys,json; print(json.load(sys.stdin).get('country','Unknown'))" 2>/dev/null || echo "Unknown")
echo "[*] Server location: $COUNTRY"
if [ "$COUNTRY" = "China" ] || [ "$COUNTRY" = "中国" ]; then
  echo "[!] WARNING: Server is in China. Cannot access Google/YouTube/etc."
  echo "    This proxy will only route domestic traffic."
fi
echo ""

# Install dante-server
echo "[1/4] Installing dante-server..."
if ! command -v danted &>/dev/null; then
  apt-get update -qq 2>/dev/null
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq dante-server python3 2>&1 | tail -1
else
  echo "  -> Already installed"
fi

# Detect external interface
IFACE=$(ip route get 8.8.8.8 | awk '{print $5; exit}')
echo "[*] External interface: $IFACE"

# Write config
echo "[2/4] Writing /etc/danted.conf..."
cat > /etc/danted.conf << CONFEOF
logoutput: syslog
internal: 0.0.0.0 port = $PORT
external: $IFACE
method: username
user.privileged: root
user.notprivileged: nobody

client pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    log: connect disconnect error
}

socks pass {
    from: 0.0.0.0/0 to: 0.0.0.0/0
    log: connect disconnect error
}
CONFEOF

# Create user
echo "[3/4] Creating proxy user '$USERNAME'..."
if id "$USERNAME" &>/dev/null; then
  echo "$USERNAME:$PASSWORD" | chpasswd
  echo "  -> Password updated"
else
  useradd -m -s /bin/bash "$USERNAME"
  echo "$USERNAME:$PASSWORD" | chpasswd
  echo "  -> User created"
fi

# Start service
echo "[4/4] Starting danted..."
systemctl enable danted 2>/dev/null || true
systemctl restart danted
sleep 1

if systemctl is-active --quiet danted; then
  echo "  -> Service running"
else
  echo "  [!] Service failed to start"
  systemctl status danted --no-pager | head -10
  exit 1
fi

echo ""
echo "============================================"
echo "  Setup Complete!"
echo "============================================"
echo ""
echo "  Server IP : $(curl -s ifconfig.me 2>/dev/null || ip addr show $IFACE | grep 'inet ' | awk '{print $2}')"
echo "  Port      : $PORT"
echo "  Username  : $USERNAME"
echo "  Password  : $PASSWORD"
echo ""
echo "  Test: curl --socks5 $USERNAME:$PASSWORD@SERVER_IP:$PORT https://www.google.com"
echo "============================================"
