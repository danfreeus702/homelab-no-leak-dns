# Homelab no-leak DNS

> One resolver to rule them all: a strict, leak-free DNS policy for a homelab.

Most DNS "leaks" are not caused by malware — they are caused by a second
resolver quietly appearing in `resolv.conf`. DHCP, NetworkManager,
systemd-resolved and Tailscale MagicDNS will all happily replace a manual
nameserver entry. This repo documents the policy and the small scripts used to
audit and enforce it.

## The policy

1. **One resolver only.** Every LAN host uses the firewall as its sole DNS
   server. No public fallbacks (`8.8.8.8`, `1.1.1.1`, `9.9.9.9`) anywhere.
2. **Same host is the gateway.** The firewall is both default gateway and DNS,
   so all name resolution stays inside the network and goes out through the
   firewall's encrypted upstream.
3. **Tailscale must not own DNS.** Set `tailscale set --accept-dns=false`
   (`CorpDNS=false`). MagicDNS overwrites `resolv.conf` on reboot otherwise.
4. **Upstream on the firewall.** Unbound forwards `.` to a DoT provider with
   TLS verification and DNSSEC enabled; the firewall's own `resolv.conf`
   points to `127.0.0.1`.
5. **Back up before editing.** Every changed file gets a
   `.bak-dns-<YYYYMMDD-HHMMSS>` suffix.

Example values below use `<FIREWALL_IP>` — substitute your own address.

## Audit

Run `./audit-dns.sh` on a host to see:

- current `resolv.conf` contents
- whether any public resolver is configured in active files
- Tailscale `CorpDNS` state
- the default route

## Apply (Linux)

Run `./apply-strict-dns.sh <FIREWALL_IP>` as root. It will:

1. back up `resolv.conf`;
2. disable Tailscale DNS takeover if Tailscale is installed;
3. write a `resolv.conf` containing only `nameserver <FIREWALL_IP>`.

Review the script before running it — it changes system DNS.

## Verify

```sh
cat /etc/resolv.conf                       # only your firewall
tailscale debug prefs | grep -i CorpDNS   # false
getent ahostsv4 example.com               # resolves through the firewall
ip route | grep default                    # gateway is the firewall
```

Reboot once and re-run the audit to confirm nothing rewrote the file.

## Caveats

- Tailnet names (`*.ts.net`) will no longer resolve when `accept-dns=false`;
  use Tailscale IPs instead. This is intentional.
- On hosts without `resolvconf`, a manual `resolv.conf` is stable as long as
  nothing else manages DNS. Check after a network restart.
- Do not paste real API keys, tailnet names or internal host details into
  issues or commits.

## Related

- [Tailscale exit node on AlmaLinux](../tailscale-exit-node-almalinux) — the
  same `accept-dns=false` rule keeps the exit node from leaking DNS.

## Support this work

If this project helped you, consider supporting the journey. Contributions help cover lab hardware, hosting, and future open-source networking and security work.

[![Support via PayPal](assets/paypal-qr.png)](https://www.paypal.com/donate/?hosted_button_id=QDHZ2BRA58ZGL)

[Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=QDHZ2BRA58ZGL) or scan the QR code with your phone camera or the PayPal app. Thank you!
