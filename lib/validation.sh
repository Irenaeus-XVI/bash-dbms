#!/usr/bin/env bash
# validation.sh - input validation helpers.

# is_valid_name NAME
# Succeeds if NAME is a safe identifier: starts with a letter or underscore,
# followed by letters, digits or underscores.
is_valid_name() {
    local name=$1
    [[ $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
}

# is_valid_int VALUE - succeeds if VALUE is an integer.
is_valid_int() {
    [[ $1 =~ ^[0-9]+$ ]]
}

# is_valid_value VALUE - succeeds if VALUE is safe to store:
# not empty and without the ':' field separator.

is_valid_value() {
    [[ -n $1 && $1 != *:* ]]
}
