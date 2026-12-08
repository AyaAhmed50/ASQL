#!/usr/bin/bash
source validation/validate_table.sh


function get_column_type {
    typeset table_name=$1
    typeset -i col_idx=$2
    typeset meta_file="storage/databases/$dbname/$table_name/schema.txt"

    awk -F: -v n="$col_idx" 'NR == n { print tolower($2); exit }' "$meta_file"
}

function apply_condition {
    typeset table_name=$1
    typeset data_file="storage/databases/$dbname/$table_name/data.txt"
    typeset ans cond_col op val col_type
    typeset -a valid_ops
    typeset -i cond_col_n

    read -rp "Do you want to add a condition? (y/n): " ans

    # No condition: return all rows
    if [[ ! "$ans" =~ ^[Yy]$ ]]
    then
        filtered_data=$(cat "$data_file")
        return 0
    fi

    # ---- Column ----------------------------------------------------------
    read -rp "Enter the column name for the condition: " cond_col
    validate_column_exists "$table_name" "$cond_col"
    cond_col_n=$?
    if (( cond_col_n == 0 ))
    then
        echo "Column doesn't exist"
        return 1
    fi

    # ---- Allowed operators depend on the column type ---------------------
    col_type=$(get_column_type "$table_name" "$cond_col_n")
    case $col_type in
        int*|float*|double*|decimal*|number*)
            valid_ops=("=" "!=" ">" "<" ">=" "<=")
            ;;
        *)  # string / text / anything else
            valid_ops=("=" "!=")
            ;;
    esac

    # ---- Operator --------------------------------------------------------
    read -rp "Enter operator (${valid_ops[*]}): " op
    if [[ ! " ${valid_ops[*]} " == *" $op "* ]]
    then
        echo "Invalid operator for a '$col_type' column"
        return 1
    fi

    # ---- Value -----------------------------------------------------------
    read -rp "Enter the value: " val
    if [[ ${#valid_ops[@]} -gt 2 && ! "$val" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]
    then
        echo "Value must be a number for a '$col_type' column"
        return 1
    fi

    # awk uses == for equality
    [[ "$op" == "=" ]] && op="=="

    # Values go through ENVIRON so awk doesn't process backslash escapes.
    filtered_data=$(COND_VAL="$val" COND_OP="$op" COND_NUM=$(( ${#valid_ops[@]} > 2 )) \
        awk -F: -v col="$cond_col_n" '
        BEGIN {
            v   = ENVIRON["COND_VAL"]
            op  = ENVIRON["COND_OP"]
            num = ENVIRON["COND_NUM"] + 0
            if (num) b = v + 0; else b = v
        }
        {
            a = num ? $col + 0 : $col

            if      (op == "==" && a == b) print
            else if (op == "!=" && a != b) print
            else if (op == ">"  && a >  b) print
            else if (op == "<"  && a <  b) print
            else if (op == ">=" && a >= b) print
            else if (op == "<=" && a <= b) print
        }' "$data_file")

    return 0
}