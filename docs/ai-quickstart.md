# AI quickstart (5 minutes)

> Goal: an AI or newcomer with no context can read this and then safely change
> this repository. Facts and constraints only, no vision statement.

## 1. What this is

**EasyXray** deploys two proxy nodes on a VPS with one command, in Docker:

- **VLESS** over **XHTTP + XTLS Vision + REALITY** (TCP, default port 443),
  with **VLESS Encryption** authentication chosen by the user:
  `x25519|mlkem768` × `native|xorpub|random` (default `mlkem768-native`).
- **Hysteria2** (UDP, default port 443), using an automatically issued
  Let's Encrypt **IP certificate** (or a domain certificate if the user
  asks for one).

The same certificate serves the **HTTPS subscriptions**: a base64
subscription (v2rayN / Shadowrocket / generic clients) and a mihomo/Clash
YAML subscription, both containing both nodes.

Formerly named Xray-Docker. Images keep their historical names
(`dockorae/xray-core`, `ghcr.io/minimaxflora/xray-core`).

## 2. Runtime chain (the only correct order)

```
install.sh (bootstrap: Docker + download compose/manage.sh/.env)
→ manage.sh install (prompts: ports, encryption mode, SNI, node name)
→ docker compose up -d  (xray container)
→ docker/entrypoint.sh  (generate/reuse data/keys.env → render server.json,
                         client.json, links.txt → xray run -test → exec xray)
→ manage.sh auto-issues IP certificate via acme.sh (HTTP-01, port 80)
→ compose up -d again   (entrypoint now adds the Hysteria2 inbound)
→ manage.sh sub         (nginx "sub" container: base64.txt + mihomo.yaml)
```

If the certificate step fails (port 80 blocked), VLESS still works;
Hysteria2 and subscriptions stay pending until `manage.sh sub` succeeds.

## 3. Repository map

| Path | Role |
| --- | --- |
| `install.sh` | One-click bootstrap; downloads only the runtime files |
| `manage.sh` | Menu/CLI: install, links, QR, certificate, subscription, rotate |
| `docker/entrypoint.sh` | Secret generation, config/link rendering, validation |
| `docker-compose.yml` | `xray` service + optional nginx `sub` service (profile) |
| `docker-compose.build.yml` | Local-build overlay |
| `Dockerfile` | Official xray binary + geo data on Alpine (distroless has no shell) |
| `.env` | User settings: ports, `VLESS_ENC`, SNI, node name, image |
| `.github/workflows/docker.yml` | Resolve newest core → smoke test → publish images |
| `.github/workflows/qc.yml` | ShellCheck / shfmt / YAML / comment language / unit tests |
| `tests/run.sh` | Unit tests with a stub xray binary (no Docker needed) |
| `README*.md` + `assets/banner.svg` | Five languages sharing one banner |
| `docs/` | This documentation set (English) |

## 4. Hard constraints

1. **Secrets persist.** `data/keys.env` is generated once; restarts, image
   updates and mode switches must never invalidate deployed clients.
   Missing fields are filled in place (upgrade path), rotation is explicit.
2. **Both encryption pairs are stored** (`DEC/ENC_X25519`,
   `DEC/ENC_MLKEM768`); the appearance mode is the second dot-segment of
   the string, rewritten at render time. Do not regenerate on mode switch.
3. **Hysteria2 needs a real certificate.** Its inbound is rendered only
   when `data/certs/fullchain.pem` + `privkey.pem` exist. No self-signed
   fallback, no `insecure=1` links.
4. **Ports are user settings** (`PORT` TCP, `HY2_PORT` UDP, may be equal).
   The container always listens on 443/tcp + 443/udp internally.
5. **Defaults are a contract**: SNI `www.lovelive-anime.jp`,
   `VLESS_ENC=mlkem768-native`, node name `EasyXray`, subscription port 8443.
6. **Five READMEs move together** on user-visible changes; all share the
   single `assets/banner.svg`.
7. **No empty commits.** Batch, test, push once. Pushing `main` publishes
   images — only when the maintainer asks.
8. **Clean Code comments**, in English: why, not what. Script UI is Chinese.

## 5. Verify

```bash
bash tests/run.sh
shellcheck install.sh manage.sh docker/entrypoint.sh tests/run.sh
shfmt -i 4 -d install.sh manage.sh docker tests
```

Full verification is the build workflow's smoke job (real image, all six
encryption modes, Hysteria2 inbound, `xray run -test`). See
[`development.md`](development.md).
