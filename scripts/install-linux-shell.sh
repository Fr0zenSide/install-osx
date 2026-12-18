#!/usr/bin/env bash
# install-linux-shell.sh: the shell setup of install-osx on a Debian/Ubuntu server (nuc-dev…).
# Installs zsh, tmux, bat, fzf, stow; links the dotfiles; exposes Debian's `batcat` as `bat`.
set -euo pipefail
DIR="$(cd "$(dirname "$0")/.." && pwd)"

sudo apt-get update
sudo apt-get install -y zsh tmux bat fzf stow git

# Debian/Ubuntu ship bat as `batcat`; batw/btail handle both, this makes `bat` work too.
mkdir -p "$HOME/.local/bin"
if ! command -v bat >/dev/null 2>&1 && command -v batcat >/dev/null 2>&1; then
  ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
fi

# Same stow layout as install-osx.sh (dotfiles/ → $HOME).
(cd "$DIR/dotfiles" && stow -t "$HOME" .)

# tools.sh carries t, batw, btail…: source it from .zshrc once.
grep -q 'config/scripts/tools.sh' "$HOME/.zshrc" 2>/dev/null \
  || echo 'source ~/.config/scripts/tools.sh' >> "$HOME/.zshrc"

echo "Done. Log in again (or run: exec zsh) to get batw and btail."
