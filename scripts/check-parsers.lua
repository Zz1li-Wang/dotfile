-- Read-only comparison with the checked-out nvim-treesitter parser definitions.
local data = vim.fn.stdpath("data")
local config = vim.env.XDG_CONFIG_HOME or vim.env.HOME .. "/.config"
local spec = vim.json.decode(table.concat(vim.fn.readfile(config .. "/dotfiles/languages.json"), "\n"))
local parsers = dofile(data .. "/lazy/nvim-treesitter/lua/nvim-treesitter/parsers.lua")
local failed = false
for _, lang in ipairs(spec.parsers) do
    local info = parsers[lang] and parsers[lang].install_info
    local file = data .. "/site/parser-info/" .. lang .. ".revision"
    if not info then
        io.stderr:write("Missing locked parser definition: " .. lang .. "\n")
        failed = true
    elseif info.revision then
        if vim.fn.filereadable(file) ~= 1 or table.concat(vim.fn.readfile(file), "\n") ~= info.revision then
            io.stderr:write("Mismatch: parser " .. lang .. " expected " .. info.revision .. "\n")
            failed = true
        end
    end
end
if failed then vim.cmd.cquit() end
