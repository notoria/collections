:- library("avlt").

% The M0 machine.

machine(s(Fail,Mode,S,Rs,H,Hs)) :-
    Fail = false,
    Mode = write,
    S = 0,
    H = 0,
    all(avlt_empty, [Rs0,Hs]),
    fold(register, s(8,Rs0), s(0,Rs)), !.

register(s(N,Rs0), s(N0,Rs)) :-
    succ(N0, N),
    avlt_insert(N0, ref(r(N0)), Rs0, Rs).

addr(A) :-
    \+ ground(A), !,
    throw(error(instantiation_error,addr/1)).
addr(r(I)) :-
    integer(I),
    I @>= 0.
addr(h(I)) :-
    integer(I),
    I @>= 0.
addr(s(I)) :-
    integer(I),
    I @>= 0.

cell(C) :-
    \+ ground(C), !,
    throw(error(instantiation_error,cell/1)).
cell(ref(A)) :-
    addr(A).
cell(str(I)) :-
    integer(I).
cell(A/N) :-
    atom(A),
    integer(N),
    N @>= 0.


execute(I, Q0, _) :-
    false,
    writeq(I), nl,
    arg0(5, Q0, Hs),
    avlt_entries(in, Hs, Heap),
    element(Heap, E),
    writeq(E), nl,
    false.
execute(put(V,A), Q0, Q) :-
    execute_put(V, A, Q0, Q).
execute(set(V), Q0, Q) :-
    execute_set(V, Q0, Q).
execute(get(V,A), Q0, Q) :-
    execute_get(V, A, Q0, Q).
execute(unify(V), Q0, Q) :-
    execute_unify(V, Q0, Q).

% STORE.
store(s(_,_,_,Rs,_,_), r(I), C) :-
    avlt_search(Rs, I, C).
store(s(_,_,_,_,_,Hs), h(I), C) :-
    avlt_search(Hs, I, C).

% STORE.
store(r(I), C, s(Fail,Mode,S,Rs0,H,Hs), s(Fail,Mode,S,Rs,H,Hs)) :-
    avlt_search(Rs0, I, _), !,
    avlt_insert(I, C, Rs0, Rs).
store(h(I), C, s(Fail,Mode,S,Rs,H,Hs0), s(Fail,Mode,S,Rs,H,Hs)) :-
    avlt_search(Hs0, I, _), !,
    avlt_insert(I, C, Hs0, Hs).
store(A, C, Q0, _) :-
    throw(error(unknown(A,C,Q0),store/4)).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Put instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_put(
    structure(PI), x(I), s(Fail,Mode,S,Rs0,H0,Hs0), s(Fail,Mode,S,Rs,H,Hs)
) :-
    succ(H0, H1),
    avlt_insert(H0, str(H1), Hs0, Hs1),
    avlt_insert(H1, PI, Hs1, Hs),
    avlt_insert(I, str(H1), Rs0, Rs),
    succ(H1, H).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Set instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_set(
    variable(x(I)), s(Fail,Mode,S,Rs0,H0,Hs0), s(Fail,Mode,S,Rs,H,Hs)
) :-
    avlt_insert(H0, ref(h(H0)), Hs0, Hs),
    avlt_insert(I, ref(h(H0)), Rs0, Rs),
    succ(H0, H).
execute_set(value(x(I)), s(Fail,Mode,S,Rs,H0,Hs0), s(Fail,Mode,S,Rs,H,Hs)) :-
    avlt_search(Rs, I, C),
    avlt_insert(H0, C, Hs0, Hs),
    succ(H0, H).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Get instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_get(structure(PI), x(I), Q0, Q) :-
    deref(Q0, r(I), A),
    store(Q0, A, C),
    get_str(C, PI, I, Q0, Q).

get_str(ref(A), PI, I, s(Fail0,Mode,S,Rs0,H0,Hs0), s(Fail,write,S,Rs,H,Hs)) :-
    !,
    succ(H0, H1),
    avlt_insert(H0, str(H1), Hs0, Hs1),
    avlt_insert(H1, PI, Hs1, Hs2),
    bind(A, h(H0), s(Fail0,Mode,S,Rs0,H0,Hs2), s(Fail,Mode,S,Rs1,H0,Hs)),
    avlt_insert(I, str(H1), Rs1, Rs),
    succ(H1, H).
