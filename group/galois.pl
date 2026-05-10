% :- library("dcg").
:- library("list").

ff(N, Es) :-
    '$integer'(N),
    N >@ 0,
    false.
