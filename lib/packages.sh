# Pacman packages, read from packages/**/*.txt

# pacman fetches one package at a time unless this is on; Arch's default pacman.conf has it commented out
enable_parallel_downloads() {
    local conf=/etc/pacman.conf
    if sudo grep -q '^#ParallelDownloads' "$conf"; then
        sudo cp -n "$conf" "$conf.a4w.bak"
        sudo sed -i 's/^#ParallelDownloads.*/ParallelDownloads = 5/' "$conf"
    fi
}

# Every list in packages/ is installed for everyone
install_packages() {
    info "Installing required packages"
    local lists packages
    mapfile -t lists < <(find "$REPO_DIR/packages" -name '*.txt' | sort)
    mapfile -t packages < <(read_packages "${lists[@]}")
    # an older install image has a stale keyring: refresh it first, or the upgrade fails with "unknown trust"
    # the -Sy above already refreshes the package list, so the upgrade below uses only -Su
    sudo pacman -Sy --needed archlinux-keyring || { error "Could not refresh the keyring. Run this script again later."; exit 1; }
    if ! sudo pacman -Su --needed "${packages[@]}"; then
        error "Package installation failed. Aborting."
        error "\"target not found\" means a package name is wrong: tell the maintainer."
        error "\"404\" errors mean a mirror is mid-update: run this script again in an hour."
        exit 1
    fi
}
