local M = {}

function M.change_window_wrap()
	vim.wo.wrap = not vim.wo.wrap
end

function M.sudo_save_cur_file()
	local file = vim.fn.expand("%:p")
	if file == "" then
		vim.notify("Save requires a named file", vim.log.levels.ERROR)
		return
	end
	vim.cmd("write !sudo tee -- " .. vim.fn.shellescape(file, 1) .. " > /dev/null")
	if vim.v.shell_error == 0 then
		vim.cmd("edit!")
	end

end

return M
