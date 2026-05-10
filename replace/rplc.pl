:- include("reif").

replace(A, B, E, F) :-
    if_(A = E, F = B, F = E).

%?- list_map(replace(o,'0'), "hello world", Cs).
