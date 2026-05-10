#!/bin/sh

rm /tmp/*.bend
# ordines -t halt lc -g gen | cut -d'-' -f1 | sed -e 's/.*/Main = &/' > /tmp/mains.bend
# ordines -t halt lc -g gen | cut -d'-' -f2 | sed -e 's/.*/Result: &/' > /tmp/checks.bend

ordines -t halt lc -g gen | while read line
do
    # echo $line | cut -d'-' -f1 | sed -e 's/.*/Main = &/' >> /tmp/mains.bend;
    # echo $line | cut -d'-' -f2 | sed -e 's/.*/Result: &/' >> /tmp/checks.bend;
    echo $line | cut -d'-' -f1 | sed -e 's/.*/Main = &/' > /tmp/main.bend;
    ./target/debug/bend check -W all /tmp/main.bend
    if [ "$?" != "0" ]; then
        echo $line
    fi
    ./target/debug/bend run-rs /tmp/main.bend | grep -E Result > /tmp/result.bend \
        && cat /tmp/result.bend >> /tmp/results.bend \
        && echo $line | cut -d'-' -f1 | sed -e 's/.*/Main = &/' >> /tmp/mains.bend \
        && echo $line | cut -d'-' -f2 | sed -e 's/.*/Result: &/' >> /tmp/checks.bend;
    if [ "$?" != "0" ]; then
        echo $line
    fi
done
