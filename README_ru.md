<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision (TCP) + Hysteria2 (UDP) · Docker · автоматический IP-сертификат и подписки</b><br>
  Одна команда развёртывает оба узла на VPS: выберите язык — всё остальное автоматически.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · Русский · [فارسی](README_fa.md)

[**Установка**](#-установка) · [**Шифрование**](#-постквантовое-шифрование) · [**Подписки**](#-подписки) · [**Документация**](docs/README.md)

</div>

---

**EasyXray** запускает два узла в одном Docker-контейнере: TCP-узел **VLESS** (**XHTTP + XTLS Vision + REALITY** с постквантовым шифрованием VLESS Encryption на **ML-KEM-768**) и UDP-узел **Hysteria2** с прыжками по портам. Оба доступны как ссылки, QR-коды и HTTPS-подписки (base64 для v2rayN/Shadowrocket, YAML для mihomo).

## ✨ Возможности

|  |  |
| --- | --- |
| 🚀 **Одна команда** | Docker устанавливается при отсутствии; ключи, IP-сертификат, ссылки и подписки — всё автоматически |
| 🌐 **Четыре языка интерфейса** | При установке спрашивается только язык: 中文 / English / Русский / فارسی, затем всё развёртывается автоматически |
| 🔐 **Постквантовое шифрование по умолчанию** | VLESS Encryption по умолчанию `mlkem768-random`; переключение native/xorpub/random в меню, ключи не меняются |
| 📡 **TCP + UDP** | VLESS по TCP, Hysteria2 по UDP с прыжками 2800-3500; оба по умолчанию на 443 и сдвигаются вперёд, если порт занят |
| 📜 **Фиксированный IP-сертификат** | IP-сертификат Let's Encrypt выпускается и продлевается автоматически (ежедневная проверка, продление при остатке <2 дней); домен не нужен |
| 🔗 **Две подписки** | HTTPS base64 + mihomo YAML, обе содержат оба узла |

## 🚀 Установка

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

Установка задаёт один вопрос — язык интерфейса — затем автоматически развёртывает всё в `/opt/docker/EasyXray`: Docker (если отсутствует), образ, ключи, IP-сертификат, оба узла, подписки и команду `EasyXray`. В конце печатается один блок с информацией об узлах: оба URL подписок (base64 + Clash) и пути к сохранённым ссылкам и QR-кодам.

Пропустить даже вопрос о языке (китайский интерфейс, полностью без участия):

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

Требования: Linux VPS с root; откройте **443/tcp**, **443/udp + 2800-3500/udp**, порт подписки (по умолчанию **8443/tcp**) и **80/tcp** для выпуска/продления сертификата — в фаерволе хоста и в группе безопасности облака.

## 🎛 Меню

После развёртывания выполните `EasyXray` (или `easyxray`) в любом месте:

```text
1 Проверить обновления
2 Сменить постквантовое шифрование VLESS
3 Информация об узле
4 Выход
```

Это всё меню. Проверка обновлений скачивает последний образ и скрипт управления и перезапускает только при изменениях; информация об узле повторно печатает тот же блок.

## 📦 Два узла

| Узел | Стек | Порт | Сертификат |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY (`www.lovelive-anime.jp`) · XTLS Vision · VLESS Encryption | `443/tcp` | нет (REALITY заимствует TLS целевого сайта) |
| **Hysteria2** | QUIC / HTTP-3, нативный inbound Xray, прыжки 2800-3500 | `443/udp` | IP-сертификат Let's Encrypt, автоматический выпуск и продление |

Если 443 занят, каждый протокол независимо сдвигается вперёд по ряду 443, 8443, 9443, 7443, 10443, 4443, 5443, 6443; подписка занимает первый свободный TCP-порт этого ряда, кроме порта VLESS (предпочтительно 8443).

## 🔐 Постквантовое шифрование

VLESS Encryption по умолчанию **`mlkem768-random`**: постквантовый обмен ключами ML-KEM-768 с полностью случайным внешним видом трафика. Пункт меню 2 переключает три режима ML-KEM-768 — `native`, `xorpub` (скрытый ключ рукопожатия) и `random` — без смены ключей; после переключения заново импортируйте ссылку или обновите подписку. Режимы `x25519-native/xorpub/random` по-прежнему работают при ручной установке в `.env`.

## 🔗 Подписки

Автоматически генерируются две HTTPS-подписки, каждая содержит оба узла, за случайным токеном в пути:

- **base64** — v2rayN, Shadowrocket и большинство универсальных клиентов
- **mihomo YAML** — mihomo / Clash.Meta, включая прыжки портов Hy2

URL печатаются при развёртывании, снова показываются пунктом меню 3 и сохранены в `data/sub/urls.txt`. Считайте их секретами.

## 📁 Файлы

Всё находится в `/opt/docker/EasyXray`:

- `data/links.txt` — ссылки VLESS + Hysteria2
- `data/sub/urls.txt` — URL подписок
- `data/qr-vless.png / data/qr-hy2.png` — изображения QR-кодов
- `data/connection-info.txt` — параметры узлов
- `data/keys.env` — все секреты — сделайте резервную копию, никогда не делитесь
- `.env` — настройки: язык, порты, режим шифрования, SNI

## 🔥 Порты и фаервол

Откройте в фаерволе хоста и группе безопасности облака: порт VLESS (TCP, по умолчанию 443), порт Hysteria2 (UDP, по умолчанию 443), диапазон прыжков `2800-3500/udp`, порт подписки (TCP, по умолчанию 8443) и `80/tcp` для выпуска и продления IP-сертификата. Если порт 80 во время выпуска занят другим контейнером или службой, EasyXray остановит её и восстановит после.

## ❓ Вопросы

**Нужен ли домен?**

Нет. Сертификат — фиксированный IP-сертификат на адрес VPS, выпускается и продлевается автоматически.

**Как часто продлевается сертификат?**

IP-сертификаты живут около 6 дней. Ежедневный cron проверяет и продлевает, когда остаётся меньше двух дней, затем перезапускает узлы и перегенерирует подписки.

**Сломают ли обновления моих клиентов?**

Нет. Ключи хранятся в `data/keys.env`; обновления и переключения шифрования только перегенерируют конфиги. После переключения шифрования заново импортируйте ссылку.

**Какие клиенты работают?**

v2rayN, Shadowrocket и mihomo/Clash.Meta покрыты ссылками и подписками. Для узла VLESS клиент должен поддерживать XHTTP + REALITY + Vision и VLESS Encryption на ML-KEM-768.

**Где всё установлено?**

`/opt/docker/EasyXray`. Выполните `EasyXray` для меню.

## 📄 Лицензия

MIT. См. [LICENSE](LICENSE).
