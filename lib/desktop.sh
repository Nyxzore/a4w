# Hyprland desktop: dotfiles and the wallpapers
# Wallpaper, colours, lock screen and idle: config/noctalia/config.toml

deploy_dotfiles() {
    # config/ mirrors ~/.config: every file in it is copied to the same place there
    info "Copying config files"
    local src rc=0
    while IFS= read -r -d '' src; do
        deploy_file "$src" "$HOME/.config/${src#"$REPO_DIR/config/"}" || rc=1
    done < <(find "$REPO_DIR/config" -type f -print0)

    # the folder Noctalia's wallpaper picker (ALT+W) shows (see config/noctalia/config.toml)
    mkdir -p "$HOME/Pictures/wallpapers"
    cp "$REPO_DIR"/assets/wallpapers/*.jpg "$HOME/Pictures/wallpapers/" || rc=1
    return $rc
}

setup_autostart() {
    # No login screen is installed: logging in on the first text console (tty1) starts Hyprland.
    # Other consoles (Ctrl+Alt+F2...) stay plain text logins, to fix things if Hyprland won't start.
    # Start from Arch's default file if there is none, so ~/.bashrc still gets loaded
    [[ -f "$HOME/.bash_profile" ]] || cp /etc/skel/.bash_profile "$HOME/.bash_profile"
    # older installs start Hyprland without uwsm: switch that line over on re-runs
    sed -i 's/exec start-hyprland$/exec uwsm start hyprland.desktop/' "$HOME/.bash_profile"
    # uwsm starts Hyprland inside a systemd session, so portals and screen sharing get the right environment
    if ! grep -q 'exec uwsm start hyprland.desktop' "$HOME/.bash_profile"; then
        cat << 'EOF' >> "$HOME/.bash_profile"

# a4w: start the desktop after logging in on the first console
if [[ -z $WAYLAND_DISPLAY && $(tty) == /dev/tty1 ]]; then
    exec uwsm start hyprland.desktop
fi
EOF
    fi
}

install_about() {
    # "About Arch for Wits" in the app launcher: the disclaimer and credits, opened in a terminal
    install -Dm644 "$REPO_DIR/CREDITS.md" "$HOME/.local/share/a4w/CREDITS.md"
    write_desktop_entry a4w-about "About Arch for Wits" \
        "kitty --title \"About Arch for Wits\" less $HOME/.local/share/a4w/CREDITS.md" \
        help-about "Utility;"
}

setup_folders() {
    # the usual folders, also listed in Luciole's sidebar (GTK's bookmark file, read by Luciole)
    mkdir -p "$HOME/Documents" "$HOME/Downloads" "$HOME/Pictures/wallpapers"
    local bm="$HOME/.config/gtk-3.0/bookmarks" dir
    mkdir -p "$(dirname "$bm")"
    touch "$bm"
    for dir in Documents Downloads Pictures; do
        grep -qxF "file://$HOME/$dir" "$bm" || echo "file://$HOME/$dir" >> "$bm"
    done
}

setup_shell() {
    # prompt and fastfetch live in ~/.config/a4w/bashrc (copied by deploy_dotfiles)
    if ! grep -q 'a4w/bashrc\|arch4wits/bashrc' "$HOME/.bashrc" 2>/dev/null; then
        printf '\n# Arch for Wits: prompt and fastfetch\n[[ -f ~/.config/a4w/bashrc ]] && . ~/.config/a4w/bashrc\n' >> "$HOME/.bashrc"
    fi
}
