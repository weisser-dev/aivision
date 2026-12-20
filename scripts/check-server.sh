#!/usr/bin/env bash
# Checks a running VisionClaude channel server for the settings this repo requires. Never prints the token.
# Usage: scripts/check-server.sh [PORT] [PROXY_PORT]      defaults: 18790, none
set -uo pipefail
PORT=${1:-18790}; PROXY=${2:-}
fail=0
say() { printf '%s\n' "$*"; }

addr=$(ss -tlnH "sport = :$PORT" 2>/dev/null | awk '{print $4}' | head -1)
if [ -z "$addr" ]; then say "nothing listens on port $PORT"; fail=1
else
  case "$addr" in
    0.0.0.0:*|'[::]:'*|'*:'*) say "FAIL: port $PORT listens on all interfaces ($addr); set VISIONCLAUDE_HOST to 127.0.0.1 or the Tailscale IP"; fail=1 ;;
    *) say "ok: port $PORT listens on $addr" ;;
  esac
fi

tf="$HOME/.claude/channels/visionclaude/.channel-token"
if [ -f "$tf" ]; then
  mode=$(stat -c %a "$tf" 2>/dev/null)
  if [ "$mode" = "600" ]; then say "ok: token file mode 600"; else say "FAIL: token file mode is $mode, expected 600"; fail=1; fi
else
  say "note: no token file at $tf (fine if VISIONCLAUDE_TOKEN is used)"
fi

code=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/health" 2>/dev/null)
if [ "$code" = "200" ]; then say "ok: /health answers 200"; else say "FAIL: /health returned $code"; fail=1; fi

if [ -n "$PROXY" ]; then
  for p in /token /local-ip; do
    code=$(curl -s -m 5 -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PROXY$p" 2>/dev/null)
    if [ "$code" = "404" ]; then say "ok: $p is blocked through the proxy ($PROXY)"; else say "FAIL: $p via proxy returned $code, expected 404"; fail=1; fi
  done
fi
[ "$fail" -eq 0 ] && say "all checks passed"
exit "$fail"
