local opt = vim.opt

-- files: no swap/backup, persistent undo (stored in stdpath("state")/undo)
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true

-- search down into subfolders with :find
opt.path:append("**")

opt.scrolloff = 10

-- no mouse (as in vim): the terminal handles selection, and the scroll wheel sends
-- arrow keys (iTerm2: "Scroll wheel sends arrow keys when in alternate screen mode"),
-- so scrolling moves the cursor instead of the view
opt.mouse = ""
opt.updatetime = 750
opt.timeoutlen = 500

-- security
opt.modeline = false
opt.modelines = 0

-- appearance
opt.guicursor = "a:block" -- block cursor in all modes
opt.termguicolors = true -- 24-bit colors (needed by bufferline)
opt.number = true
opt.cursorline = true
opt.colorcolumn = "120"
opt.signcolumn = "yes" -- always reserve space for git signs, so text doesn't shift
opt.linebreak = true
opt.list = true
opt.listchars = { tab = "→·", trail = "·", extends = "»", precedes = "«", nbsp = "·" }

-- indent
opt.smartindent = true
opt.shiftwidth = 4
opt.softtabstop = 4
opt.tabstop = 4
opt.expandtab = true

-- search
opt.ignorecase = true
opt.smartcase = true
