local manifest = require("config.languages").read()
local runners = manifest.runner

local filetypes = {}
for ft, cmd in pairs(runners) do
    if vim.fn.executable(manifest.runtime[ft] or cmd[1]) == 1 and vim.fn.executable(cmd[1]) == 1 then
        table.insert(filetypes, ft)
    end
end

return {
	name = "run file",
	builder = function()
		local ft = vim.bo.filetype
		local cmd = runners[ft]
		local file = vim.fn.expand("%:p")
		if ft ~= "rust" then
			cmd = vim.list_extend(vim.deepcopy(cmd), { file })
		end
		return {
			cmd = cmd,
			cwd = vim.fn.expand("%:p:h"),
			components = {
				{ "on_output_quickfix", set_diagnostics = true },
				"on_result_diagnostics",
				"default",
			},
		}
	end,
	condition = {
		filetype = filetypes,
	},
}
