<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · 自动证书与订阅</b><br>
  一条命令在 VPS 上部署：密钥自动生成，双节点链接、二维码、订阅链接直接打印给你。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

简体中文 · [繁體中文](README_zh_TW.md) · [English](README.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

[**一键部署**](#-一键部署) · [**加密模式**](#-vless-encryption-加密模式) · [**订阅**](#-订阅) · [**文档**](docs/README.md)

</div>

---

**EasyXray**（原 Xray-Docker）在一个 Docker 容器里部署两个节点：TCP 的 **VLESS** 节点（**XHTTP + XTLS Vision + REALITY**）和 UDP 的 **Hysteria2** 节点（自动申请 IP 证书）。一个 TCP、一个 UDP，覆盖大多数网络环境；两个节点都以分享链接、二维码和 HTTPS 订阅（v2rayN / 小火箭用 base64，mihomo 用 YAML）交付。

## ✨ 亮点

|  |  |
| --- | --- |
| 🚀 **一条命令** | 没 Docker 自动装，拉镜像、生成全部密钥、申请 IP 证书、打印链接/二维码/订阅；全自动模式不提问 |
| 🔐 **六种加密模式** | VLESS Encryption 的认证与外观任选：X25519 或后量子 ML-KEM-768，各有 `native` / `xorpub` / `random` |
| 📡 **TCP + UDP 双节点** | VLESS（XHTTP + Vision + REALITY）走 TCP，Hysteria2 走 UDP；端口都可自定义，也可相同 |
| 📜 **自动 IP 证书** | acme.sh 申请 Let's Encrypt IP 证书并自动续期；菜单里也可改用域名证书 |
| 🔗 **双订阅** | HTTPS base64 订阅（v2rayN / 小火箭）+ mihomo YAML 订阅，都包含两个节点 |
| ♻️ **密钥稳定** | 密钥保存在 `data/keys.env`，重启、更新、切换加密模式都不会让已部署客户端失效 |

## 🚀 一键部署

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

部署时只问一个问题：六种 VLESS Encryption 选哪种（回车默认 ML-KEM-768 native），选完自动部署 VLESS + Hysteria2、自动申请 IP 证书并生成 base64 + mihomo 订阅。连这一步也跳过、全默认：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要求：Linux VPS；安全组放行 **443/tcp**、**443/udp + 2800-3500/udp**（Hy2 端口跳跃范围；443 被占用时 VLESS/Hy2 按 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 顺序自动顺延）、**8443/tcp**（订阅），申请/续期证书时 **80/tcp** 可达且空闲。没有 Docker 会自动安装。

装完用菜单管理（或快捷命令 `easyxray`）：

```bash
cd /opt/docker/EasyXray && sudo bash manage.sh
```

```text
基础功能：1 安装/启动  2 更新镜像  3 卸载
服务管理：4 状态  5 启动  6 停止  7 重启  8 日志
节点管理：9 链接+二维码（VLESS+Hy2）  10 导出 client.json  11 轮换密钥
配置管理：12 编辑 .env  13 备份 data
订阅：14 申请证书（域名/IP）  15 生成订阅（base64+mihomo，自动补 IP 证书）
16 安装快捷命令  17 设置加密模式（六选一）
0 退出
```

也可以不进菜单：`manage.sh install|links|client|enc|cert|sub|update|rotate|log|backup`。

纯 Compose 也行，入口脚本会在首次启动时生成密钥和配置：

```bash
docker compose up -d
docker compose logs xray | grep -E '^(vless|hysteria2)://'
```

## 📦 两个节点

| 节点 | 组合 | 端口 | 证书 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP 传输 · REALITY 伪装（`www.lovelive-anime.jp`）· XTLS Vision 流控 · VLESS Encryption | `PORT`/tcp（443） | 不需要（REALITY 借用目标站 TLS） |
| **Hysteria2** | QUIC / HTTP-3，Xray 原生入站，兼容官方客户端 | `HY2_PORT`/udp（443） | Let's Encrypt IP 证书，自动申请续期 |

VLESS 节点要求客户端支持 VLESS Encryption（Xray-core ≥ 25.10；近期 v2rayN、小火箭、mihomo 都支持）。Hysteria2 在 v2rayN、小火箭、mihomo、sing-box 类客户端和官方客户端里都能用。

## 🔐 VLESS Encryption 加密模式

安装时选、菜单 17 选、或改 `.env` 的 `VLESS_ENC`。切换不轮换密钥，客户端重新导入链接即可。

| `VLESS_ENC` | 认证 | 外观 | 链接/二维码大小 |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | 原生握手 | 短 |
| `x25519-xorpub` | X25519 | 隐藏握手公钥 | 短 |
| `x25519-random` | X25519 | 全流量随机外观 | 短 |
| `mlkem768-native` | ML-KEM-768（后量子） | 原生握手 | 长 |
| `mlkem768-xorpub` | ML-KEM-768（后量子） | 隐藏握手公钥 | 长 |
| `mlkem768-random` | ML-KEM-768（后量子） | 全流量随机外观 | 长 |

每种模式的临时密钥交换都是后量子的；区别在长期认证密钥和流量外观。ML-KEM-768 链接约 1.6 KB，二维码天生密——终端二维码已用最小形式（半高块 + 最低纠错），订阅链接则完全不用扫码。

## 🔗 订阅

安装后自动生成（证书成功时），通过 HTTPS 8443 端口的随机 token 路径提供：

```text
v2rayN / 小火箭 / base64：https://<IP或域名>:8443/<token>/base64.txt
mihomo / Clash：          https://<IP或域名>:8443/<token>/mihomo.yaml
```

两份都包含 VLESS + Hysteria2 两个节点。随时可 `sudo bash manage.sh sub` 重新生成；安装时证书失败（多半是 80 端口没放行）它也会自动重试，期间 VLESS 不受影响。

## ⚙️ 配置

都在 `.env` 里，改完 `docker compose up -d` 生效；配置和链接每次启动重渲染，密钥不变。

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `PORT` | `443` | VLESS 对外端口（TCP） |
| `HY2_PORT` | `443` | Hysteria2 对外端口（UDP），可与 `PORT` 相同 |
| `VLESS_ENC` | `mlkem768-native` | 加密模式（见上表） |
| `SNI` | `www.lovelive-anime.jp` | 伪装站点 = REALITY target = serverName |
| `SERVER_ADDR` | 空 | 链接里的公网 IP/域名，空=自动探测 |
| `NODE_NAME` | `EasyXray` | 客户端节点名（仅 ASCII），Hy2 自动加 `-Hy2` |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP) |
| `SUB_PORT` | `8443` | HTTPS 订阅端口 |
| `IMAGE` | `dockorae/xray-core:latest` | 镜像；`latest` 跟随最新内核 |

## 📁 目录结构

```text
.
├── install.sh               # 一键 bootstrap
├── manage.sh                # 菜单/CLI（安装、链接、证书、订阅…）
├── docker-compose.yml       # xray 服务 + nginx 订阅服务
├── Dockerfile               # 官方 xray 二进制 + Alpine
├── docker/entrypoint.sh     # 密钥生成 + 配置/链接渲染
├── .env                     # 端口、加密模式、SNI、节点名
├── docs/                    # 架构、配置、排障文档（英文）
├── tests/run.sh             # 单元测试（stub 内核，无需 Docker）
└── data/                    # 首次启动后出现，挂载进容器
    ├── keys.env             # ★ 全部密钥（0600），备份它
    ├── server.json / client.json
    ├── links.txt            # vless:// + hysteria2:// 链接
    ├── certs/               # acme.sh 证书
    └── sub/                 # 订阅文件 + nginx 配置
```

## 🏗 镜像与 CI

| 来源 | 地址 |
| --- | --- |
| Docker Hub | [`dockorae/xray-core`](https://hub.docker.com/r/dockorae/xray-core) |
| GHCR | [`ghcr.io/minimaxflora/xray-core`](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core) |
| 架构 | `linux/amd64` + `linux/arm64` |
| 标签 | `latest` + `v<内核版本>`，自动跟随 Xray-core 最新版 |

镜像名是改名前的历史名称，保留是为了已有拉取不受影响。构建工作流发布前会冒烟测试（六种加密模式、Hy2 入站、`xray run -test`）；QC 跑 ShellCheck、shfmt、YAML 和单元测试。

## 🛡 安全

- `data/keys.env`、`data/links.txt`、`data/client.json` 和订阅链接等同于节点所有权，不要提交 git、不要外传。泄露后 `sudo bash manage.sh rotate` 并重新生成订阅。
- 服务端封 `geoip:cn` / `geosite:cn` 出站，不开 API，每节点单用户。
- 定期 `sudo bash manage.sh update` 跟进内核安全更新。

## ❓ FAQ

<details>
<summary><b>装完没有 Hysteria2 / 订阅</b></summary>

IP 证书需要 **80/tcp** 可达且空闲（HTTP-01）。VLESS 不受影响。放行 80 后执行 `sudo bash manage.sh sub`，会自动补证书并生成双订阅。

</details>

<details>
<summary><b>二维码太大扫不了</b></summary>

ML-KEM-768 链接约 1.6 KB。用订阅链接或复制链接文本；切到 X25519 模式（菜单 17）链接会短很多；`NO_QR=1 bash manage.sh links` 可关掉二维码。PNG 在 `data/qr-vless.png` / `data/qr-hy2.png`。

</details>

<details>
<summary><b>从 Xray-Docker 升级</b></summary>

重跑安装脚本会复用 `/opt/docker/EasyXray` 和它的 `data/keys.env`，缺失字段（X25519 密钥对、Hy2 密码）原地补齐，已有客户端不受影响；默认 ML-KEM-768 native 模式下 VLESS 链接不变。

</details>

<details>
<summary><b>改端口</b></summary>

改 `.env` 的 `PORT` / `HY2_PORT`（或安装时回答提示），然后 `docker compose up -d`。链接和订阅自动跟随，记得同步安全组。

</details>

## 📄 License

[MIT](LICENSE) · Copyright (c) 2026 MinimaxFlora。Xray-core 与 Hysteria2 是其各自作者的项目，本仓库只做打包与配置。
