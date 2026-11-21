#!/bin/sh
# Read-only DNS leak audit. Safe to run on any Linux host.
echo "=== /etc/resolv.conf ==="
cat /etc/resolv.conf 2>/dev/null || echo "(missing)"

echo
echo "=== public resolver references in active config ==="
grep -rnE '8\.8\.8\.8|1\.1\.1\.1|9\.9\.9\.9|100\.100\.100\.100' \
    /etc/resolv.conf /etc/network/interfaces /etc/network/interfaces.d \
    /etc/netplan 2>/dev/null || echo "none found"

echo
echo "=== Tailscale DNS takeover ==="
if command -v tailscale >/dev/null 2>&1; then
    tailscale debug prefs 2>/dev/null | grep -i CorpDNS || echo "(unknown)"
else
    echo "tailscale not installed"
fi

echo
echo "=== default route ==="
ip route 2>/dev/null | grep default || echo "(none)"
