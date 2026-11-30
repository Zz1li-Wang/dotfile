return {
	{
		"nvim-neotest/neotest",
        cond = require("config.languages").development,
		dependencies = {
			"nvim-neotest/nvim-nio",
			"nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
			"nvim-neotest/neotest-plenary",
			"nvim-neotest/neotest-python",

		},
		cmd = { "Neotest", "NeotestRun", "NeotestSummary", "NeotestOutput" },
		keys = {
			{
				"<leader>tl",
				function()
					require("neotest").run.run()
				end,
				desc = "Run nearest test"
			},

			{
				"<leader>tf",
				function()
					require("neotest").run.run(vim.fn.expand("%"))
				end,
				desc = "Run tests in current file"
			},

			{
				"<leader>tr",
				function()
					require("neotest").summary.toggle()
				end,
				desc = "Toggle test results summary"
			},

			{
				"<leader>ts",
				function()
					require("neotest").run.stop()
				end,
				desc = "Stop test"
			},

			{
				"<leader>ta",
				function()
					require("neotest").run.attach()
				end,
				desc = "Attach to test"
			},

			{
				"<leader>to",
				function()
					require("neotest").output.open({ enter = true })
				end,
				desc = "Open test output"
			},

			{
				"<leader>tO",
				function()
					require("neotest").output_panel.toggle()
				end,
				desc = "Toggle test output panel"
			},

		},
		config = function ()
			local neotest = require("neotest")
            local adapters = {}
            local manifest = require("config.languages").read()
            local languages = vim.tbl_keys(manifest.test)
            table.sort(languages)
            for _, language in ipairs(languages) do
                local module = manifest.test[language]
                if module == "neotest-python" then
                    if vim.fn.executable("python3") == 1 then
                        table.insert(adapters, require(module)({
                            runner = "pytest",
                            args = { "--log-level", "DEBUG", "-vv", "-s" },
                        }))
                    end
                elseif language ~= "rust" or vim.fn.executable("cargo") == 1 then
                    table.insert(adapters, require(module))
                end
            end
            neotest.setup({
                adapters = adapters,
				status = {
					enabled = true,
					signs = true,
					virtual_text = true,
				},
				output = {
					open_on_run = true,
				},
			})
			
		end
	}
}
