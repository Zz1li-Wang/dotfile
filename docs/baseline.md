# 重构前基线（2026-11-30）

- Dotfiles: cfe2829d81c9801227239b2a105c04ea51607781
- Neovim: c903951203958de1286254e44dbb75e211d9283b
- Dotfiles 工作区：tmux/tmux.conf 有未提交修改（分屏重绘、tmux-256color）；已保留原工作区并复制至重构工作区。
- Neovim 工作区干净。
- 本机备份：~/Backups/dotfiles-pre-refactor-20261130-112149（不纳入 Git）。
- 两份 Git bundle 均通过完整历史验证。备份包含实际配置内容、路径映射、差异补丁、插件实际与锁定版本、Mason receipt、parser 清单及启动日志。
- 实际生效路径：~/.zshrc、~/.wezterm.lua、~/.config/{nvim,tmux,lazygit,tmux-sessionizer} 指向原仓库；Git 身份及本机 Shell 覆盖保持独立。
- 59 个 Neovim 插件、18 个 Mason 包、41 个 Parser、14 个当前 Shell/tmux Git 插件（另记录旧 zinit checkout）已记录。
- macOS arm64，Neovim 0.12.6、tmux 3.8。
- Zsh 启动耗时（秒）：0.363、0.285、0.260。
- Neovim headless 启动耗时（秒）：0.101、0.046、0.046。
- 启动测试退出码均为 0；退出码不代表所有交互功能均有效。
- 快捷键基线见原 KEYBINDINGS.md，完整原始代码保存在 Git bundle。
- 使用独立 worktree 重构，避免正在使用的软链接受到迁移影响。
