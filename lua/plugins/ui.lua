return {
    -- Status line
    -- https://github.com/nvim-lualine/lualine.nvim
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        opts = {
            options = {
                theme = "auto",
                icons_enabled = false, -- no nerd font / devicons dependency
                component_separators = { left = "|", right = "|" },
                section_separators = { left = "", right = "" },
            },
            sections = {
                -- path relative to the directory nvim was started in (cwd)
                lualine_c = { { "filename", path = 1 } },
            },
        },
    },

    -- Buffers shown as tabs at the top, with buffer numbers (use with <leader>N mappings)
    -- https://github.com/akinsho/bufferline.nvim
    {
        "akinsho/bufferline.nvim",
        event = "VeryLazy",
        opts = {
            options = {
                mode = "buffers",
                numbers = "buffer_id",
                always_show_bufferline = true,
                -- plain characters, no nerd font / devicons dependency
                show_buffer_icons = false,
                show_buffer_close_icons = false,
                show_close_icon = false,
                modified_icon = "●",
                left_trunc_marker = "<",
                right_trunc_marker = ">",
            },
        },
    },
}
