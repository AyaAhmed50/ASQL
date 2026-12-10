#!/usr/bin/bash

source validation/validate_table.sh

function choose_type {
    PS3="Enter datatype of that column: "
    select choice in "INT" "FLOAT" "VARCHAR"
    do
        case $REPLY in
            1) col_type="INT";     break ;;
            2) col_type="FLOAT";   break ;;
            3) col_type="VARCHAR"; break ;;
            *) echo "Unknown option" ;;
        esac
    done
}

function create_table {
    validate_table_not_exists "$dbname" "$1"

    if [ $check_table -ne 1 ]
    then
        read -p "Enter number of columns: " cols

        if ! [[ $cols =~ ^[1-9][0-9]*$ ]]
        then
            echo "Number of columns must be a positive integer"
            return
        fi

        # ask whether the table should have a primary key
        while true
        do
            read -p "Do you want a primary key? (y/n): " want_pk
            case $want_pk in
                [Yy]) want_pk=y; break ;;
                [Nn]) want_pk=n; break ;;
                *) echo "Please answer y or n." ;;
            esac
        done

        typeset cols_name[$cols]
        typeset cols_type[$cols]

        # the primary key (if any) is always the first column
        if [ "$want_pk" = "y" ]
        then
            read -p "Enter primary key column name: " name
            primary=0
        else
            read -p "Enter column 1 name: " name
            primary=-1      # no column will match -> no PK mark in schema
        fi
        choose_type

        cols_name[0]=$name
        cols_type[0]=$col_type

        num=1

        while [[ $num -lt $cols ]]
        do
            read -p "Enter column $((num+1)) name: " name
            choose_type
            cols_name[$num]=$name
            cols_type[$num]=$col_type

            ((num++))
        done

        mkdir -p "storage/databases/$dbname/$1"

        touch "storage/databases/$dbname/$1/schema.txt"
        touch "storage/databases/$dbname/$1/data.txt"

        num=0

        while [[ $num -lt $cols ]]
        do
            if [[ $num -eq $primary ]]
            then
                echo "${cols_name[$num]}:${cols_type[$num]}:PK" >> "storage/databases/$dbname/$1/schema.txt"
            else
                echo "${cols_name[$num]}:${cols_type[$num]}" >> "storage/databases/$dbname/$1/schema.txt"
            fi

            ((num++))
        done

        echo "Table created successfully!"

    else
        echo "Table name already exists"
    fi
}

function drop_table {
    validate_table_not_exists "$dbname" "$1"

    if [ $check_table -eq 1 ]
    then
        rm -r "storage/databases/$dbname/$1"
        echo "Table dropped successfully!"
    else
        echo "Table name does not exist"
    fi
}