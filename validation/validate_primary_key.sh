#!/usr/bin/bash

function validate_not_null {
    if [ -z "$1" ]
    then
        return 1
        # echo "primary key is empty"
    else
        return 0
        # echo "primary key is not empty"
    fi
}
function validate_unique {
    for ids in `cut -d: -f1 storage/databases/$dbname/$1/data.txt`
    do
        if [ $2 ==  $ids ]
        then 
        return 1
        fi
    done
    return 0
}
function validate_primary_key_unique {
    #1 => table
    #2 => key
    validate_not_null "$2"
    if  [ $? -ne 0 ] ;
    then
        echo "Error: primary key cannot be empty"
        return 1
    fi
    validate_unique "$1" "$2"
    if  [ $? -ne 0 ] ;
    then
        echo "Error: primary key '$2' already exists"
        return 1
    fi
    return 0
}