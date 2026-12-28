# Hyprland desktop: config files, wallpapers, autostart, folders and shell prompt.
# Wallpaper, colour, lock screen and idle settings are in config/noctalia/config.toml.

deploy_dotfiles() {
    # config/ mirrors ~/.config: each file is copied to the same relative path
    info "Copying config files"
    local src rc=0
    while IFS= read -r -d '' src; do
        deploy_file "$src" "$HOME/.config/${src#"$REPO_DIR/config/"}" || rc=1
    done < <(find "$REPO_DIR/config" -type f -print0)
    # The loop hides a failure of find; $! is its process ID
    wait "$!" || rc=1

    # Folder used by Noctalia's wallpaper picker (SUPER+W), set in config/noctalia/config.toml
    mkdir -p "$HOME/Pictures/wallpapers"
    cp "$REPO_DIR"/assets/wallpapers/*.jpg "$HOME/Pictures/wallpapers/" || rc=1
    return $rc
}

setup_autostart() {
    # There is no graphical login screen: logging in on tty1 starts Hyprland. The other consoles
    # (Ctrl+Alt+F2 and up) remain text logins for recovery.
    # Arch's default .bash_profile is used if none exists, because it loads ~/.bashrc.
    [[ -f "$HOME/.bash_profile" ]] || cp /etc/skel/.bash_profile "$HOME/.bash_profile" || return 1
    # Migrate installs from before uwsm was used
    sed -i 's/exec start-hyprland$/exec uwsm start hyprland.desktop/' "$HOME/.bash_profile" || return 1
    # uwsm runs Hyprland in a systemd session, which gives portals and screen sharing the correct environment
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
    # App launcher entry that shows the disclaimer and credits in a terminal
    install -Dm644 "$REPO_DIR/CREDITS.md" "$HOME/.local/share/a4w/CREDITS.md" || return 1
    install -Dm644 "$REPO_DIR/assets/a4w.svg" "$HOME/.local/share/a4w/a4w.svg" || return 1
    write_desktop_entry a4w-about "About Arch for Wits" \
        "kitty --title \"About Arch for Wits\" less $HOME/.local/share/a4w/CREDITS.md" \
        "$HOME/.local/share/a4w/a4w.svg" "Utility;"
}

setup_folders() {
    # Standard folders, added to Luciole's sidebar through the GTK bookmarks file
    mkdir -p "$HOME/Documents" "$HOME/Downloads" "$HOME/Pictures/wallpapers" || return 1
    local bm="$HOME/.config/gtk-3.0/bookmarks" dir
    mkdir -p "$(dirname "$bm")" && touch "$bm" || return 1
    for dir in Documents Downloads Pictures; do
        grep -qxF "file://$HOME/$dir" "$bm" || echo "file://$HOME/$dir" >> "$bm" || return 1
    done
}

setup_shell() {
    # The prompt and fastfetch setup is in ~/.config/a4w/bashrc, copied by deploy_dotfiles
    if ! grep -q 'a4w/bashrc\|arch4wits/bashrc' "$HOME/.bashrc" 2>/dev/null; then
        printf '\n# Arch for Wits: prompt and fastfetch\n[[ -f ~/.config/a4w/bashrc ]] && . ~/.config/a4w/bashrc\n' >> "$HOME/.bashrc"
    fi
}
