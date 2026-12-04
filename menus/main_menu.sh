#!/usr/bin/bash
source core/database.sh
source utils/print_database.sh
while true
do
    echo "========================="
    echo "     Create Database     "
    echo "========================="

    
    PS3="Enter your choice(main): "
    select choice in "create Database" "List Databases" "connect to a database" "drop database"  "Exit"
    do
        case $REPLY  in 
        1) 
            read -p "Enter database name to create: " dbname
            database_create "$dbname"
            break
        ;;
        2) 
            print_database 
            break
        ;;
        3) 
            read -p "Enter database name to connect: " dbname
            validate_database_exist "$dbname"
            if [ $check != 0 ]; then
                source menus/database_menu.sh "$dbname";
            else
                echo "database does not exist"
            fi
            break
        ;;
        4) 
            read -p "Enter database name to delete: " dbname
            database_drop "$dbname"
            break
        ;;
        5)
            break 2
        ;;
        *) 
            echo "unknown command"
        ;;
        esac
    done    

done