# AI quickstart

EasyXray deploys two proxy nodes in one Docker container on a Linux VPS:
**VLESS** (XHTTP + REALITY + XTLS Vision + post-quantum VLESS
Encryption, TCP) and **Hysteria2** (UDP, port hopping). A second nginx
container serves HTTPS subscriptions (base64 + mihomo).

## Runtime chain

```text
install.sh (curl|bash)
  -> choose UI language (zh/en/ru/fa, every interactive install)
  -> download docker-compose.yml + manage.sh to /opt/docker/EasyXray
  -> manage.sh install
       -> install Docker/compose if missing
       -> resolve ports (443 series fallback), write override + .env
       -> pull image, start xray container
            -> docker/entrypoint.sh generates/persists data/keys.env,
               renders server.json/client.json/links
       -> issue fixed IP certificate (acme.sh, HTTP-01, port 80)
       -> recreate xray so the Hy2 inbound appears
       -> generate subscriptions, start xray-sub (nginx HTTPS)
       -> install EasyXray/easyxray shortcut, daily renew cron
       -> print one info box (subscriptions inside; link/QR paths only)
  -> EasyXray menu: 1 updates, 2 encryption switch, 3 node info, 4 exit
```

## Hard constraints

- Fixed **IP certificate** only (Let's Encrypt shortlived, ~6 days,
  daily cron renewal at <2 days left). No domain-certificate option.
- Menu has exactly four items. No uninstall/rotate/status subcommands;
  hidden internal commands are `install`, `renew`, `cli` only.
- Default `VLESS_ENC=mlkem768-random`; menu offers the three ML-KEM-768
  modes, entrypoint still accepts `x25519-*` from `.env`.
- Ports: VLESS TCP and Hy2 UDP default 443, fall forward through
  443,8443,9443,7443,10443,4443,5443,6443. Subscription is the first
  free 443-series TCP port != VLESS port (prefer 8443).
- Hy2 hopping 2800-3500/udp is one host nft/iptables REDIRECT rule,
  never a Docker port-range publish.
- Secrets persist in `data/keys.env` (0600); switching encryption or
  updating never rotates keys. Existing `keys.env` files are upgraded
  in place.
- Comments: Clean Code, English, why not what. UI strings live in
  `manage.sh` message tables; every key exists in zh/en/ru/fa.
- Five READMEs (en/zh/zh_TW/ja/ko) share `assets/banner.jpg`; script UI
  languages (zh/en/ru/fa) are a different set on purpose.
- Batch local changes, test, push once. Pushing `main` publishes
  Docker images; only push when the owner asks.

## Verify

```bash
bash tests/run.sh
shellcheck install.sh manage.sh docker/entrypoint.sh tests/run.sh
shfmt -i 4 -d install.sh manage.sh docker tests
```
