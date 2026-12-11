#!/usr/bin/bash
source core/database.sh
source utils/show_databases.sh
while true
do
    echo "========================="
    echo "     Database Options    "
    echo "========================="

    echo "1. create Database"
    echo "2. List Databases"
    echo "3. connect to a database"
    echo "4. drop database"
    echo "5. Exit"

    read -p "Enter your choice(main): " REPLY
    case $REPLY  in 
    1)  
        while true
        do

            read -p "Enter database name to create: " dbname
            database_create "$dbname"
            if [[ $? -ne 1 ]]; then #if database isn't found then it will be created
                break
            else #will ask the user for another name if i's exist or the name is invalid
                continue
            fi
        done
    ;;
    2) 
        show_databases
    ;;
    3) 
        read -p "Enter database name to connect: " dbname
        validate_database_exist "$dbname"
        if [ $check -eq 1 ]; then
            source menus/database_menu.sh;
        else
            echo "database does not exist"
        fi
    ;;
    4) 
        read -p "Enter database name to delete: " dbname
        database_drop "$dbname"
    ;;
    5)
        break
    ;;
    *) 
        echo "unknown command"
    ;;
    esac

done