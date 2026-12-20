#!/usr/bin/env bash
# Static checks for this repository (also run in CI): JSON validity, shell syntax, pin consistency, no secrets.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for f in config/*.json; do python3 -c 'import json,sys;json.load(open(sys.argv[1]))' "$f" || { echo "invalid JSON: $f"; fail=1; }; done
for f in scripts/*.sh; do bash -n "$f" || { echo "shell syntax: $f"; fail=1; }; done
sha=$(grep -oE 'checkout [0-9a-f]{40}' PINS.md | head -1 | awk '{print $2}')
[ -n "$sha" ] || { echo "no pinned commit in PINS.md"; fail=1; }
for f in README.md docs/SETUP.md; do
  if grep -qE 'checkout [0-9a-f]{40}' "$f" && ! grep -q "checkout $sha" "$f"; then echo "pin mismatch in $f"; fail=1; fi
done
python3 -I - <<'PY' || fail=1
import json
d=json.load(open("config/claude-settings.example.json"))["permissions"]
assert d["defaultMode"]=="dontAsk", "defaultMode must be dontAsk"
for t in ("Bash","Write","Edit","WebFetch","Agent"):
    assert t in d["deny"], f"{t} must stay denied"
assert not [a for a in d["allow"] if not a.startswith("mcp__visionclaude__")], "allowlist must only contain visionclaude tools"
PY
if git ls-files -z | xargs -0 grep -IEn '(sk-[A-Za-z0-9]{20,}|ELEVENLABS_API_KEY=[A-Za-z0-9]{10,}|VISIONCLAUDE_TOKEN=[0-9a-f]{16,}|ghp_[A-Za-z0-9]{30,})' >/dev/null 2>&1; then echo "something that looks like a secret is committed"; fail=1; fi
[ "$fail" -eq 0 ] && echo "all checks passed"
exit "$fail"
