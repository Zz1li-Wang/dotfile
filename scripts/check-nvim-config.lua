-- Bare Neovim, no user init or plugin managers; checks configuration
-- syntax and the core mapping definitions without writing editor state.
local ok, err = xpcall(function()
    local config = vim.env.XDG_CONFIG_HOME or vim.env.HOME .. "/.config"
    local path = config .. "/nvim"
    for _, file in ipairs(vim.fn.glob(path .. "/**/*.lua", false, true)) do
        assert(loadfile(file), "Syntax error: " .. file)
    end
    vim.opt.runtimepath:prepend(path)
    require("core.options")
    require("core.keymaps")
    assert(vim.o.grepprg == "rg --vimgrep --smart-case", "grepprg")
    assert(vim.fn.maparg("[q", "n"):find("cprev"), "Quickfix previous mapping")
    assert(vim.fn.maparg("<leader>e", "n") ~= "", "Oil mapping")
end, debug.traceback)
if not ok then io.stderr:write(err .. "\n"); vim.cmd.cquit() end
