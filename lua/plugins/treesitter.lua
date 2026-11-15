-- Treesitter parsers and queries: https://github.com/nvim-treesitter/nvim-treesitter (main branch)
-- Requires system binaries: tree-sitter (CLI), a C compiler, curl, tar
-- Parsers (lua/config/treesitter.lua) are built by install.sh; highlighting itself is built into Neovim.
return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- does not support lazy-loading
    -- after the plugin is updated, rebuild installed parsers so they match it (blocking)
    build = function()
        require("nvim-treesitter").update():wait(300000)
    end,
    config = function()
        vim.api.nvim_create_autocmd("FileType", {
            pattern = require("config.treesitter").filetypes,
            callback = function()
                -- pcall: no error if the parser is not installed
                pcall(vim.treesitter.start)
            end,
        })
    end,
}
