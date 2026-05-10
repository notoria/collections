:- include("borders").

borders(G) :-
    findall(
        V-Vs,
        (   (borders(V, _) ; borders(_, V)),
            V \= none,
            findall(W, ((borders(V, W) ; borders(W, V)), W \= none), Vs0),
            list_sorted(@<, Vs0, Vs)
        ),
        G0
    ),
    list_sorted(@<, G0, G).

:- include("dot").
:- library("list").

b(V) --> term_to_chars(V, []).

test :-
    % G = [a-[b],b-[c],c-[d,e,f],d-[g],e-[g],f-[g],g-[]],
    borders(G),
    phrase(dot(b, G), Cs),
    stream_property(So, alias(user_output)),
    list_map('$stream_put'(char, So), Cs),
    '$stream_flush'(So),
    false.

% RUST_LOG=warn =time -p ordines -t halt -l test -g test | dot -Tsvg > /tmp/graph.svg
