#!/usr/bin/bash
source validation/validate_table.sh
source utils/apply_condition.sh

function delete_data {
    typeset table_name=$1
    typeset data_file="storage/databases/$dbname/$table_name/data.txt"

    validate_table_not_exists $dbname $table_name
    if [ $check_table -ne 1 ]
    then
        echo "table doesn't exist"
        return 1
    fi

    # find the rows to delete (sets filtered_data)
    apply_condition $table_name || return 1

    if [ -z "$filtered_data" ]
    then
        echo "No rows match the condition, nothing will be deleted"
        return 0
    fi


    typeset count=$(echo "$filtered_data" | wc -l)
    read -p "$count row(s) will be deleted. Continue? (y/n): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]
    then
        echo "Delete cancelled"
        return 0
    fi

    # keep every row that is NOT in filtered_data
    typeset tmp_file=$(mktemp)
    grep -vxFf <(echo "$filtered_data") "$data_file" > "$tmp_file"
    mv "$tmp_file" "$data_file"

    echo "$count row(s) deleted"
}