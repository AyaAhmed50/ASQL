#!/usr/bin/bash

#if database exist
typeset -i check;
function validate_database_exist {
    if [ -d "storage/databases/$1" ]
        then
            check=1
        else
            check=0
    fi
}

function validate_database_name {
    typeset db_name="$1"

    # Check if name is empty
    if [[ -z "$db_name" ]]; then
        echo "Error: Database name cannot be empty!"
        return 0
    fi

    # Check naming rules
    if [[ ! "$db_name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        echo "Error: Invalid database name!"
        return 0
    fi

    return 1
}
