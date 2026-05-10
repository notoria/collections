#!/bin/sh

for line in $(cat /tmp/term.pl); do
    chars=$(echo $line | sed -e 's/./\0\n/g' | grep -E '[A-Z]' | sort | uniq -u | tr -d '\n');
    # echo "'s/[$chars]/_/g'";
    if [ "$chars" = "" ]; then
        echo $line;
    else
        echo $line | sed -e "s/[$chars]/_/g";
    fi
done
