#!/usr/bin/env bash
# prefers-contrast: more must raise contrast, never lower it: in dark mode muted and faint
# text get lighter than the base palette, in light mode darker. Fails on the opposite move.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$here/theme.css" <<'PY'
import re, sys
css = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)
def light(block, tok):
    m = re.search(re.escape(tok) + r':\s*hsl\([^;]*?(\d+(?:\.\d+)?)%\)\s*;', block)
    return float(m.group(1)) if m else None
def block(src, sel):
    m = re.search(r'(?:^|\})\s*' + re.escape(sel) + r'\s*\{([^{}]*)\}', src)
    return m.group(1) if m else ''
mq = re.search(r'@media \(prefers-contrast: more\) \{(.*?)\n\}', css, re.S)
fails = []
if not mq: fails.append('no prefers-contrast: more block')
else:
    for mode, sign in (('.theme-dark', 1), ('.theme-light', -1)):
        base, more = block(css, mode), block(mq.group(1), mode)
        for tok in ('--am-text-muted', '--am-text-faint'):
            b, h = light(base, tok), light(more, tok)
            if b is None or h is None: fails.append(f'{mode} {tok} missing'); continue
            if (h - b) * sign <= 0: fails.append(f'{mode} {tok}: {b}% -> {h}% under prefers-contrast: more')
for f in fails: print('FAIL', f)
if fails: sys.exit(1)
print('PASS prefers-contrast raises contrast')
PY
