#!/bin/sh

rm -rf accepted rejected
split -a 6 -l 1 -d --additional-suffix='.rs' main.rs 'main_'
mkdir accepted rejected
# for f in $(find . -maxdepth 1 -name 'main_*.rs'); do
#     rustc $f -o $f.out
#     if [ "$?" = "0" ]; then
#         rm $f.out
#         mv $f accepted/
#     else
#         mv $f rejected/
#     fi
# done
find . -maxdepth 1 -name 'main_*.rs' | xargs -L1 -P8 sh -c '
    rustc $0 -o $0.out 2> /dev/null;
    if [ "$?" = "0" ]; then
        rm $0.out;
        mv $0 accepted/
    else
        mv $0 rejected/
    fi
'
