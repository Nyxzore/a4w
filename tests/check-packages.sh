#!/bin/bash
# Checks that every name in packages/ exists in the Arch repositories, or in the AUR for aur.txt.
# Run before pushing a change to packages/: bash tests/check-packages.sh
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$REPO_DIR/lib/common.sh"
mapfile -t lists < <(find "$REPO_DIR/packages" -name '*.txt' ! -name aur.txt)
pacman -Si $(read_packages "${lists[@]}") >/dev/null || exit 1
for pkg in $(read_packages "$REPO_DIR/packages/aur.txt"); do
    curl -fsS "https://aur.archlinux.org/rpc/v5/info/$pkg" | grep -q '"resultcount":1' || { error "$pkg: not found in the AUR"; exit 1; }
done
info "All package names found"
