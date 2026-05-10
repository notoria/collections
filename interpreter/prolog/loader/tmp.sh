#!/bin/sh

# skip=$(echo 1+$1 | bc);
# # rm /tmp/o
# ln -sf /tmp/o0 /tmp/o
# echo ':- include("env/ordines/z").' | RUST_LOG=prolog_machine::insn=trace time -p /tmp/o -t halt -l mi -g start 2>&1 | tail -n+$skip | head -n 10000 > /tmp/l0.txt&
# # rm /tmp/o
# ln -sf /tmp/o1 /tmp/o
# echo ':- include("env/ordines/z").' | RUST_LOG=prolog_machine::insn=trace time -p /tmp/o -t halt -l mi -g start 2>&1 | tail -n+$skip | head -n 10000 > /tmp/l1.txt&
# wait

step=1000
for skip in $(seq 1 $step $1); do
    # skip=$(echo 1+$index*$step | bc);
    (   ln -sf /tmp/o0 /tmp/o;
        echo ':- include("env/ordines/z").' | \
            RUST_LOG=prolog_machine::insn=trace time -p /tmp/o -t halt -l mi -g start 2>&1 | \
            tail -n+$skip | head -n $step > /tmp/l0.txt;
        sed -e 's/linear/unknown/g' /tmp/l0.txt -i;
    );
    (   ln -sf /tmp/o1 /tmp/o;
        echo ':- include("env/ordines/z").' | \
            RUST_LOG=prolog_machine::insn=trace time -p /tmp/o -t halt -l mi -g start 2>&1 | \
            tail -n+$skip | head -n $step > /tmp/l1.txt;
        sed -e 's/native/unknown/g' /tmp/l1.txt -i;
    );
    wait
    diff -q /tmp/l0.txt /tmp/l1.txt
    [ $? -ne 0 ] && exit
done
