#!/usr/bin/env bash
# Settings and Search are designed surfaces, not stock Obsidian. Fails if theme.css loses:
# its Settings and Search sections and their key selectors, a focus ring on their controls,
# a shape cue on search matches (never colour alone), the accent and control tokens on
# .theme-dark / .theme-light (Obsidian sets them there, which outranks body), or if either
# section hardcodes a colour instead of reading a token.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
python3 - "$here/theme.css" <<'EOF'
import re, sys
css = re.sub(r'/\*.*?\*/', lambda m: m.group(0) if re.match(r'/\* \d+\. ', m.group(0)) else '', open(sys.argv[1]).read(), flags=re.S)
fails = []
def section(title):
    m = re.search(r'/\* \d+\. ' + title + r' -+ \*/(.*?)(?=/\* \d+\. |\Z)', css, re.S)
    if not m: fails.append(f'no "{title}" section'); return ''
    return m.group(1)
settings, search = section('Settings'), section('Search')
rules = lambda txt: [(sel.strip(), body) for sel, body in re.findall(r'([^{}]+)\{([^{}]*)\}', txt)]
def has(txt, sel):
    return any(sel in [s.strip() for s in r[0].split(',')] or any(s.strip().startswith(sel) for s in r[0].split(',')) for r in rules(txt))
need = {
    'Settings': (settings, ['.vertical-tab-nav-item:hover', '.vertical-tab-header-group-title', '.setting-item-name',
        '.setting-item-description', '.setting-item-heading', '.checkbox-container', '.checkbox-container.is-enabled',
        'input[type="range"]', '.dropdown', '.community-item', '.installed-plugins-container', '.setting-command-hotkeys']),
    'Search': (search, ['.search-input-container input', '.search-input-clear-button', '.search-results-info',
        '.search-result-file-title', '.search-result-file-match', '.search-result-file-matched-text',
        '.internal-query', '.document-search-container', '.document-search-input']),
}
for name, (txt, sels) in need.items():
    for s in sels:
        if not has(txt, s): fails.append(f'{name}: no rule for {s}')
# Focus rings on keyboard-reachable controls in both sections
def ring(txt, sel):
    return any(sel in [s.strip() for s in r[0].split(',')] and 'var(--am-focus-ring)' in r[1] for r in rules(txt))
for s in ['.vertical-tab-nav-item:focus-visible', '.checkbox-container:focus-visible', '.dropdown:focus-visible',
          'input[type="range"]:focus-visible', '.community-item:focus-visible',
          '.vertical-tab-content input[type="text"]:focus-visible',
          '.vertical-tab-content textarea:focus-visible']:
    if not ring(settings, s): fails.append(f'Settings: no --am-focus-ring on {s}')
for s in ['button:focus-visible', '.clickable-icon:focus-visible']:
    if not ring(css, s): fails.append(f'no --am-focus-ring on {s}')
for s in ['.search-result-file-title:focus-visible', '.search-input-container input:focus-visible']:
    if not has(search, s): fails.append(f'Search: no focus ring {s}')
# A search match carries a shape cue (ring, underline or outline) and weight, not colour alone
m = [b for sel, b in rules(search) if '.search-result-file-matched-text' in sel and ':' not in sel.split('.search-result-file-matched-text')[-1][:1]]
body = ' '.join(m)
if not re.search(r'box-shadow|outline|text-decoration', body): fails.append('Search: matched text has no shape cue')
if 'font-weight' not in body: fails.append('Search: matched text has no weight cue')
# Tokens Obsidian sets on .theme-dark / .theme-light must be re-mapped at that specificity
tokens = ['--text-accent', '--interactive-accent', '--interactive-accent-hover', '--interactive-normal',
          '--interactive-hover', '--background-modifier-form-field', '--text-selection', '--color-accent']
blocks = [b for sel, b in rules(css) if re.search(r'(^|,)\s*\.theme-dark\s*,\s*\.theme-light\s*$', sel)]
for t in tokens:
    if not any(re.search(re.escape(t) + r'\s*:', b) for b in blocks): fails.append(f'{t} not mapped on ".theme-dark, .theme-light"')
# Both sections read tokens only: no hex, rgb() or hsl() literals
for name, txt in (('Settings', settings), ('Search', search)):
    for lit in re.findall(r'#[0-9a-fA-F]{3,8}\b|\brgba?\(|\bhsla?\(', txt):
        fails.append(f'{name}: colour literal {lit}')
for f in fails: print('FAIL', f)
if fails: sys.exit(1)
print('PASS settings and search surfaces')
EOF
