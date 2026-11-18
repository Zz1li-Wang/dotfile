# Dotfiles

个人使用的 macOS、Ubuntu/WSL 开发环境配置。个人仓库通过 SSH 访问，公开插件通过 HTTPS 下载。

## 在 macOS 中安装终端配置

系统默认 Shell 使用 `/bin/zsh`，先安装 [Homebrew](https://brew.sh)，再执行：

```sh
cd ~/dotfile
bash install_macos.sh
exec /bin/zsh -l
```

该入口安装 fzf、fd、bat、zoxide、ripgrep、Neovim、Tree-sitter CLI、tmux、lazygit、delta、Yazi、StyLua、
Go、JetBrainsMono Nerd Font 和 zsh 插件，接入 zsh、WezTerm、Neovim 与 tmux。
Neovim 配置仍作为独立 Git 仓库管理，需要已配置 GitHub SSH 访问权限。
Windows 的 WezTerm 仍进入 WSL，macOS 的 WezTerm 使用本机 zsh。

首次运行将原 `~/.zshrc` 移到 `~/.zshrc.local` 并继续加载，保留 NVM、Android SDK、
Python 等本机设置。`.zshenv`、`.zprofile` 保持原样。改动前的文件备份位于
`~/.local/state/dotfile/backups/`。本机专属变量写入 `~/.zshrc.local`，不要写进仓库。
插件只在安装时下载，终端启动时不自动克隆或更新。重复运行安装脚本会补齐缺失项，
不更新已有插件。macOS 配置位于 `zsh/macos.zsh`，Linux/WSL 继续使用原入口。

常用操作：

- `Tab`：模糊补全（包含 SSH Host 别名）；方向键上/下：按当前输入搜索历史。
- `Ctrl-R`：模糊搜索历史；`Ctrl-T`：选择文件；`Option-C`：选择目录。
- `z 目录片段`：跳转常用目录；`fzfp`：带 bat 预览的文件搜索。
- `ll` / `la`：macOS 彩色文件列表；`open_ex`：在 Finder 中打开目录。
- `Cmd-C` / `Cmd-V`：WezTerm 复制/粘贴；Mac 的 Option 键作为 Alt 使用。

WezTerm 会加载仓库的 Catppuccin Mocha 配色和 Nerd Font。其他终端需要手动选择
`JetBrainsMono Nerd Font Mono` 字体。打开新终端后执行 `type ls fd bat` 可检查命令解析。

首次安装后初始化编辑器和 tmux 插件（需要网络）：

```sh
nvim
# 在 Neovim 中执行 :Lazy restore（使用锁定版本）、:TSUpdate、:checkhealth
tmux
# 按 Ctrl-g，松开后按 Shift-i 安装 tmux 插件
```

`~/.config/nvim` 指向 `~/dotfile/nvim`，`~/.config/tmux` 指向 `~/dotfile/tmux`。
Mac 的 tmux 使用 `/bin/zsh -l` 和 `pbcopy`，插件在初始化阶段安装，日常启动不自动下载。
`Ctrl-g` 是 tmux 前缀：随后按 `%` 左右分屏、`"` 上下分屏、`c` 新建窗口、`d` 暂离会话。
`tmux attach` 返回已有会话；`ts` 选择项目并进入对应会话，Mac 默认搜索 `~/Developer`、
`~/dev` 和 `~/dotfile`；`lg` 启动 lazygit，`ng` 启动 Neovim 的 Neogit。

## 在全新的 Ubuntu/WSL 中安装

### 1. 准备 GitHub SSH 访问

克隆仓库前，先安装 Git 和 OpenSSH：

```sh
sudo apt update
sudo apt install -y git openssh-client ca-certificates
```

如果这台电脑还没有 SSH 密钥，创建一对新密钥：

```sh
ssh-keygen -t ed25519 -C "your_email@example.com"
cat ~/.ssh/id_ed25519.pub
```

将输出的公钥添加到 GitHub 的 **Settings > SSH and GPG keys**，然后验证连接：

```sh
ssh -T git@github.com
```

如果私钥设置了口令，可以将它加入 SSH agent，避免每次推送都重复输入：

```sh
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

### 2. 克隆 dotfile 仓库

```sh
cd ~
git clone git@github.com:Zz1li-Wang/dotfile.git
cd ~/dotfile
```

### 3. 安装 Ubuntu/WSL 系统依赖

依赖安装脚本会安装 Shell 工具、开发工具链、稳定版 Neovim，以及该配置所需的官方
Tree-sitter CLI：

```sh
bash install_dependencies_ubuntu.sh
```

脚本会先在临时目录中完整解压并验证 Neovim，再替换 `/opt` 中的旧安装，避免升级时
残留旧 runtime 文件导致二进制与 runtime 版本不一致。

应用配置前，先检查环境：

```sh
bash check_dependencies.sh
```

预期输出：

```text
[OK] Dotfile and Neovim dependencies are ready.
```

当前最低要求为 Neovim 0.12 和 tree-sitter-cli 0.26.1。如果环境不满足要求，主安装
脚本会提前停止，并一次性列出缺少的依赖，避免进入 Neovim 后出现大量重复错误。

### 4. 应用 dotfiles

```sh
bash install.sh
```

该脚本会：

- 初始化 tmux 的 Git submodule；
- 通过 SSH 将独立的 nvim 仓库克隆到 `~/dotfile/nvim`；
- 为 Zsh、Git、tmux、Neovim 等配置创建软链接。

安装脚本不会覆盖已经存在的普通文件。如果提示目标文件冲突，请先手动确认并处理，
然后重新运行安装脚本。

### 5. 将 Zsh 设置为默认 Shell

```sh
chsh -s "$(command -v zsh)"
```

注销并重新登录。在 WSL 中，可以从 Windows PowerShell 完全关闭 WSL：

```powershell
wsl --shutdown
```

重新打开终端后验证：

```sh
echo "$SHELL"
ps -p $$ -o comm=
```

第二条命令应输出 `zsh`。

### 6. 完成 Neovim 初始化

打开 Neovim，等待首次启动完成，然后依次执行：

```vim
:Lazy sync
:TSUpdate
:checkhealth
```

首次执行 `:Lazy sync` 时不要中途退出。Mason 语言服务器、Treesitter parsers 和插件
原生库的安装可能需要几分钟。

如果 Treesitter 的工具链不完整，配置只会显示一条包含解决方法的提示，不会尝试安装
所有 parser 并连续输出错误。

### 7. 安装 tmux 插件

启动 tmux：

```sh
tmux
```

按 `prefix + I` 安装插件。本配置先按 `Ctrl-g`，松开后再按大写 `I`。

## 配置 Windows WezTerm

首先在 Windows 中安装 JetBrainsMono Nerd Font 的 `.ttf` 字体文件。字体必须安装在
Windows 中，只安装到 WSL 无法供 Windows 版 WezTerm 使用。

Windows 版 WezTerm 默认读取 `%USERPROFILE%\\.wezterm.lua`。使用管理员 PowerShell
创建 Windows 原生软链接，并根据实际情况替换 Linux 用户名：

```powershell
New-Item -ItemType SymbolicLink `
  -Path "$HOME\.wezterm.lua" `
  -Target "\\wsl.localhost\Ubuntu\home\ayanami\dotfile\wezterm\wezterm.lua"
```

验证软链接：

```powershell
Get-Item "$HOME\.wezterm.lua" | Format-List FullName,LinkType,Target
```

完全退出并重新启动 WezTerm。当前配置会默认进入 `WSL:Ubuntu` 并启动 `zsh -l`。

如果 WSL 发行版名称不是 `Ubuntu`，需要同时修改：

- `wezterm/wezterm.lua` 中的 `default_domain`；
- PowerShell 软链接目标中的 `\\wsl.localhost\Ubuntu`。

## 检查已有环境

更新配置或系统后，可以随时重新运行环境检查：

```sh
cd ~/dotfile
bash check_dependencies.sh
```

## 更新仓库

主 dotfile 和 nvim 是两个独立的 Git 仓库，需要分别提交和推送：

```sh
git -C ~/dotfile/nvim status
git -C ~/dotfile/nvim push origin main

git -C ~/dotfile status
git -C ~/dotfile push origin main
```
