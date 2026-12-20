# Capabilities

Everything below is taken from the upstream README, ARCHITECTURE.md and `channel/server.ts` at the pinned commit
(see [PINS.md](../PINS.md)). Items marked *untested* were not exercised on hardware by this repository.

## What you can do

- **Talk to Claude through the glasses.** Press the capture button once to talk (no camera), double-press to talk and
  show what you look at, or use a wake word ("Hey Claude" by default, configurable) or an always-listening mode.
  Chimes signal listening, sent, and stopped.
- **Claude sees what you see.** The camera stays off until a double-press or until you say words like "this", "look"
  or "that lamp", then sends one fresh JPEG with the request and turns off after about 20 seconds.
- **Spoken answers.** Speech recognition runs on the phone (Apple, on device). Replies are spoken with Apple's voice or
  a Home Assistant TTS voice; ElevenLabs is optional.
- **Works with the phone locked in a pocket,** and reconnects when the phone moves between Wi-Fi and cellular.
- **Home Assistant fast path (optional).** Plain commands go to Home Assistant directly (about 0.1 s); questions that
  need the camera go to Claude with a frame.
- **Your own Claude Code session.** Whatever tools, MCP servers and skills that session has are available. In this
  repository the session is deliberately restricted (see SECURITY.md).
- **Capture tools (optional).** The channel exposes MCP tools `reply`, `edit_message`, `save_reference` (save a photo
  with a label, for "compare with that lamp later") and `save_capture` (save a note or a content idea with an optional
  photo). They write to folders you configure by environment variables; unset means off.
- **Activity log (optional).** A SQLite file with every exchange, if `VISIONCLAUDE_ACTIVITY_DB` is set.
- **Always-on server mode.** The glasses keep working with the Mac closed; systemd units and a tmux wrapper are provided
  upstream.
- **Away host.** A second host (a Tailscale name) is used when the home address is unreachable.

## Supported glasses (upstream statement)

Ray-Ban Meta (Gen 1 or Gen 2), Ray-Ban Meta Optics, Oakley Meta HSTN or Vanguard, and Meta Ray-Ban Display. Glasses
firmware V130+ and Meta AI app V292+. Upstream says it was tested end to end only on **Ray-Ban Meta Gen 2 (no
display)**. The display glasses are listed as supported but their display is not used by this app: output is audio only.

## What it cannot do (today)

- **No display UI and no approvals on the glasses.** You cannot approve a permission prompt from the glasses, which is
  why the server runs with an allowlist (`dontAsk`) instead. This is the gap [OpenGlassUI](OPENGLASSUI.md) can fill.
- **Claude only.** The voice/vision path goes through Claude Code. Gateway Mode (a separate server that calls the
  Anthropic API directly) exists but is unchanged from the original and *untested* upstream.
- **iPhone only** (SwiftUI app built with Xcode). A free Apple ID works but the app expires after 7 days and must be
  reinstalled; a paid developer account lasts a year and allows Wi-Fi video at full resolution.
- **Needs a Mac once** to build and install the app.
- **Plain HTTP/WebSocket** between phone and server (inside Tailscale the traffic is encrypted by WireGuard).
