# AGENTS.md

**If you are an AI tool or a new contributor, read [`docs/ai-quickstart.md`](docs/ai-quickstart.md) first.**
It gives the repository overview, the runtime chain and all hard constraints in the
shortest form. The full documentation set lives in [`docs/`](docs/README.md).

## Rules that apply to every change

- The project name is **EasyXray**. The published images keep their
  historical names (`dockorae/xray-core`, `ghcr.io/minimaxflora/xray-core`)
  so existing pulls keep working; do not rename them without a migration plan.
- Two nodes, one container: **VLESS** (XHTTP + XTLS Vision + REALITY, TCP)
  and **Hysteria2** (UDP, port hopping 2800-3500 via one host
  nft/iptables REDIRECT rule; never publish the range through Docker).
- The certificate is a **fixed IP certificate** (Let's Encrypt shortlived
  via acme.sh, HTTP-01, daily cron renewal). There is no
  domain-certificate option; do not add one back.
- Every interactive install asks only for the UI language (zh/en/ru/fa,
  persisted as `UI_LANG` in `.env`, Enter keeps it), then deploys
  fully automatically to
  `/opt/docker/EasyXray`. The `EasyXray` menu has exactly four items:
  check for updates, post-quantum encryption switch, node info, exit.
  Do not add menu items or management subcommands. Deploy completion
  and node info print one info box only: subscriptions inside the box,
  node links and QR codes saved as files with paths named in the box,
  never printed directly.
- `VLESS_ENC` defaults to `mlkem768-random`. The menu offers the three
  ML-KEM-768 modes; the entrypoint still accepts `x25519-*` from `.env`.
  Both authentication pairs live in `data/keys.env`, so switching mode
  only re-renders configs and never rotates keys.
- Secrets are generated once by `docker/entrypoint.sh` and persisted in
  `data/keys.env` (0600). Upgrades must keep existing clients valid:
  fill missing fields in place, never rotate implicitly.
- Comments follow Clean Code, in English: explain *why*, not *what*.
  User-facing output is localized in `manage.sh` (zh/en/ru/fa); every
  message key must exist in all four languages.
- User-visible behavior changes must update all five READMEs. All READMEs
  share `assets/banner.jpg`; do not generate per-language banner variants.
  README languages (en/zh/zh_TW/ja/ko) differ from script UI languages.
- Do not create empty commits. Batch local changes, test, push once.
  Pushing to `main` publishes images; trigger it only when asked.
- Verify before pushing: `bash tests/run.sh`, ShellCheck, `shfmt -i 4`,
  YAML parse. See [`docs/development.md`](docs/development.md).
