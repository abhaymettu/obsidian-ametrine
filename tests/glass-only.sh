#!/usr/bin/env bash
# Ametrine is a glass theme only. Fails if a solid / non-glass mode comes back:
# a Style Settings toggle or class for solid surfaces, a glass opacity slider that
# reaches a fully opaque window, or a README line or still that advertises one.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
bad() { echo "FAIL $*"; fail=1; }
css="$here/theme.css"; readme="$here/README.md"
grep -nE 'am-solid|Solid surfaces|non-glass|no-glass|am-flat' "$css" && bad "theme.css carries a solid / non-glass option"
grep -niE 'solid surfaces|non-glass|without translucency\]|no translucency\]' "$readme" && bad "README.md advertises a non-glass mode"
grep -nE '01-note-dark\.png' "$readme" && bad "README.md shows the non-translucent still"
[ -e "$here/docs/01-note-dark.png" ] && bad "docs/01-note-dark.png (non-translucent still) is back"
# Glass opacity slider: max must keep the window see-through (DESIGN 6: alpha 0.55 + 0.45 * max <= 0.91).
max=$(awk '/id: am-window-opacity/{f=1} f&&/^ *max:/{print $2; exit}' "$css")
[ -n "$max" ] || bad "am-window-opacity slider missing"
[ -n "$max" ] && python3 -c "import sys; sys.exit(0 if 0.55 + 0.45 * float('$max') <= 0.91 + 1e-9 else 1)" || bad "glass opacity max $max makes the window opaque"
# Every class-toggle in the settings block must be a glass control, never an off switch.
awk '/\/\* @settings/{f=1} f&&/\*\//{exit} f' "$css" | grep -B3 'type: class-toggle' | grep -iE 'solid|opaque|flat|translucen' && bad "a toggle turns the glass off"
[ $fail -eq 0 ] && echo "PASS glass only" || exit 1
