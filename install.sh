#!/bin/bash
# Arch for Wits installer: runs the steps defined in lib/ in order.

if [[ $EUID -eq 0 ]]; then
    echo "This script must not be run as root"
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
A4W_TMP="$(mktemp -d)"
trap 'rm -rf "$A4W_TMP"' EXIT

for lib in "$REPO_DIR"/lib/*.sh; do
    # shellcheck source=/dev/null
    source "$lib"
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
# pkill -P also stops the loop's sleep process
# The negative PID stops fetch_aur_sources with all its child processes
trap 'pkill -P "$sudo_pid"; kill "$sudo_pid" 2>/dev/null; kill -- "-$fetch_pid" 2>/dev/null; rm -rf "$A4W_TMP"' EXIT

# setsid gives the background job its own process group, which the EXIT trap uses to stop it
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
