#!/usr/bin/env bash
# DESIGN.md claim 8. Fails if, under body.is-translucent, a pane surface adds a fill of its own
# beyond the window tint: a body.theme-light rule that paints the view header without excluding
# .is-translucent (mobile is never translucent), a light translucent main-pane container that is
# not cleared to transparent, missing .workspace-leaf / .markdown-reading-view clearing, or a
# macOS fullscreen window (no vibrancy) left without the opaque --am-canvas.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$here/theme.css" <<'PY'
import re, sys
css = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)
# Parse top-level and @media-nested rules cleanly (balanced 1-level blocks)
rules = []
i = 0
while i < len(css):
    m = re.search(r'([^{}]+)\{', css[i:])
    if not m:
        break
    sel = m.group(1).strip()
    start = i + m.end()
    depth, j = 1, start
    while j < len(css) and depth > 0:
        if css[j] == '{': depth += 1
        elif css[j] == '}': depth -= 1
        j += 1
    body = css[start:j - 1]
    if sel.startswith('@'):
        for s, b in re.findall(r'([^{}]+)\{([^{}]*)\}', body):
            rules.append((s.strip(), b))
    else:
        rules.append((sel, body))
    i = j

def split_selectors(sel):
    out, buf, depth = [], [], 0
    for ch in sel:
        if ch == '(': depth += 1
        elif ch == ')': depth -= 1
        if ch == ',' and depth == 0:
            out.append(''.join(buf).strip()); buf = []
        else:
            buf.append(ch)
    if buf: out.append(''.join(buf).strip())
    return out

fails = []
for sel, b in rules:
    for s in split_selectors(sel):
        if 'theme-light' in s and '.view-header' in s and re.search(r'background(-color)?:\s*(?!transparent)', b) \
                and ':not(.is-translucent)' not in s and '.is-mobile' not in s:
            fails.append(f'light view header paints a fill while translucent: {s}')
if not any('body.is-translucent.is-fullscreen .app-container' in split_selectors(s)
           and 'var(--am-canvas)' in b for s, b in rules):
    fails.append('fullscreen translucent window has no --am-canvas fill')
if not any('theme-light' in s and 'is-translucent' in s and ':not(.is-fullscreen)' in s
           and '.workspace-tab-container' in s
           and re.search(r'background-color:\s*transparent\b', b)
           for sel, b in rules for s in split_selectors(sel)):
    fails.append('light translucent .workspace-tab-container is not cleared to transparent')
for layer in ('.workspace-leaf', '.markdown-reading-view', '.markdown-source-view', '.markdown-preview-view'):
    if not any('body.is-translucent' in s and layer in s
               and re.search(r'background-color:\s*transparent\b', b)
               for sel, b in rules for s in split_selectors(sel)):
        fails.append(f'body.is-translucent does not clear {layer} to transparent')
if not any('body.is-translucent:not(.is-fullscreen) .titlebar' in split_selectors(sel)
           and re.search(r'background-color:\s*transparent\b', b) for sel, b in rules):
    fails.append('body.is-translucent:not(.is-fullscreen) .titlebar is not cleared to transparent')
if fails:
    print('translucency: FAIL\n  ' + '\n  '.join(fails)); sys.exit(1)
print('ok translucency: light note pane and layers clear while translucent, fullscreen falls back to --am-canvas')
PY
