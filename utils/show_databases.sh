#!/usr/bin/bash

function show_databases {
   typeset db_list=$(ls storage/databases)
   if [ -z "$db_list" ]
   then
       echo "No databases found."
       return 0
    else
        echo -e "\nDatabases:"
        for db in $db_list
        do
            echo "-$db"
        done
        echo -e "\n"
   fi
}