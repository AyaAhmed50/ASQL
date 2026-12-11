#!/usr/bin/bash
typeset -i check_table;
# furnction validate_table_name{

# }
function validate_table_not_exists {
    if [ -d "storage/databases/$1/$2" ] && validate_table_name "$2"
    then
        check_table=1;
    else
        check_table=0
    fi
}


function validate_table_name  {
    typeset t_name="$1"

    # Check if name is empty
    if [[ -z "$t_name" ]]; then
        echo "Error: Table name cannot be empty!"
        return 1
    fi

    # Check naming rules
    if [[ ! "$t_name" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
        echo "Error: Invalid table name!"
        return 1
    fi

    return 0
}