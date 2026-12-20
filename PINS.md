# Upstream pin and provenance

| Project | Source | License | Pinned commit |
|---|---|---|---|
| VisionClaude Glasses Edition | https://github.com/nathanbolda/visionclaude-glasses | MIT | `56fa4548506920d6bae36d7b85d09a2903a4bdd0` (2026-12-09, "Filming mode: camera stays on, ~1 s send pause") |
| Original VisionClaude (the edition's base) | https://github.com/mrdulasolutions/visionclaude | MIT | not pinned, not used directly |

Note: on GitHub the Glasses Edition is a standalone repository (not a GitHub fork); its README describes it as a fixed
and updated version of the original.

Use exactly this commit: `git clone https://github.com/nathanbolda/visionclaude-glasses && cd visionclaude-glasses && git checkout 56fa4548506920d6bae36d7b85d09a2903a4bdd0`.

## Reviewed (2026-12-20)

README, ARCHITECTURE.md, `ClaudeVision/channel/server.ts` (configuration, authentication, endpoints, MCP tools, WebSocket
messages), `ClaudeVision/always-on/run.sh` and `settings.local.json.example`, and `setup.sh` (scanned for installers
piped into a shell, sudo, network calls and writes outside the project: it asks before `brew install`, reads signing
identities with `security find-certificate`, and writes a session folder with a `settings.local.json`).

## Not reviewed

The iOS app (Swift), the standalone `server/` (Gateway Mode, unchanged from the original, untested by upstream), the
skills and plugin directories, the systemd units, and the parts of `server.ts` after the endpoints listed in
docs/SECURITY.md (for example the `/send-sms` handler). Treat the upstream as third-party software that handles your
camera frames and speech.

## Updating the pin

Read the upstream diff between the old and new commit, re-check the points in docs/SECURITY.md, change the SHA here
and in `scripts/check.sh`, then test on a spare device before using it for real.
