#!/usr/bin/env bash
# db_menu.sh - menu shown after connecting to a database.

db_menu() {
    local options=(
        "Create Table" "List Tables" "Drop Table"
        "Insert into Table" "Select From Table"
        "Delete From Table" "Update Table" "Back to Main Menu"
    )

    PS3="[$CURRENT_DB] Choose an option: "
    while true; do
        clear
        echo "===== Database: $CURRENT_DB ====="
        select choice in "${options[@]}"; do
            case $REPLY in
                1) print_warning "Create Table: not implemented yet" ;;
                2) print_warning "List Tables: not implemented yet" ;;
                3) print_warning "Drop Table: not implemented yet" ;;
                4) print_warning "Insert: not implemented yet" ;;
                5) print_warning "Select: not implemented yet" ;;
                6) print_warning "Delete: not implemented yet" ;;
                7) print_warning "Update: not implemented yet" ;;
                8) CURRENT_DB=""; return 0 ;;
                *) print_error "Invalid option: $REPLY" ;;
            esac
            pause
            break
        done
    done
}
