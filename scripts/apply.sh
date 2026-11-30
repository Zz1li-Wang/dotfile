#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
command -v chezmoi >/dev/null || { echo 'chezmoi is required; run make install' >&2; exit 1; }
mkdir -p "$CONFIG"
# Maintain a dedicated chezmoi config, leaving any other chezmoi setup alone.
write_cm_config "$CONFIG/chezmoi.toml"
cm diff || { status=$?; [ "$status" -eq 1 ] || exit "$status"; }
python3 "$ROOT/scripts/backup.py" --detach-symlinks
cm apply --force
