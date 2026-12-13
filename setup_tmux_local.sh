#!/bin/bash
set -euo pipefail

# always operate inside the repo directory so relative paths work
cd "$(dirname "$0")"

PREFIX="$HOME/.local"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

# --- libevent (tmux dependency) ---
LIBEVENT_VER="release-2.1.12-stable"
wget -O "$WORKDIR/libevent.tar.gz" \
  "https://github.com/libevent/libevent/archive/refs/tags/${LIBEVENT_VER}.tar.gz"
tar -zxf "$WORKDIR/libevent.tar.gz" -C "$WORKDIR"
cd "$WORKDIR/libevent-${LIBEVENT_VER}"
libtoolize --force
aclocal
autoheader
automake --force-missing --add-missing
autoconf
# build libevent statically (--disable-shared) so tmux doesn't need an rpath
# or LD_LIBRARY_PATH to find our local copy at runtime.
./configure --prefix="$PREFIX" --disable-shared
make && make install

# --- tmux ---
TMUX_VER="3.5a"
wget -O "$WORKDIR/tmux.tar.gz" \
  "https://github.com/tmux/tmux/archive/refs/tags/${TMUX_VER}.tar.gz"
tar -zxf "$WORKDIR/tmux.tar.gz" -C "$WORKDIR"
cd "$WORKDIR/tmux-${TMUX_VER}"
libtoolize --force
aclocal
autoheader
automake --force-missing --add-missing
autoconf
PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig" ./configure --prefix="$PREFIX"
make && make install
