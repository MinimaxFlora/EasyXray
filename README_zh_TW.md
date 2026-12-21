<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · 自動 IP 憑證與訂閱</b><br>
  一條命令在 VPS 上部署雙節點：先選語言，其餘全部自動。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

繁體中文 · [简体中文](README_zh.md) · [English](README.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [Русский](README_ru.md) · [فارسی](README_fa.md)

[**一鍵部署**](#-一鍵部署) · [**後量子加密**](#-後量子加密) · [**訂閱**](#-訂閱) · [**文件**](docs/README.md)

</div>

---

**EasyXray** 在一個 Docker 容器裡部署兩個節點：TCP 的 **VLESS** 節點（**XHTTP + XTLS Vision + REALITY**，帶後量子 **ML-KEM-768** VLESS Encryption）和 UDP 的 **Hysteria2** 節點（支援連接埠跳躍）。兩個節點都以分享連結、QR Code 和 HTTPS 訂閱（v2rayN/小火箭用 base64，mihomo 用 YAML）交付。

## ✨ 亮點

|  |  |
| --- | --- |
| 🚀 **一條命令** | 沒 Docker 自動裝，金鑰、IP 憑證、連結、訂閱全部自動產生 |
| 🌐 **四種介面語言** | 安裝時只問語言：中文 / English / Русский / فارسی，之後全自動部署 |
| 🔐 **預設後量子** | VLESS Encryption 預設 `mlkem768-random`，選單裡切換 native/xorpub/random，金鑰不輪換 |
| 📡 **TCP + UDP 雙節點** | VLESS 走 TCP，Hysteria2 走 UDP 並支援 2800-3500 連接埠跳躍；都預設 443，被佔用自動順延 |
| 📜 **固定 IP 憑證** | Let’s Encrypt IP 憑證自動申請、自動續簽（每天檢查，剩不到 2 天就續），不需要網域 |
| 🔗 **雙訂閱** | HTTPS base64 + mihomo YAML，都包含兩個節點 |

## 🚀 一鍵部署

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

安裝時只問一個問題——介面語言——之後全自動部署到 `/opt/docker/EasyXray`：裝 Docker（如果沒有）、拉映像、產生金鑰、申請 IP 憑證、啟動雙節點和訂閱、安裝 `EasyXray` 快捷命令。部署完成只輸出一個節點資訊框，框裡包含 base64 與 Clash 兩個訂閱連結，以及節點連結和 QR Code 圖片的儲存路徑。

連語言也不問、全預設（中文介面）：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要求：Linux VPS、root 權限；主機防火牆和雲端安全群組放行 **443/tcp**、**443/udp + 2800-3500/udp**、訂閱連接埠（預設 **8443/tcp**）和申請/續簽憑證用的 **80/tcp**。

## 🎛 選單

部署完在任意目錄執行 `EasyXray`（或 `easyxray`）：

```text
1 檢測更新
2 VLESS 後量子加密切換
3 節點資訊
4 退出
```

選單就這四項。檢測更新會拉取最新映像和管理腳本，有變化才重啟；節點資訊會重新輸出同一個資訊框。

## 📦 兩個節點

| 節點 | 組合 | 連接埠 | 憑證 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY（`www.lovelive-anime.jp`）· XTLS Vision · VLESS Encryption | `443/tcp` | 不需要（REALITY 借用目標站 TLS） |
| **Hysteria2** | QUIC / HTTP-3，Xray 原生入站，連接埠跳躍 2800-3500 | `443/udp` | Let’s Encrypt IP 憑證，自動申請續簽 |

443 被佔用時，兩個協定各自按 443、8443、9443、7443、10443、4443、5443、6443 順序順延；訂閱取第一個空閒的 443 系 TCP 連接埠（不與 VLESS 衝突，優先 8443）。

## 🔐 後量子加密

VLESS Encryption 預設 **`mlkem768-random`**：ML-KEM-768 後量子金鑰交換 + 全流量隨機外觀。選單第 2 項在三種 ML-KEM-768 外觀間切換——`native`、`xorpub`（隱藏握手公鑰）、`random`——不輪換任何金鑰；切換後重新匯入連結或重新整理訂閱。`x25519-native/xorpub/random` 仍可在 `.env` 裡手動設定。

## 🔗 訂閱

自動產生兩個 HTTPS 訂閱，都包含兩個節點，路徑帶隨機 token：

- **base64** — v2rayN、小火箭及大多數通用用戶端
- **mihomo YAML** — mihomo / Clash.Meta，含 Hy2 連接埠跳躍

訂閱連結部署時直接輸出，選單第 3 項可再看，也儲存在 `data/sub/urls.txt`。請當作金鑰保管。

## 📁 檔案位置

全部檔案在 `/opt/docker/EasyXray`：

- `data/links.txt` — VLESS + Hysteria2 節點連結
- `data/sub/urls.txt` — 訂閱連結
- `data/qr-vless.png / data/qr-hy2.png` — QR Code 圖片
- `data/connection-info.txt` — 節點參數
- `data/keys.env` — 全部金鑰——請備份，不要外傳
- `.env` — 設定：語言、連接埠、加密模式、SNI

## 🔥 連接埠與防火牆

主機防火牆和雲端安全群組放行：VLESS 連接埠（TCP，預設 443）、Hysteria2 連接埠（UDP，預設 443）、跳躍範圍 `2800-3500/udp`、訂閱連接埠（TCP，預設 8443）、申請/續簽 IP 憑證用的 `80/tcp`。簽發時 80 連接埠若被其他容器或服務佔用，EasyXray 會先停掉它、簽完再恢復。

## ❓ FAQ

**需要網域嗎？**

不需要。憑證是固定 IP 憑證，簽給 VPS 的 IP，自動申請和續簽。

**憑證多久續一次？**

IP 憑證有效期約 6 天。每天定時檢查，剩不到 2 天就自動續簽，然後重啟節點並重新產生訂閱。

**更新會讓用戶端失效嗎？**

不會。金鑰儲存在 `data/keys.env`，更新和切換加密只重新渲染設定。切換加密後重新匯入連結即可。

**哪些用戶端能用？**

連結和訂閱涵蓋 v2rayN、小火箭、mihomo/Clash.Meta。VLESS 節點要求用戶端支援 XHTTP + REALITY + Vision 和 ML-KEM-768 VLESS Encryption。

**裝在哪裡？**

`/opt/docker/EasyXray`，執行 `EasyXray` 開啟選單。

## 📄 License

MIT，見 [LICENSE](LICENSE)。
