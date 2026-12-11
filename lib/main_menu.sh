#!/usr/bin/env bash
# main_menu.sh - the top-level menu shown at startup.

main_menu() {
    local options=("Create Database" "List Databases" "Connect To Database" "Drop Database" "SQL Mode" "Exit")

    PS3="Choose an option: "
    while true; do
        clear
        echo "===== Bash DBMS ====="
        select choice in "${options[@]}"; do
            case $REPLY in
                1) create_database ;;
                2) list_databases ;;
                3) connect_database ;;
                4) drop_database ;;
                5) sql_mode ;;
                6) echo "Goodbye!"; return 0 ;;
                *) print_error "Invalid option: $REPLY" ;;
            esac
            pause
            break
        done
    done
}
