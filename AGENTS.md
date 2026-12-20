# AGENTS.md

**If you are an AI tool or a new contributor, read [`docs/ai-quickstart.md`](docs/ai-quickstart.md) first.**
It gives the repository overview, the runtime chain and all hard constraints in the
shortest form. The full documentation set lives in [`docs/`](docs/README.md).

## Rules that apply to every change

- The project name is **EasyXray** (renamed from Xray-Docker). The published
  images keep their historical names (`dockorae/xray-core`,
  `ghcr.io/minimaxflora/xray-core`) so existing pulls keep working; do not
  rename them without a migration plan.
- Two nodes, one container: **VLESS** (XHTTP + XTLS Vision + REALITY, TCP)
  and **Hysteria2** (UDP, needs the IP/domain certificate). Ports are
  user-configurable (`PORT` / `HY2_PORT`) and may be equal.
- `VLESS_ENC` is one of `x25519|mlkem768` × `native|xorpub|random`
  (default `mlkem768-native`). Both authentication pairs live in
  `data/keys.env`, so switching mode only re-renders configs.
- Secrets are generated once by `docker/entrypoint.sh` and persisted in
  `data/keys.env` (0600). Upgrades must keep existing clients valid:
  fill missing fields in place, never rotate implicitly.
- Comments follow Clean Code, in English: explain *why*, not *what*.
  User-facing script output stays Chinese.
- User-visible behavior changes must update all five READMEs. All READMEs
  share `assets/banner.svg`; do not generate per-language banner variants.
- Do not create empty commits. Batch local changes, test, push once.
  Pushing to `main` publishes images; trigger it only when asked.
- Verify before pushing: `bash tests/run.sh`, ShellCheck, `shfmt -i 4`,
  YAML parse. See [`docs/development.md`](docs/development.md).
