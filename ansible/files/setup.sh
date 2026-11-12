#!/usr/bin/env bash
set -euo pipefail

# usage: ./install.sh {home|server|prod}
#   home   -> bash_func + bash_func_home

usage() {
    echo "usage: $0 {home|server|prod}" >&2
    exit 1
}

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
rc="$HOME/.bashrc"

# symlink a repo file to a path, backing up an existing regular file once
link_config() {
    local name="$1" target="$2"
    local src="$dir/$name"

    if [[ ! -f $src ]]; then
        echo "error: $src not found" >&2
        return 1
    fi

    mkdir -p "$(dirname "$target")"

    if [[ -e $target && ! -L $target ]]; then
        mv -v "$target" "$target.bak"
    fi

    ln -sfn "$src" "$target"
    echo "linked $target -> $src"
}

# symlink <name> to ~/.<name> and source it from ~/.bashrc (once)
link_and_source() {
    local name="$1"
    local src="$dir/$name"
    local target="$HOME/.$name"
    local marker="# >>> $name >>>"

    if [[ ! -f $src ]]; then
        echo "error: $src not found" >&2
        return 1
    fi

    # -s symbolic, -f replace an existing link, -n don't descend into a dir link
    ln -sfn "$src" "$target"
    echo "linked $target -> $src"

    if grep -qF "$marker" "$rc" 2>/dev/null; then
        echo "$name already sourced in $rc, skipping"
        return 0
    fi

    cat >> "$rc" <<EOF

$marker
if [[ -f ~/.$name ]]; then
    # shellcheck disable=SC1090
    . ~/.$name
fi
# <<< $name <<<
EOF
    echo "added $name snippet to $rc"
}

main() {
    [[ $# -eq 1 ]] || usage
    profile="$1"

    case "$profile" in
        home)
            link_and_source bash_func
            link_and_source bash_func_home
            ;;
        *)
            usage
            ;;
    esac

    # htop
    link_config htoprc "$HOME/.config/htop/htoprc"

    echo "done, run 'exec bash' or open a new terminal"
    echo "optional: sudo $dir/root-setup.sh to set the root prompt"
}

main "$@"