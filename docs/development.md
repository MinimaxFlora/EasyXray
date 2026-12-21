# Development

## Local verification

```bash
bash tests/run.sh
shellcheck install.sh manage.sh docker/entrypoint.sh tests/run.sh
shfmt -i 4 -d install.sh manage.sh docker tests
python3 -c "import yaml,glob; [yaml.safe_load(open(f)) for f in glob.glob('.github/**/*.yml',recursive=True)+['docker-compose.yml','docker-compose.build.yml']]"
docker compose config -q   # if Docker is available
```

`tests/run.sh` uses a stub `xray` binary, so it runs anywhere: all six
encryption values render, the default is `mlkem768-random`, Hy2
inbound/link appear only with a certificate, legacy `keys.env` upgrades
in place, message keys are complete in zh/en/ru/fa, the menu has
exactly four items, and repository hygiene holds.

`manage.sh` is sourceable for unit tests; it only dispatches when
executed directly.

## CI

- `qc.yml` (push/PR/dispatch): syntax, ShellCheck, shfmt, YAML parse,
  English-only comments, unit tests.
- `docker.yml` (push/PR/dispatch/daily): resolves the newest Xray-core
  release, builds the image, smoke-tests keygen rendering for all six
  encryption values plus `xray run -test`, then publishes
  `ghcr.io/minimaxflora/xray-core` and Docker Hub `dockorae/xray-core`
  as `latest` + `v<core version>`. A `workflow_dispatch` pin
  (`xray_version`) publishes only that version tag, never `latest`.
- `cleanup.yml`: weekly deletion of old workflow runs (keep 10 each).

Pushing to `main` publishes images. Batch changes locally, verify, and
push once when the owner asks; do not trigger builds casually.

## Local image build

```bash
docker compose -f docker-compose.yml -f docker-compose.build.yml up -d --build
```
