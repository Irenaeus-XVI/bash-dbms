#!/usr/bin/env bash
# utils.sh - shared helpers used across the project.

# Colors (tput keeps it portable across terminals)
readonly COLOR_RED=$(tput setaf 1)
readonly COLOR_GREEN=$(tput setaf 2)
readonly COLOR_YELLOW=$(tput setaf 3)
readonly COLOR_RESET=$(tput sgr0)

# Print messages with a consistent look.
print_success() { echo "${COLOR_GREEN}✔ $1${COLOR_RESET}"; }
print_error()   { echo "${COLOR_RED}✘ $1${COLOR_RESET}" >&2; }
print_warning() { echo "${COLOR_YELLOW}! $1${COLOR_RESET}"; }

# Wait for the user before returning to a menu.
pause() {
    read -r -p "Press Enter to continue..."
}

# Path helpers for the currently connected database.
table_meta() { echo "$DB_ROOT/$CURRENT_DB/$1.meta"; }
table_data() { echo "$DB_ROOT/$CURRENT_DB/$1.data"; }

# table_exists NAME - succeeds if the table's meta file exists.
table_exists() { [[ -f "$(table_meta "$1")" ]]; }

# pk_position TABLE - prints the column number of the primary key.
pk_position() {
    awk -F: '$3 == "pk" { print NR }' "$(table_meta "$1")"
}
