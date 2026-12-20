# Architecture

## Components

| Piece | Runs where | Responsibility |
| --- | --- | --- |
| `install.sh` | VPS host, once | Install Docker if missing, download `docker-compose.yml` + `manage.sh` + `.env` to `/opt/docker/EasyXray` (reusing a pre-rename `/opt/docker/EasyXray`), then call `manage.sh install` |
| `manage.sh` | VPS host | Prompts, compose lifecycle, acme.sh certificates, subscription generation, link/QR presentation |
| `docker/entrypoint.sh` | Inside the `xray` container | Secret generation/persistence, rendering `server.json` / `client.json` / links, `xray run -test`, exec xray |
| `xray` container | Docker | VLESS inbound (TCP) + Hysteria2 inbound (UDP, once a certificate exists) |
| `sub` container | Docker, profile `sub` | nginx serving the subscription files over HTTPS with the same certificate |

The image is the official `ghcr.io/xtls/xray-core` binary and geo data
copied onto Alpine, because the official distroless image has no shell for
the entrypoint. CI always bakes in the newest Xray core release and tags
the image `latest` + `v<core version>`.

## Data flow

`data/` is bind-mounted into the container and is the single source of truth:

```
data/
├── keys.env            # all secrets (0600), generated once, backed up by the user
├── server.json         # rendered every start from keys.env + .env
├── client.json         # rendered VLESS client (socks 10808 / http 10809)
├── links.txt           # vless:// + hysteria2:// share links (0600)
├── vless-link.txt / hy2-link.txt
├── connection-info.txt # field-by-field summary manage.sh parses for mihomo
├── certs/              # acme.sh output: fullchain.pem + privkey.pem
└── sub/                # nginx.conf, token, urls.txt, www/<token>/{base64.txt,mihomo.yaml}
```

Rendering is idempotent: every start re-renders configs and links from
`keys.env` + environment, so changing a port, SNI, node name or encryption
mode is just an `.env` edit plus `docker compose up -d`.

## Encryption mode selection

`xray vlessenc` prints two authentication pairs (X25519 and ML-KEM-768),
each as `mlkem768x25519plus.native.…`. Both pairs are stored in
`keys.env`. At render time the entrypoint picks the pair named by
`VLESS_ENC` and rewrites the appearance segment (`native` / `xorpub` /
`random`) in both the server `decryption` and client `encryption` strings.
Server and client must use the same mode; the generated link and
`client.json` always match the server.

## Certificate and Hysteria2 activation

Hysteria2 is TLS-based and needs a certificate clients can verify.
`manage.sh install` therefore issues a Let's Encrypt **IP certificate**
(shortlived profile, ~6 days, acme.sh cron renews it) automatically;
`manage.sh cert` can issue a domain certificate instead. Both use HTTP-01,
so port 80/tcp must be reachable and free during issuance and renewal.

The entrypoint renders the Hysteria2 inbound only when
`data/certs/fullchain.pem` and `privkey.pem` exist, so before the
certificate lands the container serves VLESS only and nothing breaks.
After issuance, `manage.sh` recreates the container; the renewal
`--reloadcmd` restarts both containers so renewed certificates apply.

## Subscriptions

`manage.sh sub` (run automatically after install) writes, under a random
token path:

- `base64.txt` — base64 of the VLESS and Hysteria2 share links, one per
  line; v2rayN, Shadowrocket and generic clients import it directly.
- `mihomo.yaml` — a complete mihomo/Clash config (DNS fake-ip, sniffer,
  proxy groups with both nodes, cn/private rule providers).

The nginx `sub` container serves both over HTTPS on `SUB_PORT` (8443)
with the node certificate.
