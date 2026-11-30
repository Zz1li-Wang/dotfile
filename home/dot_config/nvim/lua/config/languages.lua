local M = {}
local config = vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")
local root = config .. "/dotfiles/"
function M.read()
    return vim.json.decode(table.concat(vim.fn.readfile(root .. "languages.json"), "\n"))
end
function M.profile()
    if vim.env.DOTFILES_PROFILE then return vim.env.DOTFILES_PROFILE end
    local path = root .. "profile"
    return vim.fn.filereadable(path) == 1 and vim.fn.readfile(path)[1] or "development"
end
function M.development()
    return M.profile() ~= "minimal"
end
function M.sync()
    local languages = M.read()
    require("mason").setup({ registry_cache = { refresh = true } })
    local registry = require("mason-registry")
    local refreshed = false
    for name, version in pairs(languages.mason) do
        local path = vim.fn.stdpath("data") .. "/mason/packages/" .. name .. "/mason-receipt.json"
        local installed
        if vim.fn.filereadable(path) == 1 then
            installed = vim.json.decode(table.concat(vim.fn.readfile(path), "\n")).source.id:match("@([^@]+)$")
        end
        if installed ~= version then
            if not refreshed then
                local ready, success = false, false
                registry.refresh(function(ok) ready, success = true, ok end)
                assert(vim.wait(120000, function() return ready end) and success, "Mason registry refresh failed")
                refreshed = true
            end
            local done, err = false, nil
            registry.get_package(name):install({ version = version }, function(ok, result)
                if not ok then err = result or "install failed" end
                done = true
            end)
            assert(vim.wait(600000, function() return done end) and not err, "Mason install failed: " .. name)
        end
    end
    local ts = require("nvim-treesitter")
    -- update() only updates existing parsers; a clean home first needs install().
    assert(ts.install(languages.parsers):wait(600000), "Parser installation failed")
    assert(ts.update(languages.parsers):wait(600000), "Parser restoration failed")
end
return M
