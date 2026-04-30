#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./scripts/bootstrap-macos.sh [options]

Install macOS dependencies for this Neovim config, link it into ~/.config/nvim,
and pre-sync plugins/language servers.

Options:
  --copy              Copy nvim/ into ~/.config/nvim instead of symlinking it.
  --skip-deps         Do not install Homebrew packages.
  --skip-link         Do not link or copy nvim/ into ~/.config/nvim.
  --skip-font         Do not install the Nerd Font cask.
  --skip-nvim-sync    Do not run headless Neovim plugin/LSP sync.
  -h, --help          Show this help.
EOF
}

log() {
  printf '\033[1;34m==>\033[0m %s\n' "$*"
}

warn() {
  printf '\033[1;33mWarning:\033[0m %s\n' "$*" >&2
}

die() {
  printf '\033[1;31mError:\033[0m %s\n' "$*" >&2
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

copy_config=0
install_deps=1
link_config=1
install_font=1
sync_nvim=1

while [[ $# -gt 0 ]]; do
  case "$1" in
    --copy)
      copy_config=1
      ;;
    --skip-deps)
      install_deps=0
      ;;
    --skip-link)
      link_config=0
      ;;
    --skip-font)
      install_font=0
      ;;
    --skip-nvim-sync)
      sync_nvim=0
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      usage
      die "Unknown option: $1"
      ;;
  esac
  shift
done

[[ "$(uname -s)" == "Darwin" ]] || die "This bootstrap script is intended for macOS."

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "$script_dir/.." && pwd)"
nvim_source="$repo_root/nvim"
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
nvim_target="$config_home/nvim"

brew_formulae=(
  neovim
  git
  ripgrep
  fd
  cmake
  node
  yarn
  python
  tree-sitter
)

brew_casks=(
  font-jetbrains-mono-nerd-font
)

load_homebrew_env() {
  if command_exists brew; then
    return
  fi

  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

ensure_command_line_tools() {
  if xcode-select -p >/dev/null 2>&1; then
    return
  fi

  warn "Apple Command Line Tools are required for native plugin and Treesitter builds."
  warn "A macOS installer prompt will open. Finish it, then rerun this script."
  xcode-select --install >/dev/null 2>&1 || true
  exit 1
}

ensure_homebrew() {
  load_homebrew_env

  if command_exists brew; then
    return
  fi

  log "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_homebrew_env
  command_exists brew || die "Homebrew installed, but brew is not on PATH. Add Homebrew to your shell and rerun this script."
}

install_brew_dependencies() {
  ensure_command_line_tools
  ensure_homebrew

  log "Updating Homebrew"
  brew update

  log "Installing formulae: ${brew_formulae[*]}"
  brew install "${brew_formulae[@]}"

  if [[ "$install_font" -eq 1 ]]; then
    for cask in "${brew_casks[@]}"; do
      if brew list --cask "$cask" >/dev/null 2>&1; then
        log "$cask is already installed"
      else
        log "Installing cask: $cask"
        brew install --cask "$cask" || warn "Could not install $cask. Install any Nerd Font manually if icons look wrong."
      fi
    done
  fi
}

install_config() {
  [[ -d "$nvim_source" ]] || die "Cannot find $nvim_source"

  mkdir -p "$config_home"

  if [[ -L "$nvim_target" ]]; then
    current_target="$(readlink "$nvim_target")"
    if [[ "$current_target" == "$nvim_source" ]]; then
      log "$nvim_target already points at this repo"
      return
    fi
  fi

  if [[ -e "$nvim_target" || -L "$nvim_target" ]]; then
    backup_path="$nvim_target.backup.$(date +%Y%m%d%H%M%S)"
    log "Moving existing $nvim_target to $backup_path"
    mv "$nvim_target" "$backup_path"
  fi

  if [[ "$copy_config" -eq 1 ]]; then
    log "Copying $nvim_source to $nvim_target"
    cp -R "$nvim_source" "$nvim_target"
  else
    log "Linking $nvim_target -> $nvim_source"
    ln -s "$nvim_source" "$nvim_target"
  fi
}

sync_neovim() {
  if ! command_exists nvim; then
    warn "nvim is not on PATH; skipping plugin/LSP sync."
    return
  fi

  log "Syncing lazy.nvim plugins"
  if ! nvim --headless "+Lazy! sync" "+qa"; then
    warn "lazy.nvim sync failed. Open nvim and run :Lazy sync after checking the error above."
    return
  fi

  log "Installing Mason language servers"
  if ! nvim --headless \
    "+MasonInstall lua-language-server typescript-language-server html-lsp css-lsp pyright ruff clangd marksman" \
    "+qa"; then
    warn "Mason install failed. Open nvim and run :Mason to finish installing language servers."
  fi
}

if [[ "$install_deps" -eq 1 ]]; then
  install_brew_dependencies
fi

if [[ "$link_config" -eq 1 ]]; then
  install_config
fi

if [[ "$sync_nvim" -eq 1 ]]; then
  sync_neovim
fi

if [[ "$install_font" -eq 1 ]]; then
  log "If icons look wrong, set your terminal font to JetBrainsMono Nerd Font."
fi

log "Done. Open Neovim with: nvim"
