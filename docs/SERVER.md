# Always-on server over Tailscale

Goal: the glasses keep working with your laptop closed, and the server is **never** reachable from the LAN or the
internet. Upstream ships templates in `ClaudeVision/always-on/` (a tmux wrapper `run.sh`, systemd user units, an example
`.mcp.json` and a `dontAsk` settings example). Use them as the base and apply the changes below.

## 1. Pick how Tailscale runs

**A. Normal Tailscale on the host (kernel interface).** Bind the channel server to the host's Tailscale IPv4 address:
`VISIONCLAUDE_HOST=100.x.y.z`. That is the upstream recommendation. Caveat: other services on that host that listen on
all interfaces (SSH, web UIs) are then also reachable over the tailnet unless your ACLs restrict ports.

**B. Tailscale in a container in userspace mode** (no tun device, no kernel changes, only the ports you list are
reachable). There is no tailnet interface in the host's network stack, so you cannot bind to a tailnet IP. Instead:
1. Bind the channel server to loopback: `VISIONCLAUDE_HOST=127.0.0.1`, `VISIONCLAUDE_PORT=18790`.
2. Put a small filtering proxy in front (`config/Caddyfile.example`, listens on `127.0.0.1:18791`), because the
   channel server's `/token` endpoint answers anyone whose TCP peer is loopback, and a forwarder makes every tailnet
   device look like loopback (see SECURITY.md).
3. Forward the tailnet port to the proxy with `config/tailscale-serve.example.json` (`TS_SERVE_CONFIG`):
   tailnet `:18790` -> `127.0.0.1:18791`.

## 2. Channel server and Claude Code session

1. Clone upstream at the pinned commit on the server (PINS.md) and run `bun install` in `ClaudeVision/channel`.
2. Create a session folder, for example `~/aivision-session`, with upstream's `CLAUDE.md` template, `.mcp.json`
   (from `always-on/mcp.json.example`, set the paths) and `.claude/settings.local.json` from
   `config/claude-settings.example.json` in this repo (stricter than upstream's example, see SECURITY.md).
3. Set the environment from `config/visionclaude.env.example`: `VISIONCLAUDE_HOST`, `VISIONCLAUDE_PORT`, and
   optionally `VISIONCLAUDE_TOKEN` (otherwise a random token is created on first start).
4. Edit `SESSION_DIR` in `run.sh`, install the three systemd user units, `systemctl --user enable --now ...` and
   `loginctl enable-linger $USER`. It restarts itself and starts fresh daily.
5. Run it once by hand (`tmux -L visionclaude attach -t visionclaude`) to sign in to Claude Code (your login) and accept
   the development-channel prompt. `run.sh` starts `claude --dangerously-load-development-channels server:visionclaude`
   (upstream's wording for loading a local channel) and answers that prompt automatically afterwards.

Run it as an **unprivileged user** with its own Claude login, not as root, and not as a user that can reach your other
secrets.

## 3. Connect the phone

In the app: host = the server's Tailscale name (`<host>.<tailnet>.ts.net`), port `18790`, token from
`~/.claude/channels/visionclaude/.channel-token` on the server (or the value of `VISIONCLAUDE_TOKEN`). Enter the token
on the phone by AirDrop-style copy or by reading it from the server once; do not paste it into chat or tickets.

## 4. Verify

`scripts/check-server.sh` checks the listening address, the token file mode, that `/health` answers, and (when a
proxy port is given) that `/token` and `/local-ip` are blocked through it. It never prints the token.
