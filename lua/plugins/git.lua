return {
    -- Git changes in the sign column, hunk navigation/staging, line blame
    -- https://github.com/lewis6991/gitsigns.nvim
    {
        "lewis6991/gitsigns.nvim",
        event = { "BufReadPre", "BufNewFile" },
        opts = {
            on_attach = function(bufnr)
                local gs = require("gitsigns")
                local function map(mode, lhs, rhs, desc)
                    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
                end

                -- in diff mode keep the built-in ]c / [c behaviour
                map("n", "]c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "]c", bang = true })
                    else
                        gs.nav_hunk("next")
                    end
                end, "Next git hunk")
                map("n", "[c", function()
                    if vim.wo.diff then
                        vim.cmd.normal({ "[c", bang = true })
                    else
                        gs.nav_hunk("prev")
                    end
                end, "Previous git hunk")

                map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
                map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
                map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
                map("v", "<leader>hs", function()
                    gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Stage selected lines")
                map("v", "<leader>hr", function()
                    gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
                end, "Reset selected lines")
                map("n", "<leader>hb", function()
                    gs.blame_line({ full = true })
                end, "Blame line")
            end,
        },
    },

    -- Git commands and git objects: :Git, :Git log, :Gvdiffsplit, :Git blame, ...
    -- https://github.com/tpope/vim-fugitive
    -- Not lazy-loaded: it is small and needs its autocommands for fugitive:// buffers.
    { "tpope/vim-fugitive", lazy = false },

    -- Side-by-side view of commits, branch diffs and file history
    -- https://github.com/sindrets/diffview.nvim
    {
        "sindrets/diffview.nvim",
        cmd = {
            "DiffviewOpen", "DiffviewClose", "DiffviewToggleFiles", "DiffviewFocusFiles",
            "DiffviewRefresh", "DiffviewFileHistory",
        },
        opts = {
            use_icons = false, -- no nerd font / devicons dependency
        },
    },
}
