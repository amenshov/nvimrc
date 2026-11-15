local map = vim.keymap.set

-- move between windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- clear search highlight
map("n", "//", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear search highlight" })

-- fast saving
map("n", "<leader>w", "<cmd>w!<CR>", { desc = "Save file" })

-- remove trailing whitespace (see lua/config/commands.lua)
map("n", "<F2>", "<cmd>TrimSpaces<CR>", { silent = true, desc = "Trim trailing whitespace" })

-- buffers (https://vim.fandom.com/wiki/Easier_buffer_switching)
-- \l       : list buffers
-- \b \f \g : go back/forward/last-used
-- \1 \2 \3 : go to buffer 1/2/3 etc (numbers are shown in the bufferline)
map("n", "<leader>l", "<cmd>ls<CR>", { desc = "List buffers" })
map("n", "<leader>b", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<leader>f", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<leader>g", "<cmd>edit #<CR>", { desc = "Last used buffer" })
map("n", "<leader>0", "<cmd>10buffer<CR>", { desc = "Buffer 10" })
for i = 1, 500 do
    map("n", "<leader>" .. i, "<cmd>" .. i .. "buffer<CR>", { desc = "Buffer " .. i })
end
