# aivision (`dev.weisser.aivision`)

Talk to an AI assistant through Meta Ray-Ban smart glasses: the glasses' camera and microphone go to an iPhone app,
the phone talks to an always-on server over a private network, and the answer is spoken back through the glasses.

This repository is the **setup, hardening and integration layer**. It does not copy any app code. The phone app and
the channel server come from the open-source project
[VisionClaude Glasses Edition](https://github.com/nathanbolda/visionclaude-glasses) (MIT, pinned to a reviewed commit,
see [PINS.md](PINS.md)). What this repo adds:

- a verified **prerequisites checklist** and step-by-step setup for Mac, iPhone, glasses and server,
- a **hardened always-on server setup** that is only reachable over Tailscale (including a filter for an upstream
  endpoint that would otherwise leak the access token to every tailnet device, see [docs/SECURITY.md](docs/SECURITY.md)),
- a strict **tool allowlist** so what the camera sees cannot make the agent run commands,
- a design for combining it with **[OpenGlassUI](https://github.com/weisser-dev/openglassui)** (display UI,
  approvals, provider-neutral agents), see [docs/OPENGLASSUI.md](docs/OPENGLASSUI.md).

> **Status: documentation and configuration, not yet verified on hardware.** Facts about the upstream project come
> from reading its README, architecture notes and server code at the pinned commit (see PINS.md for what was and was
> not reviewed). The setup has not been run end to end with glasses yet, and the OpenGlassUI bridge is a proposal.
> Nothing here is tested on glasses until this notice says so.

```
Glasses ──Bluetooth──▶ iPhone app ──Tailscale──▶ channel server ──▶ Claude Code session (strict allowlist)
(camera + mic)        (dev.weisser.aivision)     (loopback only)            │
     ▲                                                                     │
     └──────────────── spoken reply ◀──────────────────────────────────────┘
```

## Where to start

| You want to | Read |
|---|---|
| Know what it can and cannot do | [docs/CAPABILITIES.md](docs/CAPABILITIES.md) |
| Check what you need (Mac, Xcode, iPhone, glasses) | [docs/PREREQUISITES.md](docs/PREREQUISITES.md) |
| Build and install the iPhone app, pair the glasses | [docs/SETUP.md](docs/SETUP.md) |
| Run the server on an always-on Linux machine over Tailscale | [docs/SERVER.md](docs/SERVER.md) |
| Understand the risks (prompt injection, token, privacy) | [docs/SECURITY.md](docs/SECURITY.md) |
| Use it together with OpenGlassUI | [docs/OPENGLASSUI.md](docs/OPENGLASSUI.md) |

## Roles in a typical setup

- **Mac:** only to build and install the iOS app with Xcode.
- **iPhone:** runs the app (bundle id `dev.weisser.aivision` for the maintainer; you must use your own, see SETUP.md),
  connected to the glasses over Bluetooth.
- **Always-on Linux server:** the Claude Code session and the channel server, reachable only over Tailscale.
  No LAN exposure, no port forwarding.

## Principles

- Pinned upstream, no copied code, no secrets in this repository (only `*.example` files).
- The server listens on loopback and is exposed only through Tailscale.
- Camera and speech are untrusted input: the agent gets an allowlist of exactly the tools it needs, nothing else.
- Say what is verified and what is not.

## License

MIT for this repository. VisionClaude Glasses Edition and the original VisionClaude are separate MIT projects.
