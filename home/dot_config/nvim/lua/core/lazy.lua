local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    vim.schedule(function() vim.notify("Run make sync to install plugins", vim.log.levels.WARN) end)
    return
end
vim.g.lazydev_enabled = true -- 开启lazydev
vim.opt.rtp:prepend(lazypath)

require("lazy").setup(
	{
		spec = {
			-- import your plugins
			{ import = "plugins" },
		},
		-- Configure any other settings here. See the documentation for more details.
		-- colorscheme that will be used when installing plugins.
		-- automatically check for plugin updates
		-- checker = { enabled = true },
		change_detection = { notify = false },
		defaults = { lazy = true },
        install = { missing = vim.env.DOTFILES_SYNC == "1" },
        checker = { enabled = false },
		-- 当前插件均不依赖 LuaRocks，避免初始化未使用的独立 Lua 工具链。
		rocks = { enabled = false },
		-- Copilot 带有体积较大的多平台运行时，网络较慢时默认的
		-- 120 秒 Git 超时不足，首次安装会在 checkout 阶段反复重试。
		git = { timeout = 600 },
	}
)
