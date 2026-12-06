#!/usr/bin/bash
source validation/validate_table.sh

# Usage: apply_condition <table_name>
# Sets the global variable: filtered_data
function apply_condition {
    typeset table_name=$1
    typeset data_file="storage/databases/$dbname/$table_name/data.txt"

    read -p "Do you want to add a condition? (y/n): " ans

    # No condition: return all rows
    if [[ ! "$ans" =~ ^[Yy]$ ]]
    then
        filtered_data=$(cat "$data_file")
        return 0
    fi

    # Column to filter on
    read -p "Enter the column name for the condition: " cond_col
    validate_column_exists $table_name $cond_col
    typeset -i cond_col_n=$?
    if [ $cond_col_n -eq 0 ]
    then
        echo "Column doesn't exist"
        return 1
    fi

    # Operator
    read -p "Enter operator (=, !=, >, <, >=, <=): " op
    case $op in
        "="|"!="|">"|"<"|">="|"<=") ;;
        *) echo "Invalid operator"; return 1 ;;
    esac

    # Value
    read -p "Enter the value: " val

    # awk uses == for equality
    [ "$op" == "=" ] && op="=="

    filtered_data=$(awk -F: -v col="$cond_col_n" -v v="$val" -v op="$op" '
        {
            # numeric comparison if both are numbers, otherwise string comparison
            if ($col ~ /^-?[0-9]+(\.[0-9]+)?$/ && v ~ /^-?[0-9]+(\.[0-9]+)?$/) { a = $col + 0; b = v + 0 }
            else { a = $col; b = v }

            if      (op == "==" && a == b) print
            else if (op == "!=" && a != b) print
            else if (op == ">"  && a >  b) print
            else if (op == "<"  && a <  b) print
            else if (op == ">=" && a >= b) print
            else if (op == "<=" && a <= b) print
        }' "$data_file")

    return 0
}