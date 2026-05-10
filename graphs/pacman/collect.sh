#!/bin/sh

for v0 in $(pacman -Qqn); do
    # echo $v0 $(pactree -l -d 0 $v0 | cut -d' ' -f1)
    # v1=$(pactree -l -d 0 $v0 | cut -d' ' -f1)
    # if [ "$v0" != "$v1" ]; then
    #     echo $v0 $v1
    # fi
    echo -n '['
    echo -n '"'$v0'"'
    for v1 in $(pactree -l -d 1 $v0 | tail -n +2); do
        # v2=$(pactree -l -d 0 $v1 | cut -d' ' -f1)
        case $v1 in
            sh)
                v2=dash
                ;;
            *)
                v2=$v1
                ;;
        esac
        v=$(pacman -Qq $v2)
        echo -n ',"'$v'"'
    done
    echo -n ']'
    echo '.'
done > pactree.pl
