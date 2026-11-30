local custom = require("custom")

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPost", "BufWritePost", "BufNewFile" },
        cond = require("config.languages").development,
		dependencies = {
			{ "folke/neoconf.nvim", cmd = "Neoconf", config = false, dependencies = { "nvim-lspconfig" } },
			"williamboman/mason.nvim",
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
                registry_cache = { refresh = false },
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
            local servers = require("config.languages").read().lsp
            for name, package_name in pairs(servers) do
                if name ~= "rust_analyzer" and type(package_name) == "string" then
                    local receipt = vim.fn.stdpath("data") .. "/mason/packages/" .. package_name .. "/mason-receipt.json"
                    if vim.fn.filereadable(receipt) == 1 then vim.lsp.enable(name) end
                end
            end
			if vim.fn.executable("clangd") == 1 then
				vim.lsp.config("clangd", { cmd = { vim.fn.exepath("clangd") } })
				vim.lsp.enable("clangd")
			end
		end,
	},
}
