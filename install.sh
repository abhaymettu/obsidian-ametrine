#!/usr/bin/env bash
# Install Ametrine into one or more Obsidian vaults.
#
#   ./install.sh                 copy theme.css + manifest.json into every target vault
#   ./install.sh --activate      also set it as the active theme (appearance.json: cssTheme)
#   ./install.sh --check         validate the repo and report what each target has, change nothing
#   ./install.sh --vault PATH    target one local vault instead of the configured list
#
# Targets: one per line in $AMETRINE_TARGETS (default ~/.config/ametrine/targets).
#   /path/to/vault         a local vault
#   host:path/to/vault     a vault on another machine over ssh (path relative to its home)
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
name="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["name"])' "$here/manifest.json")"
targets_file="${AMETRINE_TARGETS:-$HOME/.config/ametrine/targets}"
mode=install
targets=()

while [ $# -gt 0 ]; do
  case "$1" in
    --activate) mode=activate ;;
    --check) mode=check ;;
    --vault) targets+=("$2"); shift ;;
    -h|--help) sed -n 2,13p "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done

# Repo checks: JSON parses, CSS braces balance, the Style Settings block parses
# as YAML and every setting is one Style Settings can render.
py=(python3)
python3 -c 'import yaml' 2>/dev/null || py=(uv run -q --with pyyaml python3)
"${py[@]}" - "$here" <<'PY'
import json, re, sys, yaml
root = sys.argv[1]
m = json.load(open(f"{root}/manifest.json"))
for k in ("name", "version", "minAppVersion", "author"):
    assert m.get(k), f"manifest.json missing {k}"
css = open(f"{root}/theme.css", encoding="utf-8").read()
body = re.sub(r"/\*.*?\*/", "", css, flags=re.S)
assert body.count("{") == body.count("}"), "theme.css braces do not balance"
assert "—" not in css, "theme.css contains an em dash"
assert "!important" not in body, "theme.css uses !important"

blocks = re.findall(r"/\*\s*@settings\s*\n(.*?)\*/", css, flags=re.S)
assert len(blocks) == 1, f"expected one @settings block, found {len(blocks)}"
cfg = yaml.safe_load(blocks[0])
assert isinstance(cfg, dict) and cfg.get("name") and cfg.get("id"), "@settings needs name and id"
items = cfg.get("settings")
assert isinstance(items, list) and items, "@settings has no settings list"
types = {"heading", "info-text", "class-toggle", "class-select", "variable-text",
         "variable-number", "variable-number-slider", "variable-select",
         "variable-color", "variable-themed-color", "color-gradient"}
formats = {"hsl", "hsl-values", "hsl-split", "hsl-split-decimal", "rgb", "rgb-values",
           "rgb-split", "hex"}
seen = set()
for it in items:
    sid, t = it.get("id"), it.get("type")
    assert sid and sid not in seen, f"setting id missing or repeated: {sid}"
    seen.add(sid)
    assert t in types, f"{sid}: unknown type {t}"
    if t == "heading":
        assert it.get("level") in range(1, 7), f"{sid}: heading needs level 1 to 6"
        continue
    assert it.get("title"), f"{sid}: no title"
    if t == "class-select":
        vals = [o["value"] if isinstance(o, dict) else o for o in it.get("options", [])]
        assert vals and it.get("default") in vals, f"{sid}: default not among options"
        for v in vals:
            if v != it["default"]:
                assert re.search(r"\." + re.escape(v) + r"\b", body), f"{sid}: no CSS for .{v}"
    elif t == "class-toggle":
        assert isinstance(it.get("default", False), bool), f"{sid}: default must be true or false"
        assert re.search(r"\." + re.escape(sid) + r"\b", body), f"{sid}: no CSS for .{sid}"
    elif t == "variable-number-slider":
        lo, hi, d, st = it.get("min"), it.get("max"), it.get("default"), it.get("step")
        assert all(isinstance(x, (int, float)) for x in (lo, hi, d, st)), f"{sid}: min, max, default, step must be numbers"
        assert lo <= d <= hi and st > 0, f"{sid}: default {d} outside {lo} to {hi}"
        assert f"var(--{sid})" in body, f"{sid}: theme.css never reads var(--{sid})"
    elif t == "variable-color":
        assert it.get("format") in formats, f"{sid}: unknown colour format {it.get('format')}"
        assert re.fullmatch(r"#[0-9a-fA-F]{6}", str(it.get("default", ""))), f"{sid}: default must be #rrggbb"
        if it["format"] in ("hsl-split", "hsl-split-decimal"):
            assert f"var(--{sid}-h)" in body and f"var(--{sid}-s)" in body, f"{sid}: theme.css never reads the split values"
print(f"repo ok: {m['name']} {m['version']}, {len(css)//1024} KB, {body.count('{')} rules, {len(items)} style settings parsed")
PY

if [ ${#targets[@]} -eq 0 ]; then
  if [ -f "$targets_file" ]; then
    while IFS= read -r line || [ -n "$line" ]; do
      line="${line#"${line%%[![:space:]]*}"}"; line="${line%"${line##*[![:space:]]}"}"
      [ -n "$line" ] && [ "${line:0:1}" != "#" ] && targets+=("$line")
    done < "$targets_file"
  fi
fi
if [ ${#targets[@]} -eq 0 ]; then
  echo "no targets: pass --vault PATH or list vaults in $targets_file" >&2
  exit 1
fi

# Runs inside the target vault (locally or over ssh). $1 = mode, $2 = theme name.
remote_py='
import json, os, sys, hashlib
mode, name = sys.argv[1], sys.argv[2]
ap = os.path.join(".obsidian", "appearance.json")
data = json.load(open(ap)) if os.path.exists(ap) else {}
if mode == "activate":
    data["cssTheme"] = name
    tmp = ap + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
    json.load(open(tmp))
    os.replace(tmp, ap)
css = os.path.join(".obsidian", "themes", name, "theme.css")
digest = hashlib.sha256(open(css, "rb").read()).hexdigest()[:12] if os.path.exists(css) else "missing"
cur = data.get("cssTheme", "")
print("appearance.json valid, cssTheme=%r, theme.css sha %s" % (cur, digest))
'

local_sha="$(sha256sum "$here/theme.css" | cut -c1-12)"
echo "source theme.css sha $local_sha"

for t in "${targets[@]}"; do
  if [[ "$t" == *:* && "$t" != /* ]]; then
    host="${t%%:*}"; path="${t#*:}"
    if [ "$mode" != check ]; then
      ssh "$host" "mkdir -p \"$path/.obsidian/themes/$name\""
      scp -q "$here/theme.css" "$here/manifest.json" "$host:$path/.obsidian/themes/$name/"
    fi
    printf '%s: ' "$t"
    ssh "$host" "cd \"$path\" && python3 -c '$remote_py' $mode \"$name\""
  else
    if [ "$mode" != check ]; then
      mkdir -p "$t/.obsidian/themes/$name"
      cp "$here/theme.css" "$here/manifest.json" "$t/.obsidian/themes/$name/"
    fi
    printf '%s: ' "$t"
    (cd "$t" && python3 -c "$remote_py" "$mode" "$name")
  fi
done
[ "$mode" = check ] || echo "done. Reload Obsidian (Cmd+R) to see changes."
