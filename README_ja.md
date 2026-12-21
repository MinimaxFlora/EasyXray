<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · IP証明書と購読の自動化</b><br>
  1コマンドでVPSに2ノードをデプロイ：言語を選ぶだけ、あとは全自動。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

日本語 · [English](README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [한국어](README_ko.md) · [Русский](README_ru.md) · [فارسی](README_fa.md)

[**インストール**](#-インストール) · [**耐量子暗号**](#-耐量子暗号) · [**購読**](#-購読) · [**ドキュメント**](docs/README.md)

</div>

---

**EasyXray** は1つのDockerコンテナで2つのノードを動かします：TCPの **VLESS**（**XHTTP + XTLS Vision + REALITY**、耐量子 **ML-KEM-768** VLESS Encryption）と、ポートホッピング対応のUDP **Hysteria2**。どちらも共有リンク、QRコード、HTTPS購読（v2rayN/Shadowrocket向けbase64、mihomo向けYAML）で提供されます。

## ✨ 特徴

|  |  |
| --- | --- |
| 🚀 **1コマンド** | Dockerが無ければ自動インストール。鍵、IP証明書、リンク、購読はすべて自動 |
| 🌐 **UI言語は4つ** | 初回に言語だけ質問：中文 / English / Русский / فارسی。その後は全自動 |
| 🔐 **デフォルトで耐量子** | VLESS Encryptionは `mlkem768-random` がデフォルト。native/xorpub/randomはメニューで切替、鍵は変わらない |
| 📡 **TCP + UDP** | VLESSはTCP、Hysteria2はUDP＋2800-3500ポートホッピング。どちらも443がデフォルトで、使用中なら自動で繰り下げ |
| 📜 **固定IP証明書** | Let’s Encrypt IP証明書を自動発行・自動更新（毎日確認、残り2日未満で更新）。ドメイン不要 |
| 🔗 **2つの購読** | HTTPS base64 + mihomo YAML、どちらも両ノード入り |

## 🚀 インストール

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

初回はUI言語を1つ聞くだけで、あとは `/opt/docker/EasyXray` へ全自動デプロイします：Docker（無ければ）インストール、イメージ取得、鍵生成、IP証明書発行、両ノードと購読の起動、`EasyXray` ショートカット設置。完了すると、base64とClashの購読URL、保存したノードリンクとQRコード画像のパスを含む情報ボックスを1つだけ表示します。

言語質問も省略（中国語UI、完全無人）：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要件：root権限のあるLinux VPS。ホストのファイアウォールとクラウドのセキュリティグループで **443/tcp**、**443/udp + 2800-3500/udp**、購読ポート（デフォルト **8443/tcp**）、証明書発行/更新用の **80/tcp** を許可してください。

## 🎛 メニュー

デプロイ後はどこでも `EasyXray`（または `easyxray`）を実行：

```text
1 更新を確認
2 VLESS耐量子暗号の切替
3 ノード情報
4 終了
```

メニューはこの4つだけです。更新確認は最新イメージと管理スクリプトを取得し、変化がある時だけ再起動します。ノード情報は同じ情報ボックスを再表示します。

## 📦 2つのノード

| ノード | 構成 | ポート | 証明書 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY（`www.lovelive-anime.jp`）· XTLS Vision · VLESS Encryption | `443/tcp` | 不要（REALITYが対象サイトのTLSを借用） |
| **Hysteria2** | QUIC / HTTP-3、Xrayネイティブ、ポートホッピング2800-3500 | `443/udp` | Let’s Encrypt IP証明書、自動発行・更新 |

443が使用中の場合、各プロトコルは 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 の順に繰り下がります。購読はVLESSと重ならない最初の空き443系TCPポート（8443優先）を使います。

## 🔐 耐量子暗号

VLESS Encryptionのデフォルトは **`mlkem768-random`**：ML-KEM-768耐量子鍵交換＋完全ランダムな見た目です。メニュー2で3つのML-KEM-768外観（`native`、`xorpub`＝ハンドシェイク鍵を隠す、`random`）を切替できます。鍵は一切変わりません。切替後はリンクを再インポートするか購読を更新してください。`x25519-native/xorpub/random` は `.env` で手動設定すれば使えます。

## 🔗 購読

両ノード入りのHTTPS購読を2つ自動生成します。パスにはランダムトークンが付きます：

- **base64** — v2rayN、Shadowrocket、その他一般的なクライアント
- **mihomo YAML** — mihomo / Clash.Meta（Hy2ポートホッピング含む）

URLはデプロイ時に表示され、メニュー3でも確認でき、`data/sub/urls.txt` にも保存されます。秘密情報として扱ってください。

## 📁 ファイル

すべて `/opt/docker/EasyXray` の下にあります：

- `data/links.txt` — VLESS + Hysteria2 共有リンク
- `data/sub/urls.txt` — 購読URL
- `data/qr-vless.png / data/qr-hy2.png` — QRコード画像
- `data/connection-info.txt` — ノードパラメータ
- `data/keys.env` — 全秘密鍵——バックアップし、共有しないこと
- `.env` — 設定：言語、ポート、暗号モード、SNI

## 🔥 ポートとファイアウォール

ホストのファイアウォールとクラウドのセキュリティグループで許可：VLESSポート（TCP、デフォルト443）、Hysteria2ポート（UDP、デフォルト443）、ホッピング範囲 `2800-3500/udp`、購読ポート（TCP、デフォルト8443）、IP証明書発行/更新用の `80/tcp`。発行時に80番を他のコンテナやサービスが使っていれば、EasyXrayが止めて発行後に戻します。

## ❓ FAQ

**ドメインは必要ですか？**

不要です。証明書はVPSのIPに対する固定IP証明書で、自動発行・自動更新されます。

**証明書はどのくらいで更新されますか？**

IP証明書は約6日有効です。毎日確認し、残り2日未満で自動更新してノードを再起動し、購読を再生成します。

**更新でクライアントは使えなくなりますか？**

なりません。鍵は `data/keys.env` に残り、更新や暗号切替は設定の再生成だけです。暗号切替後はリンクを再インポートしてください。

**どのクライアントが使えますか？**

v2rayN、Shadowrocket、mihomo/Clash.Meta向けにリンクと購読があります。VLESSノードにはXHTTP + REALITY + VisionとML-KEM-768 VLESS Encryption対応が必要です。

**どこにインストールされますか？**

`/opt/docker/EasyXray`。`EasyXray` でメニューを開きます。

## 📄 ライセンス

MIT。[LICENSE](LICENSE) を参照。
