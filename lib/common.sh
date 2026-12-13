# Shared helpers, sourced by install.sh (expects REPO_DIR and A4W_TMP to be set)

info()  { echo -e "\e[32m$*\e[0m"; }
error() { echo -e "\e[31m$*\e[0m"; }

# Print every package listed in the given files, without comments or blank lines
read_packages() {
    sed 's/#.*//' "$@" | awk 'NF { print $1 }'
}

# Copy src to dest, keeping a .bak of dest first if it exists and differs
deploy_file() {
    local src="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    if [[ -f "$dest" ]] && ! cmp -s "$src" "$dest"; then
        # dated, so a second re-run does not overwrite the first backup
        local bak="$dest.$(date +%Y-%m-%d_%H%M%S).bak"
        cp -f "$dest" "$bak"
        echo "Backed up your old $dest to $bak"
    fi
    cp -f "$src" "$dest"
}

# install_tarball <label> <url> <sha256|sha512> <expected hash>
# Downloads, verifies and extracts a .tar.gz into ~/.local/opt
install_tarball() {
    local label="$1" url="$2" algo="$3" hash="$4"
    local file code
    file="$A4W_TMP/$(basename "$url")"

    # Report the HTTP code: a retired version (404) never recovers, a busy server (503, 429) does
    code=$(curl --retry 3 --retry-delay 3 -sSLo "$file" -w '%{http_code}' "$url") || code=000
    if [[ $code != 2* ]]; then
        rm -f "$file"
        case $code in
            404) error "$label: HTTP 404. The version in lib/ides.sh may be retired: tell the maintainer." ;;
            503|429) error "$label: HTTP $code, the server is busy. Run the script again later to retry." ;;
            *) error "$label download failed (HTTP $code). Run the script again later, or tell the maintainer." ;;
        esac
        return 1
    fi
    if [[ -z "$hash" ]]; then
        error "$label: no checksum set, refusing to install an unchecked download"
        rm -f "$file"
        return 1
    fi
    if ! echo "$hash  $file" | "${algo}sum" -c -; then
        error "$label $algo mismatch"
        rm -f "$file"
        return 1
    fi
    echo "$algo match, setting up $label"
    # Unpack in the temp folder, then move into place in one step: an interrupted unpack
    # must not leave a half-finished folder that later runs mistake for a finished install
    local unpacked="$A4W_TMP/unpacked"
    rm -rf "$unpacked" && mkdir -p "$unpacked" "$HOME/.local/opt"
    tar -xzf "$file" -C "$unpacked" && rm -f "$file" || return 1
    local dir
    for dir in "$unpacked"/*; do
        rm -rf "$HOME/.local/opt/${dir##*/}" # leftover of an earlier interrupted install
        mv "$dir" "$HOME/.local/opt/"
    done
}

# write_desktop_entry <id> <name> <exec command> <icon> [categories]
write_desktop_entry() {
    mkdir -p "$HOME/.local/share/applications"
    cat << EOF > "$HOME/.local/share/applications/$1.desktop"
[Desktop Entry]
Type=Application
Name=$2
Exec=$3
Icon=$4
Terminal=false
Categories=${5:-Development;IDE;}
EOF
}
