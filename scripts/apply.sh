#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
command -v chezmoi >/dev/null || { echo 'chezmoi is required; run make install' >&2; exit 1; }
mkdir -p "$CONFIG"
# Maintain a dedicated chezmoi config, leaving any other chezmoi setup alone.
python3 - "$CONFIG/chezmoi.toml" <<'PY'
import json, os, pathlib, sys
pathlib.Path(sys.argv[1]).write_text('[data]\nprofile = '+json.dumps(os.environ['DOTFILES_PROFILE'])+'\nwsl_distro = '+json.dumps(os.environ.get('DOTFILES_WSL_DISTRO','Ubuntu'))+'\n')
PY
cm diff || { status=$?; [ "$status" -eq 1 ] || exit "$status"; }
python3 "$ROOT/scripts/backup.py" --detach-symlinks
cm apply --force
