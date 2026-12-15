#!/bin/sh

set -eu

: "${TMPDIR:=$HOME/tmp}"
: "${PDP10_PREFIX:=/usr/local}"
mkdir -p "$TMPDIR"

root="${TMPDIR}/pdp6-aap-4dt-$$"
bindir="$PDP10_PREFIX/bin"
sharedir="$PDP10_PREFIX/share/pdp6-aap"

cleanup()
{
        rm -rf "${root}"
}

trap cleanup EXIT HUP INT TERM
mkdir -p "${root}/emu"
ln -s "${sharedir}/art" "${root}/art"
ln -s "${sharedir}/init-full-4dt.ini" "${root}/emu/init.ini"
cd "${root}/emu"
"${bindir}/pdp6-aap-panel" "$@"
