#!/usr/bin/bash
source validation/validate_table.sh
source validation/validate_primary_key.sh
source validation/validate_datatype.sh
function insert {
    typeset table_name="$1"
    validate_table_not_exists $dbname $table_name
    if [ $check_table -eq 1 ]
    then
        typeset -i col_count=$(cut -d: -f1 storage/databases/$dbname/$table_name/schema.txt | wc -w)
        typeset cols_name[$col_count]
        typeset cols_type[$col_count]
        typeset values[$col_count]

        # does this table have a primary key? (marked ":PK" on the first schema line)
        typeset -i has_pk=0
        if sed -n '1p' storage/databases/$dbname/$table_name/schema.txt | grep -q ':PK$'
        then
            has_pk=1
        fi

        for ((i=0; i<col_count; i++)); do
            cols_name[$i]=$(cut -d: -f1 storage/databases/$dbname/$table_name/schema.txt | sed -n "$((i+1))p")
            cols_type[$i]=$(cut -d: -f2 storage/databases/$dbname/$table_name/schema.txt | sed -n "$((i+1))p")
        done

        let i=0
        while [ $i -lt $col_count ]
        do
            read -p "Enter value for ${cols_name[$i]} (${cols_type[$i]}): " cell
            if [ $i -eq 0 ] && [ $has_pk -eq 1 ]
            then
                validate_primary_key_unique $table_name $cell
                if [ $? -eq 1 ]
                then
                    continue
                fi
            fi
            if [ ${cols_type[$i]} == "INT" ]
            then
                if validate_int $cell
                then
                    values[$i]="$cell"
                    let i=i+1
                else
                    echo "Please enter a valid integer value."
                fi
            elif [ ${cols_type[$i]} == "FLOAT" ]
            then
                if validate_float $cell
                then
                    values[$i]="$cell"
                    let i=i+1
                else
                    echo "Please enter a valid float value."
                fi
            elif [ ${cols_type[$i]} == "VARCHAR" ]
            then
                if validate_varchar "$cell"
                then
                    values[$i]="$cell"
                    let i=i+1
                else
                    echo "Please enter a valid varchar value."
                fi
            fi
        done
        echo "Inserting values: ${values[*]}"
        echo "${values[*]}" | tr ' ' : >> storage/databases/$dbname/$table_name/data.txt
    else
     echo "table name doesn't exist"
    fi
}