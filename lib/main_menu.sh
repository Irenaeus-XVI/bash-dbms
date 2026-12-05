#!/usr/bin/env bash
# main_menu.sh - the top-level menu shown at startup.

main_menu() {
    local options=("Create Database" "List Databases" "Connect To Database" "Drop Database" "Exit")

    PS3="Choose an option: "
    while true; do
        clear
        echo "===== Bash DBMS ====="
        select choice in "${options[@]}"; do
            case $REPLY in
                1) print_warning "Create Database: not implemented yet" ;;
                2) print_warning "List Databases: not implemented yet" ;;
                3) print_warning "Connect To Database: not implemented yet" ;;
                4) print_warning "Drop Database: not implemented yet" ;;
                5) echo "Goodbye!"; return 0 ;;
                *) print_error "Invalid option: $REPLY" ;;
            esac
            pause
            break
        done
    done
}

