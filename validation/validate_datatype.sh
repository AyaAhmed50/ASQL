#!/usr/bin/bash

function validate_int {
    [[ "$1" =~ ^-?[0-9]+$ ]]
}
function validate_float {
    [[ "$1" =~ ^-?[0-9]+(\.[0-9]+)?$ ]]
}
function validate_varchar {
   [[ "$1" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]
}
function validate_column_name {
    [[ "$1" =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]
}
function validate_column_exists {
    typeset table_name=$1
    typeset col_name=$2
    typeset schema="storage/databases/$dbname/$table_name/schema.txt"
    typeset -i col_numb

    col_numb=$(awk -F: -v c="$col_name" 'tolower($1) == tolower(c) { print NR; exit }' "$schema")
    return $col_numb
}