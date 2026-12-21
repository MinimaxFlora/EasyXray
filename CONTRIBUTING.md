# Contributing

Thanks for your interest in improving **EasyXray**.

## Before you start

- Search existing [issues](https://github.com/MinimaxFlora/EasyXray/issues)
  first — your bug or idea may already be tracked.
- For bugs, include the image/core version, where it fails and the error
  summary. **Never paste secrets** (`data/keys.env`, node links, subscription
  URLs, private keys) into issues.
- AI tools and new contributors: read [`docs/ai-quickstart.md`](docs/ai-quickstart.md) first.

## Development

EasyXray is shell + Docker Compose; there is no compiled code of its own.
The Xray binary comes from the official `ghcr.io/xtls/xray-core` image.

- `docker/entrypoint.sh` owns secret generation and config rendering;
  `manage.sh` owns compose, certificates and presentation;
  `install.sh` is only a bootstrap that downloads the runtime files.
- Shell code: `bash -n` / `sh -n`, ShellCheck and `shfmt -i 4` must pass;
  comments are in English and explain *why*, not *what* (Clean Code).
  User-facing script output is localized (zh/en/ru/fa) in manage.sh.
- User-visible changes update all five READMEs; all share the single
  `assets/banner.jpg`.
- No empty commits. Batch local changes, test, push once. Pushing to
  `main` publishes Docker images, so coordinate before pushing.

## Verification

```bash
bash tests/run.sh
shellcheck install.sh manage.sh docker/entrypoint.sh tests/run.sh
shfmt -i 4 -d install.sh manage.sh docker tests
```

The QC workflow runs the same checks; the build workflow additionally
smoke-tests the image (encryption modes, Hysteria2 inbound,
`xray run -test`) before publishing.
