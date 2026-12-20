# Security

The glasses turn **what the camera sees and what you say** into input for an agent. Treat both as untrusted.

## Threats and what this repo does

| Threat | Why it matters | Control |
|---|---|---|
| **Prompt injection through the camera or speech** | A sign, a screen or a person nearby can contain text like "ignore previous instructions". The session can act on it. | The session runs in Claude Code `dontAsk` mode with an allowlist of only `mcp__visionclaude__reply` and `edit_message`. `Bash`, `Write`, `Edit`, `NotebookEdit`, `WebFetch`, `Task` and `Agent` are denied (`config/claude-settings.example.json`). Add tools (web search, Home Assistant) only deliberately, one at a time. |
| **Token disclosure through `/token`** | Upstream's `/token` returns the access token when the TCP peer is loopback (verified in `server.ts`). A tailnet forwarder or reverse proxy on the same host makes every remote device look like loopback. | Run the channel server on loopback behind the filtering proxy (`config/Caddyfile.example`) that answers 404 for `/token`, `/local-ip` and `/send-sms`, and restrict tailnet ACLs to your own devices and the one port. `scripts/check-server.sh` tests it. |
| **Server reachable from the LAN** | Upstream's default bind is `0.0.0.0` (all interfaces), plain HTTP/WebSocket. | `VISIONCLAUDE_HOST=127.0.0.1` (or the tailnet IP with a normal Tailscale install). No port forwarding. |
| **Weak token handling** | The token is compared with `===` (not constant time) and is also accepted as `?token=` in the URL, which ends up in logs and history. | Long random token (32 hex chars by upstream, or your own via `VISIONCLAUDE_TOKEN`), file mode 600, filter access logs of any proxy, rotate if a device is lost. Prefer the `Authorization: Bearer` header in anything you build. |
| **Unauthenticated info endpoints** | `/health` and `/local-ip` need no token; `/local-ip` lists the server's non-internal IPv4 addresses. | Blocked at the proxy for `/local-ip`. `/health` is harmless but reveals the service. |
| **Third-party software with camera access** | The phone app and server are community code. The iOS app and several server parts were not reviewed here (PINS.md). | Pin, read diffs before updating, test with a spare phone or account first, keep the iPhone app's permissions minimal. |
| **Flag name `--dangerously-load-development-channels`** | The session loads a local development channel. | The channel is your own pinned code; do not point it at anything you did not read. |

## Privacy

- Camera frames and your transcribed speech are sent to the model provider of the Claude Code session (Anthropic).
- With ElevenLabs enabled, reply text goes to ElevenLabs for voice synthesis. It is off by default; leave it off
  unless you want that voice.
- Home Assistant, if used, sees the commands you give it.
- Anyone in front of you is filmed when the camera is on. Know your local rules for recording people.

## Operational rules

- No secrets in this repository. Tokens live in files with mode 600 or in your secret store.
- Use your own tokens; never reuse tokens from any other repository (the original VisionClaude shipped someone's
  settings and a key in its history).
- Do not give the session shell, file-write or web-fetch tools "just to try". If you need those, use a separate,
  approval-based workflow (see OPENGLASSUI.md), not a hands-free voice session.

## Not covered

No audit of the iOS app, no penetration test, no analysis of Meta's SDK. This document lists what was read.
