#!/bin/bash
# Arch for Wits installer: runs the steps defined in lib/ in order.
# Exit codes: 0 success, 1 a step failed, 129 terminal closed, 130 Ctrl+C, 143 terminated.

if [[ $EUID -eq 0 ]]; then
    echo "This script must not be run as root" >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
A4W_TMP="$(mktemp -d)" || { echo "Could not create a temporary folder. Is the disk full?" >&2; exit 1; }

cleanup() {
    # pkill -P also stops the sudo loop's sleep process
    [[ -n $sudo_pid ]] && { pkill -P "$sudo_pid"; kill "$sudo_pid" 2>/dev/null; }
    # The negative PID stops fetch_aur_sources with all its child processes
    [[ -n $fetch_pid ]] && kill -- "-$fetch_pid" 2>/dev/null
    rm -rf "$A4W_TMP"
}
trap cleanup EXIT
# bash ignores Ctrl+C if the running command handles it and exits normally, so exit explicitly
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

for lib in "$REPO_DIR"/lib/*.sh; do
    # shellcheck source=/dev/null
    source "$lib" || { echo "Could not load $lib. Download the installer again." >&2; exit 1; }
done

# Request sudo access before the long-running steps
sudo -v || { error "You need sudo rights to run this. Ask your admin or see the README."; exit 1; }
info "This takes 30 minutes to an hour or more and downloads several GB. Stay nearby: you will be asked some questions. Press Enter to accept the default, but type y if it asks to remove a conflicting package."
# Leave time to read the message before pacman output begins
printf 'Installing in '
for n in 5 4 3 2 1; do printf '%s.. ' "$n"; sleep 1; done
echo

failed=()

# Refresh the cached sudo credentials every minute to avoid repeated password prompts
while sleep 60 && kill -0 "$$"; do sudo -n -v; done >/dev/null 2>&1 & sudo_pid=$!

# setsid gives the background job its own process group, which cleanup uses to stop it
export REPO_DIR
export -f read_packages fetch_aur_sources
setsid bash -c fetch_aur_sources >"$A4W_TMP/aur-fetch.log" 2>&1 & fetch_pid=$!

set_mirror        || failed+=("Johannesburg mirror")  # lib/packages.sh
install_packages          # lib/packages.sh (exits if pacman fails)
install_yay       || failed+=("yay")                # lib/packages.sh
setup_wireshark   || failed+=("Wireshark group")    # lib/system.sh
setup_services    || failed+=("Bluetooth or power profiles")  # lib/system.sh

deploy_dotfiles || failed+=("desktop config")      # lib/desktop.sh
setup_folders   || failed+=("folders")             # lib/desktop.sh (Documents, Downloads, Pictures in Luciole's sidebar)
setup_autostart || failed+=("desktop autostart")   # lib/desktop.sh
setup_shell     || failed+=("prompt")              # lib/desktop.sh
install_about   || failed+=("About entry")         # lib/desktop.sh

setup_postgres  || failed+=("PostgreSQL")          # lib/postgres.sh

# Runs last because the IDEs are large and no other step depends on them
wait_for_aur_sources "$fetch_pid"
install_aur_packages || failed+=("AUR packages (Android Studio or Eclipse)")  # lib/packages.sh

if ((${#failed[@]})); then
    error "Finished with problems: ${failed[*]}. Run bash install.sh again, and send a photo of the red lines above if it keeps failing."
    exit 1
fi
info "Welcome to Computer Science! Type reboot, then log in and the desktop will start by itself."
