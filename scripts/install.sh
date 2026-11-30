#!/usr/bin/env bash
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
command -v "$MANAGER" >/dev/null || { echo "Install $MANAGER first" >&2; exit 1; }
apt_updated=0
apt_run() {
    if [ "$(id -u)" -eq 0 ]; then DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::Retries=3 "$@"; else sudo env DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::Retries=3 "$@"; fi
}
apt_refresh() {
    if [ "$apt_updated" = 0 ]; then apt_run update </dev/null || return 1; apt_updated=1; fi
}
apt_candidate_satisfies() {
    local pkg=$1 minimum=$2 candidate
    [ "$pkg" != '-' ] || return 1
    apt_refresh || return 1
    candidate=$(apt-cache policy "$pkg" | awk '/Candidate:/ {print $2; exit}')
    [ -n "$candidate" ] && [ "$candidate" != '(none)' ] || return 1
    [ "$minimum" = '-' ] || dpkg --compare-versions "$candidate" ge "$minimum"
}
install_pkg() {
    local pkg=$1
    [ "$pkg" != '-' ] || return 1
    if [ "$MANAGER" = brew ]; then
        if [[ "$pkg" == --cask:* ]]; then brew install --cask "${pkg#--cask:}"; else brew install "$pkg"; fi
    else
        apt_refresh || return 1
        apt_run install -y "$pkg"
    fi
}
# Official releases for packages unavailable or too old in Ubuntu.
install_release() (
    local name=$1 version=$2 tmp arch narch tarch farch rustarch
    [ "$version" != - ] || return 1
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    case "$(uname -m)" in
        x86_64) rustarch=x86_64; arch=amd64; narch=x86_64; tarch=x64; farch=amd64;;
        aarch64|arm64) rustarch=aarch64; arch=arm64; narch=arm64; tarch=arm64; farch=arm64;;
        *) return 1;;
    esac
    case "$name" in
        chezmoi) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/twpayne/chezmoi/releases/download/v${version}/chezmoi_${version}_linux_${arch}.tar.gz" -o "$tmp/archive" && tar -xzf "$tmp/archive" -C "$tmp" && install -m755 "$tmp/chezmoi" "$HOME/.local/bin/chezmoi";;
        fzf) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/junegunn/fzf/releases/download/v${version}/fzf-${version}-linux_${farch}.tar.gz" -o "$tmp/archive" && tar -xzf "$tmp/archive" -C "$tmp" && install -m755 "$tmp/fzf" "$HOME/.local/bin/fzf";;
        nvim) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/neovim/neovim/releases/download/v${version}/nvim-linux-${narch}.tar.gz" -o "$tmp/archive" && tar -xzf "$tmp/archive" -C "$tmp" && mkdir -p "$DATA/dotfiles/releases" && { [ -x "$DATA/dotfiles/releases/nvim-${version}/bin/nvim" ] || mv "$tmp/nvim-linux-${narch}" "$DATA/dotfiles/releases/nvim-${version}"; } && ln -sfn "$DATA/dotfiles/releases/nvim-${version}/bin/nvim" "$HOME/.local/bin/nvim";;
        tree-sitter) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/v${version}/tree-sitter-linux-${tarch}.gz" -o "$tmp/tree-sitter.gz" && gzip -d "$tmp/tree-sitter.gz" && install -m755 "$tmp/tree-sitter" "$HOME/.local/bin/tree-sitter";;
        node) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://nodejs.org/dist/v${version}/node-v${version}-linux-${tarch}.tar.xz" -o "$tmp/archive" && tar -xJf "$tmp/archive" -C "$tmp" && mkdir -p "$DATA/dotfiles/releases" && { [ -x "$DATA/dotfiles/releases/node-${version}/bin/node" ] || mv "$tmp/node-v${version}-linux-${tarch}" "$DATA/dotfiles/releases/node-${version}"; } && for bin in node npm npx; do ln -sfn "$DATA/dotfiles/releases/node-${version}/bin/$bin" "$HOME/.local/bin/$bin"; done;;
        delta) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/dandavison/delta/releases/download/${version}/delta-${version}-${rustarch}-unknown-linux-gnu.tar.gz" -o "$tmp/archive" && tar -xzf "$tmp/archive" -C "$tmp" && install -m755 "$tmp/delta-${version}-${rustarch}-unknown-linux-gnu/delta" "$HOME/.local/bin/delta";;
        lazygit) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v${version}/lazygit_${version}_linux_${narch}.tar.gz" -o "$tmp/archive" && tar -xzf "$tmp/archive" -C "$tmp" && install -m755 "$tmp/lazygit" "$HOME/.local/bin/lazygit";;
        yazi) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/sxyazi/yazi/releases/download/v${version}/yazi-${rustarch}-unknown-linux-gnu.zip" -o "$tmp/archive" && unzip -q "$tmp/archive" -d "$tmp" && install -m755 "$tmp/yazi-${rustarch}-unknown-linux-gnu/yazi" "$HOME/.local/bin/yazi" && { [ ! -f "$tmp/yazi-${rustarch}-unknown-linux-gnu/ya" ] || install -m755 "$tmp/yazi-${rustarch}-unknown-linux-gnu/ya" "$HOME/.local/bin/ya"; };;
        cargo)
            curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://static.rust-lang.org/rustup/dist/${rustarch}-unknown-linux-gnu/rustup-init" -o "$tmp/rustup-init" &&
            chmod +x "$tmp/rustup-init" &&
            RUSTUP_INIT_SKIP_PATH_CHECK=yes "$tmp/rustup-init" -y --profile minimal --default-toolchain "$version" --no-modify-path || return 1
            for bin in cargo rustc rustup; do
                if [ ! -e "$HOME/.local/bin/$bin" ]; then ln -s "${CARGO_HOME:-$HOME/.cargo}/bin/$bin" "$HOME/.local/bin/$bin"; fi
            done;;
        nerd-font) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/download/v${version}/JetBrainsMono.zip" -o "$tmp/archive" && mkdir -p "$DATA/fonts/JetBrainsMono" && unzip -oq "$tmp/archive" -d "$DATA/fonts/JetBrainsMono" && { command -v fc-cache >/dev/null && fc-cache -f || true; };;
        stylua) curl --retry 3 --retry-delay 2 --retry-all-errors -fsSL "https://github.com/JohnnyMorganz/StyLua/releases/download/v${version}/stylua-linux-${rustarch}.zip" -o "$tmp/archive" && unzip -q "$tmp/archive" -d "$tmp" && install -m755 "$tmp/stylua" "$HOME/.local/bin/stylua";;
        *) return 1;;
    esac
)
mkdir -p "$HOME/.local/bin"
while IFS=$'\t' read -r name cmd profile brew_pkg apt_pkg minimum required release; do
    [[ "$name" != \#* && -n "$name" ]] || continue
    active "$profile" || continue
    check_tool "$cmd" "$minimum" && continue
    pkg=$brew_pkg
    [ "$MANAGER" = brew ] || pkg=$apt_pkg
    if [ "$MANAGER" = apt-get ] && [ "$release" != '-' ] && ! apt_candidate_satisfies "$pkg" "$minimum"; then
        install_release "$name" "$release" </dev/null || { echo "Failed to install pinned release: $name" >&2; exit 1; }
    elif ! install_pkg "$pkg" </dev/null && ! { [ "$MANAGER" = apt-get ] && install_release "$name" "$release" </dev/null; }; then
        [ "$required" = no ] && { echo "Optional: $name unavailable"; continue; }
        echo "Failed to install $name" >&2; exit 1
    fi
    if [ "$MANAGER" = apt-get ]; then
        case "$name" in fd) command -v fd >/dev/null || ln -s "$(command -v fdfind)" "$HOME/.local/bin/fd";; bat) command -v bat >/dev/null || ln -s "$(command -v batcat)" "$HOME/.local/bin/bat";; esac
    fi
    if ! check_tool "$cmd" "$minimum" && [ "$MANAGER" = apt-get ]; then install_release "$name" "$release" </dev/null || true; fi
    check_tool "$cmd" "$minimum" || { [ "$required" = no ] || { echo "$name >= $minimum not satisfied" >&2; exit 1; }; }
done < "$ROOT/manifests/tools.tsv"
