#!/bin/sh

#pacman -Qq | tr -d '\n' | python -c 'import sys; print("".join(sorted(set(sys.stdin.readline()))))'
#'+-.0123456789_abcdefghijklmnopqrstuvwxyz'
pacgraph -r
(cat pacgraph.txt | sed -e 's/set()/[]/g' | tr "{}':" '[]"-'; echo '.') > pacgraph.pl
exit

vertices=$(pacman -Qq)
for vertex in $vertices; do
    # echo $vertex
    # pacman -Qi $vertex | grep -E -e 'Required By' -e 'Installed Size'
    neigh=$(pacman -Qi $vertex | grep -E -e 'Required By' | cut -d':' -f2 | sed -e 's/ None//'g)
    echo $vertex-[$(echo $neigh | sed -e "s/^.+$/'&'/g" -e "s/ /','/g")]
done
