<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision (TCP) + Hysteria2 (UDP) · Docker · automatic IP certificate and subscriptions</b><br>
  One command deploys both nodes on a VPS: pick a language, everything else is automatic.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

English · [简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [Русский](README_ru.md) · [فارسی](README_fa.md)

[**Install**](#-install) · [**Encryption**](#-post-quantum-encryption) · [**Subscriptions**](#-subscriptions) · [**Docs**](docs/README.md)

</div>

---

**EasyXray** runs two nodes in one Docker container: a TCP **VLESS** node (**XHTTP + XTLS Vision + REALITY** with post-quantum **ML-KEM-768** VLESS Encryption) and a UDP **Hysteria2** node with port hopping. Both are delivered as share links, QR codes and HTTPS subscriptions (base64 for v2rayN/Shadowrocket, YAML for mihomo).

## ✨ Highlights

|  |  |
| --- | --- |
| 🚀 **One command** | Docker is installed if missing; keys, IP certificate, links and subscriptions are all automatic |
| 🌐 **Four UI languages** | Install asks only for the language: 中文 / English / Русский / فارسی, then deploys fully automatically |
| 🔐 **Post-quantum by default** | VLESS Encryption defaults to `mlkem768-random`; switch native/xorpub/random in the menu, keys never rotate |
| 📡 **TCP + UDP** | VLESS over TCP, Hysteria2 over UDP with 2800-3500 port hopping; both default to 443 and fall forward if occupied |
| 📜 **Fixed IP certificate** | Let’s Encrypt IP certificate issued and renewed automatically (daily check, renews at <2 days left); no domain needed |
| 🔗 **Two subscriptions** | HTTPS base64 + mihomo YAML, both containing both nodes |

## 🚀 Install

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

Install asks one question — the UI language — then deploys everything automatically to `/opt/docker/EasyXray`: Docker (if missing), image pull, key generation, IP certificate, both nodes, subscriptions and the `EasyXray` shortcut command. When it finishes it prints one node info box containing both subscription URLs (base64 + Clash) and the paths of the saved node links and QR code images.

Skip even the language question (Chinese UI, fully unattended):

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

Requirements: a Linux VPS with root; allow **443/tcp**, **443/udp + 2800-3500/udp**, the subscription port (**8443/tcp** by default) and **80/tcp** for certificate issuance/renewal, in both the host firewall and the cloud security group.

## 🎛 Menu

After deployment, run `EasyXray` (or `easyxray`) anywhere:

```text
1 Check for updates
2 Switch VLESS post-quantum encryption
3 Node info
4 Exit
```

That is the whole menu. Update check pulls the latest image and management script and restarts only if something changed; node info reprints the same info box.

## 📦 The two nodes

| Node | Stack | Port | Certificate |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY (`www.lovelive-anime.jp`) · XTLS Vision · VLESS Encryption | `443/tcp` | none (REALITY borrows the target site TLS) |
| **Hysteria2** | QUIC / HTTP-3, native Xray inbound, port hopping 2800-3500 | `443/udp` | Let’s Encrypt IP certificate, auto-issued and renewed |

If 443 is occupied, each protocol independently falls forward through 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443; the subscription takes the first free 443-series TCP port other than the VLESS port (preferring 8443).

## 🔐 Post-quantum encryption

VLESS Encryption defaults to **`mlkem768-random`**: ML-KEM-768 post-quantum key exchange with a fully random traffic appearance. Menu item 2 switches between the three ML-KEM-768 appearances — `native`, `xorpub` (hidden handshake key) and `random` — without rotating any keys; re-import the link or refresh the subscription afterwards. The `x25519-native/xorpub/random` modes still work when set manually in `.env`.

## 🔗 Subscriptions

Two HTTPS subscriptions are generated automatically, each containing both nodes, behind a random token path:

- **base64** — v2rayN, Shadowrocket and most generic clients
- **mihomo YAML** — mihomo / Clash.Meta, including Hy2 port hopping

The URLs are printed at deploy time, shown again by menu item 3, and saved in `data/sub/urls.txt`. Treat them as secrets.

## 📁 Files

Everything lives in `/opt/docker/EasyXray`:

- `data/links.txt` — VLESS + Hysteria2 share links
- `data/sub/urls.txt` — subscription URLs
- `data/qr-vless.png / data/qr-hy2.png` — QR code images
- `data/connection-info.txt` — node parameters
- `data/keys.env` — all secrets — back this up, never share
- `.env` — settings: language, ports, encryption mode, SNI

## 🔥 Ports and firewall

Allow in the host firewall and cloud security group: the VLESS port (TCP, default 443), the Hysteria2 port (UDP, default 443), the hopping range `2800-3500/udp`, the subscription port (TCP, default 8443) and `80/tcp` for IP-certificate issuance and renewal. If port 80 is held by another container or service during issuance, EasyXray stops it and restores it afterwards.

## ❓ FAQ

**Do I need a domain?**

No. The certificate is a fixed IP certificate for the VPS address, issued and renewed automatically.

**How often does the certificate renew?**

IP certificates live about 6 days. A daily cron checks and renews when fewer than two days remain, then restarts the nodes and regenerates subscriptions.

**Will updates break my clients?**

No. Keys persist in `data/keys.env`; updates and encryption switches only re-render configs. After an encryption switch, re-import the link.

**Which clients work?**

v2rayN, Shadowrocket and mihomo/Clash.Meta are covered by the links and subscriptions. The client must support XHTTP + REALITY + Vision and ML-KEM-768 VLESS Encryption for the VLESS node.

**Where is everything installed?**

`/opt/docker/EasyXray`. Run `EasyXray` for the menu.

## 📄 License

MIT. See [LICENSE](LICENSE).
