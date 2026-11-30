#!/usr/bin/env bash
set -euo pipefail
root=$1
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
export XDG_CONFIG_HOME="$fixture/config" XDG_DATA_HOME="$fixture/data"
plugin="$XDG_DATA_HOME/nvim/lazy/blink_cmp"
mkdir -p "$plugin/target/release" "$XDG_CONFIG_HOME/nvim"
git init -q "$plugin"
printf 'fixture\n' > "$plugin/source"
git -C "$plugin" add source
git -C "$plugin" -c user.name=Test -c user.email=test@example.invalid commit -qm fixture
git -C "$plugin" tag v1.0.0
commit=$(git -C "$plugin" rev-parse HEAD)
printf '{"blink_cmp":{"commit":"%s"}}\n' "$commit" > "$XDG_CONFIG_HOME/nvim/lazy-lock.json"
extension=.so
[ "$(uname -s)" != Darwin ] || extension=.dylib
library="$plugin/target/release/libblink_cmp_fuzzy$extension"
printf 'fixture binary\n' > "$library"
python3 - "$library" <<'PY'
import hashlib, pathlib, sys
path = pathlib.Path(sys.argv[1])
path.with_name(path.name + ".sha256").write_text(hashlib.sha256(path.read_bytes()).hexdigest())
PY
marker="$plugin/target/release/version"
printf v1.0.0 > "$marker"
if python3 "$root/scripts/check-blink.py" 2>/dev/null; then exit 1; fi
test "$(cat "$marker")" = v1.0.0
python3 "$root/scripts/check-blink.py" --prepare
test "$(cat "$marker")" = "$commit"
python3 "$root/scripts/check-blink.py"
printf 'damaged binary\n' > "$library"
if python3 "$root/scripts/check-blink.py" --prepare 2>/dev/null; then exit 1; fi
test "$(cat "$marker")" = invalid
printf '[OK] Blink release marker, checksum and offline validation\n'