get_str(str(I), PI, _, s(Fail,_,_,Rs,H,Hs), s(Fail,read,S,Rs,H,Hs)) :-
    avlt_search(Hs, I, PI), !,
    succ(I, S).
get_str(_, _, _, s(_,Mode,S,Rs,H,Hs), s(true,Mode,S,Rs,H,Hs)).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Unify instructions.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

execute_unify(
    variable(x(I)), s(Fail,read,S0,Rs0,H,Hs), s(Fail,read,S,Rs,H,Hs)
) :-
    !,
    avlt_search(Hs, S0, C),
    avlt_insert(I, C, Rs0, Rs),
    succ(S0, S).
execute_unify(
    variable(x(I)), s(Fail,write,S0,Rs0,H0,Hs0), s(Fail,write,S,Rs,H,Hs)
) :-
    !,
    avlt_insert(H0, ref(h(H0)), Hs0, Hs),
    avlt_insert(I, ref(h(H0)), Rs0, Rs),
    succ(H0, H),
    succ(S0, S).
execute_unify(
    value(x(I)), s(Fail,read,S0,Rs0,H,Hs0), s(Fail,read,S,Rs,H,Hs)
) :-
    !,
    unify(r(I), h(S0), s(Fail,read,S0,Rs0,H,Hs0), s(Fail,read,S0,Rs,H,Hs)),
    succ(S0, S).
execute_unify(
    value(x(I)), s(Fail,write,S0,Rs,H0,Hs0), s(Fail,write,S,Rs,H,Hs)
) :-
    !,
    avlt_search(Rs, I, C),
    avlt_insert(H0, C, Hs0, Hs),
    succ(H0, H),
    succ(S0, S).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    WAM ancillary operations.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% bind.
bind(A0, A1, Q0, Q) :-
    store(Q0, A0, C0),
    store(Q0, A1, C1),
    bind(C0, C1, A0, A1, Q0, Q).

bind(ref(_), ref(_), A0, A1, Q0, Q) :-
    !,
    extend_register(A0, E0),
    extend_register(A1, E1),
    '$lcmp'(_, E0, E1, _-B0, _-B1),
    store(Q0, B0, C),
    store(B1, C, Q0, Q).
bind(ref(_), C, A0, _, Q0, Q) :-
    !,
    store(A0, C, Q0, Q).
bind(C, ref(_), _, A1, Q0, Q) :-
    !,
    store(A1, C, Q0, Q).

extend_register(r(I), 0-r(I)).
extend_register(h(I), 1-h(I)).
extend_register(s(I), 2-s(I)).

% deref.
deref(Q, A0, A) :-
    store(Q, A0, ref(A1)), !,
    if_(A1 = A0, A = A1, deref(Q, A1, A)).
deref(Q, A, A).

% unify.
unify(A0, A1, s(_,Mode,S,Rs,H,Hs), Q) :-
    avlt_empty(T0),
    avlt_insert(A0-A1, [], T0, T),
    unify_(T, s(false,Mode,S,Rs,H,Hs), Q), !.

unify_(T0, Q, Q) :-
    avlt_empty(T0).
unify_(T0, Q0, Q) :-
    avlt_remove_minimum(A0-A1, [], T0, T),
    deref(Q0, A0, D0),
    deref(Q0, A1, D1),
    if_(D0 = D1, unify_(T, Q0, Q), unify_(T, D0, D1, Q0, Q)).

unify_(T0, D0, D1, Q0, Q) :-
    store(Q0, D0, C0),
    store(Q0, D1, C1),
    if_(C0 = C1, unify_(T0, Q0, Q), unify_case_(T0, D0, C0, D1, C1, Q0, Q)).

unify_case_(T0, A0, ref(A0), A1, _, Q0, Q) :-
    bind(A0, A1, Q0, Q), !.
unify_case_(T0, A0, _, A1, ref(A1), Q0, Q) :-
    bind(A0, A1, Q0, Q), !.
