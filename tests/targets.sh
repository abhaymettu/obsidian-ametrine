#!/usr/bin/env bash
# Red-first test for targets-file parsing: a last line without a newline, a path
# with an apostrophe and a path with a # (only a leading # starts a comment) must all be read. Uses --check against temp vaults.
set -u
here="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
for v in "a vault" "bob's vault" "vault #3"; do
  mkdir -p "$tmp/$v/.obsidian/themes/Ametrine"
  printf '{"cssTheme":"Ametrine"}' > "$tmp/$v/.obsidian/appearance.json"
  cp "$here/theme.css" "$here/manifest.json" "$tmp/$v/.obsidian/themes/Ametrine/"
done
printf '# comment\n  %s  \n  # indented comment\n%s\n%s' "$tmp/a vault" "$tmp/vault #3" "$tmp/bob's vault" > "$tmp/targets"
out="$(AMETRINE_TARGETS="$tmp/targets" "$here/install.sh" --check 2>&1)"; rc=$?
fail=0
[ $rc -eq 0 ] || { echo "FAIL exit $rc"; fail=1; }
echo "$out" | grep -q "$tmp/a vault: appearance.json valid" || { echo "FAIL first target missing (leading/trailing space trim)"; fail=1; }
echo "$out" | grep -qF "$tmp/bob's vault: appearance.json valid" || { echo "FAIL last line (no newline, apostrophe) missing"; fail=1; }
echo "$out" | grep -qF "$tmp/vault #3: appearance.json valid" || { echo "FAIL path with # truncated"; fail=1; }
[ $fail -eq 0 ] && echo "PASS targets parsing" || { echo "$out" | tail -5; exit 1; }
