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
# a power cut skips the cleanup trap below: remove what earlier runs left behind
rm -rf "$HOME/.local/opt"/.a4w-tmp.*
A4W_TMP="$(mktemp -d -p "$HOME/.local/opt" .a4w-tmp.XXXXXX)"
trap 'rm -rf "$A4W_TMP"' EXIT

for lib in "$REPO_DIR"/lib/*.sh; do
    # shellcheck source=/dev/null
    source "$lib"
done

# ask for the password before the long steps start
sudo -v || { error "You need sudo rights to run this. Ask your admin or see the README."; exit 1; }
info "This takes 30 minutes to an hour or more and downloads several GB. Stay nearby: you will be asked some Y/n questions (press Enter)."

failed=()

# The IDE installs don't depend on pacman, so they run in the background while the packages install.
# Each one writes its output to a temporary file, printed when it finishes. Stopped if the script exits early.
ide_logs="$A4W_TMP/ide-logs"
mkdir -p "$ide_logs"
install_android_studio >"$ide_logs/android-studio.log" 2>&1 & as_pid=$!
install_eclipse >"$ide_logs/eclipse.log" 2>&1 & eclipse_pid=$!
# pkill -P stops their curl and tar too: kill alone stops only the subshells
trap 'pkill -P "$as_pid"; pkill -P "$eclipse_pid"; kill "$as_pid" "$eclipse_pid" 2>/dev/null; rm -rf "$A4W_TMP"' EXIT

enable_parallel_downloads # lib/packages.sh
install_packages          # lib/packages.sh (exits if pacman fails)
setup_wireshark   || failed+=("Wireshark group")    # lib/system.sh
setup_video_group || failed+=("brightness keys")    # lib/system.sh
setup_bluetooth   || failed+=("Bluetooth")          # lib/system.sh

deploy_dotfiles || failed+=("desktop config")      # lib/desktop.sh
setup_folders   || failed+=("folders")             # lib/desktop.sh (Documents, Downloads, Pictures in Luciole's sidebar)
setup_autostart || failed+=("desktop autostart")   # lib/desktop.sh
setup_shell     || failed+=("prompt")              # lib/desktop.sh
install_about   || failed+=("About entry")         # lib/desktop.sh

setup_postgres  || failed+=("PostgreSQL")          # lib/postgres.sh

wait "$as_pid" || failed+=("Android Studio")  # lib/ides.sh, started in the background above
cat "$ide_logs/android-studio.log"
wait "$eclipse_pid" || failed+=("Eclipse")
cat "$ide_logs/eclipse.log"

if ((${#failed[@]})); then
    error "Finished with problems: ${failed[*]}. Run bash install.sh again, and send a photo of the red lines above if it keeps failing."
    exit 1
fi
# cached IDE downloads are only needed to retry a failed run: remove them after success
rm -rf "$HOME/.cache/a4w"
info "Welcome to Computer Science! Reboot now (see the README, \"After install\")."
