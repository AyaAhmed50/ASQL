#!/usr/bin/bash
source validation/validate_table.sh

function get_column_type {
    typeset table_name=$1
    typeset -i col_idx=$2
    typeset meta_file="storage/databases/$dbname/$table_name/schema.txt"

    awk -F: -v n="$col_idx" 'NR == n { print tolower($2); exit }' "$meta_file"
}

# dispatches to the right validator based on the column type
function validate_value_for_type {
    typeset col_type=$1 val=$2
    case $col_type in
        int*)   validate_int "$val" ;;
        float*) validate_float "$val" ;;
        *)      validate_varchar "$val" ;;
    esac
}

# helps us choose the condition and filter data based on it
# result is stored in the global variable: filtered_data
function apply_condition {
    typeset table_name=$1
    typeset data_file="storage/databases/$dbname/$table_name/data.txt"
    typeset ans cond_col op val col_type
    typeset -a valid_ops
    typeset -i cond_col_n is_num=0

    if [[ ! -f "$data_file" ]]
    then
        echo "Data file for table '$table_name' not found"
        return 1
    fi

    read -rp "Do you want to add a condition? (y/n): " ans

    # No condition: return all rows
    if [[ ! "$ans" =~ ^[Yy]$ ]]
    then
        filtered_data=$(<"$data_file")
        return 0
    fi

    # ---- Column (empty input cancels) ------------------------------------
    while true
    do
        read -rp "Enter the column name for the condition: " cond_col
        [[ -z "$cond_col" ]] && { echo "Condition cancelled"; return 1; }

        validate_column_exists "$table_name" "$cond_col"
        cond_col_n=$?
        (( cond_col_n )) && break
        echo "Column '$cond_col' doesn't exist, try again"
    done

    # ---- Allowed operators depend on the column type ---------------------
    col_type=$(get_column_type "$table_name" "$cond_col_n")
    case $col_type in
        int*|float*)
            valid_ops=("=" "!=" ">" "<" ">=" "<=")
            is_num=1
            ;;
        *)
            valid_ops=("=" "!=")
            is_num=0
            ;;
    esac

    # ---- Operator --------------------------------------------------------
    while true
    do
        read -rp "Enter operator (${valid_ops[*]}): " op
        [[ " ${valid_ops[*]} " == *" $op "* ]] && break
        echo "Invalid operator for a '$col_type' column, try again"
    done

    # ---- Value -----------------------------------------------------------
    while true
    do
        read -rp "Enter the value: " val
        validate_value_for_type "$col_type" "$val" && break
        echo "Invalid value for a '$col_type' column, try again"
    done

    # awk uses == for equality
    [[ "$op" == "=" ]] && op="=="

    filtered_data=$(awk -F: \
        -v col="$cond_col_n" \
        -v op="$op" \
        -v num="$is_num" \
        -v v="$val" '
        BEGIN {
            if (num) b = v + 0; else b = v ""
        }
        {
            a = num ? $col + 0 : $col ""

            if      (op == "==" && a == b) print
            else if (op == "!=" && a != b) print
            else if (op == ">"  && a >  b) print
            else if (op == "<"  && a <  b) print
            else if (op == ">=" && a >= b) print
            else if (op == "<=" && a <= b) print
        }' "$data_file")
    return 0
}