:- library("list").
:- flag(occurs_check, false).

nrev([],[]).
nrev([X|Rest],Ans) :- nrev(Rest,L), app(L,[X],Ans).

app([],L,L).
app([X|L1],L2,[X|L3]) :- app(L1,L2,L3).

test :-
    list_length(Ls, 10000),
    repeat,
    cpu_time(nrev(Ls, Rs0)),
    wall_time(nrev(Ls, Rs1)),
    _ = [Ls,Rs0,Rs1],
    false.

:- library("format").
code :-
    '$pdb_disassemble'(nrev/2, Is),
    list_map(portray_clause(user_output), Is),
    false.
