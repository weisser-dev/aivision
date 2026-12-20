# Prerequisites

Versions are the upstream's stated minimums at the pinned commit. Check each box before starting.

## Mac (build only)
- [ ] macOS 26.2 or later, Xcode 26.4 or later (open Xcode once: accept the license, install the iOS platform).
- [ ] Homebrew. `setup.sh` offers to install Bun and XcodeGen with it (it asks first).
- [ ] An Apple ID signed in under Xcode > Settings > Accounts. Free: the app runs 7 days, then reinstall. Paid
      developer account: one year, and the option for Wi-Fi video.
- [ ] A free choice of bundle id: Apple requires a unique one per developer. The maintainer uses
      `dev.weisser.aivision`; use your own reverse-DNS id (for example `com.example.aivision`).

## iPhone
- [ ] iOS 17.2 or later, a USB cable that carries data (not charge-only), Developer Mode available
      (Settings > Privacy & Security > Developer Mode, needs a restart).

## Glasses
- [ ] Which model and generation? Only Ray-Ban Meta Gen 2 is reported as tested; others are listed as supported.
- [ ] Firmware V130 or later, Meta AI app V292 or later, Developer Mode switchable in the Meta AI app.

## Always-on server (Linux)
- [ ] Claude Code installed and signed in (a subscription login is a login step that only you can do).
- [ ] Bun, tmux, and Tailscale (see SERVER.md for the two ways to run Tailscale).
- [ ] The server's Tailscale name (`<host>.<tailnet>.ts.net`) and your phone in the same tailnet.
- [ ] Decided: do you want ElevenLabs voices? If not, leave it off (Apple TTS is the default).
