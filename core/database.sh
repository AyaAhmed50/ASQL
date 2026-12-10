#!/usr/bin/bash
source validation/validate_database.sh


function database_create {
    validate_database_name $1
    if [[ $? -eq 1 ]]
    then
    validate_database_exist $1
        if [[ $check -eq 1 ]] 
        then
            echo "database already exist"
            return 1
        else
            `mkdir storage/databases/$1`
            echo "database created successfully"
        fi
    else
        return 1
    fi
}
function database_listing {
    for db in `ls storage/databases`
    do
        echo $db
    done
}
function database_drop {
    validate_database_exist $1
    if [ $check -ne 0 ]; then
        `rm -r storage/databases/$1`
        echo "database deleted successfully"
    else
        echo "database not found to delete"
    fi
}