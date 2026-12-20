<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision（TCP）+ Hysteria2（UDP）· Docker · 証明書とサブスクリプションの自動化</b><br>
  VPS でコマンドを 1 つ実行するだけ：鍵は自動生成され、2 つのノードリンク、QR コード、サブスクリプション URL が表示されます。
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [English](README.md) · 日本語 · [한국어](README_ko.md)

[**クイックスタート**](#-クイックスタート) · [**暗号化モード**](#-vless-encryption-暗号化モード) · [**サブスクリプション**](#-サブスクリプション) · [**ドキュメント**](docs/README.md)

</div>

---

**EasyXray**（旧 Xray-Docker）は、1 つの Docker コンテナに 2 つのノードをデプロイします。TCP の **VLESS** ノード（**XHTTP + XTLS Vision + REALITY**）と、IP 証明書を自動取得する UDP の **Hysteria2** ノードです。TCP と UDP を 1 つずつ用意することで、ほとんどのネットワーク環境に対応できます。どちらも共有リンク、QR コード、HTTPS サブスクリプション（v2rayN / Shadowrocket 向け base64、mihomo 向け YAML）で提供されます。

## ✨ 特長

|  |  |
| --- | --- |
| 🚀 **コマンド 1 つ** | Docker がなければインストールし、イメージを取得し、すべての鍵を生成し、IP 証明書を取得して、リンク / QR コード / サブスクリプションを表示します。自動モードでは質問されません |
| 🔐 **6 種類の暗号化モード** | VLESS Encryption の認証と外観を選択できます：X25519 または耐量子 ML-KEM-768、それぞれ `native` / `xorpub` / `random` |
| 📡 **TCP + UDP** | VLESS（XHTTP + Vision + REALITY）は TCP、Hysteria2 は UDP。両方のポートは変更可能で、同じ番号にもできます |
| 📜 **IP 証明書の自動取得** | acme.sh で Let's Encrypt の IP 証明書を取得し、自動更新します。メニューからドメイン証明書も選べます |
| 🔗 **2 種類のサブスクリプション** | HTTPS の base64 サブスクリプション（v2rayN / Shadowrocket）と mihomo YAML。どちらにも 2 つのノードが含まれます |
| ♻️ **安定した鍵** | シークレットは `data/keys.env` に保存されます。再起動、更新、モード切替で既存クライアントが無効になることはありません |

## 🚀 クイックスタート

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

インストール時に聞くのは1つだけ：6種類の VLESS Encryption のどれにするか（Enter で ML-KEM-768 native）。選んだら VLESS + Hysteria2 のデプロイ、IP証明書の取得、base64 + mihomo 購読の生成まで自動です。それも省略して全デフォルトにする場合：

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

要件：Linux VPS。セキュリティグループで **443/tcp**、**443/udp + 2800-3500/udp**（Hy2 ポートホッピング範囲。443 が使用中なら 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 の順に自動で繰り下がります）、**8443/tcp**（サブスクリプション）を開放し、証明書の取得 / 更新時には **80/tcp** に到達でき、空いている必要があります。Docker がなければ自動でインストールされます。

インストール後はメニュー（または `easyxray` ショートカット）で管理できます：

```bash
cd /opt/docker/EasyXray && sudo bash manage.sh
```

```text
1 インストール / 起動   2 イメージ更新        3 アンインストール
4 状態                  5 起動                6 停止        7 再起動     8 ログ
9 リンク + QR コード    10 client.json を書き出し  11 鍵のローテーション
12 .env を編集          13 data をバックアップ
14 証明書（ドメイン / IP）                    15 サブスクリプション（base64 + mihomo）
16 ショートカットをインストール  17 VLESS Encryption モード（6 種類から選択）
0 終了
```

メニューを使わない場合：`manage.sh install|links|client|enc|cert|sub|update|rotate|log|backup`。

純粋な Compose でも動作します。エントリポイントが初回起動時に鍵を生成し、設定をレンダリングします：

```bash
docker compose up -d
docker compose logs xray | grep -E '^(vless|hysteria2)://'
```

## 📦 2 つのノード

| ノード | 構成 | ポート | 証明書 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP トランスポート · REALITY 偽装（`www.lovelive-anime.jp`）· XTLS Vision フロー · VLESS Encryption | `PORT`/tcp（443） | 不要（REALITY が対象サイトの TLS を借用） |
| **Hysteria2** | QUIC / HTTP-3、Xray ネイティブのインバウンド、公式クライアントと互換 | `HY2_PORT`/udp（443） | Let's Encrypt IP 証明書、自動取得・自動更新 |

VLESS ノードには VLESS Encryption 対応クライアントが必要です（Xray-core ≥ 25.10。最近の v2rayN、Shadowrocket、mihomo は対応しています）。Hysteria2 は v2rayN、Shadowrocket、mihomo、sing-box 系クライアント、公式 Hysteria2 クライアントで利用できます。

## 🔐 VLESS Encryption 暗号化モード

インストール時、メニュー 17、または `.env` の `VLESS_ENC` で選択できます。切り替えても鍵はローテーションされません。クライアントはリンクを再インポートするだけです。

| `VLESS_ENC` | 認証 | 外観 | リンク / QR コードのサイズ |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | 通常のハンドシェイク | 短い |
| `x25519-xorpub` | X25519 | ハンドシェイク公開鍵を隠す | 短い |
| `x25519-random` | X25519 | 完全にランダムに見える通信 | 短い |
| `mlkem768-native` | ML-KEM-768（耐量子） | 通常のハンドシェイク | 長い |
| `mlkem768-xorpub` | ML-KEM-768（耐量子） | ハンドシェイク公開鍵を隠す | 長い |
| `mlkem768-random` | ML-KEM-768（耐量子） | 完全にランダムに見える通信 | 長い |

一時的な鍵交換はどのモードでも耐量子です。違いは長期認証鍵と通信の外観です。ML-KEM-768 のリンクは約 1.6 KB あるため QR コードは密になります。ターミナルの QR 出力はすでに最小形式（半分の高さのブロック、最低の誤り訂正）になっており、サブスクリプション URL を使えばスキャン自体が不要です。

## 🔗 サブスクリプション

インストール後に自動生成され（証明書が取得できた場合）、ランダムなトークンパスで HTTPS 8443 ポートから提供されます：

```text
v2rayN / Shadowrocket / base64:  https://<IP-or-domain>:8443/<token>/base64.txt
mihomo / Clash:                  https://<IP-or-domain>:8443/<token>/mihomo.yaml
```

どちらにも VLESS と Hysteria2 の両ノードが含まれます。いつでも `sudo bash manage.sh sub` で再生成できます。インストール時に IP 証明書の取得に失敗していた場合（通常はポート 80 がブロックされているため。VLESS は問題なく動作します）は、その再試行も行います。

## ⚙️ 設定

すべて `.env` にあります。編集して `docker compose up -d` を実行してください。設定とリンクは起動時に再レンダリングされ、鍵は保持されます。

| 変数 | デフォルト | 意味 |
| --- | --- | --- |
| `PORT` | `443` | VLESS の公開ポート（TCP） |
| `HY2_PORT` | `443` | Hysteria2 の公開ポート（UDP）。`PORT` と同じでも可 |
| `VLESS_ENC` | `mlkem768-native` | 暗号化モード（上の表を参照） |
| `SNI` | `www.lovelive-anime.jp` | 偽装サイト = REALITY target = serverName |
| `SERVER_ADDR` | 空 | リンク用の公開 IP / ドメイン。空 = 自動検出 |
| `NODE_NAME` | `EasyXray` | クライアントでのノード名（ASCII）。Hy2 には `-Hy2` が付きます |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP) |
| `SUB_PORT` | `8443` | HTTPS サブスクリプションのポート |
| `IMAGE` | `dockorae/xray-core:latest` | イメージ。`latest` は最新の Xray コアに追従します |

