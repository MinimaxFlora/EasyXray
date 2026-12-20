# Configuration

All user settings live in `.env` next to `docker-compose.yml`.
After editing ports, re-run the installer (or `sudo bash manage.sh install`)
so host mappings, the hop rule and subscriptions are rewritten; other edits
take effect with `docker compose up -d --force-recreate`. Keys do not change.

| Variable | Default | Meaning |
| --- | --- | --- |
| `PORT` | `443` | VLESS public port (TCP) |
| `HY2_PORT` | `443` | Hysteria2 public port (UDP); may equal `PORT` |
| `VLESS_ENC` | `mlkem768-native` | VLESS Encryption authentication + appearance (below) |
| `SNI` | `www.lovelive-anime.jp` | Camouflage site = REALITY target = serverName |
| `SERVER_ADDR` | empty | Public IP/domain for links; empty = auto-detect |
| `NODE_NAME` | `EasyXray` | Node name in clients (ASCII, no `#`); Hy2 gets `-Hy2` |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP), empty disables |
| `SUB_PORT` | `8443` | HTTPS subscription port |
| `XRAY_IMAGE` | `ghcr.io/xtls/xray-core:latest` | Upstream core image, local builds only |
| `CERT_HOST` | empty | Certificate IP/domain; set by `manage.sh` on issuance |
| `IMAGE` | `dockorae/xray-core:latest` | Image to pull; pin `:v<core>` to freeze |
| `REGEN` | `0` | `1` rotates every key on next start (set back to `0`) |
| `TZ` | `Asia/Shanghai` | Container timezone |

## VLESS Encryption modes

| `VLESS_ENC` | Authentication | Appearance | Link length |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | plain handshake | short |
| `x25519-xorpub` | X25519 | handshake public keys hidden | short |
| `x25519-random` | X25519 | fully random-looking traffic | short |
| `mlkem768-native` | ML-KEM-768 (post-quantum) | plain handshake | long (~1.6 KB) |
| `mlkem768-xorpub` | ML-KEM-768 (post-quantum) | handshake public keys hidden | long |
| `mlkem768-random` | ML-KEM-768 (post-quantum) | fully random-looking traffic | long |

Notes:

- The ephemeral key exchange is post-quantum in every mode; the choice is
  about the long-term authentication key and traffic appearance.
- ML-KEM-768 links make QR codes dense. If scanning is painful, pick an
  X25519 mode or use the subscription link instead.
- Switching mode does not rotate keys; clients must re-import the link.
- Clients need a core with VLESS Encryption support (Xray-core ≥ 25.10;
  current v2rayN / Shadowrocket / mihomo releases qualify).

Choose interactively during install, via menu item 17, or
`sudo bash manage.sh enc`.

## Ports and firewall

Open in the cloud security group and host firewall:

| Port | Protocol | Used by |
| --- | --- | --- |
| `PORT` (443) | TCP | VLESS |
| `HY2_PORT` (443) | UDP | Hysteria2 main port |
| `HY2_HOP_RANGE` (2800-3500) | UDP | Hysteria2 port hopping |
| `SUB_PORT` (8443) | TCP | HTTPS subscription |
| 80 | TCP | Certificate issuance/renewal (HTTP-01), must be free then |

## Camouflage site

`SNI` must be a foreign site speaking TLS 1.3 + HTTP/2 whose certificate
covers the domain, without redirects. Verify before switching:

```bash
docker compose exec xray xray tls ping <domain>
```
