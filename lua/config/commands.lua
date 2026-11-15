-- :TrimSpaces - remove trailing whitespace (whole file, or a range: :'<,'>TrimSpaces).
-- Keeps the cursor/view and the last search pattern. Mapped to <F2> in keymaps.lua.
vim.api.nvim_create_user_command("TrimSpaces", function(args)
    local view = vim.fn.winsaveview()
    vim.cmd(string.format([[keeppatterns %d,%ds/\s\+$//e]], args.line1, args.line2))
    vim.fn.winrestview(view)
end, { range = "%", desc = "Remove trailing whitespace" })
