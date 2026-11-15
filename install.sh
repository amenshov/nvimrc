#!/usr/bin/env bash
#
# Installs Neovim, the tools the config depends on, the config itself and its plugins.
# Works on macOS (Homebrew) and Linux (apt or dnf).
#
#   ./install.sh                # packages + config + plugins
#   ./install.sh --config-only  # skip system packages
#
# Existing ~/.config/nvim is backed up to ~/.config/nvim.bak-<timestamp> if it differs.

set -euo pipefail

NVIM_VERSION="${NVIM_VERSION:-v0.12.6}" # official release used on Linux
NVIM_MIN_VERSION="0.11.0"               # distro nvim older than this is replaced
FZF_VERSION="${FZF_VERSION:-0.56.3}"    # official release used on Linux
FZF_MIN_VERSION="0.53.0"                # recommended minimum for fzf-lua
TREE_SITTER_VERSION="${TREE_SITTER_VERSION:-0.27.2}" # official release used on Linux
TREE_SITTER_MIN_VERSION="0.26.1"                     # required by nvim-treesitter

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
CONFIG_FILES=(init.lua lua lazy-lock.json)

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# version_ge A B: true if version A >= version B
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }

nvim_version() { nvim --version 2>/dev/null | head -n1 | sed -E 's/^NVIM v([0-9.]+).*/\1/'; }
fzf_version()  { fzf --version 2>/dev/null | awk '{print $1}'; }
tree_sitter_version() { tree-sitter --version 2>/dev/null | awk '{print $2}'; }

linux_arch() {
    case "$(uname -m)" in
        x86_64|amd64)  echo x86_64 ;;
        aarch64|arm64) echo arm64 ;;
        *) die "Unsupported architecture: $(uname -m)" ;;
    esac
}

# ---------------------------------------------------------------------------
# system packages
# ---------------------------------------------------------------------------

