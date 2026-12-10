#!/usr/bin/bash
source validation/validate_table.sh
source validation/validate_datatype.sh
source utils/print_table.sh
source utils/apply_condition.sh

function select_data {
    typeset table_name=$1
    typeset schema="storage/databases/$dbname/$table_name/schema.txt"
    typeset select_all cols name col_list result header
    typeset -a cols_name cols_numb
    typeset -i cols_total i col_n

    validate_table_not_exists "$dbname" "$table_name"
    if [ "$check_table" -ne 1 ]
    then
        echo "table doesn't exist"
        return 1
    fi

    cols_total=$(wc -l < "$schema")
    if [ "$cols_total" -eq 0 ]
    then
        echo "table is empty"
        return 1
    fi

    while true
    do
        read -rp "Select all columns? (y/n): " select_all
        case $select_all in
            [Yy]|[Yy][Ee][Ss]) select_all=y; break ;;
            [Nn]|[Nn][Oo])     select_all=n; break ;;
            *) echo "Please answer yes or no." ;;
        esac
    done

    if [ "$select_all" = "y" ]
    then
        cols_name=($(cut -d: -f1 "$schema"))
        cols_numb=($(seq 1 "$cols_total"))
    else
        while true
        do
            read -rp "Enter the number of columns to select: " cols
            if ! validate_int "$cols" || [ "$cols" -lt 1 ]
            then
                echo "Please enter a positive number"
            elif [ "$cols" -gt "$cols_total" ]
            then
                echo "Error: table has only $cols_total columns"
            else
                break
            fi
        done

        i=0
        while [ $i -lt $cols ]
        do
            read -rp "Enter the name of column $((i+1)): " name
            validate_column_exists "$table_name" "$name"
            col_n=$?
            if [ $col_n -ne 0 ]
            then
                cols_name[$i]=$name
                cols_numb[$i]=$col_n
                i=$((i+1))
            else
                echo "Column doesn't exist, try again"
            fi
        done
    fi

    apply_condition "$table_name" || return 1

    if [ -z "$filtered_data" ]
    then
        echo "No rows match the condition"
        return 0
    fi

    col_list=$(echo "${cols_numb[*]}" | tr ' ' ',')
    result=$(echo "$filtered_data" | awk -F: -v cols="$col_list" '
        BEGIN { n = split(cols, c, ",") }
        {
            line = ""
            for (i = 1; i <= n; i++)
                line = line (i > 1 ? ":" : "") $(c[i])
            print line
        }')

    header=$(echo "${cols_name[*]}" | tr ' ' ':')

    display_table "$result" "$header"
}