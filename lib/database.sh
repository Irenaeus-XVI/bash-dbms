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

drop_database() {
    local name
    local confirm

    read -r -p "Database name to drop: " name

    if ! is_valid_name "$name"; then
        print_error "Invalid name."
        return 1
    fi

    if [[ ! -d "$DB_ROOT/$name" ]]; then
        print_error "Database '$name' does not exist."
        return 1
    fi

    read -r -p "Delete '$name' and ALL its tables? This cannot be undone. [y/N]: " confirm

    if [[ $confirm == [Yy] ]]; then
        if rm -r "$DB_ROOT/$name"; then
            print_success "Database '$name' dropped."
        else
            print_error "Could not drop database '$name'."
            return 1
        fi
    else
        print_warning "Drop cancelled."
    fi
}

connect_database() {
    local name

    read -r -p "Database name to connect: " name

    if ! is_valid_name "$name"; then
        print_error "Invalid name."
        return 1
    fi

    if [[ ! -d "$DB_ROOT/$name" ]]; then
        print_error "Database '$name' does not exist."
        return 1
    fi

    CURRENT_DB="$name"
    print_success "Connected to '$name'."
    db_menu
}


