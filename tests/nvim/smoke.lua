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
        assert(not vim.lsp.is_enabled("rust_analyzer"), "native LSP must not start rust_analyzer")
        assert(require("conform").list_formatters_for_buffer()[1] == "stylua")
        if vim.fn.executable("stylua") == 1 then
            vim.api.nvim_buf_set_lines(0, 0, -1, false, { "local x={a=1,b=2}" })
            require("conform").format({ async = false, lsp_format = "never", timeout_ms = 5000 })
            assert(vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]:find("a = 1", 1, true))
        end
    end
    local seen = {}
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = vim.api.nvim_get_current_buf() })) do
        assert(not seen[client.name], "Duplicate LSP " .. client.name)
        seen[client.name] = true
    end
    vim.cmd.enew({ bang = true })
    vim.api.nvim_buf_set_lines(0, 0, -1, false, {"first", "second"})
    local bufnr = vim.api.nvim_get_current_buf()
    vim.fn.setqflist({{bufnr=bufnr, lnum=1, text="first"}, {bufnr=bufnr, lnum=2, text="second"}})
    vim.cmd.cfirst()
    vim.cmd.cnext()
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("[q", true, true, true), "mx", false)
    assert(vim.fn.getqflist({idx=0}).idx == 1, "Quickfix [q does not jump backwards")
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<leader>u", true, true, true), "mx", false)
    assert(plugins.undotree._.loaded, "Undotree first keypress did not load plugin")
    require("lazy").load({plugins={"blink_cmp"}})
    assert(vim.wait(5000, function() return require("blink.cmp.fuzzy").implementation_type == "rust" end, 100), "Blink offline native matcher unavailable")
    require("lazy").load({plugins={"fzf-lua"}})
    assert(type(vim.g.fzf_lua_server) == "string" and #vim.g.fzf_lua_server > 0, "fzf-lua RPC unavailable")
    assert(vim.v.errmsg == "", vim.v.errmsg)
end, debug.traceback)
if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd.cquit()
end
