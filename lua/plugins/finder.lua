-- Fuzzy finder: https://github.com/ibhagwan/fzf-lua
-- Requires system binaries: fzf, rg (ripgrep), fd

-- CtrlP-like file search: inside a git repo list tracked + untracked (not ignored)
-- files from the repo root, otherwise fall back to fd in the current directory.
local function find_files()
    local fzf = require("fzf-lua")
    local root = vim.fs.root(0, ".git") or vim.fs.root(vim.fn.getcwd(), ".git")
    if root then
        fzf.git_files({ cwd = root, cmd = "git ls-files --cached --others --exclude-standard" })
    else
        fzf.files()
    end
end

return {
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    keys = {
        { "<C-p>", find_files, desc = "Find files" },
        { "<leader>sg", function() require("fzf-lua").live_grep() end, desc = "Search: live grep" },
        { "<leader>sb", function() require("fzf-lua").buffers() end, desc = "Search: buffers" },
        { "<leader>sr", function() require("fzf-lua").oldfiles() end, desc = "Search: recent files" },
        { "<leader>sc", function() require("fzf-lua").git_commits() end, desc = "Search: git commits" },
    },
    opts = {
        defaults = {
            file_icons = false, -- no nerd font / devicons dependency
            git_icons = false,  -- skip per-file git status lookup (faster in big repos)
        },
    },
}
