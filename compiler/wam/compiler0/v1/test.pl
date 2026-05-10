:- op(950, fx, *). *(_). goal_expansion(*_, true).

:- include("compiler0.pl").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */


fterms(N, Fs, [_|Ts]) :-
    list_length(Tss, N),
    list_map(fterm, Fs, Ts0),
    copy(Ts0, Es),
    list_chain(tlevel(Es), [[_]|Tss]),
    list_append(Tss, Ts).

fterm(N/A, T) :-
    term_functor(T, N/A).

tlevel(Es, Ts0, Ts) :-
    findall(T, '@tlevel'(Es, Ts0, T), Ts).

'@tlevel'(Es, Ts, T) :-
    list_element(Ts, T0),
    copy(T0, T),
    '$unique_variables'(T, Vs),
    list_element(Vs, V),
    list_element(Es, V).

bindings([]).
bindings([A|As]) :-
    list_split(As, Bs, Cs),
    list_map(=(A), Cs),
    % list_map(dif(A), Bs),
    bindings(Bs).

clause([H], H).
clause([H|Gs0], (H:-G)) :-
    list_reversed(Gs0, [G0|Gs]),
    list_foldl(conj, Gs, G0, G).

conj(G, S, (G,S)).

test_clause0((loop:-loop)).
test_clause0((neck:-!)).
test_clause0((neck:-!,body)).
test_clause0((get:-body,!)).
test_clause0((get:-body,!,body)).
test_clause0((get:-!,body,!,body)).
test_clause0((p(X,f(a),f(a),g(X)):-true)).
test_clause0((p(_A,B,C):-q(B,C,D),!,r(C,D,_E))).

test_clause1(C0) :-
    list_element(
        [(a(_,_,_):-true),(b(_,_,_):-c(_,_,_)),(d(_,_,_):-e(_,_,_),f(_,_,_))],
        C0
    ),
    '$unique_variables'(C0, Vs),
    bindings(Vs).

compile(G_2, Q0, Q) :-
    portray_clause(user_output, Q0),
    call(G_2, Q0, Q).

test :-
    false,
    clause(Q0),
    % Q0 = p(A,f(a),f(a),g(A)),
    nl,
    portray_clause(user_output, 0+Q0),
    phase1(Q0, Q1),
    portray_clause(user_output, 1+Q1),
    phase2(Q1, Q2),
    portray_clause(user_output, 2+Q2),
    phase3(Q2, Q3),
    portray_clause(user_output, 3+Q3),
    phase4(Q3, Q4),
    portray_clause(user_output, 4+Q4),
    false.
test :-
    % call_nth(test_clause1(C0), Nth),
    Nth = 0, C0 = (a(A,B,C) :- b(A,B,D),c(B,C,D)),
    portray_clause(user_error, Nth-C0),
    list_foldl(compile, [phase1,phase2,phase3/*,phase4*/], C0, Q0),
    portray_clause(user_error, Q0),
    false.
test :-
    false,
    *Nth = 8,
    *call_nth(
        (   *fterms(1, [p/3], [_|Gs]),
            fterms(1, [p/3,q/3,r/3], [_|Gs]),
            fterms(1, ['.'/0,'.'/1,'.'/2], Es),
            '$unique_variables'(Gs, Vs0),
            list_map(list_element(Es), Vs0),
            '$unique_variables'(Gs, Vs),
            bindings(Vs),
            clause(Gs, Q0)
        ),
        Nth
    ),
    Q0 = (db(A, ["He","He"], A):-true),
    % list_foldl(compile, [phase1,phase2,phase3,phase4], Q0, _),
    nl,
    portray_clause(user_output, Nth+Q0),
    phase1(Q0, Q1),
    portray_clause(user_output, 1+Q1),
    phase2(Q1, Q2),
    portray_clause(user_output, 2+Q2),
    phase3(Q2, Q3),
    portray_clause(user_output, 3+Q3),
    phase4(Q3, Q4),
    portray_clause(user_output, 4+Q4),
    false.
