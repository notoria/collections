#!/bin/sh

head -n 40 inputs/input07 > input07_
flamegraph -o /tmp/ordines4.svg /tmp/ordines -g 'answer(1)' -g halt aoc07.pl
