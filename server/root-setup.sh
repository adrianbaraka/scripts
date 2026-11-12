#!/usr/bin/env bash
set -euo pipefail

# usage: sudo ./install-root.sh
# sets the root prompt in /root/.bashrc, same on home, server and prod

if [[ $EUID -ne 0 ]]; then
    echo "error: run with sudo" >&2
    exit 1
fi

rc="/root/.bashrc"
start="# >>> root_ps1 >>>"
end="# <<< root_ps1 <<<"

touch "$rc"

# drop any previous block so rerunning updates the prompt instead of duplicating it
if grep -qF "$start" "$rc"; then
    sed -i "/^$start\$/,/^$end\$/d" "$rc"
    echo "replaced existing root_ps1 block"
fi

cat >> "$rc" <<'EOF'

# >>> root_ps1 >>>
PS1='┌──${debian_chroot:+($debian_chroot)} [\[\e[38;5;45;3m\]\t\[\e[0m\]] \[\e[91m\](\[\e[1m\]\u\[\e[22m\]@\h)\[\e[0m\]:[\[\e[91;3m\]\w\[\e[0m\]]\n└─\[\e[91m\]#\[\e[0m\] '
# <<< root_ps1 <<<
EOF

echo "root prompt written to $rc"