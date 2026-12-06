#!/usr/bin/env bash
# database.sh - database-level operations (a database is a directory).

create_database() {
    local name

    read -r -p "Database name: " name

    if ! is_valid_name "$name"; then
        print_error "Invalid name. Use letters, digits, and underscores; don't start with a digit."
        return 1
    fi

    if [[ -d "$DB_ROOT/$name" ]]; then
        print_error "Database '$name' already exists."
        return 1
    fi

    if mkdir "$DB_ROOT/$name"; then
        print_success "Database '$name' created."
    else
        print_error "Could not create database '$name'."
        return 1
    fi
}

list_databases() {
    local dbs=()
    local d

    for d in "$DB_ROOT"/*/; do
        [[ -d $d ]] && dbs+=("$(basename "$d")")
    done

    if (( ${#dbs[@]} == 0 )); then
        print_warning "No databases found."
        return 0
    fi

    echo "Databases:"
    printf '  - %s\n' "${dbs[@]}"
}
