:- library("avlt").
:- library("dcg").
:- library("list").
:- library("format").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).

link(G__2, E, S0, S) --> call(G__2, S0, E), { S = E }.

chain(_G__2, []) --> [].
chain(G__2, [Q|Qs]) --> foldl(link(G__2), Qs, Q, _).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    States.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].
% state(S0, S), [S] --> [S0,S].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Storage.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

get(attribute(Z)) --> state(s(Z,_,_)).
get(verifier(Z))  --> state(s(_,Z,_)).
get(reifier(Z))   --> state(s(_,_,Z)).

put(attribute(A)) --> state(s(_,B,C), s(A,B,C)).
put(verifier(B))  --> state(s(A,_,C), s(A,B,C)).
put(reifier(C))   --> state(s(A,B,_), s(A,B,C)).

initialization -->
    get(attribute([])),
    get(verifier([])),
    get(reifier([])).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G, Gs) :-
    phrase(solver(G, Gs), _, _).


solver(G, Gs) -->
    initialization,
    solve(G),
    goals(Gs).

solve(G) -->
    { variable(G) }, !,
    { throw(error(instantiation_error,solve//1)) }.
solve(G) -->
    { false },
    { portray_clause(user_error, call-G) },
    % { writeq(call(G)), nl },
    { false }.
solve(G0) -->
    {   G0 =.. [call|[F|As0]],
        F =.. [N|As1],
        list_append(As1, As0, As),
        G =.. [N|As]
    }, !,
    solve(G).
solve(true) -->
    !.
solve(false) -->
    !,
    { false }.
solve((G0,G)) -->
    !,
    solve(G0),
    solve(G).
solve(!) -->
    !,
    {   list_map(put_char(user_error), "Warning: Unhandled cut\n"),
        '$stream_flush'(user_error)
    }.
solve((G0->G;_)) -->
    solve(G0),
    !,
    solve(G).
solve((G;_)) -->
    { G \= (_->_) },
    solve(G).
solve((_;G)) -->
    !,
    solve(G).
solve((G0->G)) -->
    !,
    solve(G0),
    !,
    solve(G).
solve(once(G)) -->
    !,
    solve(G),
    !.
solve(catch(G0,E,G)) -->
    !,
    state(Q0, Q),
    % chain(state, Qs),
    {   catch(
            phrase(solve(G0), [Q0|Qs0], [Q]),
            E,
            phrase(solve(G), [Q0|Qs0], [Q])
        )
    }.
solve(throw(E)) -->
    !,
    { throw(E) }.
solve(findall(T,G,Es0,Es)) -->
    !,
    state(Q0),
    { findall(T, phrase(solve(G), [Q0|_], [_]), Es0, Es) }.
solve(put_attribute(S,V,D)) -->
    !,
    { variable(V) },
    put_attribute(S, V, D).
solve(put_verifier(S,V,G__2)) -->
    !,
    { variable(V) },
    put_verifier(S, V, G__2).
solve(put_reifier(S,V,G__1)) -->
    !,
    { variable(V) },
    put_reifier(S, V, G__1).
solve(get_attribute(S,V,D)) -->
    !,
    { variable(V) },
    get_attribute(S, V, D).
solve(get_verifier(S,V,G__2)) -->
    !,
    { variable(V) },
    get_verifier(S, V, G__2).
solve(get_reifier(S,V,G__1)) -->
    !,
    { variable(V) },
    get_reifier(S, V, G__1).
solve(G0) -->
    { term_functor(G0, F), pi(F) }, !,
    {   % copy(G0, G1), head_body(G1, G)
        findall(G0-G, head_body(G0, G), GGs),
        % failure(GGs, G0),
        % choice(GGs),
        list_element(GGs, G1-G)
    },
    unify(G0, G1),
    % { cycle(G0) },
    invariants,
    solve(G).
solve(G0) -->
    { term_functor(G0, F) }, !,
    { throw(error(existence_error(procedure,F),solve//1)) }.

choice([]).
choice([GG0,GG1|GGs]) :-
    G-_ = GG0,
    term_functor(G, F),
    portray_clause(user_error, F-[GG0,GG1|GGs]),
    false.
choice([_|_]).

failure([], G) :-
    portray_clause(user_error, false-G).
failure([_|_], G).

cycle(G) :-
    \+ acyclic(G),
    portray_clause(user_error, cycle-G),
    false.
cycle(G).

invariants -->
    get(attribute(Qs0)),
    { list_map(term_arg0(0), Qs0, Vs0), term_variables(Vs0, Vs0) },
    get(verifier(Qs1)),
    { list_map(term_arg0(0), Qs1, Vs1), term_variables(Vs1, Vs1) },
    % get(reifier(Qs2)),
    % { list_map(term_arg0(0), Qs2, Vs2), term_variables(Vs2, Vs2) },
    !.
invariants -->
    state(S),
    { throw(error(invariant_error(S),invariants//0)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Unification.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

unify(G0, G) --> variables(Vs), unify(Vs, G0, G).

variables(Vs) -->
    get(verifier(Qs)),
    { list_map(term_arg0(0), Qs, Vs0), term_variables(Vs0, Vs) }.

unify(Vs, G, G) -->
    { list_map(variable, Vs), term_variables(Vs, Vs) }, !.
unify(Vs, G0, G) -->
    % { term_functor(G0, F), portray_clause(user_error, unify(F)) },
    {   phrase(equations(G0, G), Eqs0),
        phrase(map(unsafe_goal(Vs), Eqs0), Eqs)
        % permutation(Eqs1, Eqs)
    },
    foldl(trigger, Eqs, Gs, []),
    % { G0 = G }, cleaner, invariants, % delayed too far?
    map(solve, Gs).

% equations(X, Y, S0, S) :-
%     phrase('@equations'(X, Y), Eqs0),
%     % '$sort'(@<, Eqs0, Eqs),
%     '$uniques'(Eqs0, Eqs),
%     list_append(Eqs, S, S0).
% 
% '@equations'(X, Y) -->
%     { X == Y }, !.
% '@equations'(X, Y) -->
%     { nonvariable(X), nonvariable(Y) }, !,
%     {   term_functor(X, F), term_functor(Y, F),
%         X =.. [N|Xs0], Y =.. [N|Ys0]
%     },
%     map('@equations', Xs0, Ys0).
% '@equations'(X0, Y0) -->
%     { '$compare'(_, X0, Y0, X, Y) },
%     [X=Y].

equations(X, Y) --> call('@equations'(X, Y)).

'@equations'(X, Y, Eqs0, Eqs) :-
    phrase('@equations'(Eqs0, X, Y), Eqs0, Eqs).

'@equations'(Eqs0, X, Y) -->
    { X == Y }, !.
'@equations'(Eqs0, X, Y) -->
    { nonvariable(X), nonvariable(Y) }, !,
    {   term_functor(X, F), term_functor(Y, F),
        X =.. [N|Xs0], Y =.. [N|Ys0]
    },
    map('@equations'(Eqs0), Xs0, Ys0).
'@equations'(Eqs0, X, Y) -->
    { list_element([X=Y,Y=X], Eq), \+ list_map(\==(Eq), Eqs0) }, !.
'@equations'(Eqs0, X, Y) -->
    [X=Y].

unsafe_goal(Vs, G_0) -->
    { call(G_0), list_map(variable, Vs), term_variables(Vs, Vs) }, !.
unsafe_goal(_, G_0) -->
    [G_0].

trigger(X=Y, Gs0, Gs) -->
    get(verifier(Qs)),
    {   list_split(Qs, _, [X0-Hs0,Y0-Hs1]), X == X0, Y == Y0,
        avlt_list(in, lr, key, Hs0, Hs2),
        avlt_list(in, lr, key, Hs1, Hs3),
        list_append(Hs2, Hs3, Hs4),
        '$uniques'(Hs4, Hs4)
    }, !,
    { Gs = Gs0 }.
trigger(X=Y, Gs0, Gs) -->
    trigger(X, Y, Gs0, Gs),
    % foldl(call, [trigger(X,Y),trigger(Y,X)], Gs0, Gs),
    { X = Y }, cleaner, invariants. % Not right? [X=Y,X=9] % f(X,X)=f(Y,9)

trigger(X, Y, Gs0, Gs) -->
    { variable(X) },
    get(verifier(Qs)),
    {   list_element(Qs, V-G__2s0), X == V,
        avlt_list(in, lr, key, G__2s0, G__2s)
    }, !,
    foldl(trigger(X, Y), G__2s, Gs0, Gs),
    clean_attribute(X).
trigger(Y, X, Gs0, Gs) -->
    { variable(X) },
    get(verifier(Qs)),
    {   list_element(Qs, V-G__2s0), X == V,
        avlt_list(in, lr, key, G__2s0, G__2s)
    }, !,
    foldl(trigger(X, Y), G__2s, Gs0, Gs),
    clean_attribute(X).

% trigger(X, Y, Gs0, Gs) -->
%     { variable(X) },
%     get(verifier(Qs)),
%     {   list_element(Qs, V-G__2s0), X == V,
%         avlt_keys(pre, G__2s0, G__2s)
%     }, !,
%     foldl(trigger(X, Y), G__2s, Gs0, Gs).
% trigger(_, _, Gs, Gs) --> [].

trigger(X, Y, G__2, Gs0, Gs) -->
    solve(call(G__2,X,Y,Gs0,Gs)).

clean_attribute(V) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,clean_attribute//1)) }.
clean_attribute(V) -->
    get(attribute(As0)),
    % Wrong implementation, which attribute from `V` to remove?
    { list_select(W-_, As0, As), V == W, ! },
    put(attribute(As)).

cleaner -->
    get(attribute(As0)),
    { phrase(map(cleaner, As0), As1), '$uniques'(As1, As) },
    put(attribute(As)),
    get(verifier(Vs0)),
    { phrase(map(cleaner, Vs0), Vs1), merger(Vs1, Vs2), '$uniques'(Vs2, Vs) },
    put(verifier(Vs)),
    get(reifier(Gs0)),
    { phrase(map(cleaner, Gs0), Gs1), merger(Gs1, Gs2), '$uniques'(Gs2, Gs) },
    put(reifier(Gs)).

cleaner(V-As) --> { variable(V) }, !, [V-As].
cleaner(_) --> [].

merger(Qs0, Qs) :-
    list_foldl(list_select, [V0-Ts0,V1-Ts1], Qs0, Qs1),
    V0 == V1, !,
    avlt_merge(Ts0, Ts1, Ts),
    merger([V0-Ts|Qs1], Qs).
merger(Qs, Qs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Goals.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

goals(Gs) -->
    get(reifier(Qs)),
    foldl(goal, Qs, Gs, []).

goal(V-G__1s0, Gs0, Gs) -->
    { avlt_list(in, lr, key, G__1s0, G__1s) },
    foldl('@goal'(V), G__1s, Gs0, Gs).

'@goal'(V, G__1, Gs0, Gs) -->
    solve(call(G__1, V, Gs0, Gs)),
    { variable(Gs) }, !.
'@goal'(V, G__1, Gs, Gs) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Put.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

put_attribute(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,put_attribute//3)) }.
put_attribute(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,put_attribute//3)) }.
put_attribute(+, V, D) -->
    get(attribute(Qs0)),
    { list_select(V0-As0, Qs0, Qs), V == V0 }, !,
    { term_functor(D, F), avlt_insert(F, D, As0, As) },
    put(attribute([V-As|Qs])).
put_attribute(+, V, D) -->
    get(attribute(Qs)),
    { avlt_empty(As0), term_functor(D, F), avlt_insert(F, D, As0, As) },
    put(attribute([V-As|Qs])).
put_attribute(-, V, D) -->
    get(attribute(Qs0)),
    { list_select(V0-As0, Qs0, Qs1), V == V0 },
    { term_functor(D, F), avlt_remove(F, D, As0, As) }, !,
    { '@simplify'(V, As, Qs1, Qs) },
    put(attribute(Qs)).
put_attribute(-, V, D) --> [].

put_verifier(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,put_verifier//3)) }.
put_verifier(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,put_verifier//3)) }.
put_verifier(+, V, G__2) -->
    get(verifier(Qs0)),
    { list_select(V0-G__2s0, Qs0, Qs), V == V0 }, !,
    { avlt_insert(G__2, [], G__2s0, G__2s) },
    put(verifier([V-G__2s|Qs])).
put_verifier(+, V, G__2) -->
    get(verifier(Qs)),
    { avlt_empty(G__2s0), avlt_insert(G__2, [], G__2s0, G__2s) },
    put(verifier([V-G__2s|Qs])).
put_verifier(-, V, G__2) -->
    get(verifier(Qs0)),
    { list_select(V0-G__2s0, Qs0, Qs1), V == V0 },
    { avlt_remove(G__2, [], G__2s0, G__2s) }, !,
    { '@simplify'(V, G__2s, Qs1, Qs) },
    put(verifier(Qs)).
put_verifier(-, V, G__2) --> [].

put_reifier(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,put_reifier//3)) }.
put_reifier(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,put_reifier//3)) }.
put_reifier(+, V, G__1) -->
    get(reifier(Qs0)),
    { list_select(V0-G__1s0, Qs0, Qs), V == V0 }, !,
    { avlt_insert(G__1, [], G__1s0, G__1s) },
    put(reifier([V-G__1s|Qs])).
put_reifier(+, V, G__1) -->
    get(reifier(Qs)),
    { avlt_empty(G__1s0), avlt_insert(G__1, [], G__1s0, G__1s) },
    put(reifier([V-G__1s|Qs])).
put_reifier(-, V, G__1) -->
    get(reifier(Qs0)),
    { list_select(V0-G__1s0, Qs0, Qs1), V == V0 },
    { avlt_remove(G__1, [], G__1s0, G__1s) }, !,
    { '@simplify'(V, G__1s, Qs1, Qs) },
    put(reifier(Qs)).
put_reifier(-, V, G__1) --> [].

'@simplify'(_, t, Qs, Qs).
'@simplify'(W, t(K,V,H,L,R), Qs, [W-t(K,V,H,L,R)|Qs]).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Get.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

get_attribute(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,get_attribute//3)) }.
get_attribute(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,get_attribute//3)) }.
get_attribute(+, V, D) -->
    get(attribute(Qs)),
    { list_element(Qs, V0-As0), V == V0 }, !,
    { term_functor(D, F), avlt_search(As0, F, D) }.
get_attribute(-, V, D) -->
    get(attribute(Qs)),
    { list_element(Qs, V0-As0), V == V0 },
    { term_functor(D, F), avlt_search(As0, F, D) },
    !,
    { false }.
get_attribute(-, V, D) --> [].

get_verifier(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,get_verifier//3)) }.
get_verifier(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,get_verifier//3)) }.
get_verifier(+, V, G__2) -->
    get(verifier(Qs)),
    { list_element(Qs, V0-G__2s0), V == V0 }, !,
    { avlt_search(G__2s0, G__2, []) }.
get_verifier(-, V, G__2) -->
    get(verifier(Qs)),
    { list_element(Qs, V0-G__2s0), V == V0 },
    { avlt_search(G__2s0, G__2, []) },
    !,
    { false }.
get_verifier(-, V, G__2) --> [].

get_reifier(S, V, _) -->
    { variable(S) }, !,
    { throw(error(instantiation_error,get_reifier//3)) }.
get_reifier(S, V, _) -->
    { nonvariable(V) }, !,
    { throw(error(uninstantiation_error,get_reifier//3)) }.
get_reifier(+, V, G__1) -->
    get(reifier(Qs)),
    { list_element(Qs, V0-G__1s0), V == V0 }, !,
    { avlt_search(G__1s0, G__1, []) }.
get_reifier(-, V, G__1) -->
    get(reifier(Qs)),
    { list_element(Qs, V0-G__1s0), V == V0 },
    { avlt_search(G__1s0, G__1, []) },
    !,
    { false }.
get_reifier(-, V, G__1) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Bodies.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/*
head_body(A=A, true).
head_body(p(a), true).
head_body(p(b), true).
head_body(simple(_,_,Gs,Gs), true).
head_body(
    a(X,Y,Gs,Gs),
    (   get_attribute(+, X, a(Xn)) ->
        (   variable(Y) ->
            (   get_attribute(+, Y, a(Yn)) ->
                add(Xn, Yn, Zn),
                % put_attribute(+, X, a(Zn)), put_attribute(-, Y, a(_))
                put_attribute(+, Y, a(Zn)), put_attribute(-, X, a(_))
            ;   true
            )
        ;   put_attribute(-, X, a(_))
        )
    ;   true
    )
).
head_body(variable(X), true) :-
    variable(X).
head_body(add(X,Y,Z), true) :-
    '$integer_add'(X, Y, Z).

head_body(A=A) --> [].
head_body(p(a)) --> [].
head_body(p(b)) --> [].
head_body(variable(X)) --> { variable(X) }.
head_body(add(X,Y,Z)) --> { '$integer_add'(X, Y, Z) }.
head_body(simple(_,_,Gs,Gs)) --> [].
head_body(a(X,Y,Gs,Gs)) --> [
    (   get_attribute(+, X, a(Xn)) ->
        (   variable(Y) ->
            (   get_attribute(+, Y, a(Yn)) ->
                add(Xn, Yn, Zn),
                % put_attribute(+, X, a(Zn)), put_attribute(-, Y, a(_))
                put_attribute(+, Y, a(Zn)), put_attribute(-, X, a(_))
            ;   true
            )
        ;   put_attribute(-, X, a(_))
        )
    ;   true
    )
].
head_body(freezer(V,W,Gs0,Gs)) --> [
    (   get_attribute(+, V, frozen(G0_0)) ->
        (   variable(W) ->
            (   get_attribute(+, W, frozen(G1_0)) ->
                put_attribute(+, V, frozen((G0_0,G1_0))),
                put_attribute(-, W, frozen(_))
                % put_attribute(+, W, frozen((G1_0,G0_0))),
                % put_attribute(-, V, frozen(_))
            ;   true
            ),
            Gs0 = Gs
        ;   put_attribute(-, V, frozen(_)),
            Gs0 = [G0_0|Gs]
        )
    ;   Gs0 = Gs
    )
].
head_body(freeze(V,G_0)) --> [
    (   variable(V) ->
        put_attribute(+, W, frozen(G_0)),
        put_verifier(+, W, freezer),
        W = V
    ;   call(G_0)
    )
].
%*/


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

:- library("is").

test :-
    false,
    mi(call(',', call(true), call(p, X)), As),
    portray_clause(user_output, [As]),
    false.
test :-
    false,
    mi((put_attribute(+,X,data),X=a), As),
    portray_clause(user_output, [X,As]),
    false.
test :-
    false,
    mi((put_verifier(+,X,simple),X=a), As),
    portray_clause(user_output, [X,As]),
    false.
test :-
    false,
    mi((put_verifier(+,X,simple),put_verifier(+,Y,simple),X=Y), As),
    portray_clause(user_output, [X,Y,As]),
    false.
test :-
    false,
    mi(
        (   put_attribute(+,X,a(1)),put_verifier(+,X,a),
            put_attribute(+,Y,a(2)),put_verifier(+,Y,a)
        ),
        As
    ),
    portray_clause(user_output, [X,Y,As]),
    false.
test :-
    false,
    mi(
        (   put_attribute(+,X,a(1)),put_verifier(+,X,a),
            put_attribute(+,Y,a(2)),put_verifier(+,Y,a),
            X=Y
        ),
        As
    ),
    portray_clause(user_output, [X,Y,As]),
    false.
test :-
    false,
    mi(freeze(X,A=a), As),
    portray_clause(user_output, [X,A,As]),
    false.
test :-
    false,
    mi((freeze(X,A=a),X=x), As),
    portray_clause(user_output, [X,A,As]),
    false.
test :-
    false,
    % mi((freeze(A,A=a),freeze(B,B=b),freeze(C,C=c),[C,C]=[A,B]), As),
    mi((freeze(A,A=a),freeze(B,B=b),freeze(C,C=c),[D,D,D]=[A,B,C]), As),
    portray_clause(user_output, [A,B,C,D,As]),
    false.
test :-
    % RUST_LOG=warn ordines mi_attr code pi clpz/{ops,iso_ops,is}.pl
    % RUST_LOG=warn ordines -l mi_attr -l code -l pi -l clpz/ops -l clpz/iso_ops
    % false,
    mi(#=(X,1), As),
    portray_clause(user_output, [X,As]),
    false.
