#!/usr/bin/env bash
# validation.sh - input validation helpers.

# is_valid_name NAME
# Succeeds if NAME is a safe identifier: starts with a letter or underscore,
# followed by letters, digits or underscores.
is_valid_name() {
    local name=$1
    [[ $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]
}
