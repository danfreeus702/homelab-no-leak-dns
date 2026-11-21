#!/bin/sh
# Usage: sudo ./apply-strict-dns.sh <FIREWALL_IP>
# Sets a single resolver and stops Tailscale from overwriting it.
set -e

FW="$1"
if [ -z "$FW" ]; then
    echo "Usage: $0 <FIREWALL_IP>" >&2
    exit 1
fi

TS=$(date +%Y%m%d-%H%M%S)
BACKUP="/etc/resolv.conf.bak-dns-$TS"
cp /etc/resolv.conf "$BACKUP"
echo "backup: $BACKUP"

if command -v tailscale >/dev/null 2>&1; then
    tailscale set --accept-dns=false
    echo "Tailscale DNS takeover disabled"
fi

printf 'nameserver %s\n' "$FW" > /etc/resolv.conf
chmod 644 /etc/resolv.conf
echo "resolv.conf now contains only: nameserver $FW"
echo "Run audit-dns.sh to verify."
