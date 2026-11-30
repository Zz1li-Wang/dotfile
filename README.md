# Dotfiles

macOS、Ubuntu / WSL 的个人开发环境。Chezmoi 管理配置，Homebrew / APT 管理系统工具，lazy.nvim 管理 Neovim 插件。

## 快速安装

准备 Git、可用网络和平台包管理器（macOS: Homebrew；Ubuntu/WSL: APT 和 sudo 权限）。

```sh
git clone <dotfile-repository>
cd dotfile
./bootstrap
```

默认 Development；也可选择 `./bootstrap --profile minimal` 或 `./bootstrap --profile desktop`。安装不会改系统默认 Shell、SSH 密钥或现有 Git 身份。WSL 可以在部署前设置 `DOTFILES_WSL_DISTRO=发行版名称`。

| 命令 | 作用 |
|---|---|
| `make install` | 补齐缺失/过旧的系统依赖 |
| `make diff` | 预览配置差异 |
| `make apply` | 备份、预览、应用配置（不安装插件） |
| `make sync` | 应用配置、恢复锁定插件和语言工具 |
| `make doctor` | 只读诊断 |
| `make update` | 显式更新系统软件及 Git 插件版本记录 |
| `make test` | 本地自动化测试；跳过的环境检查会明确列出 |
| `make backup` | 备份受管理配置 |

本机设置请放在 `~/.zshrc.local`、`~/.config/nvim/local.lua` 或本机 Git 配置中，不提交到仓库。

- [架构与维护](docs/architecture.md)
- [快捷键](docs/keybindings.md)
- [故障排查与回滚](docs/troubleshooting.md)
- [重构前基线](docs/baseline.md)
- [实际验证状态](docs/validation.md)

**macOS Desktop、Ubuntu 24.04 ARM64 Development 和 Minimal 已通过实际部署、严格测试与重复执行验证。** Ubuntu Development 另完成断网测试；WSL 实机与 GitHub Actions 执行尚未验证，详见 [验收记录](docs/validation.md)。
