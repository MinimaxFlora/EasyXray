<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision (TCP) + Hysteria2 (UDP) · Docker · auto certificate &amp; subscriptions</b><br>
  One command on a VPS: keys auto-generated, both node links, QR codes and subscription URLs printed for you.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · English · [日本語](README_ja.md) · [한국어](README_ko.md)

[**Quick start**](#-quick-start) · [**Encryption modes**](#-vless-encryption-modes) · [**Subscriptions**](#-subscriptions) · [**Docs**](docs/README.md)

</div>

---

**EasyXray** (formerly Xray-Docker) deploys two nodes in one Docker container: a **VLESS** node over **XHTTP + XTLS Vision + REALITY** on TCP, and a **Hysteria2** node on UDP with an automatically issued IP certificate. One TCP node plus one UDP node cover most network conditions, and both are delivered as share links, QR codes and HTTPS subscriptions (base64 for v2rayN / Shadowrocket, YAML for mihomo).

## ✨ Highlights

|  |  |
| --- | --- |
| 🚀 **One command** | Installs Docker if needed, pulls the image, generates every key, issues the IP certificate, prints links/QR/subscriptions — no questions in automatic mode |
| 🔐 **Six encryption modes** | VLESS Encryption authentication and appearance are your choice: X25519 or post-quantum ML-KEM-768, each in `native` / `xorpub` / `random` |
| 📡 **TCP + UDP** | VLESS (XHTTP + Vision + REALITY) on TCP, Hysteria2 on UDP; both ports are configurable and may be equal |
| 📜 **Auto IP certificate** | Let's Encrypt IP certificate via acme.sh, auto-renewed; a domain certificate is available from the menu |
| 🔗 **Dual subscriptions** | HTTPS base64 subscription (v2rayN / Shadowrocket) and mihomo YAML, both containing both nodes |
| ♻️ **Stable keys** | Secrets persist in `data/keys.env`; restarts, updates and mode switches never invalidate deployed clients |

## 🚀 Quick start

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

Install asks exactly one question — which of the six VLESS Encryption modes (Enter = ML-KEM-768 native) — then deploys VLESS + Hysteria2, issues an IP certificate and generates base64 + mihomo subscriptions automatically. To skip even that and use all defaults:

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

Requirements: a Linux VPS; open **443/tcp**, **443/udp + 2800-3500/udp** (Hysteria2 port-hopping range; if 443 is taken, VLESS/Hy2 fall forward through 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443), **8443/tcp** (subscription) in the security group, and **80/tcp** reachable and free while the certificate is issued/renewed. Docker is installed automatically if missing.

After install, manage everything from the menu (or `easyxray` shortcut):

```bash
cd /opt/docker/EasyXray && sudo bash manage.sh
```

```text
1 Install / start      2 Update image        3 Uninstall
4 Status               5 Start               6 Stop        7 Restart     8 Logs
9 Links + QR codes     10 Export client.json 11 Rotate keys
12 Edit .env           13 Backup data
14 Certificate (domain / IP)                 15 Subscriptions (base64 + mihomo)
16 Install shortcut    17 VLESS Encryption mode (six choices)
0 Exit
```

Non-menu equivalents: `manage.sh install|links|client|enc|cert|sub|update|rotate|log|backup`.

Pure Compose also works; the entrypoint generates keys and renders configs on first start:

```bash
docker compose up -d
docker compose logs xray | grep -E '^(vless|hysteria2)://'
```

## 📦 The two nodes

| Node | Stack | Port | Certificate |
| --- | --- | --- | --- |
| **VLESS** | XHTTP transport · REALITY camouflage (`www.lovelive-anime.jp`) · XTLS Vision flow · VLESS Encryption | `PORT`/tcp (443) | none needed (REALITY borrows the target's TLS) |
| **Hysteria2** | QUIC / HTTP-3, Xray native inbound, compatible with official clients | `HY2_PORT`/udp (443) | Let's Encrypt IP certificate, auto-issued and renewed |

Clients need VLESS Encryption support for the VLESS node (Xray-core ≥ 25.10; current v2rayN, Shadowrocket and mihomo releases qualify). Hysteria2 works in v2rayN, Shadowrocket, mihomo, sing-box clients and the official Hysteria2 client.

## 🔐 VLESS Encryption modes

Pick during install, from menu item 17, or with `VLESS_ENC` in `.env`. Switching never rotates keys; clients just re-import the link.

| `VLESS_ENC` | Authentication | Appearance | Link / QR size |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | plain handshake | short |
| `x25519-xorpub` | X25519 | handshake public keys hidden | short |
| `x25519-random` | X25519 | fully random-looking traffic | short |
| `mlkem768-native` | ML-KEM-768 (post-quantum) | plain handshake | long |
| `mlkem768-xorpub` | ML-KEM-768 (post-quantum) | handshake public keys hidden | long |
| `mlkem768-random` | ML-KEM-768 (post-quantum) | fully random-looking traffic | long |

The ephemeral key exchange is post-quantum in every mode; the choice is about the long-term authentication key and traffic appearance. ML-KEM-768 links are ~1.6 KB, so their QR codes are dense — terminal QR output already uses the smallest form (half-height blocks, lowest error correction), and the subscription URL avoids scanning altogether.

## 🔗 Subscriptions

Generated automatically after install (certificate permitting) and served over HTTPS on port 8443 under a random token path:

```text
v2rayN / Shadowrocket / base64:  https://<IP-or-domain>:8443/<token>/base64.txt
mihomo / Clash:                  https://<IP-or-domain>:8443/<token>/mihomo.yaml
```

Both contain the VLESS and Hysteria2 nodes. Regenerate any time with `sudo bash manage.sh sub` — it also retries the IP certificate if that step failed during install (usually port 80 blocked; VLESS works regardless).

## ⚙️ Configuration

Everything lives in `.env`; edit and run `docker compose up -d`. Configs and links re-render on start, keys persist.

| Variable | Default | Meaning |
| --- | --- | --- |
| `PORT` | `443` | VLESS public port (TCP) |
| `HY2_PORT` | `443` | Hysteria2 public port (UDP), may equal `PORT` |
| `VLESS_ENC` | `mlkem768-native` | Encryption mode (table above) |
| `SNI` | `www.lovelive-anime.jp` | Camouflage site = REALITY target = serverName |
| `SERVER_ADDR` | empty | Public IP/domain for links; empty = auto-detect |
| `NODE_NAME` | `EasyXray` | Node name in clients (ASCII); Hy2 gets `-Hy2` |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP) |
| `SUB_PORT` | `8443` | HTTPS subscription port |
| `IMAGE` | `dockorae/xray-core:latest` | Image; `latest` follows the newest Xray core |

## 📁 Layout

```text
.
├── install.sh               # one-click bootstrap
├── manage.sh                # menu / CLI (install, links, cert, sub, ...)
├── docker-compose.yml       # xray service + nginx subscription service
├── Dockerfile               # official xray binary on Alpine
├── docker/entrypoint.sh     # key generation + config/link rendering
├── .env                     # ports, encryption mode, SNI, node name
├── docs/                    # architecture, configuration, troubleshooting
├── tests/run.sh             # unit tests (stub xray, no Docker needed)
└── data/                    # created on first start, bind-mounted
    ├── keys.env             # ★ all secrets (0600) — back this up
    ├── server.json / client.json
    ├── links.txt            # vless:// + hysteria2:// links
    ├── certs/               # acme.sh certificate
    └── sub/                 # subscription files + nginx config
```

## 🏗 Images & CI

| Source | Address |
| --- | --- |
| Docker Hub | [`dockorae/xray-core`](https://hub.docker.com/r/dockorae/xray-core) |
| GHCR | [`ghcr.io/minimaxflora/xray-core`](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core) |
| Architectures | `linux/amd64` + `linux/arm64` |
| Tags | `latest` + `v<core version>`, auto-following upstream Xray-core releases |

Image names predate the EasyXray rename and are kept so existing pulls keep working. The build workflow smoke-tests every image (all six encryption modes, Hysteria2 inbound, `xray run -test`) before publishing; QC runs ShellCheck, shfmt, YAML and unit tests.

## 🛡 Security

- `data/keys.env`, `data/links.txt`, `data/client.json` and subscription URLs equal node ownership — never commit or share them. Leaked? `sudo bash manage.sh rotate`, then regenerate the subscription.
- The server blocks `geoip:cn` / `geosite:cn` outbound, exposes no API, and runs a single user per node.
- Keep the image updated (`sudo bash manage.sh update`) to follow Xray core security fixes.

## ❓ FAQ

<details>
<summary><b>Hysteria2 / subscription missing after install</b></summary>

The IP certificate needs **80/tcp** reachable and free (HTTP-01). VLESS works without it. Open port 80 and run `sudo bash manage.sh sub`; it retries the certificate and then generates both subscriptions.

</details>

<details>
<summary><b>QR code too big to scan</b></summary>

ML-KEM-768 links are ~1.6 KB. Use the subscription URL or copy the link text, switch to an X25519 mode (menu 17) for a short link, or hide QR codes with `NO_QR=1 bash manage.sh links`. PNGs are saved as `data/qr-vless.png` / `data/qr-hy2.png`.

</details>

<details>
<summary><b>Upgrading from Xray-Docker</b></summary>

Re-running the installer reuses `/opt/docker/EasyXray` and its `data/keys.env`; missing fields (X25519 pair, Hy2 password) are filled in place, so existing clients keep working. The VLESS link stays identical in the default ML-KEM-768 native mode.

</details>

<details>
<summary><b>Changing ports</b></summary>

Set `PORT` / `HY2_PORT` in `.env`, then re-run the installer (or `sudo bash manage.sh install`): it rewrites the host port mappings, hop rule and subscriptions. Plain `docker compose up -d` does not update host mappings.

</details>

## 📄 License

[MIT](LICENSE) · Copyright (c) 2026 MinimaxFlora. Xray-core and Hysteria2 are projects of their respective authors; this repository only packages and configures them.
