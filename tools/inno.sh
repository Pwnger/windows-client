#!/bin/sh
# Puts Inno Setup, which makes the installer, into a folder: tools/inno.sh <folder>. For MSYS2 and Git Bash.
set -eu
INNO=7.1.1 # newest: jrsoftware/issrc
INNO_SUM=8a5a6711c3766a6e5fb74f280ba0e3551e719ce94538d901fdbd1f8f9920b3f0
INNO_TAG=$(echo "$INNO" | tr . _)
get() { # <address> <sha256>
    curl -sfLo "$file" "$1"
    echo "$2 *$file" | sha256sum -c
}
file=$(mktemp -d)/inno.exe
get "https://github.com/jrsoftware/issrc/releases/download/is-$INNO_TAG/innosetup-$INNO-x64.exe" "$INNO_SUM"
MSYS2_ARG_CONV_EXCL='*' "$file" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART "/DIR=$(cygpath -w "$1")"
