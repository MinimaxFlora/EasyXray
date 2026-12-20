# Development

## Local verification (no Docker needed)

```bash
bash tests/run.sh
shellcheck install.sh manage.sh docker/entrypoint.sh tests/run.sh
shfmt -i 4 -d install.sh manage.sh docker tests
python3 -c "import yaml,glob; [yaml.safe_load(open(f)) for f in glob.glob('.github/**/*.yml', recursive=True)]"
```

`tests/run.sh` drives `docker/entrypoint.sh` with a stub `xray` binary and
asserts: all six `VLESS_ENC` modes render matching server/client strings,
the Hysteria2 inbound appears only with a certificate, pre-rename
`keys.env` files are upgraded in place, and repository hygiene rules
(English comments, five READMEs, no stale Xray-Docker URLs).

## CI

| Workflow | Trigger | What it does |
| --- | --- | --- |
| `qc.yml` | push / PR / manual | ShellCheck, shfmt, YAML parse, English-comment check, unit tests |
| `docker.yml` | push to `main`, daily, manual | Resolve newest Xray core → build amd64 image → smoke test (keygen in all six modes, Hy2 inbound, `xray run -test`) → publish multi-arch `latest` + `v<core>` to GHCR and Docker Hub |

Pushing to `main` publishes images. Batch changes locally, verify, and
push once when the maintainer asks. A manual `docker.yml` run with
`xray_version` set is a rollback build: it publishes only that version tag
and never moves `latest`.

## Release/versioning

There is no separate EasyXray version scheme: image tags mirror the baked-in
Xray core version. The daily schedule rebuilds only when upstream ships a
new core release.

## Conventions

- Comments: Clean Code, English, why not what. Script UI: Chinese.
- Five READMEs (`README.md`, `README_zh.md`, `README_ja.md`,
  `README_ko.md`, `README_zh_TW.md`) move together and share
  `assets/banner.svg`.
- No empty commits; batch local changes into as few commits as possible.
