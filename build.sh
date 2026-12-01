#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
case "$PDP10_PREFIX" in /*) ;; *) PDP10_PREFIX="$PWD/$PDP10_PREFIX" ;; esac
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR"
. "$root/install-priv-v1.sh"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac

# Preserve the SIMH pdp6 binary name. AAP uses pdp6-aap.
cd "$root"
make -B -j"$JOBS" -C emu pdp6 pdp6_s pdp6_n pdp6_headless_v1
make -B -j"$JOBS" -C tools all
p10_install_bin emu/pdp6 pdp6-aap
for name in pdp6_s pdp6_n pdp6_headless_v1; do
    p10_install_bin "emu/$name" "$name"
done
for name in as6 ld6 ptdump dtr2dta; do
    p10_install_bin "tools/$name" "$name"
done
# DAIMOS has its own dta2dtr; do not overwrite it.
if [ ! -x "$PDP10_PREFIX/bin/dta2dtr" ]; then
    p10_install_bin tools/dta2dtr dta2dtr
fi
