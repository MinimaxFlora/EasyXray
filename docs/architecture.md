# Architecture

## Components

| Piece | Role |
| --- | --- |
| `install.sh` | Bootstrap: language choice, download runtime files to `/opt/docker/EasyXray`, hand over to `manage.sh install` |
| `manage.sh` | Deployment and management: Docker setup, ports, hop rule, IP certificate, subscriptions, QR files, info box, update check, encryption switch, renewal |
| `docker/entrypoint.sh` | In-container: generate/persist secrets, render `server.json`/`client.json`/links, validate with `xray run -test`, exec Xray |
| `docker-compose.yml` | `xray` node container + `xray-sub` nginx subscription container (profile `sub`) |
| `Dockerfile` | Official Xray binary + geo data copied into Alpine (the official image is distroless, so the shell entrypoint cannot run in it) |

## Why it is shaped this way

- **Secrets in the container**: the entrypoint owns `data/keys.env`, so
  image updates, encryption switches and certificate renewals re-render
  configs without invalidating deployed clients. Missing fields in an
  older `keys.env` are filled in place.
- **Certificate after first start**: VLESS needs no certificate, so it
  comes up first; once the IP certificate exists the container is
  recreated and the Hysteria2 inbound appears. A plain
  `docker compose up -d` would not re-render, hence `--force-recreate`.
- **Port override file**: final host ports are only known after
  occupied 443-series ports fall forward, so `manage.sh` writes
  `docker-compose.override.yml` with the real mappings.
- **Hop rule on the host**: publishing 701 UDP ports through Docker
  creates one userland proxy per port (~40s container start). One
  nft/iptables REDIRECT rule does the same job; an `@reboot` cron entry
  restores it.
- **Own renewal cron**: IP certificates live ~6 days. A daily cron
  (`/etc/cron.d/easyxray-cert`) runs `manage.sh renew`, which frees
  port 80 (stopping and later restoring whatever holds it), renews via
  acme.sh, recreates the containers and regenerates subscriptions.
  acme.sh's own cron is disabled so the two never race for port 80.
- **Subscription token path**: nginx serves only
  `/<random-token>/base64.txt` and `/<random-token>/mihomo.yaml` over
  HTTPS with the same IP certificate; everything else returns 404.

## Data layout (`/opt/docker/EasyXray`)

```text
.env                        settings (UI_LANG, ports, encryption, ...)
docker-compose.yml          services
docker-compose.override.yml generated host port mappings
manage.sh                   management script
data/keys.env               all secrets (0600, back this up)
data/server.json            rendered server config (0600)
data/client.json            rendered Xray client config (0600)
data/links.txt              VLESS + Hy2 share links (0600)
data/connection-info.txt    node parameters (0600)
data/qr-vless.png           VLESS QR code (0600)
data/qr-hy2.png             Hysteria2 QR code (0600)
data/certs/                 IP certificate + key
data/sub/urls.txt           subscription URLs (0600)
data/sub/www/<token>/       base64.txt + mihomo.yaml
```
