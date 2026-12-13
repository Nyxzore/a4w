# PostgreSQL (Database Fundamentals): https://wiki.archlinux.org/title/PostgreSQL

setup_postgres() {
    info "Setting up pgsql"
    if sudo test ! -f /var/lib/postgres/data/PG_VERSION; then
        sudo -iu postgres initdb --locale=C.UTF-8 -E UTF8 -D /var/lib/postgres/data --data-checksums --auth-local=peer --auth-host=scram-sha-256
    fi
    sudo systemctl enable --now postgresql
    # on a re-run the user and database already exist: only that error is ignored
    local out
    if ! out=$(sudo -iu postgres createuser -s "$USER" 2>&1) && [[ $out != *"already exists"* ]]; then
        error "Could not create the PostgreSQL user: $out"
        return 1
    fi
    if ! out=$(sudo -iu postgres createdb -O "$USER" "$USER" 2>&1) && [[ $out != *"already exists"* ]]; then
        error "Could not create the PostgreSQL database: $out"
        return 1
    fi
}