unify_case_(T0, A0, str(I0), A1, str(I1), Q0, Q) :-
    store(Q0, h(I0), PI),
    store(Q0, h(I1), PI),
    !,
    _/N = PI,
    succ(I0, J0),
    succ(I1, J1),
    fold(push_, s(T0,N,J0,J1), s(T,0,_,_)), !,
    unify_(T, Q0, Q).
unify_case_(_, _, _, _, _, s(_,Mode,S,Rs,H,Hs), s(true,Mode,S,Rs,H,Hs)).

push_(s(T0,N0,I0,I1), s(T,N,J0,J1)) :-
    succ(N, N0),
    avlt_insert(h(I0)-h(I1), [], T0, T),
    succ(I0, J0),
    succ(I1, J1).

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    % Figure 2.1, p.11
    % Exercicee 2.1, p.13
    % Figure 2.3, p.14
    % Query: `?- p(Z, h(Z,W), f(W))`.
    writeq(query), nl,
    machine(Q0),
    foldl(
        execute,
        [
            put(structure(h/2),x(2)),
            set(variable(x(1))),
            set(variable(x(4))),
            put(structure(f/1),x(3)),
            set(value(x(4))),
            put(structure(p/3),x(0)),
            set(value(x(1))),
            set(value(x(2))),
            set(value(x(3)))
        ],
        Q0,
        Q
    ),
    % writeq(Q), nl,
    arg0(5, Q, Hs),
    avlt_entries(in, Hs, Heap),
    element(Heap, E),
    writeq(E), nl,
    false.
test :-
    % Figure 2.4, p.16
    % Exercicee 2.1, p.13
    % Figure 2.3, p.14
    % Clause: `p(f(X), h(Y,f(a)), Y)`.
    writeq(clause), nl,
    machine(Q0),
    foldl(
        execute,
        [
            get(structure(p/3),x(0)),
            unify(variable(x(1))),
            unify(variable(x(2))),
            unify(variable(x(3))),
            get(structure(f/1),x(1)),
            unify(variable(x(4))),
            get(structure(h/2),x(2)),
            unify(value(x(3))),
            unify(variable(x(5))),
            get(structure(f/1),x(5)),
            unify(variable(x(6))),
            get(structure(a/0),x(6))
        ],
        Q0,
        Q
    ),
    % writeq(Q), nl,
    arg0(5, Q, Hs),
    avlt_entries(in, Hs, Heap),
    element(Heap, E),
    writeq(E), nl,
    false.
test :-
    % Exercicee 2.3, p.13
    writeq(mgu), nl,
    machine(Q0),
    foldl(
        execute,
        [
            put(structure(h/2),x(2)),
            set(variable(x(1))),
            set(variable(x(4))),
            put(structure(f/1),x(3)),
            set(value(x(4))),
            put(structure(p/3),x(0)),
            set(value(x(1))),
            set(value(x(2))),
            set(value(x(3))),

            get(structure(p/3),x(0)),
            unify(variable(x(1))),
            unify(variable(x(2))),
            unify(variable(x(3))),
            get(structure(f/1),x(1)),
            unify(variable(x(4))),
            get(structure(h/2),x(2)),
            unify(value(x(3))),
            unify(variable(x(5))),
            get(structure(f/1),x(5)),
            unify(variable(x(6))),
            get(structure(a/0),x(6))
        ],
        Q0,
        Q
    ),
    % writeq(Q), nl,
    arg0(5, Q, Hs),
    avlt_entries(in, Hs, Heap),
    element(Heap, E),
    writeq(E), nl,
    false.

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State management ideas.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/*
state(S), [S] --> [S].
state(S0), [S] --> [S0].
% state(S0), [S] --> [S0,S].

states(G_3, [], S, S) --> [S].
states(G_3, [E|Es], S0, S) -->
    [S0], { call(G_3, E, S0, S1) }, states(GR_3, Es, S1, S).

state(G_3, E, S0, S) --> [S0], { call(G_3, E, S0, S) }.

states(GR_3, Es, Ss, S0, S) :-
    phrase(foldl(state(G_3), Es, S0, S), Ss, [S]).

foldl(GR_3, [], S, S) --> [].
foldl(GR_3, [E|Es], S0, S) --> call(GR_3, E, S0, S1), foldl(GR_3, Es, S1, S).
%*/
