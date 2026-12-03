#!/usr/bin/env bash
# Release VERSION: run every check, tag VERSION (no "v": Obsidian matches the tag to
# manifest.json) and publish a GitHub release with manifest.json and theme.css attached.
#
#   scripts/release.sh --check        run the checks only, change nothing
#   scripts/release.sh 1.0.1          bump manifest.json, check, commit, tag, push, release
#   NOTES="What changed." scripts/release.sh 1.0.1
#
# Extra words that must never appear in the tree or history can be listed one per line
# (extended regex, matched case-insensitive as whole words) in $AMETRINE_LEAK_PATTERNS,
# default ~/.config/ametrine/leak-patterns. The file stays outside the repo.
set -euo pipefail
cd "$(dirname "$0")/.."
arg=${1:?usage: scripts/release.sh --check | VERSION}
fail() { echo "FAIL $*" >&2; exit 1; }

checks() {
	local v name tmp patterns n out re
	v=$(python3 -c 'import json;print(json.load(open("manifest.json"))["version"])')
	name=$(python3 -c 'import json;print(json.load(open("manifest.json"))["name"])')

	# Manifest: the directory reads name, version, minAppVersion, author.
	python3 - <<'PY' || fail "manifest.json"
import json, re
m = json.load(open("manifest.json"))
for k in ("name", "version", "minAppVersion", "author"):
    assert m.get(k), f"missing {k}"
assert re.fullmatch(r"\d+\.\d+\.\d+", m["version"]), "version must be x.y.z"
assert re.fullmatch(r"[A-Za-z0-9 +()-]+", m["name"]), "name: Basic Latin, no punctuation"
assert "theme" not in m["name"].lower(), "name may not contain Theme"
PY
	echo "ok manifest: $name $v"

	# Required files at the root.
	for f in README.md LICENSE manifest.json theme.css screenshot.png; do
		[ -f "$f" ] || fail "missing $f"
	done

	# theme.css and Style Settings, through the installer's own validation.
	tmp=$(mktemp -d); trap 'rm -rf "$tmp"' RETURN
	mkdir -p "$tmp/v/.obsidian"
	out=$(./install.sh --check --vault "$tmp/v") || fail "install.sh --check"
	echo "ok ${out%%$'\n'*}"

	# No remote assets: the directory rejects themes that make network calls.
	! grep -nE 'url\(["'\'']?(https?:)?//|@import' theme.css || fail "theme.css loads a remote asset"

	# Screenshot at least 1200px wide (high-res for community.obsidian.md hero/lightbox), PNGs carry no text chunks (only IHDR, PLTE, tRNS, iCCP, IDAT, IEND).
	python3 - <<'PY' || fail "png"
import glob, struct
ok = {"IHDR", "PLTE", "tRNS", "iCCP", "IDAT", "IEND"}
for f in ["screenshot.png"] + sorted(glob.glob("docs/**/*.png", recursive=True)):
    d = open(f, "rb").read()
    assert d[:8] == b"\x89PNG\r\n\x1a\n", f"{f}: not a PNG"
    i, seen = 8, []
    while i < len(d):
        n, = struct.unpack(">I", d[i:i + 4]); seen.append(d[i + 4:i + 8].decode("latin1")); i += 12 + n
    extra = set(seen) - ok
    assert not extra, f"{f}: extra chunks {sorted(extra)}"
    if f == "screenshot.png":
        w, h = struct.unpack(">II", d[16:24])
        assert w >= 1200 and h >= 675, f"screenshot.png is {w}x{h}, want at least 1200x675"
print(f"ok png: screenshot {w}x{h}, {len(glob.glob('docs/**/*.png', recursive=True)) + 1} files with no metadata chunks")
PY

	# Tests, including tests/glass-only.sh: no solid or non-glass mode may return.
	for t in tests/*.sh; do bash "$t"; done

	# README: no em dash.
	! grep -n '—' README.md || fail "README.md has an em dash"

	# Leaks (history = what a push publishes: HEAD and tags, not local tool refs): home paths, emails other than the GitHub noreply, IP addresses, private words.
	git ls-files -z | xargs -0 grep -nIE '/(home|Users)/[a-z]' && fail "home path in tree"
	git ls-files -z | xargs -0 grep -nIoE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[a-z]{2,}' | grep -v 'users\.noreply\.github\.com' && fail "email in tree"
	git ls-files -z | xargs -0 grep -nIE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' && fail "IP address in tree"
	git log HEAD --tags --format='%an %ae %cn %ce' | sort -u | grep -v 'users\.noreply\.github\.com' && fail "author email in history"
	patterns=${AMETRINE_LEAK_PATTERNS:-$HOME/.config/ametrine/leak-patterns}
	if [ -f "$patterns" ]; then
		n=$(grep -cv '^\s*$' "$patterns")
		re=$(grep -v '^\s*$' "$patterns" | paste -sd'|' -)
		git ls-files -z | xargs -0 grep -nIiwE "$re" && fail "private word in tree"
		git log HEAD --tags --format='%H %an %cn %s %b' | grep -iwE "$re" && fail "private word in history"
		git log HEAD --tags -p | grep -iwE "$re" >/dev/null && fail "private word in a past diff"
		echo "ok leaks: no home paths, emails, IPs, or any of $n private words in tree, messages or diffs"
	else
		echo "ok leaks: no home paths, emails or IPs (no private word list at $patterns)"
	fi
	git ls-files | grep -E '^\.design-|(^|/)node_modules/' && fail "tooling files tracked"
	echo "all checks pass"
}

if [ "$arg" = --check ]; then checks; exit 0; fi

v=$arg
[[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "version must be x.y.z" >&2; exit 2; }
[ -z "$(git status --porcelain)" ] || fail "working tree not clean"
if [ "$(python3 -c 'import json;print(json.load(open("manifest.json"))["version"])')" != "$v" ]; then
	python3 - "$v" <<'PY'
import json, sys
m = json.load(open("manifest.json")); m["version"] = sys.argv[1]
open("manifest.json", "w").write(json.dumps(m, indent=2) + "\n")
PY
	sed -i -E "s/^(  Version )[0-9]+\.[0-9]+\.[0-9]+/\1$v/" theme.css
	git add manifest.json theme.css
	git commit -q -m "Release $v"
fi
checks
git tag -a "$v" -m "$v"
git push -q origin HEAD "$v"
gh release create "$v" manifest.json theme.css --title "$v" --notes "${NOTES:-Release $v.}"
repo=$(gh repo view --json url -q .url)
for f in manifest.json theme.css; do
	url="$repo/releases/download/$v/$f"
	got=$(curl -sfL "$url" | sha256sum | cut -c1-64)
	want=$(sha256sum "$f" | cut -c1-64)
	[ "$got" = "$want" ] || fail "$url sha $got, want $want"
	echo "200 sha ok $url"
done

# Ask community.obsidian.md to pick up the release now; a no-op where the tool is not installed.
if command -v obsidian-community-rescan >/dev/null; then
	obsidian-community-rescan ametrine || echo "WARN: community.obsidian.md rescan skipped" >&2
fi
