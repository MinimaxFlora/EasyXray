# Security Policy

## Supported versions

Only the latest published image (`latest`, tracking the newest Xray core)
is supported with security fixes. Pin a version tag only if you accept
updating it yourself.

| Version | Supported |
| --- | --- |
| `latest` image | ✅ |
| Pinned older tags | ❌ |

## Secrets

`data/keys.env`, `data/links.txt`, `data/client.json` and the subscription
URLs are equivalent to node ownership. They are generated on your server,
never leave it except through your own actions, and must not be committed
to git or shared. If any of them leak, stop the containers, delete
`data/` and reinstall so every key and the subscription token change.

## Reporting a vulnerability

Please **do not** open a public issue for security problems.

Use GitHub's private vulnerability reporting instead:
**Security → Report a vulnerability** on this repository. Include:

- A description of the issue and its impact
- The image/core version affected
- Steps to reproduce, without real credentials or private keys
