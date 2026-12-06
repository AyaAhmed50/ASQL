#!/usr/bin/bash
source validation/validate_table.sh
source validation/validate_datatype.sh
source utils/print_table.sh
source utils/apply_condition.sh

function select_data {
    typeset table_name=$1
    validate_table_not_exists $dbname $table_name

    if [ $check_table -eq 1 ]
    then
        read -p "Enter the number of columns to select: " cols
        typeset -a cols_name
        typeset -a cols_numb
        typeset -i i=0
        while [ $i -lt $cols ]
        do
            read -p "Enter the name of column $((i+1)): " name
            validate_column_exists $table_name $name
            typeset -i col_n=$?
            if [ $col_n -ne 0 ]
            then
                cols_name[$i]=$name
                cols_numb[$i]=$col_n
                i=$i+1
            else
                echo "Column doesn't exist, try again"
            fi
        done

        # Step 1: filter rows (WHERE)
        apply_condition $table_name || return 1

        # Step 2: pick columns
        typeset col_list=$(echo "${cols_numb[*]}" | tr ' ' ',')
        typeset result=$(echo "$filtered_data" | cut -d: -f"$col_list")

        typeset header=$(echo "${cols_name[*]}" | tr ' ' ':')

        if [ -z "$result" ]
        then
            echo "No rows match the condition"
        else
            display_table "$result" "$header"
        fi
    else
        echo "table doesn't exist"
    fi
}