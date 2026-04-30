# Neovim Config

Personal Neovim configuration for macOS.

The git repository is intentionally rooted one level above the actual config:

```text
neovim-config/
  nvim/       # goes to ~/.config/nvim
  scripts/    # setup helpers
  README.md
```

That keeps the Neovim config portable while still letting the repo track setup docs and scripts. Clone the repo anywhere, then symlink or copy `nvim/` into `~/.config/nvim`.

## Quick Start

```sh
git clone <repo-url> ~/neovim-config
cd ~/neovim-config
./scripts/bootstrap-macos.sh
nvim
```

By default the bootstrap script:

- installs required macOS dependencies with Homebrew
- installs a Nerd Font for `nvim-web-devicons`
- backs up any existing `~/.config/nvim`
- symlinks this repo's `nvim/` directory to `~/.config/nvim`
- runs a headless Neovim sync for plugins and Mason language servers

If you prefer a physical copy instead of a symlink:

```sh
./scripts/bootstrap-macos.sh --copy
```

Useful options:

```sh
./scripts/bootstrap-macos.sh --skip-deps
./scripts/bootstrap-macos.sh --skip-link
./scripts/bootstrap-macos.sh --skip-font
./scripts/bootstrap-macos.sh --skip-nvim-sync
```

## External Dependencies

The script installs these with Homebrew where appropriate:

| Dependency | Why it is needed |
| --- | --- |
| Apple Command Line Tools | Provides `clang`, `make`, and system build tools for native plugins and Treesitter parsers. |
| Homebrew | Installs the rest of the macOS dependencies. |
| Neovim 0.11+ | Required by this config's `vim.lsp.config` usage. |
| Git | Used by `lazy.nvim` to clone plugins. |
| CMake | Builds `telescope-fzf-native.nvim`. |
| ripgrep | Powers Telescope live grep (`<leader>fg`). |
| fd | Speeds up Telescope file finding. |
| Node.js/npm | Required by Mason packages for TypeScript, HTML, CSS, and Pyright language servers. |
| Yarn | Installs `markdown-preview.nvim`'s preview app without dirtying the plugin checkout. |
| Python | Useful for Python tooling and Mason-managed Python packages. |
| tree-sitter | Helpful for parser workflows alongside `nvim-treesitter`. |
| Nerd Font | Required for `nvim-web-devicons` icons to render correctly in your terminal. |

macOS already includes several tools Mason may use, such as `curl`, `tar`, `gzip`, and `unzip`. Homebrew and the Command Line Tools cover the rest of the expected setup.

After the font is installed, select `JetBrainsMono Nerd Font` in your terminal app if icons render as boxes or question marks.

## Neovim-Managed Tools

Plugins are managed by `lazy.nvim`. Language servers are managed inside Neovim by Mason and `mason-lspconfig`.

Configured Mason LSP servers:

- `lua_ls`
- `ts_ls`
- `html`
- `cssls`
- `pyright`
- `ruff`
- `clangd`
- `marksman`

If the headless sync does not finish during bootstrap, open Neovim and run:

```vim
:Lazy sync
:Mason
```

Markdown preview is provided by `markdown-preview.nvim`. Open a Markdown file and run:

```vim
:MarkdownPreview
```

## Manual Install

If you do not want to run the script, install the dependencies yourself and then link the config:

```sh
mkdir -p ~/.config
ln -s "$(pwd)/nvim" ~/.config/nvim
```

Use `cp -R nvim ~/.config/nvim` instead if you want a detached copy.

## Git Notes

This repo should track `nvim/lazy-lock.json`; it pins plugin versions for reproducible installs. Plugin downloads, Mason packages, and Treesitter parser builds live under Neovim's data directories and are not committed.

After editing, commit the setup like any normal repo:

```sh
git status
git add README.md .gitignore scripts/bootstrap-macos.sh nvim
git commit -m "Initial Neovim config"
```
