# nvimrc

Neovim configuration files.

## Install

```sh
./install.sh                # system packages + config + plugins
./install.sh --config-only  # config + plugins only
```

`install.sh` works on macOS (Homebrew) and Linux (apt or dnf). It:

1. Installs `neovim`, `git`, `fzf`, `ripgrep`, `fd`, `tree-sitter` (CLI) and a C compiler.
   On Linux, Neovim, fzf and tree-sitter come from their official GitHub releases
   (`NVIM_VERSION`, `FZF_VERSION`, `TREE_SITTER_VERSION`), because distro packages are usually too old.
   On macOS the C compiler comes from Xcode Command Line Tools (`xcode-select --install`).
2. Copies `init.lua`, `lua/` and `lazy-lock.json` to `~/.config/nvim`.
   An existing, different config is moved to `~/.config/nvim.bak-<timestamp>`.
3. Installs plugins at the versions pinned in `lazy-lock.json`.
4. Builds the treesitter parsers listed in `lua/config/treesitter.lua`.

After updating plugins with `:Lazy update`, copy `~/.config/nvim/lazy-lock.json` back into this repo
and commit it.

## Test in a container

```sh
podman build -t nvimrc .
podman run -it --rm nvimrc
```

The image contains only the dependencies, the config and the plugins. To work on files from the host,
map a directory in:

```sh
podman run -it --rm -v "$PWD":/root/work -w /root/work nvimrc
```

## Plugins

| Plugin | Purpose |
|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager |
| [fzf-lua](https://github.com/ibhagwan/fzf-lua) | Fuzzy finder |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git changes in the sign column, hunk staging, blame |
| [vim-fugitive](https://github.com/tpope/vim-fugitive) | Git commands and git objects |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | Side-by-side view of commits, diffs and file history |
| [lualine.nvim](https://github.com/nvim-lualine/lualine.nvim) | Status line |
| [bufferline.nvim](https://github.com/akinsho/bufferline.nvim) | Buffers shown as tabs at the top, with buffer numbers |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Treesitter parsers (C, C++) for syntax highlighting |
| [kanagawa.nvim](https://github.com/rebelot/kanagawa.nvim) | Color scheme (default) |
| [everforest-nvim](https://github.com/neanias/everforest-nvim) | Color scheme |
| [rose-pine](https://github.com/rose-pine/neovim) | Color scheme |

Switch color schemes with `:colorscheme <name>`:
`kanagawa` (`kanagawa-wave`, `kanagawa-dragon`, `kanagawa-lotus`), `everforest`,
`rose-pine` (`rose-pine-main`, `rose-pine-moon`, `rose-pine-dawn`).
Kanagawa and Everforest follow `background`, so use `:set background=dark` / `light` to switch between their dark and light versions.
To change the default, edit `lua/plugins/colorscheme.lua`.

To add a language, add it to `parsers` and `filetypes` in `lua/config/treesitter.lua`, then run
`./install.sh --config-only` (or `:TSInstall <language>` in Neovim).

## Key mappings

Leader is `\`.

| Keys | Action |
|---|---|
| `<C-p>` | Find files (git tracked + untracked files, or all files outside git) |
| `<leader>sg` | Search file contents (live grep) |
| `<leader>sb` | Search open buffers |
| `<leader>sr` | Search recent files |
| `<leader>sc` | Search git commits |
| `]c` / `[c` | Next / previous git hunk |
| `<leader>hp` | Preview hunk |
| `<leader>hs` | Stage hunk (or selected lines in visual mode) |
| `<leader>hr` | Reset hunk (or selected lines in visual mode) |
| `<leader>hb` | Blame current line |
| `<leader>1` … `<leader>500` | Go to buffer N (number shown in the bufferline); `<leader>0` is buffer 10 |
| `<leader>b` / `<leader>f` | Previous / next buffer |
| `<leader>g` | Last used buffer |
| `<leader>l` | List buffers |
| `<C-h/j/k/l>` | Move between windows |
| `//` | Clear search highlight |
| `<leader>w` | Save file |
| `<F2>` | Remove trailing whitespace (`:TrimSpaces`, also takes a range: `:'<,'>TrimSpaces`) |

Useful commands: `:Git` (status), `:Git log`, `:Git blame`, `:Gvdiffsplit`,
`:DiffviewOpen`, `:DiffviewFileHistory %`, `:FzfLua` (list all pickers).
