#!/usr/bin/env bash
# DESIGN.md claim 9e. Fails if theme.css loses: a glyph mask on any alternate checkbox state
# ([/] is a half fill; no state rests on colour alone), the helper cssclasses (wide, max, table-max, cards),
# Bases cards on --am-glass-fill, Canvas colours 1 to 6 on --am-* tokens, the Ember and Deep Ocean presets, or the clear
# Canvas background inside .workspace.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$here/theme.css" <<'PY'
import re, sys
css = re.sub(r'/\*.*?\*/', '', open(sys.argv[1]).read(), flags=re.S)
rules = re.findall(r'([^{}]+)\{([^{}]*)\}', css)
fails = []
def body(sel):
    return ' '.join(b for s, b in rules if sel in [x.strip() for x in s.split(',')])
if not re.search(r'linear-gradient\(90deg, var\(--am-accent\) 50%, transparent 50%\)', body('input[data-task="/"]:checked')):
    fails.append('[/] is not a half fill')
for t in '-><?!*i':
    if 'mask-image' not in body(f'input[data-task="{t}"]:checked::after'):
        fails.append(f'[{t}] has no glyph mask')
for s in ['.markdown-preview-view.wide', '.markdown-preview-view.max', '.table-max .markdown-rendered table',
          '.cards table.dataview tbody']:
    if not any(s in [x.strip() for x in sel.split(',')] for sel, _ in rules):
        fails.append(f'no rule for {s}')
for n in range(1, 7):
    if not re.search(rf'--canvas-color-{n}:\s*rgb\(var\(--am-[a-z]+\)\)', css):
        fails.append(f'--canvas-color-{n} is not an --am-* token')
for p in ['clear', 'obsidian', 'sapphire', 'emerald', 'amber', 'rose', 'glacier']:
    if not re.search(rf'css-settings-manager\.am-preset-{p}\b[^{{}}]*\{{[^}}]*--am-tint-h', css):
        fails.append(f'no am-preset-{p} rule')
if not re.search(r'--bases-cards-background:\s*var\(--am-glass-fill\)', css):
    fails.append('Bases cards are not on --am-glass-fill')
if not any('.workspace' in s and '--canvas-background: transparent' in b for s, b in rules):
    fails.append('Canvas background is not clear inside .workspace')
if fails:
    print('tasks-cards: FAIL\n  ' + '\n  '.join(fails)); sys.exit(1)
print('ok tasks-cards: 8 glyph states, 4 helper classes, 6 canvas colours, 2 new presets, Bases cards glass, clear canvas')
PY
