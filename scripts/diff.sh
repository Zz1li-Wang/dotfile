#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
write_cm_config "$tmp/chezmoi.toml"
chezmoi --source "$ROOT" --destination "$HOME" --config "$tmp/chezmoi.toml" diff
