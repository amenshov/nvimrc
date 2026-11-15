-- Color schemes. Kanagawa is the default; the others are loaded by lazy.nvim on
-- :colorscheme, so they cost nothing at startup.
--
--   :colorscheme kanagawa        (variants: kanagawa-wave, kanagawa-dragon, kanagawa-lotus [light])
--   :colorscheme everforest      (light/dark follows 'background': :set background=light)
--   :colorscheme rose-pine       (variants: rose-pine-main, rose-pine-moon, rose-pine-dawn [light])
return {
    -- https://github.com/rebelot/kanagawa.nvim
    {
        "rebelot/kanagawa.nvim",
        lazy = false,
        priority = 1000, -- load before other plugins so they pick up its highlights
        config = function()
            require("kanagawa").setup({})
            vim.cmd.colorscheme("kanagawa")
        end,
    },

    -- https://github.com/neanias/everforest-nvim
    {
        "neanias/everforest-nvim",
        lazy = true,
        main = "everforest",
        opts = {},
    },

    -- https://github.com/rose-pine/neovim
    {
        "rose-pine/neovim",
        name = "rose-pine",
        lazy = true,
        opts = {},
    },
}