install_macos() {
    have brew || die "Homebrew is required: https://brew.sh"
    local pkgs=()
    have nvim || pkgs+=(neovim)
    have git  || pkgs+=(git)
    have fzf  || pkgs+=(fzf)
    have rg   || pkgs+=(ripgrep)
    have fd   || pkgs+=(fd)
    have tree-sitter || pkgs+=(tree-sitter-cli)
    have cc || die "C compiler not found, install Xcode Command Line Tools: xcode-select --install"
    if [ ${#pkgs[@]} -gt 0 ]; then
        info "brew install ${pkgs[*]}"
        brew install "${pkgs[@]}"
    else
        info "All packages already installed"
    fi
}

install_linux() {
    local sudo=""
    if [ "$(id -u)" -ne 0 ]; then
        have sudo || die "Run as root or install sudo"
        sudo="sudo"
    fi

    if have apt-get; then
        info "Installing packages with apt"
        $sudo apt-get update
        # fzf from apt is usually too old for fzf-lua, it is installed from the release below
        DEBIAN_FRONTEND=noninteractive $sudo apt-get install -y --no-install-recommends \
            ca-certificates curl tar gzip git ripgrep fd-find gcc libc6-dev
        # Debian/Ubuntu ship fd as 'fdfind'
        if ! have fd && have fdfind; then
            $sudo ln -sf "$(command -v fdfind)" /usr/local/bin/fd
        fi
    elif have dnf; then
        info "Installing packages with dnf"
        $sudo dnf install -y ca-certificates curl tar gzip git fzf ripgrep fd-find gcc
    else
        die "Unsupported package manager. Install manually: git fzf ripgrep fd curl gcc tree-sitter-cli"
    fi

    install_linux_fzf
    install_linux_tree_sitter
    install_linux_nvim
}

# Official tree-sitter CLI release, if missing or older than TREE_SITTER_MIN_VERSION
# (distros usually don't package a recent enough version).
install_linux_tree_sitter() {
    if have tree-sitter && version_ge "$(tree_sitter_version)" "$TREE_SITTER_MIN_VERSION"; then
        info "tree-sitter $(tree_sitter_version) already installed"
        return
    fi
    local arch
    arch="$(linux_arch)"
    [ "$arch" = x86_64 ] && arch=x64
    local url="https://github.com/tree-sitter/tree-sitter/releases/download/v${TREE_SITTER_VERSION}/tree-sitter-linux-${arch}.gz"

    info "Installing tree-sitter ${TREE_SITTER_VERSION} to /usr/local/bin"
    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL "$url" -o "$tmp/tree-sitter.gz"
    gunzip "$tmp/tree-sitter.gz"
    $sudo install -m 755 "$tmp/tree-sitter" /usr/local/bin/tree-sitter
    rm -rf "$tmp"
    hash -r
}

# Official fzf release, if fzf is missing or older than FZF_MIN_VERSION.
install_linux_fzf() {
    if have fzf && version_ge "$(fzf_version)" "$FZF_MIN_VERSION"; then
        info "fzf $(fzf_version) already installed"
        return
    fi
    local arch
    arch="$(linux_arch)"
    [ "$arch" = x86_64 ] && arch=amd64
    local url="https://github.com/junegunn/fzf/releases/download/v${FZF_VERSION}/fzf-${FZF_VERSION}-linux_${arch}.tar.gz"

    info "Installing fzf ${FZF_VERSION} to /usr/local/bin"
    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL "$url" -o "$tmp/fzf.tar.gz"
    tar -xzf "$tmp/fzf.tar.gz" -C "$tmp"
    $sudo install -m 755 "$tmp/fzf" /usr/local/bin/fzf
    rm -rf "$tmp"
    hash -r
}

# Official Neovim release, if nvim is missing or older than NVIM_MIN_VERSION
# (distro packages are usually too old).
install_linux_nvim() {
    if have nvim && version_ge "$(nvim_version)" "$NVIM_MIN_VERSION"; then
        info "Neovim $(nvim_version) already installed"
        return
    fi
    local name
    name="nvim-linux-$(linux_arch)"
    local url="https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/${name}.tar.gz"

    info "Installing Neovim ${NVIM_VERSION} to /opt/${name}"
    local tmp
    tmp="$(mktemp -d)"
    curl -fsSL "$url" -o "$tmp/nvim.tar.gz"
    $sudo rm -rf "/opt/${name}"
    $sudo tar -xzf "$tmp/nvim.tar.gz" -C /opt
    $sudo ln -sf "/opt/${name}/bin/nvim" /usr/local/bin/nvim
    rm -rf "$tmp"
    hash -r
}

install_packages() {
    case "$(uname -s)" in
        Darwin) install_macos ;;
        Linux)  install_linux ;;
        *) die "Unsupported OS: $(uname -s)" ;;
    esac

    local missing=()
    for cmd in nvim git fzf rg fd tree-sitter cc; do
        have "$cmd" || missing+=("$cmd")
    done
    [ ${#missing[@]} -eq 0 ] || die "Still missing after install: ${missing[*]}"
}

# ---------------------------------------------------------------------------
# config + plugins
# ---------------------------------------------------------------------------

install_config() {
    local staging
    staging="$(mktemp -d)"
    for f in "${CONFIG_FILES[@]}"; do
        [ -e "$REPO_DIR/$f" ] && cp -R "$REPO_DIR/$f" "$staging/"
    done

    if [ -e "$CONFIG_DIR" ]; then
        if diff -rq "$staging" "$CONFIG_DIR" >/dev/null 2>&1; then
            info "Config in $CONFIG_DIR is up to date"
            rm -rf "$staging"
            return
        fi
        local backup
        backup="${CONFIG_DIR}.bak-$(date +%Y%m%d-%H%M%S)"
        info "Backing up existing config to $backup"
        mv "$CONFIG_DIR" "$backup"
    fi

    info "Installing config to $CONFIG_DIR"
    mkdir -p "$(dirname "$CONFIG_DIR")"
    mv "$staging" "$CONFIG_DIR"
}

install_plugins() {
    have nvim || die "nvim not found"
    # 'restore' installs plugins at the commits pinned in lazy-lock.json
    local cmd="Lazy! restore"
    [ -f "$CONFIG_DIR/lazy-lock.json" ] || cmd="Lazy! install"
    info "Installing plugins ($cmd)"
    local log
    log="$(mktemp)"
    if ! nvim --headless "+$cmd" +qa >"$log" 2>&1; then
        cat "$log"
        die "Plugin installation failed"
    fi

    # Verify that every plugin ended up on disk.
    local check='local m = {}
        for _, p in ipairs(require("lazy").plugins()) do
            if not p._.installed then table.insert(m, p.name) end
        end
        if #m > 0 then io.stderr:write("missing plugins: " .. table.concat(m, " ") .. "\n"); vim.cmd("cquit") end'
    if ! nvim --headless -c "lua $check" -c "qa" 2>>"$log"; then
        cat "$log"
        die "Plugin installation failed"
    fi

    # Build treesitter parsers listed in lua/config/treesitter.lua and check they load.
    info "Installing treesitter parsers"
    local ts='local parsers = require("config.treesitter").parsers
        require("nvim-treesitter").install(parsers):wait(300000)
        local m = {}
        local dir = vim.fn.stdpath("data") .. "/site/parser/"
        for _, p in ipairs(parsers) do
            if vim.fn.filereadable(dir .. p .. ".so") == 0 then table.insert(m, p) end
        end
        if #m > 0 then io.stderr:write("missing parsers: " .. table.concat(m, " ") .. "\n"); vim.cmd("cquit") end'
    if ! nvim --headless -c "lua $ts" -c "qa" >>"$log" 2>&1; then
        cat "$log"
        die "Treesitter parser installation failed"
    fi
    rm -f "$log"
}

main() {
    case "${1:-}" in
        --config-only) ;;
        "") install_packages ;;
        -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
        *) die "Unknown option: $1" ;;
    esac
    install_config
    install_plugins
    info "Done. Neovim config installed to $CONFIG_DIR"
}

main "$@"
