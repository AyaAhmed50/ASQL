#!/usr/bin/bash
source validation/validate_table.sh
source validation/validate_datatype.sh
source validation/validate_primary_key.sh
source utils/apply_condition.sh

function validate_value_by_type {
    #1(to lower this is a datatype) , 2 value to check if it's in datatype
    case "${1,,}" in
        int)     validate_int "$2" ;;
        float)   validate_float "$2" ;;
        varchar) validate_varchar "$2" ;;
        *)       return 0 ;;   # unknown type in schema: don't block
    esac
}

function update_data {
    typeset table_name=$1
    typeset table_dir="storage/databases/$dbname/$table_name"
    typeset data_file="$table_dir/data.txt"
    typeset schema_file="$table_dir/schema.txt"

    validate_table_not_exists $dbname $table_name
    if [ $check_table -ne 1 ]
    then
        echo "table doesn't exist"
        return 1
    fi

    read -p "Enter the column name to update: " set_col
    if ! validate_column_name "$set_col"
    then
        echo "Error: invalid column name"
        return 1
    fi

    validate_column_exists "$table_name" "$set_col"
    typeset -i set_col_n=$?
    if [ $set_col_n -eq 0 ]
    then
        echo "Column doesn't exist"
        return 1
    fi

    read -p "Enter the new value: " new_val

    # ---- datatype check (schema line N = column N, assumed "name:type[:...]") ----
    typeset col_type=$(sed -n "${set_col_n}p" "$schema_file" | cut -d: -f2)

    if [[ "$new_val" == *:* ]]
    then
        echo "Error: value cannot contain ':'"
        return 1
    fi
    if ! validate_value_by_type "$col_type" "$new_val"
    then
        echo "Error: '$new_val' is not a valid $col_type"
        return 1
    fi

    # ---- primary key check (the primary key is column 1, as in validate_unique) ----
    typeset -i is_pk=0
    [ $set_col_n -eq 1 ] && is_pk=1

    if [ $is_pk -eq 1 ]
    then
        validate_primary_key_unique "$table_name" "$new_val"
    fi

    # find the rows to update (sets filtered_data)
    apply_condition $table_name

    if [ -z "$filtered_data" ]
    then
        echo "No rows match the condition, nothing updated"
        return 0
    fi

    typeset count=$(echo "$filtered_data" | wc -l)

    # one value can't be written into the primary key of several rows
    if [ $is_pk -eq 1 ] && [ $count -gt 1 ]
    then
        echo "Error: cannot set the same primary key on $count rows"
        return 1
    fi

    read -p "$count row(s) will be updated. Continue? (y/n): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]
    then
        echo "Update cancelled"
        return 0
    fi

    typeset tmp_file=$(mktemp)
    awk -F: -v OFS=: -v col="$set_col_n" -v nv="$new_val" '
    NR == FNR { match_rows[$0] = 1; next }   # first input: filtered_data
    ($0 in match_rows) { $col = nv }         # matched row: replace the column
    { print }                                # print every row
    ' <(echo "$filtered_data") "$data_file" > "$tmp_file"
    mv "$tmp_file" "$data_file"
    echo "$count row(s) updated"
}