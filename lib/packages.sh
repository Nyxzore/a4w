# Packages, read from packages/**/*.txt (pacman) and packages/aur.txt (yay)

# Installs every list in packages/ except aur.txt
install_packages() {
    info "Installing required packages"
    local lists packages
    mapfile -t lists < <(find "$REPO_DIR/packages" -name '*.txt' ! -name aur.txt | sort)
    mapfile -t packages < <(read_packages "${lists[@]}")
    # Update the keyring first: an outdated one makes the upgrade fail with "unknown trust".
    # -Sy also refreshes the package databases, so the upgrade below only needs -Su.
    sudo pacman -Sy --needed archlinux-keyring || { error "Could not refresh the keyring. Run this script again later."; exit 1; }
    if ! sudo pacman -Su --needed "${packages[@]}"; then
        error "Package installation failed. Aborting."
        error "\"target not found\" means a package name is wrong: tell the maintainer."
        error "\"conflicts\" means an installed package must be replaced: run this script again and type y when asked to remove it."
        error "\"404\" errors mean a mirror is mid-update: run this script again in an hour."
        exit 1
    fi
}

# Installs yay, an AUR helper, for packages that are not in the Arch repositories.
# yay-bin is the prebuilt version: building yay itself would download the whole Go toolchain.
install_yay() {
    # Run yay rather than look for it: after a pacman upgrade an old build can stop working
    yay --version >/dev/null 2>&1 && return 0
    info "Installing yay (AUR helper)"
    local dir="$A4W_TMP/yay-bin"
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$dir" || return 1
    # Subshell, so the installer's working directory does not change
    (cd "$dir" && makepkg -si --noconfirm) || return 1
    yay --version
}

# Installs packages/aur.txt one at a time, so one failure does not stop the others
install_aur_packages() {
    local packages pkg rc=0
    mapfile -t packages < <(read_packages "$REPO_DIR/packages/aur.txt")
    for pkg in "${packages[@]}"; do
        info "Installing $pkg from the AUR"
        # PKGEXT=.pkg.tar skips compressing the package, which is slow for the IDEs and only undone again.
        # --cleanafter deletes the build files, which take several GB.
        if ! PKGEXT=.pkg.tar yay -S --needed --noconfirm --cleanafter "$pkg"; then
            error "Could not install $pkg. Run the script again later, or tell the maintainer."
            rc=1
        fi
    done
    remove_old_ide_launchers
    return $rc
}

# Earlier versions of this installer put the IDEs in ~/.local/opt. Their launchers would hide the
# ones from the AUR packages, so remove each launcher once its package is installed.
remove_old_ide_launchers() {
    local pkg name entry
    for pkg in android-studio eclipse-java-bin; do
        name=${pkg%-java-bin}
        entry="$HOME/.local/share/applications/$name.desktop"
        if pacman -Q "$pkg" >/dev/null 2>&1 && grep -qF "Exec=$HOME/.local/opt/$name/" "$entry" 2>/dev/null; then
            rm -f "$entry"
            info "$name now comes from the AUR. You can delete the old copy in ~/.local/opt/$name to free space."
        fi
    done
}
