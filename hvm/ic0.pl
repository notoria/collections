:- library("dcg").
:- library("list").

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

rule(n(s,[A]), n(+,[B,C])) --> [A-n(+,[B,D]),D-n(s,[C])].
rule(n(0,[]), n(+,[A,A])) --> [].

rule(n(s,[A]), n(*,[B,C])) --> [A-n(*,[D,E]),E-n(+,[F,C]),B-n(d,[F,D])].
rule(n(0,[]), n(*,[A,B])) --> [A-n(e,[]),B-n(0,[])].

rule(n(s,[A]), n(d,[B,C])) --> [A-n(d,[D,E]),B-n(s,[D]),C-n(s,[E])].
rule(n(0,[]), n(d,[A,B])) --> [A-n(0,[]),B-n(0,[])].

rule(n(s,[A]), n(e,[])) --> [A-n(e,[])].
rule(n(0,[]), n(e,[])) --> [].

rule(n(g,[A,B]), n(d,[C,D])) -->
    [A-n(d,[E,F]),B-n(d,[G,H]),C-n(g,[G,E]),D-n(g,[H,F])].
rule(n(g,[A,B]), n(e,[])) --> [A-n(e,[]),B-n(e,[])].

reduce -->
    state(S0, S),
    {   list_foldl(list_select, [V-M,W-N], S0, S1), V == W,
        phrase(rule(M, N), S, S1)
    }, !,
    reduce.
reduce --> [].

test :-
    N0 = [_0-n(0,[]),_1-n(s,[_0]),_2-n(s,[_1]),_2-n(d,[_3,_4]),_3-n(*,[_4,_5])],
    writeq(N0), nl,
    phrase(reduce, [N0|Ns], [N]),
    writeq(N), nl,
    false.
