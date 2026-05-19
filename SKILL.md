---
name: proxy-setup
description: Set up Dante SOCKS5 proxy on remote Linux servers (Ubuntu/Debian). Use when the user wants to configure a proxy server, set up IP forwarding, or create a secure tunnel. Triggers: "proxy", "代理", "SOCKS5", "dante", "翻墙", "隧道".
---

# Proxy Setup Skill

Set up a Dante SOCKS5 proxy server on a remote Linux machine in under 5 minutes.

## Architecture

```
Your Device → SOCKS5 (port 1080) → Server → Internet
               encrypted optional
```

## Quick Start

The skill auto-detects the server's country and configures accordingly.

### Setup

```bash
# 1. SSH into server
# 2. Run the setup script:
bash <(curl -s https://raw.githubusercontent.com/pkey9527-oss/proxy-setup/main/setup.sh)
```

### Post-Setup

```bash
# Check status
systemctl status danted

# View logs
journalctl -u danted -f

# Change password
sudo useradd -m proxyuser 2>/dev/null
echo "proxyuser:NEW_PASSWORD" | sudo chpasswd
```

## Manual Configuration

Copy `configs/danted.conf` to `/etc/danted.conf` and customize.

## Compose with Local Proxy

```
[Proxy] → SOCKS5:47.236.144.193:1080 → [Browser/App]
```

Most proxy tools (Clash, SwitchyOmega, Proxifier) support SOCKS5 natively.
