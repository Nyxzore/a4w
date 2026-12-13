#!/bin/bash
# install script for students setting up arch for wits
# The steps live in lib/; this file only runs them in order.

if [[ $EUID -eq 0 ]]; then
    echo "This script must not be run as root"
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Downloads and unpacking happen here, next to where the IDEs end up: not /tmp, which on Arch
# lives in RAM and is too small for Android Studio. Same disk also makes the final mv instant.
mkdir -p "$HOME/.local/opt"
A4W_TMP="$(mktemp -d -p "$HOME/.local/opt" .a4w-tmp.XXXXXX)"
trap 'rm -rf "$A4W_TMP"' EXIT

# append, so a re-run keeps the error from the run before it
LOG_FILE="$HOME/wits-install.txt"
exec > >(tee -a "$LOG_FILE") 2>&1
echo "===== a4w install, $(date) ====="

for lib in "$REPO_DIR"/lib/*.sh; do
    # shellcheck source=/dev/null
    source "$lib"
done

# ask for the password before the long steps start
sudo -v || { error "You need sudo rights to run this. Ask your admin or see the README."; exit 1; }
info "This takes 30 minutes to an hour or more and downloads several GB. Stay nearby: you will be asked some Y/n questions (press Enter)."

failed=()
install_packages          # lib/packages.sh (exits if pacman fails)
check_hyprland_version    # lib/packages.sh
setup_wireshark           # lib/system.sh
setup_video_group         # lib/system.sh (brightness keys)
setup_bluetooth

deploy_dotfiles           # lib/desktop.sh
setup_autostart
setup_shell
install_about

setup_postgres || failed+=("PostgreSQL")           # lib/postgres.sh

install_android_studio || failed+=("Android Studio") # lib/ides.sh
install_eclipse || failed+=("Eclipse")

if ((${#failed[@]})); then
    error "Finished with problems: ${failed[*]}. Run bash install.sh again. Log: $LOG_FILE"
    exit 1
fi
info "Welcome to Computer Science! Reboot now (see the README, \"After install\")."
