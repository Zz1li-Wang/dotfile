# 验证状态（2026-11-30）

此文档记录实际执行结果，不以 CI 文件存在代替 CI 通过。

| 项目 | 状态 |
|---|---|
| Git 历史与原始配置备份 | 通过，两份完整 bundle 通过 git bundle verify |
| 原 tmux 未提交修改 | 保留；新仓库也包含重绘修复 |
| Neovim 历史合并 | 通过，重构前原提交是合并提交的祖先 |
| Bash/Zsh/Lua 语法与清单 | 本机测试通过 |
| 备份与旧软链接接管/恢复 | 临时 HOME 集成测试通过 |
| Git 身份保留及 include 幂等 | 独立 modify 脚本测试通过（真实 Chezmoi 调用仍待验证） |
| Git 插件锁定、重复恢复、回滚及中断重试 | 本地临时 Git 仓库集成测试通过；保留本地未提交修改 |
| Neovim Development / Minimal | 隔离 XDG 路径、复用现有锁定插件的启动及基础功能测试通过 |
| 插件实际 Git commit 与新锁一致 | 使用本机已有插件副本通过 |
| Mason 18 个实际版本与清单、41 个已有 Parser | 使用本机已有数据副本通过 Mason 版本、可执行文件和 Parser 存在性检查 |
| Treesitter Parser revision | **未通过**：c、cpp、elixir、gitcommit、markdown_inline、nginx、sql 与锁定插件定义不一致；需联网 sync 恢复 |
| Neovim 启动耗时 | 0.070 / 0.044 / 0.036 秒（隔离数据已具备，非完整首次部署）；原 0.101 / 0.046 / 0.046 秒 |
| Zsh 隔离 HOME 启动与本机覆盖 | 通过，0.850 / 0.315 / 0.304 秒；隔离冷缓存与原本机热缓存不可直接比较，正式迁移后需复测 |
| fzf-lua 实际交互 | 未验证；当前沙箱禁止 RPC socket 创建 |
| tmux 独立服务器加载 | 未验证；当前沙箱禁止创建 socket |
| Chezmoi 渲染 / apply / 幂等性 / 全量 Doctor | 未验证；缺少 chezmoi，Homebrew 安装被文件系统权限拒绝，GitHub DNS 解析失败 |
| 干净机器首次插件/语言依赖安装 | 未验证，需要网络；Docker API socket 也被当前沙箱拒绝访问 |
| 当前 macOS 迁移到正式管理 | 尚未执行；原工作区和软链接保持正常 |
| macOS CI / Ubuntu CI | 配置已添加，未实际运行 |
| WSL 平台判断 | 模拟内核字符串和 WSL_DISTRO_NAME 检查通过，剪贴板、Windows WezTerm 仍未实测 |
| WSL 真实环境 | 未验证 |
| 版本回滚后的下载恢复 | 未验证 |

本地测试使用 `make test`。仅 Minimal 的 `DOTFILES_TEST_PROFILE=minimal make test` 实际退出码为 0，Chezmoi 和 tmux socket 检查仍明确跳过。新增 Parser revision 检查后，当前数据导致整体非零退出；这不是语法错误，而是已安装 Parser 的实际版本漂移。CI 使用 `DOTFILES_TEST_STRICT=1` 禁止跳过必需检查。当前沙箱的本机测试不是干净环境的完整部署证明。

仍需在具备网络、正常系统包管理器权限的机器运行真实 Bootstrap，检查 Chezmoi 源布局与模板、发布产物下载、Mason 与 parser 恢复、Doctor 幂等性及终端交互，再执行当前环境切换。
