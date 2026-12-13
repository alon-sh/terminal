#!/bin/bash
set -e

if [ -f /etc/arch-release ]; then
    echo "Installing on Arch Linux ... "
    sudo pacman -Syu --noconfirm
    # no g++ or clang-format package on Arch
    sudo pacman -S --noconfirm alacritty ttf-hack \
        base-devel bison flex gawk ncurses texinfo unzip libtool gperf help2man automake \
        gcc clang llvm lldb make maven swig cmake zip \
        expat openssl patch curl git wget luarocks ripgrep linux-headers \
        libx11 libxml2 libxt zlib gtest jdk21-openjdk xclip \
        riscv64-linux-gnu-binutils riscv64-linux-gnu-gcc riscv64-linux-gnu-gdb qemu-arch-extra
elif [ -f /etc/lsb-release ] && grep -q "Ubuntu" /etc/lsb-release; then
    echo "Installing on Ubuntu ... "
    sudo apt-get update
    sudo apt-get install -y alacritty fonts-hack fonts-hack-ttf \
        build-essential autoconf automake libtool-bin pkg-config bison flex gawk libncurses-dev ncurses-term texinfo unzip gperf help2man \
        gcc g++ clang llvm lldb make maven swig cmake zip \
        libexpat-dev libssl-dev patch curl git wget python3 gettext luarocks ripgrep xclip \
        linux-headers-generic libevent-dev libx11-dev libxml2-dev libxt-dev \
        libmotif-common libmotif-dev python3-dev zlib1g-dev llvm-dev libclang-dev libudunits2-dev \
        libgtest-dev openjdk-11-jdk fontforge python3-fontforge \
        gdb-multiarch qemu-system-misc gcc-riscv64-linux-gnu binutils-riscv64-linux-gnu \
        cvs subversion
else
    echo "Unknown distro - exiting"
    exit 1
fi
