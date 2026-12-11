#!/usr/bin/bash

function display_table {

    typeset result="$1"
    typeset header="$2"

    typeset formatted
    formatted=$(
        {
            echo "$header"
            echo "$result"
        } | column -t -s ':'
    )
    echo "$formatted"
}
