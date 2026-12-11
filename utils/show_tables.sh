#!/usr/bin/bash

function show_tables {
   typeset tb_list=$(ls storage/databases/$dbname)
   if [ -z "$tb_list" ]
   then
       echo "No tables found."
       return 0
    else
        echo "Tables:"
        for tb in $tb_list
        do
            echo "$tb"
        done
   fi
}