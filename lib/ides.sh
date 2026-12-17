# IDEs not packaged for Arch (Mobile Computing), installed into ~/.local/opt
# To update an IDE: change its version and its checksum together, take the checksum from the
# vendor's download page (not from the same mirror as the file), then test the URL still resolves.
# Versions are pinned on purpose, so everyone gets the same IDE version.

install_android_studio() {
    # see https://developer.android.com/studio/ archive for tar.gz redirects for other versions
    local version="2025.3.1.3"
    local url="https://redirector.gvt1.com/edgedl/android/studio/ide-zips/${version}/android-studio-${version}-linux.tar.gz"
    local sha256="4fe7b7ac431e3e59452b72e13792ec3af7704bd849d195ba29fbbf9c54f5a246"
    local dir="$HOME/.local/opt/android-studio"

    info "Installing Android Studio"
    [[ -d "$dir/bin" ]] && return 0
    install_tarball "Android Studio" "$url" sha256 "$sha256" &&
        write_desktop_entry android-studio "Android Studio" "$dir/bin/studio.sh" "$dir/bin/studio.svg"
}

install_eclipse() {
    local release="2026-09"
    local url="https://download.eclipse.org/technology/epp/downloads/release/${release}/R/eclipse-java-${release}-R-linux-gtk-x86_64.tar.gz"
    # sha512 of this release's tarball, from Eclipse's published .sha512 file
    local sha512="483af23506520a37e96857dbafc74e36194152b10471c558b1c2a31b34053f5f20af4a5d88509acb7cfa38bd2aff3fa7e6e45159ff827260cdf8838c46bd73a4"
    local dir="$HOME/.local/opt/eclipse"
    local icon

    info "Installing Eclipse"
    # Eclipse later moves older releases to archive.eclipse.org: use that once download.eclipse.org drops it
    curl -sfIL "$url" >/dev/null || url=${url/download.eclipse.org/archive.eclipse.org}
    if [[ ! -x "$dir/eclipse" ]]; then
        install_tarball "Eclipse" "$url" sha512 "$sha512" || return 1
    fi

    # app launchers can't show the top-level icon.xpm; the PNG sits in a versioned plugin folder
    icon=$(compgen -G "$dir/plugins/org.eclipse.platform_*/eclipse256.png" | head -1)
    write_desktop_entry eclipse "Eclipse IDE" "$dir/eclipse" "${icon:-$dir/icon.xpm}"
}
