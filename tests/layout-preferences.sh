#!/bin/sh
set -eu

app=$1
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

export HOME="$tmp" XDG_CONFIG_HOME="$tmp/config" XDG_CONFIG_DIRS="$tmp/system"
export QT_QPA_PLATFORM=offscreen
mkdir -p "$XDG_CONFIG_HOME/MX-Linux" "$tmp/bin"
config=$XDG_CONFIG_HOME/MX-Linux/exit-options.conf
printf '%s\n' '[General]' 'layout=vertical' 'timeout=off' 'Geometry=obsolete' > "$config"

check_layout()
{
    expected=$1
    shift
    # Hide host pgrep and pkill so the single-instance toggle cannot close a
    # real dialog. The command-line timeout must override timeout=off.
    PATH="$tmp/bin" "$app" --timeout 0 "$@"
    if ! grep -Fxq "layout=$expected" "$config"; then
        echo "Expected saved layout $expected after running with $*" >&2
        cat "$config" >&2
        exit 1
    fi
}

check_layout horizontal --horizontal
grep -q '^geometry=.' "$config"
if grep -q '^Geometry=' "$config"; then
    echo 'Legacy geometry key survived a settings save' >&2
    exit 1
fi
check_layout horizontal
check_layout vertical --vertical
check_layout vertical
