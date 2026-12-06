#!/usr/bin/env bash
# table.sh - table-level operations (a table = .meta + .data files).

create_table() {
    local table ncols i col type pk_choice
    local has_pk=0
    local -a names=()
    local meta_lines=()

    read -r -p "Table name: " table
    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi
    if table_exists "$table"; then
        print_error "Table '$table' already exists."
        return 1
    fi

    read -r -p "Number of columns: " ncols
    if [[ ! $ncols =~ ^[1-9][0-9]*$ ]]; then
        print_error "Number of columns must be a positive integer."
        return 1
    fi

    for (( i = 1; i <= ncols; i++ )); do
        read -r -p "Column $i name: " col
        if ! is_valid_name "$col"; then
            print_error "Invalid column name."
            return 1
        fi
        if [[ " ${names[*]} " == *" $col "* ]]; then
            print_error "Duplicate column name '$col'."
            return 1
        fi

        read -r -p "Column $i type (int/string): " type
        if [[ $type != int && $type != string ]]; then
            print_error "Type must be 'int' or 'string'."
            return 1
        fi

        pk_choice=""
        if (( has_pk == 0 )); then
            read -r -p "Is '$col' the primary key? [y/N]: " pk_choice
        fi

        if [[ $pk_choice == [Yy] ]]; then
            has_pk=1
            meta_lines+=("$col:$type:pk")
        else
            meta_lines+=("$col:$type:")
        fi
        names+=("$col")
    done

    if (( has_pk == 0 )); then
        print_error "A primary key is required."
        return 1
    fi

    printf '%s\n' "${meta_lines[@]}" > "$(table_meta "$table")"
    : > "$(table_data "$table")"
    print_success "Table '$table' created."
}

list_tables() {
    local f
    local tables=()

    for f in "$DB_ROOT/$CURRENT_DB"/*.meta; do
        [[ -f $f ]] && tables+=("$(basename "$f" .meta)")
    done

    if (( ${#tables[@]} == 0 )); then
        print_warning "No tables in '$CURRENT_DB'."
        return 0
    fi

    echo "Tables in '$CURRENT_DB':"
    printf '  - %s\n' "${tables[@]}"
}

drop_table() {
    local table confirm

    read -r -p "Table name to drop: " table

    if ! is_valid_name "$table"; then
        print_error "Inalid table name."
        return 1
    fi

    if ! table_exists "$table"; then
        print_error "Table '$table' does not exist."
        return 1
    fi


    read -r -p "Delete table '$table' and ALL its data? [y/N]: " confirm

    if [[ $confirm == [Yy] ]]; then
        if rm "$(table_meta "$table")" "$(table_data "$table")"; then
            print_success "Table '$table' dropped."
        else
            print_error "Could not drop table '$table'."
            return 1
        fi
    else
        print_warning "Drop cancelled."
    fi
}
