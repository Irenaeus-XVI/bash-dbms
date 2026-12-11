#!/usr/bin/env bash
# sql.sh - SQL mode: type SQL-like commands instead of using the menus.

sql_help() {
    echo "Supported commands (a trailing ; is optional):"
    echo "  SHOW DATABASES | SHOW TABLES"
    echo "  CREATE DATABASE name | DROP DATABASE name | USE name"
    echo "  CREATE TABLE t (id int pk, name string, age int)"
    echo "  DROP TABLE t"
    echo "  INSERT INTO t VALUES (1, ali, 20)"
    echo "  SELECT * FROM t [WHERE col = value]"
    echo "  UPDATE t SET col = value WHERE col = value"
    echo "  DELETE FROM t WHERE col = value"
    echo "  HELP | EXIT"
}

# sql_need_db - fails with a message if no database is selected.
sql_need_db() {
    if [[ -z $CURRENT_DB ]]; then
        print_error "No database selected. Use: USE name"
        return 1
    fi
}

# sql_need_table NAME - checks the name is valid and the table exists.
sql_need_table() {
    if ! is_valid_name "$1"; then
        print_error "Invalid table name."
        return 1
    fi
    if ! table_exists "$1"; then
        print_error "Table '$1' does not exist."
        return 1
    fi
}

# sql_col_pos TABLE COLUMN - prints the column number (empty if missing).
sql_col_pos() {
    awk -F: -v c="$2" '$1 == c { print NR }' "$(table_meta "$1")"
}

# sql_check_where TABLE WHERE COL OP VALUE - validates "WHERE col = value".
sql_check_where() {
    local table=$1 kw=$2 col=$3 op=$4 val=$5

    if [[ ${kw^^} != WHERE || $op != "=" || -z $val ]]; then
        print_error "Expected: WHERE column = value"
        return 1
    fi
    if [[ -z $(sql_col_pos "$table" "$col") ]]; then
        print_error "Column '$col' does not exist."
        return 1
    fi
}

# ---------- databases ----------

sql_show() {
    case ${1^^} in
        DATABASES) list_databases ;;
        TABLES) sql_need_db && list_tables ;;
        *) print_error "Unknown SHOW target: $1" ;;
    esac
}

sql_use() {
    if ! is_valid_name "$1" || [[ ! -d "$DB_ROOT/$1" ]]; then
        print_error "Database '$1' does not exist."
        return 1
    fi
    CURRENT_DB=$1
    print_success "Using database '$1'."
}

sql_create_database() {
    local name=$1

    if ! is_valid_name "$name"; then
        print_error "Invalid database name."
        return 1
    fi
    if [[ -d "$DB_ROOT/$name" ]]; then
        print_error "Database '$name' already exists."
        return 1
    fi
    mkdir "$DB_ROOT/$name" && print_success "Database '$name' created."
}

sql_drop_database() {
    local name=$1

    if ! is_valid_name "$name" || [[ ! -d "$DB_ROOT/$name" ]]; then
        print_error "Database '$name' does not exist."
        return 1
    fi
    rm -r "$DB_ROOT/$name" || return 1
    [[ $CURRENT_DB == "$name" ]] && CURRENT_DB=""
    print_success "Database '$name' dropped."
}

# ---------- tables ----------

