# 验证状态（2026-11-30）

本记录区分实际执行验证与尚未运行的 CI。权限恢复后已完成当前 macOS 的真实迁移。

| 项目 | 状态 |
|---|---|
| Git 历史与原始配置备份 | 通过，两份完整 bundle 通过 git bundle verify |
| 原 tmux 未提交修改 | 保留；新仓库也包含重绘修复 |
| Neovim 历史合并 | 通过，重构前原提交是合并提交的祖先 |
| Bash/Zsh/Lua 语法与清单 | 通过 |
| 备份、旧软链接接管、恢复及 Git 旧模块清理 | 临时 HOME 集成测试通过，当前 macOS 正式接管完成 |
| Git 身份保留及 include 幂等 | 独立脚本与真实 Chezmoi 集成均通过 |
| Git 插件锁定、重复恢复、回滚及中断重试 | 本地临时仓库测试通过；保留本地未提交修改 |
| Neovim Development / Minimal | 严格隔离启动与功能测试通过 |
| LSP、格式化器 | Lua LS 实际连接，Rust LSP 仅一个客户端；StyLua、Ruff、Biome、Prettier 格式化通过 |
| 插件 Git commit、Mason 18 个版本、41 个 Parser | 当前 macOS Doctor 通过；原 7 个 Parser revision 漂移已联网恢复 |
| Neovim 启动耗时 | 迁移后 0.069 / 0.033 / 0.033 秒；原 0.101 / 0.046 / 0.046 秒 |
| Zsh 启动耗时 | 迁移后 0.491 / 0.280 / 0.310 秒；原 0.363 / 0.285 / 0.260 秒；随后同一环境交替测量 8 轮，热启动中位数原 0.292 秒、新 0.298 秒（差 6 ms）；未证实性能改善 |
| Zsh 本机覆盖 | 隔离 HOME 启动和覆盖测试通过 |
| fzf-lua | RPC socket 实际建立及独立 tmux 会话中实际文件搜索、筛选并打开测试通过 |
| tmux | 独立服务器配置加载、前缀与 terminfo 测试通过；现有会话未被重启 |
| WezTerm | 真实 CLI 读取配置并输出按键表通过；图形界面交互未自动验证 |
| Chezmoi 渲染、apply、幂等性 | Minimal/Development/Desktop 全部实际渲染通过；当前 macOS 连续部署后 diff 为空 |
| 当前 macOS Desktop bootstrap / Doctor | 通过，重复 bootstrap 返回 0；Doctor 0 个必需项失败 |
| Ubuntu 24.04 arm64 Minimal | 全新 HOME 的真实 Bootstrap、Doctor、严格测试和再次部署均通过；无显示环境、无编译器，首次 Git TLS 中断后重复执行成功 |
| Ubuntu 24.04 arm64 Development | 真正干净的 Ubuntu 容器完成系统依赖、全部锁定插件、18 个 Mason 工具及 41 个声明 Parser 安装；Bootstrap、严格测试、Doctor 和重复部署均返回 0 |
| Ubuntu Development 断网验证 | Docker bridge 网络断开，确认网络列表为空；完整严格测试（包括实际 LSP、格式化、交互式 fzf）及 Doctor 返回 0 |
| macOS / Ubuntu GitHub Actions | 工作流已添加，未实际在 GitHub 运行 |
| WSL 平台判断 | 模拟内核字符串和 WSL_DISTRO_NAME 通过 |
| WSL 真实环境 | 未验证（本机 macOS 无 WSL）；Windows WezTerm 和剪贴板交互仍需实机 |
| 旧 Git commit 回滚后插件恢复 | 本地 Git fixture 测试通过；另将真实仓库配置及插件数据复制至隔离 HOME，在两个测试提交间切换，实际 make sync 将 Undotree 恢复到上一 commit 并再次恢复当前 commit，Doctor 通过 |

Ubuntu 首装过程真实暴露并修复了 APT 读取清单标准输入、临时 Git TLS/503 下载失败、首次 Parser 缺失，以及 Ubuntu Rust 1.75 不满足锁定 rust-analyzer 最低 1.94 的问题。Rustup 固定安装 1.96.1 后最终测试不再出现旧工具链警告。

本地严格验证：`DOTFILES_TEST_STRICT=1 make test` 退出 0，无必需检查跳过。当前正式部署配置由本仓库管理，原两仓库 Git 历史和原 tmux 工作区仍保留。

本机迁移前备份在 `~/Backups/dotfiles-pre-refactor-20261130-112149`；首次真实接管前的 Chezmoi 配置备份在 `~/.local/state/dotfiles/backups/20261130-115225-595947`。

完整本机验证日志保存在 `~/Backups/dotfiles-validation-20261130`（本机私有，不提交 Git）。
