#!/usr/bin/env bash
# crud.sh - row-level operations: insert, select, update, delete.

insert_into_table() {
    local table line col type key
    local row=""

    read -r -p "Table name: " table

    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi

    if ! table_exists "$table"; then
        print_error "Table '$table' does not exists."
        return 1
    fi

    for line in $(cat "$(table_meta "$table")"); do
        col=$(echo "$line" | cut -d: -f1)
        type=$(echo "$line" | cut -d: -f2)

        read -r -p "$col ($type): " value

        if [[ -z $row ]]; then
            row="$value"
        else
            row="$row:$value"
        fi
    done

    echo "$row" >> "$(table_data "$table")"
    print_success "Row inserted."
}
