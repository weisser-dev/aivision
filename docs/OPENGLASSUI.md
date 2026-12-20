# Using aivision together with OpenGlassUI

[OpenGlassUI](https://github.com/weisser-dev/openglassui) is a web UI for display glasses (Meta Ray-Ban Display's
browser) in front of a self-hosted agent gateway: paired devices with bearer tokens, tasks, approvals, and adapters for
Codex, the Claude Agent SDK, Kiro/OpenCode/ACP agents and generic CLIs. Since its PR #1 the gateway also accepts photo
attachments (`POST /api/attachments` with base64 JPEG/PNG/WebP up to 5 MB, then `attachments: [ids]` on
`/api/tasks` and `/api/tasks/:id/resume`).

> **Status: design only.** Nothing in this document is implemented or tested. The protocol details of the VisionClaude
> channel come from its `server.ts` at the pinned commit; the iOS client was not read.

## They fill each other's gaps

| | VisionClaude (aivision path) | OpenGlassUI |
|---|---|---|
| Camera and microphone from the glasses | **Yes** (Meta's device-access toolkit via the iPhone app) | Only if the glasses' browser exposes a camera; unknown |
| Speech in and out, wake word, hands-free | **Yes** | Voice composition depends on the device browser |
| Output | Audio only | **Display UI**: tasks, results, approvals |
| Approvals ("may I run this?") | **No** (hence the strict allowlist) | **Yes** |
| Agents | Claude Code only | **Provider-neutral** (Codex, Claude, ACP, CLI) |
| Glasses | Ray-Ban Meta family, Oakley Meta, Display listed | Meta Ray-Ban Display |

Together: voice and vision in, answers by ear, and for anything with consequences a card with an approve/deny button on
the display.

## Three levels of integration

**1. Side by side (no code).** Run both. Use the voice session for quick questions about what you see (read-only
allowlist). Use OpenGlassUI for tasks that need agents, tools or approvals. They share the server and the private
network, nothing else.

**2. A bridge: `aivision-bridge` (proposal, recommended next step).** A small service that speaks the VisionClaude
channel protocol to the iPhone app and forwards to the OpenGlassUI gateway. The app only needs its server address
changed.
- Phone to bridge (from `server.ts`): WebSocket `/ws` with JSON `{id?, text?, source?, image?(base64)}`, `POST /upload`
  multipart with fields `id`, `text`, `source` (`iphone`|`rayban`) and `image` or `file`, `POST /message` with JSON
  `{id?, text?, source?}`; all with the channel token (`Authorization: Bearer` or `?token=`).
- Bridge to phone: WebSocket messages `{type:'reply', id, text, audio_url?}`, `{type:'status', status}` and
  `{type:'thinking', text}`. Replies without `audio_url` are spoken by the phone (Apple or Home Assistant voice).
- Bridge to OpenGlassUI: upload the frame with `POST /api/attachments`, create a task through `/api/tasks` with the
  transcript as the prompt and the attachment id, then send the agent's short result back as a `reply`.
- Gains: any agent behind OpenGlassUI answers (not only Claude), photos reach agents, long-running or risky work shows
  up on the display for approval instead of being refused.
- Open questions to settle before building: the exact bridge-side behavior the iPhone app expects (read the iOS
  `ClaudeBridge.swift` first), how to keep answers short for speech, which provider may see which photos, and token
  mapping (one channel token for the phone, one paired-device token for the bridge).

**3. A tool inside the Claude session (use with care).** Give the voice session one MCP tool that creates an
OpenGlassUI task. It turns a spoken sentence into an agent run, so it is an outward action driven by untrusted input.
Only with an OpenGlassUI agent that is read-only or requires approval for every change, and never with a shell-capable
agent unattended.

## Rules that apply to every level

- The camera and microphone are untrusted input (SECURITY.md). Do not route a voice request straight into an agent
  that can write, run commands or spend money without an approval step on the display.
- Keep everything on the private network (Tailscale). The OpenGlassUI gateway is built to be exposed through a tunnel;
  do not expose the bridge that way.
- Decide the data class per photo: a frame sent to an agent goes to that agent's model provider.
