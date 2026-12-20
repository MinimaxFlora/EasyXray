# Documentation

English documentation for **EasyXray**, written so an AI tool or a new
contributor can become productive without prior context.

| Document | Read it when |
| --- | --- |
| [ai-quickstart.md](ai-quickstart.md) | First. Five-minute overview, runtime chain, hard constraints |
| [architecture.md](architecture.md) | You need to know how install, entrypoint, certificate and subscription fit together |
| [configuration.md](configuration.md) | You change `.env`, ports, encryption mode or defaults |
| [development.md](development.md) | You verify locally, run QC, or publish images |
| [troubleshooting.md](troubleshooting.md) | Something failed and you need the known cause fast |

## Maintenance rules

- AI tools read `ai-quickstart.md` before changing anything.
- A behavior change updates the affected document in the same commit.
- Commands in these docs are copy-pasteable from the repository root.
- Claims carry evidence: workflow run, test output, or file path.
