# System-wide settings (need sudo)

setup_wireshark() {
    # only root and the wireshark group may capture packets (takes effect after logging in again)
    sudo usermod -aG wireshark "$USER"
}

setup_video_group() {
    # the brightness keys (brightnessctl) may only write the backlight for members of this group
    sudo usermod -aG video "$USER"
}

setup_bluetooth() {
    # Arch installs the Bluetooth service switched off; --now starts it without a reboot
    sudo systemctl enable --now bluetooth
}
