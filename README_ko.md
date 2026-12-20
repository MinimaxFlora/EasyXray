<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision(TCP) + Hysteria2(UDP) · Docker · 인증서와 구독 자동화</b><br>
  VPS에서 명령어 하나로 배포합니다: 키는 자동 생성되고, 두 노드 링크와 QR 코드, 구독 URL이 바로 출력됩니다.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [English](README.md) · [日本語](README_ja.md) · 한국어

[**빠른 시작**](#-빠른-시작) · [**암호화 모드**](#-vless-encryption-암호화-모드) · [**구독**](#-구독) · [**문서**](docs/README.md)

</div>

---

**EasyXray**(구 Xray-Docker)는 하나의 Docker 컨테이너에 두 개의 노드를 배포합니다. TCP의 **VLESS** 노드(**XHTTP + XTLS Vision + REALITY**)와 IP 인증서를 자동 발급받는 UDP의 **Hysteria2** 노드입니다. TCP 하나와 UDP 하나로 대부분의 네트워크 환경을 커버하며, 두 노드 모두 공유 링크, QR 코드, HTTPS 구독(v2rayN / Shadowrocket용 base64, mihomo용 YAML)으로 제공됩니다.

## ✨ 주요 특징

|  |  |
| --- | --- |
| 🚀 **명령어 하나** | Docker가 없으면 설치하고, 이미지를 받고, 모든 키를 생성하고, IP 인증서를 발급받아 링크/QR/구독을 출력합니다. 자동 모드에서는 질문하지 않습니다 |
| 🔐 **여섯 가지 암호화 모드** | VLESS Encryption의 인증과 외관을 선택할 수 있습니다: X25519 또는 양자내성 ML-KEM-768, 각각 `native` / `xorpub` / `random` |
| 📡 **TCP + UDP** | VLESS(XHTTP + Vision + REALITY)는 TCP, Hysteria2는 UDP입니다. 두 포트 모두 변경할 수 있고, 같게 설정할 수도 있습니다 |
| 📜 **IP 인증서 자동 발급** | acme.sh로 Let's Encrypt IP 인증서를 발급받고 자동 갱신합니다. 메뉴에서 도메인 인증서도 선택할 수 있습니다 |
| 🔗 **이중 구독** | HTTPS base64 구독(v2rayN / Shadowrocket)과 mihomo YAML 구독, 둘 다 두 노드를 모두 포함합니다 |
| ♻️ **안정적인 키** | 시크릿은 `data/keys.env`에 저장됩니다. 재시작, 업데이트, 모드 전환으로 기존 클라이언트가 무효화되지 않습니다 |

## 🚀 빠른 시작

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

설치 시 묻는 것은 하나뿐입니다: 여섯 가지 VLESS Encryption 중 어느 것을 쓸지(Enter = ML-KEM-768 native). 고르면 VLESS + Hysteria2 배포, IP 인증서 발급, base64 + mihomo 구독 생성까지 자동입니다. 그것도 건너뛰고 전부 기본값으로 하려면:

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

요구 사항: Linux VPS. 보안 그룹에서 **443/tcp**, **443/udp + 2800-3500/udp**(Hy2 포트 호핑 범위. 443이 사용 중이면 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443 순서로 자동 이동), **8443/tcp**(구독)를 열고, 인증서 발급/갱신 시에는 **80/tcp**에 도달할 수 있고 비어 있어야 합니다. Docker가 없으면 자동으로 설치됩니다.

설치 후에는 메뉴(또는 `easyxray` 바로가기)로 관리합니다:

```bash
cd /opt/docker/EasyXray && sudo bash manage.sh
```

```text
1 설치 / 시작          2 이미지 업데이트     3 제거
4 상태                 5 시작                6 중지        7 재시작     8 로그
9 링크 + QR 코드       10 client.json 내보내기  11 키 교체
12 .env 편집           13 data 백업
14 인증서(도메인 / IP)                       15 구독(base64 + mihomo)
16 바로가기 설치       17 VLESS Encryption 모드(여섯 가지 중 선택)
0 종료
```

메뉴 없이 실행: `manage.sh install|links|client|enc|cert|sub|update|rotate|log|backup`.

순수 Compose도 동작합니다. 엔트리포인트가 첫 시작 시 키를 생성하고 설정을 렌더링합니다:

```bash
docker compose up -d
docker compose logs xray | grep -E '^(vless|hysteria2)://'
```

## 📦 두 개의 노드

| 노드 | 구성 | 포트 | 인증서 |
| --- | --- | --- | --- |
| **VLESS** | XHTTP 전송 · REALITY 위장(`www.lovelive-anime.jp`) · XTLS Vision 플로 · VLESS Encryption | `PORT`/tcp(443) | 불필요(REALITY가 대상 사이트의 TLS를 빌려 씀) |
| **Hysteria2** | QUIC / HTTP-3, Xray 네이티브 인바운드, 공식 클라이언트와 호환 | `HY2_PORT`/udp(443) | Let's Encrypt IP 인증서, 자동 발급 및 갱신 |

VLESS 노드는 VLESS Encryption을 지원하는 클라이언트가 필요합니다(Xray-core ≥ 25.10. 최근 v2rayN, Shadowrocket, mihomo는 지원합니다). Hysteria2는 v2rayN, Shadowrocket, mihomo, sing-box 계열 클라이언트와 공식 Hysteria2 클라이언트에서 사용할 수 있습니다.

## 🔐 VLESS Encryption 암호화 모드

설치 시, 메뉴 17번, 또는 `.env`의 `VLESS_ENC`로 선택합니다. 전환해도 키는 교체되지 않으며, 클라이언트는 링크를 다시 가져오기만 하면 됩니다.

| `VLESS_ENC` | 인증 | 외관 | 링크 / QR 코드 크기 |
| --- | --- | --- | --- |
| `x25519-native` | X25519 | 일반 핸드셰이크 | 짧음 |
| `x25519-xorpub` | X25519 | 핸드셰이크 공개키 숨김 | 짧음 |
| `x25519-random` | X25519 | 완전히 무작위로 보이는 트래픽 | 짧음 |
| `mlkem768-native` | ML-KEM-768(양자내성) | 일반 핸드셰이크 | 김 |
| `mlkem768-xorpub` | ML-KEM-768(양자내성) | 핸드셰이크 공개키 숨김 | 김 |
| `mlkem768-random` | ML-KEM-768(양자내성) | 완전히 무작위로 보이는 트래픽 | 김 |

임시 키 교환은 모든 모드에서 양자내성입니다. 차이는 장기 인증 키와 트래픽 외관입니다. ML-KEM-768 링크는 약 1.6 KB라 QR 코드가 촘촘합니다. 터미널 QR 출력은 이미 가장 작은 형태(절반 높이 블록, 최소 오류 정정)이며, 구독 URL을 쓰면 스캔 자체가 필요 없습니다.

## 🔗 구독

설치 후 자동으로 생성되며(인증서가 발급된 경우), 무작위 토큰 경로로 HTTPS 8443 포트에서 제공됩니다:

```text
v2rayN / Shadowrocket / base64:  https://<IP-or-domain>:8443/<token>/base64.txt
mihomo / Clash:                  https://<IP-or-domain>:8443/<token>/mihomo.yaml
```

둘 다 VLESS와 Hysteria2 노드를 모두 포함합니다. 언제든 `sudo bash manage.sh sub`로 다시 생성할 수 있습니다. 설치 중 IP 인증서 발급에 실패했다면(보통 포트 80이 막힌 경우이며, VLESS는 정상 동작합니다) 그 재시도도 함께 수행합니다.

## ⚙️ 설정

모든 설정은 `.env`에 있습니다. 편집한 뒤 `docker compose up -d`를 실행하세요. 설정과 링크는 시작 시 다시 렌더링되고, 키는 유지됩니다.

| 변수 | 기본값 | 의미 |
| --- | --- | --- |
| `PORT` | `443` | VLESS 공개 포트(TCP) |
| `HY2_PORT` | `443` | Hysteria2 공개 포트(UDP), `PORT`와 같아도 됨 |
| `VLESS_ENC` | `mlkem768-native` | 암호화 모드(위 표 참조) |
| `SNI` | `www.lovelive-anime.jp` | 위장 사이트 = REALITY target = serverName |
| `SERVER_ADDR` | 비어 있음 | 링크용 공개 IP/도메인. 비어 있으면 자동 감지 |
| `NODE_NAME` | `EasyXray` | 클라이언트에서의 노드 이름(ASCII). Hy2에는 `-Hy2`가 붙음 |
| `HY2_HOP_RANGE` | `2800-3500` | Hysteria2 port-hopping range (UDP) |
| `SUB_PORT` | `8443` | HTTPS 구독 포트 |
| `IMAGE` | `dockorae/xray-core:latest` | 이미지. `latest`는 최신 Xray 코어를 따라감 |

## 📁 디렉터리 구조

```text
.
├── install.sh               # 원클릭 bootstrap
├── manage.sh                # 메뉴 / CLI(install, links, cert, sub, ...)
├── docker-compose.yml       # xray 서비스 + nginx 구독 서비스
├── Dockerfile               # Alpine 위의 공식 xray 바이너리
├── docker/entrypoint.sh     # 키 생성 + 설정/링크 렌더링
├── .env                     # 포트, 암호화 모드, SNI, 노드 이름
├── docs/                    # 아키텍처, 설정, 문제 해결
├── tests/run.sh             # 단위 테스트(스텁 xray, Docker 불필요)
└── data/                    # 첫 시작 시 생성되어 바인드 마운트됨
    ├── keys.env             # ★ 모든 시크릿(0600) — 백업하세요
    ├── server.json / client.json
    ├── links.txt            # vless:// + hysteria2:// 링크
    ├── certs/               # acme.sh 인증서
    └── sub/                 # 구독 파일 + nginx 설정
```

## 🏗 이미지 및 CI

| 출처 | 주소 |
| --- | --- |
| Docker Hub | [`dockorae/xray-core`](https://hub.docker.com/r/dockorae/xray-core) |
| GHCR | [`ghcr.io/minimaxflora/xray-core`](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core) |
| 아키텍처 | `linux/amd64` + `linux/arm64` |
| 태그 | `latest` + `v<core version>`, 업스트림 Xray-core 릴리스를 자동 추종 |

이미지 이름은 EasyXray로 이름을 바꾸기 전의 것으로, 기존 pull이 계속 동작하도록 유지하고 있습니다. 빌드 워크플로는 게시 전에 모든 이미지를 스모크 테스트합니다(여섯 가지 암호화 모드, Hysteria2 인바운드, `xray run -test`). QC는 ShellCheck, shfmt, YAML, 단위 테스트를 실행합니다.

## 🛡 보안

- `data/keys.env`, `data/links.txt`, `data/client.json`, 구독 URL은 노드 소유권과 같습니다. 절대 커밋하거나 공유하지 마세요. 유출됐다면 `sudo bash manage.sh rotate`를 실행하고 구독을 다시 생성하세요.
- 서버는 `geoip:cn` / `geosite:cn` 아웃바운드를 차단하고, API를 노출하지 않으며, 노드당 단일 사용자로 동작합니다.
- Xray 코어 보안 수정을 따라가려면 이미지를 최신으로 유지하세요(`sudo bash manage.sh update`).

## ❓ FAQ

<details>
<summary><b>설치 후 Hysteria2 / 구독이 없음</b></summary>

IP 인증서는 **80/tcp**에 도달할 수 있고 비어 있어야 합니다(HTTP-01). VLESS는 인증서 없이도 동작합니다. 포트 80을 열고 `sudo bash manage.sh sub`를 실행하세요. 인증서를 재시도한 뒤 두 구독을 모두 생성합니다.

</details>

<details>
<summary><b>QR 코드가 너무 커서 스캔이 안 됨</b></summary>

ML-KEM-768 링크는 약 1.6 KB입니다. 구독 URL을 쓰거나, 링크 텍스트를 복사하거나, X25519 모드(메뉴 17)로 전환해 짧은 링크를 쓰거나, `NO_QR=1 bash manage.sh links`로 QR 코드를 숨기세요. PNG는 `data/qr-vless.png` / `data/qr-hy2.png`에 저장됩니다.

</details>

<details>
<summary><b>Xray-Docker에서 업그레이드</b></summary>

설치 스크립트를 다시 실행하면 `/opt/docker/EasyXray`와 그 `data/keys.env`를 재사용합니다. 누락된 필드(X25519 쌍, Hy2 비밀번호)는 제자리에서 채워지므로 기존 클라이언트는 계속 동작합니다. 기본 ML-KEM-768 native 모드에서는 VLESS 링크가 동일하게 유지됩니다.

</details>

<details>
<summary><b>포트 변경</b></summary>

`.env`의 `PORT` / `HY2_PORT`를 설정하고(또는 설치 프롬프트에 답하고) `docker compose up -d`를 실행하세요. 링크와 구독은 자동으로 따라갑니다. 보안 그룹도 함께 변경하세요.

</details>

## 📄 License

[MIT](LICENSE) · Copyright (c) 2026 MinimaxFlora. Xray-core와 Hysteria2는 각 저작자의 프로젝트이며, 이 저장소는 이를 패키징하고 설정할 뿐입니다.
