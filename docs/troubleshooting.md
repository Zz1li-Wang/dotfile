# 故障排查与回滚

## 部署失败

1. 先运行 `make doctor`，定位具体缺失项。
2. 确认 Homebrew/APT 与网络可用，且自身有相应安装权限。
3. 重新执行 `./bootstrap --profile development`（或原 Profile）。已满足要求的系统依赖会跳过安装。
4. 若插件工作区包含本地修改，先检查该插件目录的 Git 状态；部署脚本拒绝覆盖本地修改。
5. Ubuntu 软件包版本不足时，检查清单中固定发布版本及其官方资产是否可用。不要用 latest 替换固定版本。

## 现有配置冲突

每次 apply 先预览差异并在 `$XDG_STATE_HOME/dotfiles/backups/`（默认 `~/.local/state/dotfiles/backups/`）备份受管配置。对于旧软链接，original/ 保存链接本身，resolved/ 保存实际内容；tmux 插件工作目录是可重建缓存，未复制到配置备份中。

如需恢复：先从备份逐项确认文件和软链接，保留重构后的配置副本，再把 original/ 中的文件或链接恢复到对应位置。如果原链接目标不存在，用 resolved/ 的内容恢复为普通文件。不要无检查地将整个备份覆盖 HOME。

## 恢复旧版本

已有 Chezmoi 结构的旧提交：在独立 worktree 检出目标提交，执行 `make diff`，确认后 `make sync`。这样同时恢复配置和插件版本。

重构前版本：参见 [baseline.md](baseline.md)，找到本机 Git bundle 和配置备份。原 Dotfiles 与 Neovim 仓库及其远程均保留；本次迁移没有删除它们。

## Neovim

- 启动提示缺少 lazy.nvim：在仓库运行 `make sync`。
- LSP 不启动：确认不是 Minimal，检查 Mason 安装记录及运行时。
- 格式化不生效：检查语言清单和 `:ConformInfo`；按需运行 `make sync`。
- Parser 不可用：`make sync` 使用锁定的 Treesitter 插件定义恢复 parser。
- 本机额外设置：在 `~/.config/nvim/local.lua` 中加载，禁止提交私有内容。

## 平台差异

WSL 在 Linux 环境使用 xclip/wl-copy（是否可用取决于本机图形/剪贴板设置），Windows 端 WezTerm 的发行版名称可由 DOTFILES_WSL_DISTRO 指定。对应实机交互尚未验证。
