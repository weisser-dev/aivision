# Setup: Mac, iPhone, glasses

Run these on the Mac. Steps follow the upstream README at the pinned commit.

1. **Get the code at the pinned commit** (see PINS.md):
   ```bash
   git clone https://github.com/nathanbolda/visionclaude-glasses
   cd visionclaude-glasses && git checkout 56fa4548506920d6bae36d7b85d09a2903a4bdd0
   ```
2. **Open Xcode once** (license, iOS platform) and sign in with your Apple ID.
3. **`./setup.sh`.** It checks your tools, finds your Apple Team ID, asks for a bundle id (use your own, for example
   `dev.<yourdomain>.aivision`) and whether the Apple account is paid, generates the Xcode project, and can install the
   app on the iPhone. It asks before installing anything with Homebrew. You can skip the Claude Code parts if the
   server runs elsewhere (SERVER.md).
4. **iPhone, cable plugged in:** unlock, tap Trust, enable Developer Mode (the phone restarts), let `setup.sh` or Xcode
   install the app, then trust your Apple ID under Settings > General > VPN & Device Management.
5. **Glasses:** in the Meta AI app switch Developer Mode on, restart the glasses, then in the app tap
   "Connect Glasses via Meta AI" and approve. Set the camera source to Meta Ray-Ban.
6. **Point the app at the server** (SERVER.md): host = the server's `.ts.net` name, port `18790`, token from the server.
   Test: press the capture button, ask a question, the answer plays through the glasses.

Free Apple ID: re-run `./setup.sh` with the phone plugged in about once a week.
If the app complains that Wi-Fi video needs entitlements, you enabled the paid-only Wi-Fi option; answer "no" to the
paid-account question.
