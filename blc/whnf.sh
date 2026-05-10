#!/bin/sh

SIZE=$(echo 2^19 | bc -l)
state=$(echo 8-452914.)
while sleep 1; do
    state=$(echo $state | ORDINES_MEMORY=$SIZE sh -c 'timeout -s INT 10 ordines -t halt -l test -g test_whnf0 2> /dev/null; exit' | tail -n 1)
    # state=$(echo $state | ORDINES_MEMORY=$SIZE sh -c 'ordines -t halt -l test -g test_whnf0 2> /dev/null; exit' | tail -n 1)
    echo $state
done
