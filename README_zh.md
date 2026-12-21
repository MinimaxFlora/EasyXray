<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · 自动 IP 证书与订阅</b><br>
  一条命令在 VPS 上部署双节点：先选语言，其余全部自动。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

简体中文 · [繁體中文](README_zh_TW.md) · [English](README.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [Русский](README_ru.md) · [فارسی](README_fa.md)

[**一键部署**](#-一键部署) · [**后量子加密**](#-后量子加密) · [**订阅**](#-订阅) · [**文档**](docs/README.md)

</div>

---

**EasyXray** 在一个 Docker 容器里部署两个节点：TCP 的 **VLESS** 节点（**XHTTP + XTLS Vision + REALITY**，带后量子 **ML-KEM-768** VLESS Encryption）和 UDP 的 **Hysteria2** 节点（支持端口跳跃）。两个节点都以分享链接、二维码和 HTTPS 订阅（v2rayN/小火箭用 base64，mihomo 用 YAML）交付。

## ✨ 亮点

|  |  |
| --- | --- |
| 🚀 **一条命令** | 没 Docker 自动装，密钥、IP 证书、链接、订阅全部自动生成 |
| 🌐 **四种界面语言** | 安装时只问语言：中文 / English / Русский / فارسی，之后全自动部署 |
| 🔐 **默认后量子** | VLESS Encryption 默认 `mlkem768-random`，菜单里切换 native/xorpub/random，密钥不轮换 |
| 📡 **TCP + UDP 双节点** | VLESS 走 TCP，Hysteria2 走 UDP 并支持 2800-3500 端口跳跃；都默认 443，被占用自动顺延 |
| 📜 **固定 IP 证书** | Let’s Encrypt IP 证书自动申请、自动续签（每天检查，剩不到 2 天就续），不需要域名 |
| 🔗 **双订阅** | HTTPS base64 + mihomo YAML，都包含两个节点 |

## 🚀 一键部署

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

安装时只问一个问题——界面语言——之后全自动部署到 `/opt/docker/EasyXray`：装 Docker（如果没有）、拉镜像、生成密钥、申请 IP 证书、启动双节点和订阅、安装 `EasyXray` 快捷命令。部署完成只输出一个节点信息框，框里包含 base64 与 Clash 两个订阅链接，以及节点链接和二维码图片的保存路径。

连语言也不问、全默认（中文界面）：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要求：Linux VPS、root 权限；主机防火墙和云安全组放行 **443/tcp**、**443/udp + 2800-3500/udp**、订阅端口（默认 **8443/tcp**）和申请/续签证书用的 **80/tcp**。

## 🎛 菜单

部署完在任意目录执行 `EasyXray`（或 `easyxray`）：

```text
1 检测更新
2 VLESS 后量子加密切换
3 节点信息
4 退出
```

菜单就这四项。检测更新会拉取最新镜像和管理脚本，有变化才重启；节点信息会重新输出同一个信息框。

## 📦 两个节点

| 节点 | 组合 | 端口 | 证书 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY（`www.lovelive-anime.jp`）· XTLS Vision · VLESS Encryption | `443/tcp` | 不需要（REALITY 借用目标站 TLS） |
| **Hysteria2** | QUIC / HTTP-3，Xray 原生入站，端口跳跃 2800-3500 | `443/udp` | Let’s Encrypt IP 证书，自动申请续签 |

443 被占用时，两个协议各自按 443、8443、9443、7443、10443、4443、5443、6443 顺序顺延；订阅取第一个空闲的 443 系 TCP 端口（不与 VLESS 冲突，优先 8443）。

## 🔐 后量子加密

VLESS Encryption 默认 **`mlkem768-random`**：ML-KEM-768 后量子密钥交换 + 全流量随机外观。菜单第 2 项在三种 ML-KEM-768 外观间切换——`native`、`xorpub`（隐藏握手公钥）、`random`——不轮换任何密钥；切换后重新导入链接或刷新订阅。`x25519-native/xorpub/random` 仍可在 `.env` 里手动设置。

## 🔗 订阅

自动生成两个 HTTPS 订阅，都包含两个节点，路径带随机 token：

- **base64** — v2rayN、小火箭及大多数通用客户端
- **mihomo YAML** — mihomo / Clash.Meta，含 Hy2 端口跳跃

订阅链接部署时直接输出，菜单第 3 项可再看，也保存在 `data/sub/urls.txt`。请当作密钥保管。

## 📁 文件位置

全部文件在 `/opt/docker/EasyXray`：

- `data/links.txt` — VLESS + Hysteria2 节点链接
- `data/sub/urls.txt` — 订阅链接
- `data/qr-vless.png / data/qr-hy2.png` — 二维码图片
- `data/connection-info.txt` — 节点参数
- `data/keys.env` — 全部密钥——请备份，不要外传
- `.env` — 配置：语言、端口、加密模式、SNI

## 🔥 端口与防火墙

主机防火墙和云安全组放行：VLESS 端口（TCP，默认 443）、Hysteria2 端口（UDP，默认 443）、跳跃范围 `2800-3500/udp`、订阅端口（TCP，默认 8443）、申请/续签 IP 证书用的 `80/tcp`。签发时 80 端口若被其他容器或服务占用，EasyXray 会先停掉它、签完再恢复。

## ❓ FAQ

**需要域名吗？**

不需要。证书是固定 IP 证书，签给 VPS 的 IP，自动申请和续签。

**证书多久续一次？**

IP 证书有效期约 6 天。每天定时检查，剩不到 2 天就自动续签，然后重启节点并重新生成订阅。

**更新会让客户端失效吗？**

不会。密钥保存在 `data/keys.env`，更新和切换加密只重新渲染配置。切换加密后重新导入链接即可。

**哪些客户端能用？**

链接和订阅覆盖 v2rayN、小火箭、mihomo/Clash.Meta。VLESS 节点要求客户端支持 XHTTP + REALITY + Vision 和 ML-KEM-768 VLESS Encryption。

**装在哪里？**

`/opt/docker/EasyXray`，执行 `EasyXray` 打开菜单。

## 📄 License

MIT，见 [LICENSE](LICENSE)。
