# System-wide settings (require sudo)

setup_wireshark() {
    # Only root and the wireshark group can capture packets. Takes effect at the next login.
    sudo usermod -aG wireshark "$USER"
}

setup_services() {
    # Arch does not enable services by default
    sudo systemctl enable --now bluetooth power-profiles-daemon
}
