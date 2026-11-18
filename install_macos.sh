#!/usr/bin/env bash
# 安装 macOS 终端、Neovim 与 tmux，不调用 Linux 桌面安装器。
set -euo pipefail
[[ $(uname -s) == Darwin ]] || { echo '此脚本仅适用于 macOS。' >&2; exit 1; }
dotfile_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
brew_bin=$(command -v brew || true)
[[ -n $brew_bin ]] || { echo '请先安装 Homebrew：https://brew.sh' >&2; exit 1; }
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_CLEANUP=1
export PATH="$("$brew_bin" --prefix)/bin:$PATH"
installed_formulae=$("$brew_bin" list --formula)
missing=()
for formula in fzf fd bat zoxide ripgrep neovim tree-sitter-cli tmux lazygit git-delta yazi stylua go; do
  if ! printf '%s\n' "$installed_formulae" | grep -Fxq "$formula"; then
    missing+=("$formula")
  fi
done
if (( ${#missing[@]} )); then
  "$brew_bin" install "${missing[@]}"
fi

bash "$dotfile_dir/check_dependencies.sh"
if [[ ! -e $dotfile_dir/nvim ]]; then
  git clone git@github.com:Zz1li-Wang/nvim.git "$dotfile_dir/nvim"
elif [[ ! -e $dotfile_dir/nvim/.git ]]; then
  echo 'nvim 目录不是 Git 仓库，请检查后再安装。' >&2
  exit 1
fi
git -C "$dotfile_dir" submodule update --init --recursive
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
link_config() {
  local source_path="$1" target_path="$2"
  if [[ -L $target_path && $(readlink "$target_path") == "$source_path" ]]; then
    return
  fi
  if [[ -e $target_path || -L $target_path ]]; then
    mv "$target_path" "$backup_dir/$(basename "$target_path")-previous"
  fi
  mkdir -p "$(dirname "$target_path")"
  ln -s "$source_path" "$target_path"
}
link_config "$dotfile_dir/nvim" "$HOME/.config/nvim"
link_config "$dotfile_dir/tmux" "$HOME/.config/tmux"
link_config "$dotfile_dir/local/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
link_config "$dotfile_dir/tmux-sessionizer" "$HOME/.config/tmux-sessionizer"
link_config "$dotfile_dir/lazygit" "$HOME/.config/lazygit"
printf '\n配置已接入；原文件备份：%s\n新开终端，或执行 exec /bin/zsh -l。\n' "$backup_dir"
printf '首次安装请执行 nvim 中的 :Lazy restore，以及 tmux 中的 Ctrl-g I 安装插件。\n'