# sql_create_table NAME col type [pk] col type [pk] ...
sql_create_table() {
    local table=$1
    shift
    local -a args=("$@")
    local -a names=()
    local -a meta_lines=()
    local i=0 n=${#args[@]}
    local col type key
    local has_pk=0

    sql_need_db || return 1
    if ! is_valid_name "$table"; then
        print_error "Invalid table name."
        return 1
    fi
    if table_exists "$table"; then
        print_error "Table '$table' already exists."
        return 1
    fi
    if (( n == 0 )); then
        print_error "Expected: CREATE TABLE t (col type [pk], ...)"
        return 1
    fi

    while (( i < n )); do
        col=${args[i]}
        type=${args[i+1],,}
        key=""
        i=$((i + 2))
        if [[ ${args[i]} == [Pp][Kk] ]]; then
            key=pk
            i=$((i + 1))
        fi

        if ! is_valid_name "$col"; then
            print_error "Invalid column name '$col'."
            return 1
        fi
        if [[ " ${names[*]} " == *" $col "* ]]; then
            print_error "Duplicate column name '$col'."
            return 1
        fi
        if [[ $type != int && $type != string ]]; then
            print_error "Type of '$col' must be 'int' or 'string'."
            return 1
        fi
        if [[ $key == pk ]]; then
            if (( has_pk == 1 )); then
                print_error "Only one primary key is allowed."
                return 1
            fi
            has_pk=1
        fi

        meta_lines+=("$col:$type:$key")
        names+=("$col")
    done

    if (( has_pk == 0 )); then
        print_error "A primary key is required (add 'pk' after a column)."
        return 1
    fi

    printf '%s\n' "${meta_lines[@]}" > "$(table_meta "$table")"
    : > "$(table_data "$table")"
    print_success "Table '$table' created."
}

sql_drop_table() {
    sql_need_db && sql_need_table "$1" || return 1
    rm "$(table_meta "$1")" "$(table_data "$1")" && print_success "Table '$1' dropped."
}

# ---------- rows ----------

# sql_insert TABLE VALUES v1 v2 v3 ...
sql_insert() {
    local table=$1 kw=$2
    shift 2
    local -a values=("$@")
    local line col type key value data
    local pos=0
    local row=""

    sql_need_db && sql_need_table "$table" || return 1
    if [[ ${kw^^} != VALUES ]]; then
        print_error "Expected: INSERT INTO t VALUES (v1, v2, ...)"
        return 1
    fi

    data=$(table_data "$table")

    if (( ${#values[@]} != $(wc -l < "$(table_meta "$table")") )); then
        print_error "Wrong number of values."
        return 1
    fi

    while read -r line; do
        col=$(echo "$line" | cut -d: -f1)
        type=$(echo "$line" | cut -d: -f2)
        key=$(echo "$line" | cut -d: -f3)
        value=${values[pos]}
        pos=$((pos + 1))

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
            row=$value
        else
            row="$row:$value"
        fi
    done < "$(table_meta "$table")"

    echo "$row" >> "$data"
    print_success "1 row inserted."
}

# sql_select FROM TABLE [WHERE col = value]
sql_select() {
    local from=$1 table=$2 where=$3 col=$4 op=$5 val=$6
    local pos=0

    sql_need_db && sql_need_table "$table" || return 1
    if [[ ${from^^} != FROM ]]; then
        print_error "Expected: SELECT * FROM t"
        return 1
    fi
    if [[ -n $where ]]; then
        sql_check_where "$table" "$where" "$col" "$op" "$val" || return 1
        pos=$(sql_col_pos "$table" "$col")
    fi

    awk -F: 'NR == 1 { h = $1 } NR > 1 { h = h " | " $1 } END { print h }' "$(table_meta "$table")"
    echo "----------------------------------------"
    awk -F: -v p="$pos" -v v="$val" '
        p == 0 || $p == v {
            line = $1
            for (i = 2; i <= NF; i++)
                line = line " | " $i
            print line
            n++
        }
        END { print "Rows: " n + 0 }' "$(table_data "$table")"
}

# sql_delete FROM TABLE WHERE col = value
sql_delete() {
    local from=$1 table=$2 where=$3 col=$4 op=$5 val=$6
    local pos data tmp before after

    sql_need_db && sql_need_table "$table" || return 1
    if [[ ${from^^} != FROM ]]; then
        print_error "Expected: DELETE FROM t WHERE col = value"
        return 1
    fi
    sql_check_where "$table" "$where" "$col" "$op" "$val" || return 1

    pos=$(sql_col_pos "$table" "$col")
    data=$(table_data "$table")
    tmp="$data.tmp"

    before=$(wc -l < "$data")
    awk -F: -v p="$pos" -v v="$val" '$p != v' "$data" > "$tmp" && mv "$tmp" "$data"
    after=$(wc -l < "$data")
    print_success "Deleted $((before - after)) row(s)."
}

# sql_update TABLE SET col = value WHERE wcol = wvalue
sql_update() {
    local table=$1 set=$2 col=$3 op=$4 new=$5
    local where=$6 wcol=$7 wop=$8 wval=$9
    local cpos wpos ctype ckey data tmp count meta

    sql_need_db && sql_need_table "$table" || return 1
    if [[ ${set^^} != SET || $op != "=" ]]; then
        print_error "Expected: UPDATE t SET col = value WHERE col = value"
        return 1
    fi
    sql_check_where "$table" "$where" "$wcol" "$wop" "$wval" || return 1

    cpos=$(sql_col_pos "$table" "$col")
    if [[ -z $cpos ]]; then
        print_error "Column '$col' does not exist."
        return 1
    fi
    wpos=$(sql_col_pos "$table" "$wcol")

    meta=$(table_meta "$table")
    data=$(table_data "$table")
    ctype=$(awk -F: -v n="$cpos" 'NR == n { print $2 }' "$meta")
    ckey=$(awk -F: -v n="$cpos" 'NR == n { print $3 }' "$meta")

    if ! is_valid_value "$new"; then
        print_error "Value must not be empty or contain ':'."
        return 1
    fi
    if [[ $ctype == int ]] && ! is_valid_int "$new"; then
        print_error "'$col' must be a non-negative integer."
        return 1
    fi
    if [[ $ckey == pk ]]; then
        if [[ $wpos != "$cpos" ]]; then
            print_error "To change the primary key, use WHERE on the primary key."
            return 1
        fi
        if ! is_unique_in_column "$data" "$cpos" "$new"; then
            print_error "Primary key '$new' already exists."
            return 1
        fi
    fi

    count=$(awk -F: -v p="$wpos" -v v="$wval" '$p == v { n++ } END { print n + 0 }' "$data")
    if (( count == 0 )); then
        print_warning "No rows matched."
        return 0
    fi

    tmp="$data.tmp"
    awk -F: -v OFS=: -v p="$wpos" -v v="$wval" -v c="$cpos" -v n="$new" \
        '$p == v { $c = n } { print }' "$data" > "$tmp" && mv "$tmp" "$data"
    print_success "Updated $count row(s)."
}

# ---------- parser ----------

# sql_execute LINE - runs one SQL command.
sql_execute() {
    local line=$1
    local clean
    local -a w

    # Put spaces around ( ) , ; and = so every token is a separate word.
    clean=$(echo "$line" | sed 's/[(),;]/ /g; s/=/ = /g')
    read -r -a w <<< "$clean"
    (( ${#w[@]} == 0 )) && return 0

    case "${w[0]^^} ${w[1]^^}" in
        "HELP"*) sql_help ;;
        "SHOW "*) sql_show "${w[1]}" ;;
        "USE "*) sql_use "${w[1]}" ;;
        "CREATE DATABASE") sql_create_database "${w[2]}" ;;
        "DROP DATABASE") sql_drop_database "${w[2]}" ;;
        "CREATE TABLE") sql_create_table "${w[2]}" "${w[@]:3}" ;;
        "DROP TABLE") sql_drop_table "${w[2]}" ;;
        "INSERT INTO") sql_insert "${w[2]}" "${w[3]}" "${w[@]:4}" ;;
        "SELECT *") sql_select "${w[2]}" "${w[3]}" "${w[4]}" "${w[5]}" "${w[6]}" "${w[7]}" ;;
        "DELETE FROM") sql_delete "${w[1]}" "${w[2]}" "${w[3]}" "${w[4]}" "${w[5]}" "${w[6]}" ;;
        "UPDATE "*) sql_update "${w[1]}" "${w[2]}" "${w[3]}" "${w[4]}" "${w[5]}" "${w[6]}" "${w[7]}" "${w[8]}" "${w[9]}" ;;
        *) print_error "Unknown command: $line" ;;
    esac
}

sql_mode() {
    local line

    echo "SQL mode. Type 'help' for commands, 'exit' to leave."
    while true; do
        read -r -p "sql[${CURRENT_DB:-none}]> " line || break
        line=${line%;}

        case ${line^^} in
            EXIT|QUIT) break ;;
        esac

        sql_execute "$line"
    done
    CURRENT_DB=""
}
