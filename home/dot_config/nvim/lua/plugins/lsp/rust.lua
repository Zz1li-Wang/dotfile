return {
	{ "mrcjkb/rustaceanvim", ft = "rust", cond = require("config.languages").development, init = function()
		vim.g.rustaceanvim = function()
			local server = { capabilities = require("blink.cmp").get_lsp_capabilities() }
            local mason = vim.fn.stdpath("data") .. "/mason/bin/rust-analyzer"
            if vim.fn.executable(mason) == 1 then server.cmd = { mason } end
            return { server = server }
		end
	end },
	{
		"Saecki/crates.nvim",
        cond = require("config.languages").development,
		categories = { "lang", "rust" },
		event = { "BufRead Cargo.toml" },
		opts = {
			lsp = { enabled = true, completion = true, actions = true, hover = true },
		},
	}
}
