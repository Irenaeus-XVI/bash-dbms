#!/usr/bin/env bash
# crud.sh - row-level operations: insert, select, update, delete.

insert_into_table() {
    local table line col type key value data
    local pos=0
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

    data=$(table_data "$table")

    for line in $(cat "$(table_meta "$table")"); do
        pos=$((pos + 1))
        col=$(echo "$line" | cut -d: -f1)
        type=$(echo "$line" | cut -d: -f2)
        key=$(echo "$line" | cut -d: -f3)

        read -r -p "$col ($type): " value


        if ! is_valid_value "$value"; then
            print_error "Value must not be empty or contain ':'."
            return 1
        fi


        if [[ $type == int ]] && ! is_valid_int "$value"; then
            print_error "'$col' must be a non-negative integer."
            return 1
        fi

        if [[ $key == pk ]] && ! is_unique_in_column "$data" "$pos" "$value"; then
            print_error "Primary key '$value' already exists."
            return 1
        fi



        if [[ -z $row ]]; then
            row="$value"
        else
            row="$row:$value"
        fi
    done

    echo "$row" >> "$(table_data "$table")"
    print_success "Row inserted."
}


select_from_table() {

    local table meta data


    read -r -p "Table name: " table


    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi

    if ! table_exists "$table"; then
        print_error "Table '$table' does not exist."
        return 1
    fi

    meta=$(table_meta "$table")
    data=$(table_data "$table")


    awk -F: '{
        if (NR > 1)
            header = header " | " 
            header = header $1
    }
    END { print header }' "$meta"

    echo "----------------------------------------"


    awk -F: '{
        line = $1
        for (i = 2; i <=NF; i++)
            line = line " | " $i
        print line 

    }' "$data"

    print_success "Number of rows: $(wc -l < "$data")"
}


delete_from_table() {
    local table value pos data tmp

    read -r -p "Table name: " table

    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi
    if ! table_exists "$table"; then
        print_error "Table '$table' does not exist."
        return 1
    fi

    read -r -p "Primary key value to delete: " value

    if ! is_valid_value "$value"; then
        print_error "Value must not be empty or contain ':'."
        return 1
    fi

    pos=$(pk_position "$table")
    data=$(table_data "$table")

    if is_unique_in_column "$data" "$pos" "$value"; then
        print_error "No row with primary key '$value'."
        return 1
    fi

    tmp="$data.tmp"
    awk -F: -v p="$pos" -v v="$value" '$p != v' "$data" > "$tmp" && mv "$tmp" "$data"
    print_success "Row deleted."
}

update_table() {
    local table value col new pos cpos ctype ckey data tmp

    read -r -p "Table name: " table

    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi

    if ! table_exists "$table"; then
        print_error "Table '$table' does not exist."
        return 1
    fi

    read -r -p "Enter primary key value of the row: " value

    pos=$(pk_position "$table")
    data=$(table_data "$table")

    if ! is_valid_value "$value" || is_unique_in_column "$data" "$pos" "$value"; then
        print_error "No row with primary key '$value'."
        return 1
    fi

    read -r -p "Enter column name to update: " col

    cpos=$(awk -F: -v c="$col" '$1 == c { print NR }' "$(table_meta "$table")")

    if [[ -z $cpos ]]; then
        print_error "Column '$col' does not exist."
        return 1
    fi

    ctype=$(awk -F: -v cline="$cpos" 'cline == NR { print $2 }' "$(table_meta "$table")")
    ckey=$(awk -F: -v cline="$cpos" 'cline == NR { print $3 }' "$(table_meta "$table")")

    read -r -p "Enter new value: " new

    if ! is_valid_value "$new"; then
        print_error "Value must not be empty or contain ':'."
        return 1
    fi

    if [[ $ctype == int ]] && ! is_valid_int "$new"; then
        print_error "'$col' must be a non-negative integer."
        return 1
    fi

    if [[ $ckey == pk && $new != "$value" ]] && ! is_unique_in_column "$data" "$cpos" "$new"; then
        print_error "Primary key '$new' already exists."
        return 1
    fi

    tmp="$data.tmp"

    awk -F: -v OFS=: -v p="$pos" -v v="$value" -v c="$cpos" -v n="$new" \
        '$p == v { $c = n } { print }' "$data" > "$tmp" && mv "$tmp" "$data"
    print_success "Row updated."
}
