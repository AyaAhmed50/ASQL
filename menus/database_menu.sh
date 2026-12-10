#!/usr/bin/bash

source core/table.sh
source core/insert.sh
source core/select.sh
source core/delete.sh
source core/update.sh

source utils/print_schema.sh
source utils/show_tables.sh
while true
do
    echo "============================"
    echo "     Connected to $dbname   "
    echo "============================="

    echo "1. create Table"
    echo "2. List Tables"
    echo "3. Drop Table"
    echo "4. Insert Into Table"
    echo "5. Select From Table"
    echo "6. Delete From Table"
    echo "7. Update Table"
    echo "8. Execute SQL Command"
    echo "9. Print schema"
    echo "10. Disconnect"

    read -p "Enter your choice(db): " REPLY
    case $REPLY  in 
    1) 
        read -p "Enter table name: " table_name
        create_table $table_name
    ;;
    2) 
        echo "List Tables"
        show_tables
    ;;
    3) 
        read -p "Enter table name: " table_name
        echo "Drop Table $table_name"
        drop_table $table_name
    ;;
    4) 
        echo "Insert Into Table"
        read -p "enter the name of table: " table
        insert $table
    ;;
    5)
        echo "Select From Table"
        read -p "enter the name of table: " table
        select_data $table
    ;;
    6)
        echo "Delete From Table"
        read -p "enter the name of table: " table
        delete_data $table
    ;;
    7)
        echo "Update Table"
        read -p "enter the name of table: " table
        update_data $table
    ;;
    8)
        echo "Execute SQL Command" #later
    ;;
    9) 
        echo "printing schema.."
        read -p "Enter table name to print its schema: " table
        print_schema $table
    ;;
    10)
        echo "Disconnecting from database..."
        break
    ;;
    *) 
        echo "unknown command"
    ;;
    esac
done