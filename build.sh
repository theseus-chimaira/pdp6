#!/bin/sh
# Build the host component and install into the selected PDP-10 prefix.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
: "${PDP10_PREFIX:=/usr/local}"
case "$PDP10_PREFIX" in /*) ;; *) PDP10_PREFIX="$PWD/$PDP10_PREFIX" ;; esac
export PDP10_PREFIX
: "${TMPDIR:=$HOME/tmp}"
export TMPDIR
mkdir -p "$TMPDIR"
: "${JOBS:=2}"
: "${MAKE:=make}"
: "${CC:=cc}"
# OpenBSD/octeon uses a system linker supporting DWARF 2.
if [ "$(uname -s)" = OpenBSD ]; then
    : "${DEBUGFLAGS:=-gdwarf-2}"
else
    : "${DEBUGFLAGS:=-g}"
fi
# The interactive panel requires SDL; keep headless worker builds independent.
panel=no
case "${1:-}" in
    --panel) panel=yes; shift ;;
esac
[ "$#" -eq 0 ] || { echo "usage: build.sh [--panel]" >&2; exit 2; }
case "$JOBS" in ''|*[!0-9]*|0) echo "invalid JOBS" >&2; exit 2;; esac

p10_path_writable()
{
    p10_path=$1
    # A missing destination inherits the access of its nearest parent.
    while [ ! -e "$p10_path" ] && [ ! -L "$p10_path" ]; do
        p10_parent=$(dirname "$p10_path")
        [ "$p10_parent" != "$p10_path" ] || return 1
        p10_path=$p10_parent
    done
    if [ -d "$p10_path" ]; then
        [ -w "$p10_path" ] && [ -x "$p10_path" ]
    elif [ -L "$p10_path" ]; then
        [ -w "$(dirname "$p10_path")" ] && [ -x "$(dirname "$p10_path")" ]
    else
        [ -w "$p10_path" ] && [ -w "$(dirname "$p10_path")" ] &&
            [ -x "$(dirname "$p10_path")" ]
    fi
}

p10_install_select()
{
    p10_elevate=
    p10_need=no
    case "${PDP10_INSTALL_PRIV:-auto}" in
        auto)
            for p10_dest do
                if ! p10_path_writable "$p10_dest"; then
                    p10_need=yes
                    break
                fi
            done ;;
        always) p10_need=yes ;;
        never)
            for p10_dest do
                if ! p10_path_writable "$p10_dest"; then
                    printf 'Installation destination is not writable: %s\n' "$p10_dest" >&2
                    return 1
                fi
            done ;;
        *) echo "PDP10_INSTALL_PRIV must be auto, always or never" >&2
           return 2 ;;
    esac
    [ "$p10_need" = yes ] && [ "$(id -u)" != 0 ] || return 0
    p10_elevate=${SUDO:-sudo}
}

p10_install_run()
{
    if [ -n "${p10_elevate:-}" ]; then
        # Allow fixed options such as SUDO='sudo -S' without globbing.
        set -f
        set -- $p10_elevate "$@"
        set +f
        "$@"
    else
        "$@"
    fi
}

p10_install_bin()
{
    p10_bin_dir=$PDP10_PREFIX/bin
    p10_install_select "$p10_bin_dir" "$p10_bin_dir/$2"
    # Replace atomically rather than changing a hardlinked prior binary.
    p10_install_run sh -eu -c '
        mkdir -p "$1"
        tmp=$(mktemp "$1/.$3.XXXXXXXX")
        trap '\''rm -f "$tmp"'\'' EXIT HUP INT TERM
        install -m 755 "$2" "$tmp"
        mv -f "$tmp" "$1/$3"
    ' sh "$p10_bin_dir" "$1" "$2"
}

# Preserve the SIMH pdp6 binary name. AAP uses pdp6-aap.
cd "$root"
"$MAKE" -B -j"$JOBS" -C emu pdp6_s pdp6_n pdp6_headless CC="$CC" DEBUGFLAGS="$DEBUGFLAGS"
"$MAKE" -B -j"$JOBS" -C tools all CC="$CC" DEBUGFLAGS="$DEBUGFLAGS"
if [ "$panel" = yes ]; then
    "$MAKE" -B -j"$JOBS" -C emu pdp6 CC="$CC" DEBUGFLAGS="$DEBUGFLAGS"
fi
p10_install_bin emu/pdp6_headless pdp6-aap
for name in pdp6_s pdp6_n pdp6_headless; do
    p10_install_bin "emu/$name" "$name"
done
for name in as6 ld6 ptdump dtr2dta; do
    p10_install_bin "tools/$name" "$name"
done
# DAIMOS has its own dta2dtr; do not overwrite it.
if [ ! -x "$PDP10_PREFIX/bin/dta2dtr" ]; then
    p10_install_bin tools/dta2dtr dta2dtr
fi


# The panel, unlike the headless runner, reads init.ini and panel artwork.
if [ "$panel" = yes ]; then
    p10_install_bin emu/pdp6 pdp6-aap-panel
    p10_data_dir="$PDP10_PREFIX/share/pdp6-aap"
    p10_install_select "$p10_data_dir" "$p10_data_dir/art" \
        "$p10_data_dir/init-full-4dt.ini" "$p10_data_dir/init-full-8dt.ini"
    p10_install_run install -d "$p10_data_dir" "$p10_data_dir/art"
    p10_install_run install -m 644 emu/init-full-4dt.ini \
        emu/init-full-8dt.ini "$p10_data_dir/"
    p10_install_run install -m 644 art/*.png "$p10_data_dir/art/"
fi
