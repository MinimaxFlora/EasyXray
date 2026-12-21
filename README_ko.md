<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision(TCP) + Hysteria2(UDP) · Docker · IP 인증서와 구독 자동화</b><br>
  명령 하나로 VPS에 두 노드를 배포합니다. 언어만 고르면 나머지는 전부 자동입니다.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

한국어 · [English](README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [日本語](README_ja.md) · [Русский](README_ru.md) · [فارسی](README_fa.md)

[**설치**](#-설치) · [**양자내성 암호화**](#-양자내성-암호화) · [**구독**](#-구독) · [**문서**](docs/README.md)

</div>

---

**EasyXray**는 Docker 컨테이너 하나에서 두 노드를 실행합니다. TCP **VLESS** 노드(**XHTTP + XTLS Vision + REALITY**, 양자내성 **ML-KEM-768** VLESS Encryption)와 포트 호핑을 지원하는 UDP **Hysteria2** 노드입니다. 두 노드 모두 공유 링크, QR 코드, HTTPS 구독(v2rayN/Shadowrocket용 base64, mihomo용 YAML)으로 제공됩니다.

## ✨ 특징

|  |  |
| --- | --- |
| 🚀 **명령 하나** | Docker가 없으면 자동 설치. 키, IP 인증서, 링크, 구독까지 전부 자동 |
| 🌐 **UI 언어 4개** | 첫 실행 때 언어만 묻습니다: 中文 / English / Русский / فارسی. 이후 완전 자동 배포 |
| 🔐 **기본값이 양자내성** | VLESS Encryption 기본값은 `mlkem768-random`. native/xorpub/random은 메뉴에서 전환, 키는 바뀌지 않음 |
| 📡 **TCP + UDP** | VLESS는 TCP, Hysteria2는 UDP + 2800-3500 포트 호핑. 둘 다 기본 443, 사용 중이면 자동 이동 |
| 📜 **고정 IP 인증서** | Let’s Encrypt IP 인증서를 자동 발급·자동 갱신(매일 확인, 2일 미만 남으면 갱신). 도메인 불필요 |
| 🔗 **구독 2개** | HTTPS base64 + mihomo YAML, 둘 다 두 노드 포함 |

## 🚀 설치

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

첫 실행 때는 UI 언어 하나만 묻고, 이후 `/opt/docker/EasyXray`에 전부 자동으로 배포합니다. Docker 설치(없는 경우), 이미지 받기, 키 생성, IP 인증서 발급, 두 노드와 구독 시작, `EasyXray` 바로가기 설치까지 자동입니다. 완료되면 base64와 Clash 구독 URL, 저장된 노드 링크와 QR 코드 이미지 경로가 담긴 정보 상자 하나만 출력합니다.

언어 질문까지 생략(중국어 UI, 완전 무인):

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

요구 사항: root 권한이 있는 Linux VPS. 호스트 방화벽과 클라우드 보안 그룹에서 **443/tcp**, **443/udp + 2800-3500/udp**, 구독 포트(기본 **8443/tcp**), 인증서 발급/갱신용 **80/tcp**를 허용하세요.

## 🎛 메뉴

배포 후 어디서든 `EasyXray`(또는 `easyxray`)를 실행하세요:

```text
1 업데이트 확인
2 VLESS 양자내성 암호화 전환
3 노드 정보
4 종료
```

메뉴는 이 네 가지뿐입니다. 업데이트 확인은 최신 이미지와 관리 스크립트를 받아 변경이 있을 때만 재시작합니다. 노드 정보는 같은 정보 상자를 다시 출력합니다.

## 📦 두 노드

| 노드 | 구성 | 포트 | 인증서 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY(`www.lovelive-anime.jp`) · XTLS Vision · VLESS Encryption | `443/tcp` | 불필요(REALITY가 대상 사이트 TLS 차용) |
| **Hysteria2** | QUIC / HTTP-3, Xray 네이티브, 포트 호핑 2800-3500 | `443/udp` | Let’s Encrypt IP 인증서, 자동 발급·갱신 |

443이 사용 중이면 각 프로토콜은 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 순으로 이동합니다. 구독은 VLESS와 겹치지 않는 첫 번째 빈 443 계열 TCP 포트(8443 우선)를 씁니다.

## 🔐 양자내성 암호화

VLESS Encryption 기본값은 **`mlkem768-random`**입니다. ML-KEM-768 양자내성 키 교환에 완전 무작위 외형입니다. 메뉴 2번에서 세 가지 ML-KEM-768 외형(`native`, `xorpub`=핸드셰이크 키 숨김, `random`)을 전환할 수 있으며 키는 전혀 바뀌지 않습니다. 전환 후에는 링크를 다시 가져오거나 구독을 새로고침하세요. `x25519-native/xorpub/random`은 `.env`에서 수동으로 설정하면 쓸 수 있습니다.

## 🔗 구독

두 노드가 모두 들어간 HTTPS 구독 두 개를 자동 생성합니다. 경로에는 무작위 토큰이 붙습니다.

- **base64** — v2rayN, Shadowrocket 및 대부분의 일반 클라이언트
- **mihomo YAML** — mihomo / Clash.Meta(Hy2 포트 호핑 포함)

URL은 배포 때 출력되고 메뉴 3번에서도 볼 수 있으며 `data/sub/urls.txt`에도 저장됩니다. 비밀 정보로 취급하세요.

## 📁 파일

모든 파일은 `/opt/docker/EasyXray` 아래에 있습니다:

- `data/links.txt` — VLESS + Hysteria2 공유 링크
- `data/sub/urls.txt` — 구독 URL
- `data/qr-vless.png / data/qr-hy2.png` — QR 코드 이미지
- `data/connection-info.txt` — 노드 매개변수
- `data/keys.env` — 모든 비밀 키 — 백업하고 공유하지 마세요
- `.env` — 설정: 언어, 포트, 암호화 모드, SNI

## 🔥 포트와 방화벽

호스트 방화벽과 클라우드 보안 그룹에서 허용하세요. VLESS 포트(TCP, 기본 443), Hysteria2 포트(UDP, 기본 443), 호핑 범위 `2800-3500/udp`, 구독 포트(TCP, 기본 8443), IP 인증서 발급/갱신용 `80/tcp`. 발급 시 80번을 다른 컨테이너나 서비스가 쓰고 있으면 EasyXray가 멈췄다가 발급 후 되돌립니다.

## ❓ FAQ

**도메인이 필요한가요?**

아니요. 인증서는 VPS IP에 대한 고정 IP 인증서이며 자동 발급·자동 갱신됩니다.

**인증서는 얼마나 자주 갱신되나요?**

IP 인증서는 약 6일 유효합니다. 매일 확인해 2일 미만 남으면 자동 갱신하고 노드를 재시작하며 구독을 다시 만듭니다.

**업데이트하면 클라이언트가 끊기나요?**

아니요. 키는 `data/keys.env`에 남아 있고 업데이트와 암호화 전환은 설정 재생성만 합니다. 암호화 전환 후에는 링크를 다시 가져오세요.

**어떤 클라이언트를 쓸 수 있나요?**

v2rayN, Shadowrocket, mihomo/Clash.Meta용 링크와 구독이 있습니다. VLESS 노드는 XHTTP + REALITY + Vision과 ML-KEM-768 VLESS Encryption 지원이 필요합니다.

**어디에 설치되나요?**

`/opt/docker/EasyXray`. `EasyXray`를 실행하면 메뉴가 열립니다.

## 📄 라이선스

MIT. [LICENSE](LICENSE) 참조.
