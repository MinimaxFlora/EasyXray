# Troubleshooting

## Hysteria2 link missing / subscription not generated

The IP certificate could not be issued, almost always because **80/tcp**
is blocked by the security group or occupied by another web server.
VLESS keeps working meanwhile. Free port 80, then:

```bash
sudo bash manage.sh sub   # retries the IP certificate, then both subscriptions
```

Let's Encrypt also rate-limits repeated issuance for the same IP; wait
and retry instead of looping.

## Client cannot connect (VLESS)

Check in order:

1. Security group / firewall allows `PORT`/tcp (and `HY2_PORT`/udp for Hy2).
2. Client core supports VLESS Encryption (Xray-core ≥ 25.10); older cores
   fail with `unsupported encryption`.
3. Container is up: `docker compose ps`, logs: `sudo bash manage.sh log`.
4. Server can reach the camouflage site:
   `docker compose exec xray xray tls ping www.lovelive-anime.jp`.
5. Link fields (`encryption`, `pbk`, `sid`, `path`) match
   `data/connection-info.txt`; re-import after switching `VLESS_ENC`.

## Client cannot connect (Hysteria2)

1. `HY2_PORT`/udp is open (UDP is a separate security-group rule).
2. The certificate is valid: IP certificates live ~6 days and rely on the
   acme.sh cron for renewal, which needs 80/tcp reachable at renewal time.
3. The link `sni` equals the certificate host (`CERT_HOST` in `.env`).

## Links contain YOUR_SERVER_IP

Address auto-detection failed. Set `SERVER_ADDR=<IP or domain>` in `.env`
and run `docker compose up -d`.

## QR code is huge / hard to scan

ML-KEM-768 authentication makes the VLESS link ~1.6 KB, so the QR code is
inherently dense. Terminal output already uses the smallest form
(half-height blocks, lowest error correction). Alternatives: use the
subscription URL, copy the link text, or switch to an X25519 mode
(menu item 17) for a much shorter link. `NO_QR=1 bash manage.sh links`
hides QR codes entirely.

## Image pull fails / old core after update

`manage.sh update` pulls exactly the tag in `.env` `IMAGE`. If it is pinned
to an old `:v<core>` tag, change it back to `:latest` first. If Docker Hub
is unreachable, switch `IMAGE` to `ghcr.io/minimaxflora/xray-core:latest`.

## Install prompt seems stuck under curl | bash

Piped stdin cannot answer prompts; the one-liner therefore runs fully
automatic with defaults. For interactive choices, download first:

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh -o /tmp/easyxray-install.sh
sudo bash /tmp/easyxray-install.sh --interactive
```
