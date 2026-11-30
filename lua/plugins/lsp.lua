local custom = require("custom")

local LspSetting = require("lsp_setting")

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost", "BufWritePost", "BufNewFile" },
		dependencies = {
			{ "folke/neoconf.nvim", cmd = "Neoconf", config = false, dependencies = { "nvim-lspconfig" } },
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
		},
		config = function()
			-- vim.diagnostic.config({
			-- 	virtual_text = false
			-- })
			vim.diagnostic.config({
				virtual_text = true,
				-- update_in_insert = true,
				float = {
					focusable = false,
					style = "minimal",
					border = custom.border,
					source = true,
					header = "",
					prefix = "",
				},
			})

			require("neoconf").setup({
				-- override any of the default settings here
			})
			require("mason").setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})

			local capabilities = require("blink.cmp").get_lsp_capabilities()
			vim.lsp.config("*", {
				capabilities = capabilities,
			})
			require("mason-lspconfig").setup({
				ensure_installed = require("preflight").filter_lsp_servers(LspSetting.ensure_installed_list),
				automatic_enable = { exclude = { "rust_analyzer" } },
			})
			if vim.uv.os_uname().sysname == "Darwin" and vim.fn.executable("/usr/bin/clangd") == 1 then
				vim.lsp.config("clangd", { cmd = { "/usr/bin/clangd" } })
				vim.lsp.enable("clangd")
			end
		end,
	},
}
