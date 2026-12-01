#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:?set PDP10_PREFIX}"
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR" "$PDP10_PREFIX/bin"
: "${JOBS:=2}"
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac
install_bin()
{
    dest="$PDP10_PREFIX/bin/$2"
    tmp=$(mktemp "$PDP10_PREFIX/bin/.$2-v1.XXXXXXXX")
    if install -m 755 "$1" "$tmp" && mv -f "$tmp" "$dest"; then
        return 0
    fi
    rm -f "$tmp"
    return 1
}
# Preserve the SIMH pdp6 binary name. AAP uses pdp6-aap.
cd "$root"
make -B -j"$JOBS" -C emu pdp6 pdp6_s pdp6_n pdp6_headless_v1
make -B -j"$JOBS" -C tools all
install_bin emu/pdp6 pdp6-aap
for name in pdp6_s pdp6_n pdp6_headless_v1; do
    install_bin "emu/$name" "$name"
done
for name in as6 ld6 ptdump dtr2dta; do
    install_bin "tools/$name" "$name"
done
# DAIMOS has its own dta2dtr; do not overwrite it.
if [ ! -x "$PDP10_PREFIX/bin/dta2dtr" ]; then
    install_bin tools/dta2dtr dta2dtr
fi
