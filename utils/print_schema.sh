#!/usr/bin/bash

function print_schema {
    validate_table_not_exists $dbname $1
    if [ $check_table -eq 1 ]
    then
        typeset schema=$(cat "storage/databases/$dbname/$1/schema.txt")
        formatted=$(
            {   echo "column:Datatype:Constraint"
                echo "$schema"
            } | column -t -s ':' 
        )
        echo -e "\n"
        echo "$formatted"
    else
        echo "table name doesn't exist"
    fi
}