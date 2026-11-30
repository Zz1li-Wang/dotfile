# 架构与维护

## 目录

- `home/`：Chezmoi 源目录，按原生命名规则维护；`.chezmoiroot` 指向这里。
- `manifests/tools.tsv`：系统依赖、Profile、包管理器映射、最低版本和必要时的官方发布版本。
- `manifests/plugins.lock`：Zsh 和 tmux 插件的 Git commit。
- `manifests/languages.json`：指向唯一的语言清单 `home/dot_config/dotfiles/languages.json`；同一文件由部署流程及 Neovim 消费。
- `home/dot_config/nvim/lazy-lock.json`：Neovim 插件锁。
- `scripts/`：生命周期逻辑；`tests/`：隔离验证；`extras/`：保留但不默认部署的配置。

## Profile

Minimal 提供交互 Shell、Git、tmux 和编辑器基础能力；Development 增加 LSP、格式化、语言工具及任务/测试；Desktop 另外启用 WezTerm 和 Nerd Font。已存在的高阶 Profile 文件不会在切换到 Minimal 时自动删除；Minimal 的运行时插件条件负责关闭不必要功能。

Profile 持久化于 `~/.config/dotfiles/profile`。可用环境变量 `DOTFILES_PROFILE` 覆盖当次操作。默认使用 Development。临时测试需将 HOME 和 XDG 路径都指向隔离目录；部署目标为 HOME 下的标准 .config 路径。

## 生命周期

```text
bootstrap
  -> install  (读取工具清单，补齐依赖)
  -> apply    (Chezmoi diff，备份旧文件/链接，应用配置)
  -> sync     (恢复锁定 Git 插件、Mason 和 parser)
  -> doctor   (只读验证)
```

`apply` 不调用任何包管理器或插件管理器。日常 Zsh/Neovim 启动不安装插件。需要重新部署旧版本时，使用对应提交的锁文件，而非执行 update。

Chezmoi 使用独立的 `~/.config/dotfiles/chezmoi.toml`，不覆盖本机已有的其他 Chezmoi 配置。Git 全局配置通过 modify 脚本添加共享 include，保留当前身份和原内容。原有历史中的身份记录未重写，因为本次迁移明确要求保留完整历史。

## 新增依赖

- 系统工具：在 tools.tsv 增加唯一的一行；跨平台包名不同分别填写 brew/apt 列；如果 Ubuntu 必须使用官方发布产物，需要在 install.sh 增加该工具的下载/解包方式并记录固定版本。Rust 工具链要求至少 1.94（对应现有锁定 rust-analyzer 的最低版本）；APT 候选版本不足时用官方 Rustup 安装清单中的固定工具链，不修改 Shell 启动文件。
- Zsh/tmux 插件：选择 Git commit，写入 plugins.lock；安装和检查均使用该文件。
- 语言：修改 languages.json 中 lsp、mason、parsers、formatters、runtime、runner、test 的相应记录；声明新运行时的系统依赖。新测试适配器还需在 Neotest 插件 spec 集成。
- Neovim 插件：在 plugins/ 增加或调整 spec，并通过显式更新生成 lockfile；不要直接在启动时增加网络安装逻辑。

## 更新

执行 `make update`，查看 Git diff，运行 Doctor 和自动化测试后提交锁文件。Mason 工具版本和固定官方发布版本需要显式编辑清单然后 sync；不是系统镜像级复现。

## 参考上游资料

Chezmoi 源目录布局依据 [Source root 规则](https://www.chezmoi.io/reference/special-files/chezmoiroot/)；官方 Linux 发布产物的文件命名已对照 [Chezmoi](https://github.com/twpayne/chezmoi/releases/expanded_assets/v2.74.2)、[Neovim](https://github.com/neovim/neovim/releases/expanded_assets/v0.12.6)、[Tree-sitter](https://github.com/tree-sitter/tree-sitter/releases/expanded_assets/v0.27.2)、[Lazygit](https://github.com/jesseduffield/lazygit/releases/expanded_assets/v0.66.3)、[Yazi](https://github.com/sxyazi/yazi/releases/expanded_assets/v26.9.1) 和 [StyLua](https://github.com/JohnnyMorganz/StyLua/releases/expanded_assets/v2.6.0)。产物实际下载、解包和执行需要在联网测试环境继续验证。

## PHP 支持

Development / Desktop 通过统一语言清单锁定 Intelephense 与 PHP、PHP-only、PHPDoc Parser；Node 已由系统依赖清单提供，无需为语言服务器另外安装 PHP CLI 或 Composer。含 Git 根目录或 composer.json 的 PHP 项目打开时自动启用 LSP。需要执行 PHP 程序或 Composer 命令时，可按项目选择本机或容器运行时。
