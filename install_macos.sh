#!/usr/bin/env bash
# 仅安装 macOS 的 zsh 和 WezTerm 配置，不调用 Linux 桌面安装器。
set -euo pipefail
[[ $(uname -s) == Darwin ]] || { echo '此脚本仅适用于 macOS。' >&2; exit 1; }
dotfile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
brew_bin=$(command -v brew || true)
[[ -n $brew_bin ]] || { echo '请先安装 Homebrew：https://brew.sh' >&2; exit 1; }
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1
installed_formulae=$("$brew_bin" list --formula)
missing=()
for formula in fzf fd bat zoxide ripgrep; do
  if ! printf '%s\n' "$installed_formulae" | grep -Fxq "$formula"; then
    missing+=("$formula")
  fi
done
if (( ${#missing[@]} )); then
  "$brew_bin" install "${missing[@]}"
fi
if ! "$brew_bin" list --cask | grep -Fxq font-jetbrains-mono-nerd-font; then
  "$brew_bin" install --cask font-jetbrains-mono-nerd-font
fi

plugin_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dotfile/plugins"
mkdir -p "$plugin_dir"
for repo in Aloxaf/fzf-tab zsh-users/zsh-completions \
    zdharma-continuum/fast-syntax-highlighting \
    zsh-users/zsh-history-substring-search \
    zsh-users/zsh-autosuggestions romkatv/powerlevel10k; do
  target="$plugin_dir/${repo##*/}"
  if [[ ! -e $target ]]; then
    git clone --quiet --depth 1 "https://github.com/$repo.git" "$target"
  elif [[ ! -d $target/.git ]]; then
    echo "插件目录不是 Git 仓库，请检查：$target" >&2
    exit 1
  fi
done

# 主题依赖的原生程序也提前下载，避免首次打开终端时联网。
sh "$plugin_dir/powerlevel10k/gitstatus/install"

backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfile/backups/$(date +%Y%m%d-%H%M%S)-$$"
mkdir -p -m 700 "$backup_dir"
for name in .zshrc .zshenv .zprofile .wezterm.lua; do
  if [[ -e $HOME/$name || -L $HOME/$name ]]; then
    cp -pP "$HOME/$name" "$backup_dir/$name"
  fi
done

# 将本机原有初始化完整保留为 local 配置，拒绝覆盖已有 local 文件。
if [[ ! -L $HOME/.zshrc || $(readlink "$HOME/.zshrc") != "$dotfile_dir/zsh/.zshrc" ]]; then
  if [[ -e $HOME/.zshrc || -L $HOME/.zshrc ]]; then
    if [[ -e $HOME/.zshrc.local || -L $HOME/.zshrc.local ]]; then
      echo '已有 ~/.zshrc.local，停止以避免覆盖本机设置。' >&2
      exit 1
    fi
    mv "$HOME/.zshrc" "$HOME/.zshrc.local"
  fi
  ln -s "$dotfile_dir/zsh/.zshrc" "$HOME/.zshrc"
fi

# 备份普通文件或旧链接后再替换；重复运行时无需改动。
if [[ ! -L $HOME/.wezterm.lua || $(readlink "$HOME/.wezterm.lua") != "$dotfile_dir/wezterm/wezterm.lua" ]]; then
  if [[ -e $HOME/.wezterm.lua || -L $HOME/.wezterm.lua ]]; then
    mv "$HOME/.wezterm.lua" "$backup_dir/wezterm-previous"
  fi
  ln -s "$dotfile_dir/wezterm/wezterm.lua" "$HOME/.wezterm.lua"
fi
printf '\n配置已接入；原文件备份：%s\n新开终端，或执行 exec /bin/zsh -l。\n' "$backup_dir"
