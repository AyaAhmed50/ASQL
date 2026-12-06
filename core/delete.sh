#!/usr/bin/bash

function delete_data {
    typeset table_name=$1
    validate_table_not_exists $dbname $table_name

    if [ $check_table -eq 1 ]
    then
        # Step 1: filter rows (WHERE)
        apply_condition $table_name || return 1

        # Step 2: delete rows
        typeset data_file="storage/databases/$dbname/$table_name/data.txt"
        typeset temp_file="storage/databases/$dbname/$table_name/temp_data.txt"

        # Write filtered data to a temporary file
        $(echo "filtered data: " $filtered_data)
        echo "$filtered_data" > "$temp_file"

        # Replace the original data file with the temporary file
        mv "$temp_file" "$data_file"

        echo "Rows deleted successfully."
    else
        echo "Table doesn't exist."
    fi
}