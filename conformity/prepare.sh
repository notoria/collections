#!/bin/sh

rm -r tests
mkdir tests

count=0
cat conformity.html |\
    grep -E '<td><a name="[0-9]+">[0-9]+</a></td><td>' |\
    sed -e 's/<td><a name="[0\-9]*">[0\-9]*<\/a><\/td><td> *//g' |\
    head -n+344 |\
    sed -e 's/&gt;/>/g' -e 's/&nbsp;/ /g' |\
while read -r line; do
    echo "$line" | sed -e 's/<br>/\n/g' > tests/test_$count.pl
    count=$(expr $count + 1)
done
