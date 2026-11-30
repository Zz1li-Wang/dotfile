return {
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
        cond = require("config.languages").development,
		event = "InsertEnter",
		dependencies = {
			"copilotlsp-nvim/copilot-lsp", -- (optional) for NES functionality
		},
		config = function()
			-- 系统 /usr/bin/node 是 v18，但 copilot 要求 node>=22。
			-- 显式指向 nvm 安装的最高版本 node，避免依赖启动时的 PATH。
			local nodes = vim.fn.glob(vim.fn.expand("~") .. "/.nvm/versions/node/*/bin/node", false, true)
			table.insert(nodes, vim.fn.exepath("node"))
			local node_cmd, best = nil, 0
			for _, node in ipairs(nodes) do
				if vim.fn.executable(node) == 1 then
					local version = vim.fn.system({ node, "--version" })
					local major, minor, patch = version:match("v(%d+)%.(%d+)%.(%d+)")
					local rank = major and (tonumber(major)*1000000 + tonumber(minor)*1000 + tonumber(patch)) or 0
					if rank >= 22000000 and rank > best then node_cmd, best = node, rank end
				end
			end
			if not node_cmd then vim.notify("Copilot requires Node >= 22", vim.log.levels.WARN); return end
			require("copilot").setup({
				copilot_node_command = node_cmd,
				suggestion = {
					enabled = true,
					auto_trigger = true,
					auto_refresh = true,
					debounce = 75,
					keymap = {
						accept_word = false,
						accept_line = false,
						next = "<M-]>",
						prev = "<M-[>",
						accept = "<C-y>"
					},
				},
			})
			vim.g.copilot_nes_debounce = 500
		end,
	},
}
