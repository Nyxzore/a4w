# Shared helpers, sourced by install.sh (expects REPO_DIR and A4W_TMP to be set)

info()  { echo -e "\e[32m$*\e[0m"; }
error() { echo -e "\e[31m$*\e[0m" >&2; }

# Print every package listed in the given files, without comments or blank lines.
# Fails if a file cannot be read, or if none are given, because awk would then read from the terminal.
read_packages() {
    (($#)) || return 1
    awk '{ sub(/#.*/, "") } NF { print $1 }' "$@"
}

# Copy src to dest, keeping a .bak of dest first if it exists and differs
deploy_file() {
    local src="$1" dest="$2"
    mkdir -p "$(dirname "$dest")"
    if [[ -f "$dest" ]] && ! cmp -s "$src" "$dest"; then
        # Timestamped, so repeated runs keep every backup
        local bak="$dest.$(date +%Y-%m-%d_%H%M%S).bak"
        cp -f "$dest" "$bak" || return 1
        echo "Backed up your old $dest to $bak"
    fi
    cp -f "$src" "$dest"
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
