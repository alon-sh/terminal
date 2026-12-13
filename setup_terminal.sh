#!/bin/bash
set -e

# always run from the repo directory so relative paths work
cd "$(dirname "$0")"

# install configs as symlinks so edits in ~/.config stay in sync with the repo
# (and generated files like lazy-lock.json land in version control).
# existing real files are backed up rather than silently overwritten.
link() {
    mkdir -p "$(dirname "$2")"
    [ -e "$2" ] && [ ! -L "$2" ] && mv "$2" "$2.bak.$(date +%s)"
    ln -sfn "$PWD/$1" "$2"
}
link config/nvim ~/.config/nvim
link config/alacritty/alacritty.toml ~/.config/alacritty/alacritty.toml
link tmux/tmux.conf ~/.tmux.conf
link tmux/tmux.conf.local ~/.tmux.conf.local
link clang-format ~/.clang-format

# build neovim into ~/.local
if [ ! -d neovim ]; then
    git clone --branch v0.12.5 --depth 1 https://github.com/neovim/neovim.git
fi
cd neovim
make CMAKE_BUILD_TYPE=Release CMAKE_EXTRA_FLAGS="-DCMAKE_INSTALL_PREFIX=$HOME/.local"
make install
cd ..

# bashrc setup (idempotent - only append lines not already present)
append_once() {
    grep -qxF "$1" ~/.bashrc || echo "$1" >> ~/.bashrc
}
append_once 'export PATH="$HOME/.local/bin:$PATH"'
append_once 'export EDITOR=nvim'
append_once 'alias vi=nvim'
append_once 'alias vim=nvim'
# make ~/.local/bin available to the rest of this script (sourcing ~/.bashrc
# is a no-op here: default bashrc files return early for non-interactive shells)
export PATH="$HOME/.local/bin:$PATH"

# tree-sitter CLI (required by nvim-treesitter to compile parsers)
mkdir -p ~/.local/bin
ts_tmp="$(mktemp)"
trap 'rm -f "$ts_tmp"' EXIT
if ! curl -fsSL https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz \
      | gunzip > "$ts_tmp"; then
    echo "error: failed to download tree-sitter CLI" >&2
    exit 1
fi
mv "$ts_tmp" ~/.local/bin/tree-sitter
chmod +x ~/.local/bin/tree-sitter
trap - EXIT
if ! ~/.local/bin/tree-sitter --version >/dev/null 2>&1; then
    echo "error: tree-sitter CLI is not runnable" >&2
    exit 1
fi

# install plugins and treesitter parsers
nvim --headless "+Lazy! sync" "+qall"
# :wait blocks until every parser is built, so a failed compile surfaces here
# instead of silently leaving treesitter broken on first launch.
nvim --headless \
  "+lua require('nvim-treesitter').install(require('langs')):wait(300000)" \
  "+qa"