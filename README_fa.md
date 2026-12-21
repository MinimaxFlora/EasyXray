<div align="center">

<p align="center">
  <img src="assets/banner.jpg" alt="EasyXray" width="100%">
</p>

<p align="center">
  <b>VLESS · XHTTP · REALITY · Vision (TCP) + Hysteria2 (UDP) · Docker · گواهی IP و اشتراک خودکار</b><br>
  یک دستور هر دو نود را روی VPS مستقر می‌کند: زبان را انتخاب کنید، بقیه خودکار است.
</p>

[![Build](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/docker.yml)
[![QC](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml/badge.svg)](https://github.com/MinimaxFlora/EasyXray/actions/workflows/qc.yml)
[![Docker Pulls](https://img.shields.io/docker/pulls/dockorae/xray-core?logo=docker)](https://hub.docker.com/r/dockorae/xray-core)
[![ghcr.io](https://img.shields.io/badge/ghcr.io-minimaxflora%2Fxray--core-2496ED?logo=github)](https://github.com/MinimaxFlora/EasyXray/pkgs/container/xray-core)
[![Xray](https://img.shields.io/github/v/release/XTLS/Xray-core?label=Xray-core&color=6E4AFF)](https://github.com/XTLS/Xray-core)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

[English](README.md) · [简体中文](README_zh.md) · [繁體中文](README_zh_TW.md) · [日本語](README_ja.md) · [한국어](README_ko.md) · [Русский](README_ru.md) · فارسی

[**نصب**](#-نصب) · [**رمزنگاری**](#-رمزنگاری-پساکوانتومی) · [**اشتراک‌ها**](#-اشتراکها) · [**مستندات**](docs/README.md)

</div>

---

**EasyXray** دو نود را در یک کانتینر Docker اجرا می‌کند: نود TCP **VLESS** (**XHTTP + XTLS Vision + REALITY** با رمزنگاری پساکوانتومی VLESS Encryption بر پایه **ML-KEM-768**) و نود UDP **Hysteria2** با پرش پورت. هر دو به صورت لینک اشتراک، کد QR و اشتراک HTTPS ارائه می‌شوند (base64 برای v2rayN/Shadowrocket و YAML برای mihomo).

## ✨ ویژگی‌ها

|  |  |
| --- | --- |
| 🚀 **یک دستور** | اگر Docker نباشد نصب می‌شود؛ کلیدها، گواهی IP، لینک‌ها و اشتراک‌ها همه خودکارند |
| 🌐 **چهار زبان رابط کاربری** | نصب فقط زبان را می‌پرسد: 中文 / English / Русский / فارسی، سپس کاملاً خودکار مستقر می‌شود |
| 🔐 **رمزنگاری پساکوانتومی به صورت پیش‌فرض** | VLESS Encryption به صورت پیش‌فرض `mlkem768-random` است؛ تغییر native/xorpub/random در منو، کلیدها هرگز عوض نمی‌شوند |
| 📡 **TCP + UDP** | VLESS روی TCP و Hysteria2 روی UDP با پرش پورت 2800-3500؛ هر دو به صورت پیش‌فرض 443 هستند و در صورت اشغال بودن جلو می‌روند |
| 📜 **گواهی IP ثابت** | گواهی IP از Let's Encrypt به صورت خودکار صادر و تمدید می‌شود (بررسی روزانه، تمدید وقتی کمتر از ۲ روز مانده باشد)؛ دامنه لازم نیست |
| 🔗 **دو اشتراک** | HTTPS با base64 و mihomo YAML، هر دو شامل هر دو نود |

## 🚀 نصب

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash
```

نصب یک سؤال می‌پرسد — زبان رابط کاربری — سپس همه چیز را به صورت خودکار در `/opt/docker/EasyXray` مستقر می‌کند: Docker (اگر نباشد)، دریافت ایمیج، تولید کلید، گواهی IP، هر دو نود، اشتراک‌ها و دستور میانبر `EasyXray`. در پایان یک بلوک اطلاعات نود چاپ می‌شود که شامل هر دو URL اشتراک (base64 و Clash) و مسیر لینک‌ها و تصاویر QR ذخیره‌شده است.

حتی سؤال زبان را هم رد کنید (رابط چینی، کاملاً بدون دخالت):

```bash
curl -fsSL https://raw.githubusercontent.com/MinimaxFlora/EasyXray/main/install.sh | sudo bash -s -- --auto
```

پیش‌نیازها: یک VPS لینوکسی با دسترسی root؛ پورت‌های **443/tcp**، **443/udp + 2800-3500/udp**، پورت اشتراک (به صورت پیش‌فرض **8443/tcp**) و **80/tcp** برای صدور/تمدید گواهی را هم در فایروال میزبان و هم در گروه امنیتی ابری باز کنید.

## 🎛 منو

پس از استقرار، در هر جایی `EasyXray` (یا `easyxray`) را اجرا کنید:

```text
1 بررسی به‌روزرسانی
2 تغییر رمزنگاری پساکوانتومی VLESS
3 اطلاعات نود
4 خروج
```

تمام منو همین است. بررسی به‌روزرسانی آخرین ایمیج و اسکریپت مدیریت را می‌گیرد و فقط در صورت تغییر راه‌اندازی مجدد می‌کند؛ اطلاعات نود همان بلوک را دوباره چاپ می‌کند.

## 📦 دو نود

| نود | پشته | پورت | گواهی |
| --- | --- | --- | --- |
| **VLESS** | XHTTP · REALITY (`www.lovelive-anime.jp`) · XTLS Vision · VLESS Encryption | `443/tcp` | ندارد (REALITY از TLS سایت مقصد استفاده می‌کند) |
| **Hysteria2** | QUIC / HTTP-3، ورودی بومی Xray، پرش پورت 2800-3500 | `443/udp` | گواهی IP از Let's Encrypt، صدور و تمدید خودکار |

اگر 443 اشغال باشد، هر پروتکل به صورت مستقل در ردیف 443، 8443، 9443، 7443، 10443، 4443، 5443، 6443 جلو می‌رود؛ اشتراک اولین پورت TCP آزاد این ردیف غیر از پورت VLESS را می‌گیرد (ترجیحاً 8443).

## 🔐 رمزنگاری پساکوانتومی

VLESS Encryption به صورت پیش‌فرض **`mlkem768-random`** است: تبادل کلید پساکوانتومی ML-KEM-768 با ظاهر کاملاً تصادفی ترافیک. گزینه ۲ منو بین سه حالت ML-KEM-768 جابه‌جا می‌شود — `native`، `xorpub` (کلید پنهان دست‌دهی) و `random` — بدون تغییر هیچ کلیدی؛ پس از تغییر، لینک را دوباره وارد کنید یا اشتراک را تازه‌سازی کنید. حالت‌های `x25519-native/xorpub/random` با تنظیم دستی در `.env` همچنان کار می‌کنند.

## 🔗 اشتراک‌ها

دو اشتراک HTTPS به صورت خودکار تولید می‌شود که هر کدام شامل هر دو نود است و پشت یک مسیر توکن تصادفی قرار دارد:

- **base64** — v2rayN، Shadowrocket و بیشتر کلاینت‌های عمومی
- **mihomo YAML** — mihomo / Clash.Meta، شامل پرش پورت Hy2

URLها هنگام استقرار چاپ می‌شوند، با گزینه ۳ منو دوباره نمایش داده می‌شوند و در `data/sub/urls.txt` ذخیره شده‌اند. آن‌ها را محرمانه بدانید.

## 📁 فایل‌ها

همه چیز در `/opt/docker/EasyXray` است:

- `data/links.txt` — لینک‌های اشتراک VLESS و Hysteria2
- `data/sub/urls.txt` — URLهای اشتراک
- `data/qr-vless.png / data/qr-hy2.png` — تصاویر کد QR
- `data/connection-info.txt` — پارامترهای نود
- `data/keys.env` — همه رازها — از آن پشتیبان بگیرید و هرگز به اشتراک نگذارید
- `.env` — تنظیمات: زبان، پورت‌ها، حالت رمزنگاری، SNI

## 🔥 پورت‌ها و فایروال

در فایروال میزبان و گروه امنیتی ابری باز کنید: پورت VLESS (TCP، پیش‌فرض 443)، پورت Hysteria2 (UDP، پیش‌فرض 443)، بازه پرش `2800-3500/udp`، پورت اشتراک (TCP، پیش‌فرض 8443) و `80/tcp` برای صدور و تمدید گواهی IP. اگر پورت 80 هنگام صدور توسط کانتینر یا سرویس دیگری اشغال باشد، EasyXray آن را متوقف و پس از پایان بازیابی می‌کند.

## ❓ پرسش‌های متداول

**آیا به دامنه نیاز دارم؟**

نه. گواهی، گواهی IP ثابت برای آدرس VPS است و به صورت خودکار صادر و تمدید می‌شود.

**گواهی هر چند وقت تمدید می‌شود؟**

گواهی‌های IP حدود ۶ روز عمر دارند. یک cron روزانه بررسی می‌کند و وقتی کمتر از دو روز مانده باشد تمدید می‌کند، سپس نودها را راه‌اندازی مجدد و اشتراک‌ها را بازتولید می‌کند.

**آیا به‌روزرسانی کلاینت‌های من را خراب می‌کند؟**

نه. کلیدها در `data/keys.env` باقی می‌مانند؛ به‌روزرسانی و تغییر رمزنگاری فقط کانفیگ‌ها را بازتولید می‌کند. پس از تغییر رمزنگاری، لینک را دوباره وارد کنید.

**کدام کلاینت‌ها کار می‌کنند؟**

v2rayN، Shadowrocket و mihomo/Clash.Meta با لینک‌ها و اشتراک‌ها پوشش داده می‌شوند. برای نود VLESS کلاینت باید از XHTTP + REALITY + Vision و VLESS Encryption بر پایه ML-KEM-768 پشتیبانی کند.

**همه چیز کجا نصب شده است؟**

`/opt/docker/EasyXray`. برای منو `EasyXray` را اجرا کنید.

## 📄 مجوز

MIT. به [LICENSE](LICENSE) مراجعه کنید.
