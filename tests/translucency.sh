#!/usr/bin/env bash
# DESIGN.md claim 8. Fails if, under body.is-translucent, a pane surface adds a fill of its own
# beyond the window tint and the light main-pane sheet: a body.theme-light rule that paints the
# view header without excluding .is-translucent (mobile is never translucent), or a macOS fullscreen window (no vibrancy)
# left without the opaque --am-canvas.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$here/theme.css" <<'PY'
import re, sys
css = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)
rules = [(s.strip(), b) for s, b in re.findall(r'([^{}]+)\{([^{}]*)\}', css)]
fails = []
for sel, b in rules:
    for s in (x.strip() for x in sel.split(',')):
        if 'theme-light' in s and '.view-header' in s and re.search(r'background(-color)?:\s*(?!transparent)', b) \
                and ':not(.is-translucent)' not in s and '.is-mobile' not in s:
            fails.append(f'light view header paints a fill while translucent: {s}')
if not any('body.is-translucent.is-fullscreen .app-container' in [x.strip() for x in s.split(',')]
           and 'var(--am-canvas)' in b for s, b in rules):
    fails.append('fullscreen translucent window has no --am-canvas fill')
if fails:
    print('translucency: FAIL\n  ' + '\n  '.join(fails)); sys.exit(1)
print('ok translucency: no extra light header fill, fullscreen falls back to --am-canvas')
PY
