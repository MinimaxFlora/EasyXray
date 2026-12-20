<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · 自動憑證與訂閱</b><br>
  一條指令在 VPS 上部署：金鑰自動產生，雙節點連結、QR Code、訂閱連結直接印給你。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[简体中文](README_zh.md) · 繁體中文 · [English](README.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

[**一鍵部署**](#-一鍵部署) · [**加密模式**](#-vless-encryption-加密模式) · [**訂閱**](#-訂閱) · [**文件**](docs/README.md)

</div>

---

**EasyXray**（原 Xray-Docker）在一個 Docker 容器裡部署兩個節點：TCP 的 **VLESS** 節點（**XHTTP + XTLS Vision + REALITY**）和 UDP 的 **Hysteria2** 節點（自動申請 IP 憑證）。一個 TCP、一個 UDP，涵蓋大多數網路環境；兩個節點都以分享連結、QR Code 和 HTTPS 訂閱（v2rayN / Shadowrocket 用 base64，mihomo 用 YAML）交付。

## ✨ 亮點

|  |  |
| --- | --- |
| 🚀 **一條指令** | 沒 Docker 自動裝，拉映像檔、產生全部金鑰、申請 IP 憑證、印出連結/QR Code/訂閱；全自動模式不提問 |
| 🔐 **六種加密模式** | VLESS Encryption 的驗證與外觀任選：X25519 或後量子 ML-KEM-768，各有 `native` / `xorpub` / `random` |
| 📡 **TCP + UDP 雙節點** | VLESS（XHTTP + Vision + REALITY）走 TCP，Hysteria2 走 UDP；連接埠都可自訂，也可相同 |
| 📜 **自動 IP 憑證** | acme.sh 申請 Let's Encrypt IP 憑證並自動續期；選單裡也可改用網域憑證 |
| 🔗 **雙訂閱** | HTTPS base64 訂閱（v2rayN / Shadowrocket）+ mihomo YAML 訂閱，都包含兩個節點 |
| ♻️ **金鑰穩定** | 金鑰保存在 `data/keys.env`，重新啟動、更新、切換加密模式都不會讓已部署的用戶端失效 |

## 🚀 一鍵部署

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

部署時只問一個問題：六種 VLESS Encryption 選哪種（Enter 預設 ML-KEM-768 native），選完自動部署 VLESS + Hysteria2、自動申請 IP 憑證並生成 base64 + mihomo 訂閱。連這一步也跳過、全預設：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要求：Linux VPS；安全群組放行 **443/tcp**、**443/udp + 2800-3500/udp**（Hy2 連接埠跳躍範圍；443 被佔用時按 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 順序自動順延）、**8443/tcp**（訂閱），申請/續期憑證時 **80/tcp** 可達且空閒。沒有 Docker 會自動安裝。

裝完用選單管理（或快捷指令 `easyxray`）：

```bash
cd /opt/docker/EasyXray && sudo bash manage.sh
```

```text
基礎功能：1 安裝/啟動  2 更新映像檔  3 解除安裝
服務管理：4 狀態  5 啟動  6 停止  7 重新啟動  8 日誌
節點管理：9 連結+QR Code（VLESS+Hy2）  10 匯出 client.json  11 輪換金鑰
設定管理：12 編輯 .env  13 備份 data
訂閱：14 申請憑證（網域/IP）  15 產生訂閱（base64+mihomo，自動補 IP 憑證）
16 安裝快捷指令  17 設定加密模式（六選一）
0 離開
```

也可以不進選單：`manage.sh install|links|client|enc|cert|sub|update|rotate|log|backup`。

純 Compose 也行，進入點腳本會在首次啟動時產生金鑰和設定：

```bash
docker compose up -d
docker compose logs xray | grep -E '^(vless|hysteria2)://'
```

## 📦 兩個節點

| 節點 | 組合 | 連接埠 | 憑證 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP 傳輸 · REALITY 偽裝（`www.lovelive-anime.jp`）· XTLS Vision 流控 · VLESS Encryption | `PORT`/tcp（443） | 不需要（REALITY 借用目標站 TLS） |
| **Hysteria2** | QUIC / HTTP-3，Xray 原生入站，相容官方用戶端 | `HY2_PORT`/udp（443） | Let's Encrypt IP 憑證，自動申請續期 |

VLESS 節點要求用戶端支援 VLESS Encryption（Xray-core ≥ 25.10；近期 v2rayN、Shadowrocket、mihomo 都支援）。Hysteria2 在 v2rayN、Shadowrocket、mihomo、sing-box 類用戶端和官方用戶端裡都能用。

## 🔐 VLESS Encryption 加密模式

安裝時選、選單 17 選、或改 `.env` 的 `VLESS_ENC`。切換不輪換金鑰，用戶端重新匯入連結即可。

| `VLESS_ENC` | 驗證 | 外觀 | 連結/QR Code 大小 |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | 原生交握 | 短 |
| `x25519-xorpub` | X25519 | 隱藏交握公鑰 | 短 |
| `x25519-random` | X25519 | 全流量隨機外觀 | 短 |
| `mlkem768-native` | ML-KEM-768（後量子） | 原生交握 | 長 |
| `mlkem768-xorpub` | ML-KEM-768（後量子） | 隱藏交握公鑰 | 長 |
| `mlkem768-random` | ML-KEM-768（後量子） | 全流量隨機外觀 | 長 |

每種模式的臨時金鑰交換都是後量子的；差別在長期驗證金鑰和流量外觀。ML-KEM-768 連結約 1.6 KB，QR Code 天生密——終端機 QR Code 已用最小形式（半高區塊 + 最低糾錯），訂閱連結則完全不用掃碼。

## 🔗 訂閱

安裝後自動產生（憑證成功時），透過 HTTPS 8443 連接埠的隨機 token 路徑提供：

```text
v2rayN / Shadowrocket / base64：https://<IP或網域>:8443/<token>/base64.txt
mihomo / Clash：                https://<IP或網域>:8443/<token>/mihomo.yaml
```

兩份都包含 VLESS + Hysteria2 兩個節點。隨時可 `sudo bash manage.sh sub` 重新產生；安裝時憑證失敗（多半是 80 連接埠沒放行）它也會自動重試，期間 VLESS 不受影響。

## ⚙️ 設定

都在 `.env` 裡，改完 `docker compose up -d` 生效；設定和連結每次啟動重新渲染，金鑰不變。

| 變數 | 預設值 | 說明 |
| --- | --- | --- |
| `PORT` | `443` | VLESS 對外連接埠（TCP） |
| `HY2_PORT` | `443` | Hysteria2 對外連接埠（UDP），可與 `PORT` 相同 |
| `VLESS_ENC` | `mlkem768-native` | 加密模式（見上表） |
| `SNI` | `www.lovelive-anime.jp` | 偽裝網站 = REALITY target = serverName |
| `SERVER_ADDR` | 空 | 連結裡的公網 IP/網域，空=自動偵測 |
| `NODE_NAME` | `EasyXray` | 用戶端節點名稱（僅 ASCII），Hy2 自動加 `-Hy2` |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP) |
| `SUB_PORT` | `8443` | HTTPS 訂閱連接埠 |
| `IMAGE` | `dockorae/xray-core:latest` | 映像檔；`latest` 跟隨最新核心 |

## 📁 目錄結構

```text
.
├── install.sh               # 一鍵 bootstrap
├── manage.sh                # 選單/CLI（安裝、連結、憑證、訂閱…）
├── docker-compose.yml       # xray 服務 + nginx 訂閱服務
├── Dockerfile               # 官方 xray 二進位檔 + Alpine
├── docker/entrypoint.sh     # 金鑰產生 + 設定/連結渲染
├── .env                     # 連接埠、加密模式、SNI、節點名稱
├── docs/                    # 架構、設定、排障文件（英文）
├── tests/run.sh             # 單元測試（stub 核心，無需 Docker）
└── data/                    # 首次啟動後出現，掛載進容器
    ├── keys.env             # ★ 全部金鑰（0600），備份它
    ├── server.json / client.json
    ├── links.txt            # vless:// + hysteria2:// 連結
    ├── certs/               # acme.sh 憑證
    └── sub/                 # 訂閱檔案 + nginx 設定
```

## 🏗 映像檔與 CI

| 來源 | 位址 |
| --- | --- |
| Docker Hub | [`dockorae/xray-core`](https://hub.docker.com/r/dockorae/xray-core) |
| GHCR | [`ghcr.io/minimaxflora/xray-core`](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core) |
| 架構 | `linux/amd64` + `linux/arm64` |
| 標籤 | `latest` + `v<核心版本>`，自動跟隨 Xray-core 最新版 |

映像檔名稱是改名前的歷史名稱，保留是為了已有拉取不受影響。建置工作流程發布前會冒煙測試（六種加密模式、Hy2 入站、`xray run -test`）；QC 跑 ShellCheck、shfmt、YAML 和單元測試。

## 🛡 安全

- `data/keys.env`、`data/links.txt`、`data/client.json` 和訂閱連結等同於節點所有權，不要提交 git、不要外傳。外洩後 `sudo bash manage.sh rotate` 並重新產生訂閱。
- 伺服器端封 `geoip:cn` / `geosite:cn` 出站，不開 API，每節點單一使用者。
- 定期 `sudo bash manage.sh update` 跟進核心安全更新。

## ❓ FAQ

<details>
<summary><b>裝完沒有 Hysteria2 / 訂閱</b></summary>

IP 憑證需要 **80/tcp** 可達且空閒（HTTP-01）。VLESS 不受影響。放行 80 後執行 `sudo bash manage.sh sub`，會自動補憑證並產生雙訂閱。

</details>

<details>
<summary><b>QR Code 太大掃不了</b></summary>

ML-KEM-768 連結約 1.6 KB。用訂閱連結或複製連結文字；切到 X25519 模式（選單 17）連結會短很多；`NO_QR=1 bash manage.sh links` 可關掉 QR Code。PNG 在 `data/qr-vless.png` / `data/qr-hy2.png`。

</details>

<details>
<summary><b>從 Xray-Docker 升級</b></summary>

重跑安裝腳本會複用 `/opt/docker/EasyXray` 和它的 `data/keys.env`，缺失欄位（X25519 金鑰對、Hy2 密碼）原地補齊，已有用戶端不受影響；預設 ML-KEM-768 native 模式下 VLESS 連結不變。

</details>

<details>
<summary><b>改連接埠</b></summary>

改 `.env` 的 `PORT` / `HY2_PORT`（或安裝時回答提示），然後 `docker compose up -d`。連結和訂閱自動跟隨，記得同步安全群組。

</details>

## 📄 License

[MIT](LICENSE) · Copyright (c) 2026 MinimaxFlora。Xray-core 與 Hysteria2 是其各自作者的專案，本儲存庫只做打包與設定。
