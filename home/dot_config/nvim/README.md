# Neovim 配置

个人使用的 Neovim 配置，由主 dotfile 仓库作为独立仓库克隆和管理。

## 环境要求

- Neovim 0.12 或更高版本；
- Git、curl 和 tar；
- `tree-sitter-cli` 0.26.1 或更高版本（使用官方二进制文件，不使用 npm 包）；
- C 编译器（`cc`、`gcc` 或 `clang`）；
- Node.js、npm、Python 3 和 Go，用于安装配置中启用的 Mason 语言服务器。

在 Ubuntu/WSL 中，通过主 dotfile 仓库安装并检查全部依赖：

```sh
cd ~/dotfile
bash install_dependencies_ubuntu.sh
bash check_dependencies.sh
```

在 macOS 中使用主仓库的 `bash install_macos.sh`，安装 Homebrew 版 Neovim、
Tree-sitter CLI、StyLua 等依赖并接入 `~/.config/nvim`。Lua 格式化使用 StyLua；
其他系统可在 `:Mason` 中安装 `stylua`。Web 格式化使用 `biome` 和 `prettier`。
macOS 若已有 `/usr/bin/clangd`，C/C++ 直接使用该系统服务，Mason 不再重复安装 clangd。

环境检查通过后打开 Neovim，执行：

```vim
:Lazy sync
:TSUpdate
:checkhealth
```

首次同步可能需要几分钟，请不要中途退出。Lazy 会安装插件和原生组件，Mason 会安装
配置中启用的语言服务器，Treesitter 会下载并编译 parsers。

`copilot.lua` 包含体积较大的多平台运行时，首次 checkout 可能明显慢于其他插件；本
配置已将 Lazy 的 Git 超时调整为 10 分钟，保持网络连接并等待同步完成即可。

当 Treesitter 工具链不完整时，配置会跳过 parser 安装并显示一条包含解决方法的提示，
不会尝试安装所有 parser 后连续输出重复错误。

## 插件版本

`lazy-lock.json` 用于锁定插件提交。更新插件后应一并检查并提交 lockfile，特别留意插件
的破坏性更新和新增构建步骤。

本配置中的 `blink.pairs` 使用预编译原生库：

```lua
build = function()
    require("blink.pairs").download():pwait(60000)
end
```

如果已经安装过旧版本，在更新配置后执行：

```vim
:Lazy build blink.pairs
```

## 与主仓库的关系

nvim 不是主 dotfile 仓库的 Git submodule，而是一个独立 Git 仓库。主仓库的
`install.sh` 会通过以下 SSH 地址将它克隆到 `~/dotfile/nvim`：

```text
git@github.com:Zz1li-Wang/nvim.git
```

提交和推送 nvim 配置时，需要在该仓库中单独操作：

```sh
git -C ~/dotfile/nvim status
git -C ~/dotfile/nvim push origin main
```
