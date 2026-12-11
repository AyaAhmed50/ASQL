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
# function display_table {
#     typeset result="$1"
#     typeset header="$2"
#     typeset delim="${3:-:}"

#     {
#         echo "$header"
#         echo "$result"
#     } | awk -F"$delim" '
#     {
#         rows[NR] = $0
#         if (NF > ncols) ncols = NF
#         for (i = 1; i <= NF; i++) {
#             cell[NR, i] = $i
#             if (length($i) > w[i]) w[i] = length($i)
#         }
#         nf[NR] = NF
#     }
#     function sep(   i, j, line) {
#         line = "+"
#         for (i = 1; i <= ncols; i++) {
#             for (j = 0; j < w[i] + 2; j++) line = line "-"
#             line = line "+"
#         }
#         print line
#     }
#     function row(r,   i, line) {
#         line = "|"
#         for (i = 1; i <= ncols; i++) {
#             line = line sprintf(" %-" w[i] "s |", cell[r, i])
#         }
#         print line
#     }
#     END {
#         sep()
#         row(1)
#         sep()
#         for (r = 2; r <= NR; r++) row(r)
#         sep()
#     }'
# }