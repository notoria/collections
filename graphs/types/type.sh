#!/bin/sh

home=$(pwd)
cd /tmp
if [ -f log.txt ]; then
    grep -E -o 'type\(.*\)\.$' log.txt > type0.pl
    sort type0.pl | uniq > type1.pl
    grep -E -v '~' type1.pl > type2.pl
    grep -E prolog type2.pl > type3.pl
    grep -E '"prolog' type3.pl > type4.pl
fi
cd $home
