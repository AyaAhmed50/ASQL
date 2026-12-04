#!/usr/bin/bash

source core/table.sh
source core/insert.sh
while true
do
    echo "============================"
    echo "     Connected to $dbname   "
    echo "============================="
    PS3="Enter your choice(db): "
    # shellcheck disable=SC2034
    select choice in "create Table" "List Tables" "Drop Table" "Insert Into Table" "Select From Table" "Delete From Table" "Update Table" "Execute SQL Command" "Disconnect "
    do
        case $REPLY  in 
        1) 
            read -p "Enter table name: " table_name
            create_table $table_name
            break
        ;;
        2) 
            echo "List Tables"
            break
        ;;
        3) 
            read -p "Enter table name: " table_name
            echo "Drop Table $table_name"
            drop_table $table_name
            break
        ;;
        4) 
            echo "Insert Into Table"
            read -p "enter the name of table: " table
            insert $table
        ;;
        5)
            echo "Select From Table"
            break
        ;;
        6)
            echo "Delete From Table"
            break
        ;;
        7)
            echo "Update Table"
            break
        ;;
        8)
            echo "Execute SQL Command"
            break
        ;;
        9)
            echo "Disconnecting from database..."
            break 2
        ;;
        *) 
            echo "unknown command"
        ;;
        esac
    done
done