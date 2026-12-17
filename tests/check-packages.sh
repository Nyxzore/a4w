#!/bin/bash
# Fails if any name in packages/ is not in the Arch repos (what makes pacman stop with "target not found").
# Run before pushing a change to packages/: bash tests/check-packages.sh
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$REPO_DIR/lib/common.sh"
mapfile -t lists < <(find "$REPO_DIR/packages" -name '*.txt')
pacman -Si $(read_packages "${lists[@]}") >/dev/null && info "All package names found"
