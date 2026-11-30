local fixture = vim.fn.tempname()
local ok, err = xpcall(function()
    vim.fn.mkdir(fixture .. "/src", "p")
    vim.fn.writefile({ "{}" }, fixture .. "/.luarc.json")
    vim.fn.writefile({ "return {x=1}" }, fixture .. "/init.lua")
    vim.cmd.edit(fixture .. "/init.lua")
    assert(vim.wait(15000, function()
        return #vim.lsp.get_clients({ bufnr = 0, name = "lua_ls" }) == 1
    end, 100), "lua_ls failed to attach")
    print("lua_ls attached")
    if vim.fn.executable("cargo") == 1 and vim.system({"cargo", "--version"}):wait().code == 0 then
        vim.fn.writefile({ "[package]", 'name = "dotfiles_smoke"', 'version = "0.1.0"', 'edition = "2021"' }, fixture .. "/Cargo.toml")
        vim.fn.writefile({ "fn main() {}" }, fixture .. "/src/main.rs")
        vim.cmd.edit(fixture .. "/src/main.rs")
        local function rust_clients()
            local n = 0
            for _, c in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
                if c.name:find("rust") then n = n + 1 end
            end
            return n
        end
        assert(vim.wait(20000, function() return rust_clients() == 1 end, 100), "Rust LSP did not attach")
        vim.wait(1000)
        assert(rust_clients() == 1, "duplicate Rust LSP")
        print("Rust LSP attached exactly once")
    end
    vim.fn.writefile({ '{"name":"dotfiles/php-smoke"}' }, fixture .. "/composer.json")
    vim.fn.writefile({ "<?php", "/** Example. */", "function example(): string { return 'ok'; }", "example();" }, fixture .. "/index.php")
    vim.cmd.edit(fixture .. "/index.php")
    assert(vim.wait(20000, function()
        return #vim.lsp.get_clients({ bufnr = 0, name = "intelephense" }) == 1
    end, 100), "PHP Intelephense failed to attach")
    local php_client = vim.lsp.get_clients({ bufnr = 0, name = "intelephense" })[1]
    assert(php_client:supports_method("textDocument/completion"), "PHP completion unavailable")
    assert(php_client:supports_method("textDocument/definition"), "PHP definition unavailable")
    assert(vim.treesitter.get_parser(0, "php"):parse()[1], "PHP parser unavailable")
    print("PHP Intelephense and Treesitter verified")
    local cases = {
        { "py", "x=1", "x = 1" },
        { "json", '{"a":1}', '"a": 1' },
        { "html", '<div  class = "x"><span> y </span></div>', '<div class="x">' },
    }
    for _, case in ipairs(cases) do
        local path = fixture .. "/format." .. case[1]
        vim.fn.writefile({ case[2] }, path)
        vim.cmd.edit({ args = { path }, bang = true })
        local result
        require("conform").format({ async = false, lsp_format = "never", timeout_ms = 10000 }, function(e) result = e end)
        local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
        assert(not result, tostring(result))
        assert(text:find(case[3], 1, true) and text ~= case[2], "formatter did not change " .. case[1])
        print("Formatter verified: " .. case[1])
    end
end, debug.traceback)
for _, client in ipairs(vim.lsp.get_clients()) do client:stop() end
vim.wait(5000, function() return #vim.lsp.get_clients() == 0 end, 50)
for _, client in ipairs(vim.lsp.get_clients()) do client:stop(true) end
vim.wait(1000)
vim.fn.delete(fixture, "rf")
if not ok then io.stderr:write(err .. "\n"); vim.cmd.cquit() end
