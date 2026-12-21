# Configuration

Settings live in `/opt/docker/EasyXray/.env`, maintained by
`manage.sh`. After a manual edit, run
`docker compose up -d --force-recreate` in that directory.

| Key | Default | Meaning |
| --- | --- | --- |
| `UI_LANG` | chosen at install | Script UI language: `zh`, `en`, `ru`, `fa` |
| `PORT` | `443` | VLESS public port (TCP); falls forward through the 443 series if occupied |
| `HY2_PORT` | `443` | Hysteria2 public port (UDP); may equal `PORT` |
| `HY2_HOP_RANGE` | `2800-3500` | Hy2 port-hopping range (UDP); empty disables hopping |
| `SUB_PORT` | `8443` | HTTPS subscription port (TCP), first free 443-series port != `PORT` |
| `VLESS_ENC` | `mlkem768-random` | Encryption mode; menu offers the three ML-KEM-768 modes, `x25519-native/xorpub/random` also accepted |
| `SNI` | `www.lovelive-anime.jp` | REALITY camouflage site / target / serverName |
| `SERVER_ADDR` | auto-detected | Public IP of the VPS |
| `NODE_NAME` | `EasyXray` | Node name in clients (ASCII, no `#`); Hy2 gets `-Hy2` |
| `CERT_HOST` | set by manage.sh | IP the fixed IP certificate was issued for |
| `TZ` | `Asia/Shanghai` | Container timezone |
| `IMAGE` | `dockorae/xray-core:latest` | Node image; alternative `ghcr.io/minimaxflora/xray-core:latest` |
| `XRAY_IMAGE` | `ghcr.io/xtls/xray-core:latest` | Upstream core image, local builds only |

## Encryption modes

VLESS Encryption combines an authentication key exchange with a traffic
appearance mode:

| Mode | Authentication | Appearance |
| --- | --- | --- |
| `mlkem768-native` | ML-KEM-768 (post-quantum) | native |
| `mlkem768-xorpub` | ML-KEM-768 (post-quantum) | handshake public key hidden |
| `mlkem768-random` | ML-KEM-768 (post-quantum) | fully random appearance (default) |
| `x25519-*` | X25519 | same three appearances; manual `.env` only |

Both key pairs are stored in `data/keys.env`, so switching modes only
re-renders configs; the UUID and other secrets do not change. Clients
must import the new link after a switch.

## Firewall

Allow `PORT/tcp`, `HY2_PORT/udp`, `HY2_HOP_RANGE/udp`, `SUB_PORT/tcp`,
and `80/tcp` for IP-certificate issuance/renewal. Cloud security
groups count too.
