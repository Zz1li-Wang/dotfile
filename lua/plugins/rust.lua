return {
	{ "mrcjkb/rustaceanvim", ft = "rust", init = function()
		vim.g.rustaceanvim = function()
			return { server = { capabilities = require("blink.cmp").get_lsp_capabilities() } }
		end
	end },
	{
		"Saecki/crates.nvim",
		categories = { "lang", "rust" },
		event = { "BufRead Cargo.toml" },
		opts = {
			lsp = { enabled = true, completion = true, actions = true, hover = true },
		},
	}
}
