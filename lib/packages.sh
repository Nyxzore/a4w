# Packages, read from packages/**/*.txt (pacman) and packages/aur.txt (yay)

# Puts the official Johannesburg mirror first; the existing mirrors stay below it as fallbacks.
# The backup also marks this step as done, so later runs keep any changes the user makes to the list.
set_mirror() {
    local list=/etc/pacman.d/mirrorlist
    [[ -e "$list.a4w-backup" ]] && return 0
    info "Using the Johannesburg mirror for downloads"
    sudo sed -i.a4w-backup '1i Server = https://johannesburg.mirror.pkgbuild.com/$repo/os/$arch' "$list"
}

# Installs every list in packages/ except aur.txt
install_packages() {
    info "Installing required packages"
    local lists packages
    mapfile -t lists < <(find "$REPO_DIR/packages" -name '*.txt' ! -name aur.txt | sort)
    mapfile -t packages < <(read_packages "${lists[@]}")
    # mapfile hides a failure of read_packages; $! is its process ID
    wait "$!" || { error "Could not read the package lists in $REPO_DIR/packages. Download the installer again."; exit 1; }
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
# yay-bin is the prebuilt version and does not require the Go toolchain.
install_yay() {
    # Running yay also detects a build broken by a pacman upgrade
    yay --version >/dev/null 2>&1 && return 0
    info "Installing yay (AUR helper)"
    local dir="$A4W_TMP/yay-bin"
    git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$dir" || return 1
    # Subshell keeps the installer's working directory unchanged
    (cd "$dir" && PKGDEST="$dir" makepkg) || return 1
    # Installed with sudo directly because makepkg -i ignores cached sudo credentials.
    # The pattern excludes the yay-bin-debug package.
    sudo pacman -U --noconfirm "$dir"/yay-bin-[0-9]*.pkg.tar* || return 1
    yay --version
}

# Downloads the sources of packages/aur.txt into yay's cache, where install_aur_packages reuses them.
# Runs in the background during the other steps: --verifysource needs neither sudo nor the pacman lock.
fetch_aur_sources() {
    local packages pkg dir
    mapfile -t packages < <(read_packages "$REPO_DIR/packages/aur.txt")
    for pkg in "${packages[@]}"; do
        pacman -Q "$pkg" >/dev/null 2>&1 && continue
        dir="${XDG_CACHE_HOME:-$HOME/.cache}/yay/$pkg"
        {
            [[ -d "$dir/.git" ]] || git clone "https://aur.archlinux.org/$pkg.git" "$dir"
            cd "$dir" && git pull --ff-only && makepkg --verifysource
        } &
    done
    wait
}

# Shows the amount downloaded until fetch_aur_sources ends. Failed downloads are retried by yay.
wait_for_aur_sources() {
    kill -0 "$1" 2>/dev/null || return 0
    info "Waiting for the Android Studio and Eclipse downloads"
    while kill -0 "$1" 2>/dev/null; do
        printf '\r%s downloaded ' "$(du -sh "${XDG_CACHE_HOME:-$HOME/.cache}/yay" 2>/dev/null | cut -f1)"
        sleep 2
    done
    echo
}

# Installs each package in packages/aur.txt separately, so one failure does not stop the others
install_aur_packages() {
    local packages pkg rc=0
    mapfile -t packages < <(read_packages "$REPO_DIR/packages/aur.txt")
    wait "$!" || { error "Could not read $REPO_DIR/packages/aur.txt. Download the installer again."; return 1; }
    for pkg in "${packages[@]}"; do
        info "Installing $pkg from the AUR"
        # PKGEXT=.pkg.tar disables package compression, which is slow for large packages.
        # The --answer options skip yay's build menus.
        # yay exits 0 when the package does not exist, so pacman -Q checks that it was installed.
        if ! PKGEXT=.pkg.tar yay -S --needed --noconfirm --answerclean None --answerdiff None "$pkg" ||
            ! pacman -Q "$pkg" >/dev/null; then
            error "Could not install $pkg. Run the script again later, or tell the maintainer."
            rc=1
            continue
        fi
        # The sources and built packages use several GB and are not needed once installed.
        # After a failure they are kept, so the next run does not download them again.
        rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/yay/${pkg:?}"
    done
    remove_old_ide_launchers
    return $rc
}

# Removes launchers created by v1.0, which installed the IDEs in ~/.local/opt. They take precedence
# over the launchers from the AUR packages.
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
