#!/usr/bin/env bash
# utils.sh - shared helpers used across the project.

# Colors (tput # Colors (tput keeps it portable across terminals)
readonly COLOR_RED=$(tput setaf 1)
readonly COLOR_GREEN=$(tput setaf 2)
readonly COLOR_YELLOW=$(tput setaf 3)
readonly COLOR_RESET=$(tput sgr0)

# Print messages with a consistent look.
print_success() {echo "${COLOR_GREEN}✔ $1${COLOR_RESET}";}
print_error()   { echo "${COLOR_RED}✘ $1${COLOR_RESET}" >&2; }
print_warning() { echo "${COLOR_YELLOW}! $1${COLOR_RESET}"; }

# Wait for the user before returning to a menu.
pause() {
    read -r -p "Press Enter to continue..."
}
