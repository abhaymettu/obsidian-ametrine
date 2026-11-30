#!/usr/bin/env bash
# Obsidian community theme review, browser-feature scan, run locally: theme.css must give
# 0 warnings and 0 errors against Obsidian 1.7.4 (Chromium 128). Negative control: the
# scan must still flag tests/scan/bad.css, so a broken scanner cannot pass silently.
# Needs node and npm; installs the pinned scanner into tests/scan/node_modules (untracked).
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
scan="$here/tests/scan"
if [ ! -x "$scan/node_modules/.bin/stylelint" ]; then
  (cd "$scan" && npm ci --silent --no-audit --no-fund) || { echo "FAIL npm ci in tests/scan"; exit 1; }
fi
lint() { (cd "$scan" && node_modules/.bin/stylelint --config stylelint.config.mjs --max-warnings 0 "$@"); }
if ! out=$(lint "$here/theme.css" 2>&1); then
  echo "$out" | tail -25
  echo "FAIL theme.css has scanner warnings (see above)"; exit 1
fi
if lint "$scan/bad.css" >/dev/null 2>&1; then
  echo "FAIL negative control: scanner passed tests/scan/bad.css"; exit 1
fi
echo "PASS theme scan: 0 warnings on theme.css, negative control flagged"
