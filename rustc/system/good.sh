#!/bin/sh

rm -rf accepted crashed
mkdir accepted crashed
i=0
/tmp/ordines -t halt trait.pl -g generate | while read line; do
    i=$(echo $i+1 | bc)
    f=main_$i.rs
    echo $line > $f
    while true; do
        if [ $(echo main_*.rs | wc -w) -lt 8 ]; then
            break
        fi
    done
    echo $f
done | xargs -L1 -P4 sh -c '
    ulimit -c 0
    ulimit -v 10000000
    timeout -s KILL 10 rustc $0 -o $0.out 2> /dev/null
    case $? in
        0)
            rm $0.out
            mv $0 accepted
        ;;
        1)
            rm $0
        ;;
        *)
            mv $0 crashed
        ;;
    esac
    # if [ "$?" = "0" ]; then
    #     rm $0.out
    #     mv $0 accepted
    # else
    #     rm $0
    # fi
'