## 📁 ディレクトリ構成

```text
.
├── install.sh               # ワンクリック bootstrap
├── manage.sh                # メニュー / CLI（install、links、cert、sub、...）
├── docker-compose.yml       # xray サービス + nginx サブスクリプションサービス
├── Dockerfile               # Alpine 上の公式 xray バイナリ
├── docker/entrypoint.sh     # 鍵生成 + 設定 / リンクのレンダリング
├── .env                     # ポート、暗号化モード、SNI、ノード名
├── docs/                    # アーキテクチャ、設定、トラブルシューティング
├── tests/run.sh             # ユニットテスト（スタブ xray、Docker 不要）
└── data/                    # 初回起動時に作成され、バインドマウントされます
    ├── keys.env             # ★ すべてのシークレット（0600）— バックアップしてください
    ├── server.json / client.json
    ├── links.txt            # vless:// + hysteria2:// リンク
    ├── certs/               # acme.sh 証明書
    └── sub/                 # サブスクリプションファイル + nginx 設定
```

## 🏗 イメージと CI

| ソース | アドレス |
| --- | --- |
| Docker Hub | [`dockorae/xray-core`](https://hub.docker.com/r/dockorae/xray-core) |
| GHCR | [`ghcr.io/minimaxflora/xray-core`](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core) |
| アーキテクチャ | `linux/amd64` + `linux/arm64` |
| タグ | `latest` + `v<core version>`。上流の Xray-core リリースに自動追従 |

イメージ名は EasyXray への改名以前のもので、既存の pull が壊れないよう維持されています。ビルドワークフローは公開前にすべてのイメージをスモークテストします（6 種類の暗号化モード、Hysteria2 インバウンド、`xray run -test`）。QC では ShellCheck、shfmt、YAML、ユニットテストを実行します。

## 🛡 セキュリティ

- `data/keys.env`、`data/links.txt`、`data/client.json`、サブスクリプション URL はノードの所有権そのものです。コミットしたり共有したりしないでください。漏洩した場合は `sudo bash manage.sh rotate` を実行し、サブスクリプションを再生成してください。
- サーバーは `geoip:cn` / `geosite:cn` への送信をブロックし、API を公開せず、ノードごとに単一ユーザーで動作します。
- Xray コアのセキュリティ修正に追従するため、イメージを更新してください（`sudo bash manage.sh update`）。

## ❓ FAQ

<details>
<summary><b>インストール後に Hysteria2 / サブスクリプションがない</b></summary>

IP 証明書には **80/tcp** に到達でき、空いている必要があります（HTTP-01）。VLESS は証明書なしでも動作します。ポート 80 を開放して `sudo bash manage.sh sub` を実行してください。証明書を再試行し、2 種類のサブスクリプションを生成します。

</details>

<details>
<summary><b>QR コードが大きすぎてスキャンできない</b></summary>

ML-KEM-768 のリンクは約 1.6 KB です。サブスクリプション URL を使うか、リンクテキストをコピーするか、X25519 モード（メニュー 17）に切り替えて短いリンクにするか、`NO_QR=1 bash manage.sh links` で QR コードを非表示にしてください。PNG は `data/qr-vless.png` / `data/qr-hy2.png` に保存されます。

</details>

<details>
<summary><b>Xray-Docker からのアップグレード</b></summary>

インストーラーを再実行すると `/opt/docker/EasyXray` とその `data/keys.env` が再利用されます。不足しているフィールド（X25519 ペア、Hy2 パスワード）はその場で補完されるため、既存クライアントはそのまま使えます。デフォルトの ML-KEM-768 native モードでは VLESS リンクは変わりません。

</details>

<details>
<summary><b>ポートの変更</b></summary>

`.env` の `PORT` / `HY2_PORT` を設定し（またはインストール時のプロンプトに答え）、`docker compose up -d` を実行してください。リンクとサブスクリプションは自動で追従します。セキュリティグループの変更も忘れずに。

</details>

## 📄 License

[MIT](LICENSE) · Copyright (c) 2026 MinimaxFlora。Xray-core と Hysteria2 はそれぞれの作者のプロジェクトです。本リポジトリはそれらをパッケージングし、設定するだけです。
