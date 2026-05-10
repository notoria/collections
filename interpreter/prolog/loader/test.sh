#!/bin/sh

# echo ':- include("env/clp/z"). ?- true. :- debug(true). ?- #A #= #B + #C + #D, #A #=< 300, #B #>= 1, #C #>= 1, #D #>= 1.' | RUST_LOG=warn time -p ordines -t halt -l mi -g start 3>&1 1>&2 2>&3 | grep -E -v goal_expansion > /tmp/log1.txt
# echo ':- include("env/clp/z"). ?- true. :- debug(true). ?- all_different([1,A,B,C]).' | RUST_LOG=warn time -p ordines -t halt -l mi -g start 3>&1 1>&2 2>&3 | grep -E -v goal_expansion > /tmp/log1.txt
# echo ':- include("env/clp/z"). ?- true. :- debug(true). ?- lex_chain([[A0],[B0,B1]]), list_element([_-_,0-_,_-0,0-0], A0-B0).' | RUST_LOG=warn time -p ordines -t halt -l mi -g start 3>&1 1>&2 2>&3 | grep -E -v goal_expansion > /tmp/log1.txt
echo ':- include("env/clp/z"). ?- true. :- debug(true). ?- 8 #= -2 mod #Y, Y in -11..11, contracting([Y]).' | RUST_LOG=warn time -p ordines -t halt -l mi -g start 3>&1 1>&2 2>&3 | grep -E -v goal_expansion > /tmp/log1.txt
