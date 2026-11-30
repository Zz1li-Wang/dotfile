return {
    {
        "catppuccin/nvim",
        name = "catppuccin",
        lazy = false,
        priority = 1000, -- load before other start plugins
        config = function()
            require("catppuccin").setup({
                flavour = "mocha",
                transparent_background = false, -- 背景不透明
            })
            vim.opt.background = "dark"
            vim.cmd.colorscheme("catppuccin-mocha")
        end,
    },

    -- winbar breadcrumbs
    {
        "Bekaboo/dropbar.nvim",
        event = "BufReadPost",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        opts = {},
    },
}
