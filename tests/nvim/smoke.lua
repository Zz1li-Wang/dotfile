local ok, err = xpcall(function()
    assert(vim.o.grepprg == "rg --vimgrep --smart-case")
    assert(vim.fn.maparg("[q", "n"):find("cprev"))
    assert(vim.fn.maparg("<leader>u", "n") ~= "")
    assert(vim.g.colors_name == "catppuccin-mocha")
    local plugins = require("lazy.core.config").plugins
    assert(not plugins["fzf-lua"]._.loaded, "fzf-lua loaded at startup")
    assert(not plugins["compile-mode.nvim"]._.loaded, "Compile-mode loaded at startup")
    vim.cmd.edit(vim.fn.tempname() .. ".lua")
    vim.wait(300)
    assert(vim.bo.filetype == "lua")
    assert(vim.wo.foldcolumn == "1")
    assert(plugins["nvim-surround"]._.loaded, "Surround unavailable in Normal mode")
    if vim.env.DOTFILES_PROFILE == "minimal" then
        assert(not plugins["nvim-lspconfig"] or not plugins["nvim-lspconfig"]._.loaded)
        assert(not plugins["copilot.lua"] or not plugins["copilot.lua"]._.loaded)
    else
        assert(plugins["nvim-lspconfig"]._.loaded)
        assert(require("conform").list_formatters_for_buffer()[1] == "stylua")
        if vim.fn.executable("stylua") == 1 then
            vim.api.nvim_buf_set_lines(0, 0, -1, false, { "local x={a=1,b=2}" })
            require("conform").format({ async = false, lsp_format = "never", timeout_ms = 5000 })
            assert(vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]:find("a = 1", 1, true))
        end
    end
    vim.cmd.enew({ bang = true })
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<leader>u", true, true, true), "mx", false)
    assert(plugins.undotree._.loaded, "Undotree first keypress did not load plugin")
    local seen = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        assert(not seen[client.name], "Duplicate LSP " .. client.name)
        seen[client.name] = true
    end
    assert(vim.v.errmsg == "", vim.v.errmsg)
end, debug.traceback)
if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd.cquit()
end
