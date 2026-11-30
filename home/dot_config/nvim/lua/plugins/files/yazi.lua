return
---@type LazySpec
{
    "mikavilpas/yazi.nvim",
    cmd = "Yazi",
    cond = function() return require("config.languages").development() and vim.fn.executable("yazi") == 1 end,
    keys = {
        -- 👇 in this section, choose your own keymappings!
        {
            "<leader>ra",
            "<cmd>Yazi<cr>",
            desc = "Open yazi at the current file",
        },
        {
            -- Open in the current working directory
            "<leader>cw",
            "<cmd>Yazi cwd<cr>",
            desc = "Open the file manager in nvim's working directory",
        },
        {
            -- NOTE: this requires a version of yazi that includes
            -- https://github.com/sxyazi/yazi/pull/1305 from 2024-07-18
            '<leader>rr',
            "<cmd>Yazi toggle<cr>",
            desc = "Resume the last yazi session",
        },
    },
    ---@type YaziConfig
    opts = {
        -- if you want to open yazi instead of netrw, see below for more info
        open_for_directories = false,
        keymaps = {
            show_help = '<f1>',
        },
    },
}
