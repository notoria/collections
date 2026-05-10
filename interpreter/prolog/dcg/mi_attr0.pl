:- library("avlt").
:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    DCGs.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

map(_G__1, []) --> [].
map(G__1, [E|Es]) --> call(G__1, E), map(G__1, Es).

foldl(_G__3, [], S, S) --> [].
foldl(G__3, [E|Es], S0, S) --> call(G__3, E, S0, S1), foldl(G__3, Es, S1, S).

map(_G__2, [], []) --> [].
map(G__2, [E0|Es0], [E|Es]) --> call(G__2, E0, E), map(G__2, Es0, Es).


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
get(verifier(Z))    --> state(s(_,Z,_)).
get(goal(Z))      --> state(s(_,_,Z)).

put(attribute(A)) --> state(s(_,B,C), s(A,B,C)).
put(verifier(B))    --> state(s(A,_,C), s(A,B,C)).
put(goal(C))      --> state(s(A,B,_), s(A,B,C)).

initialization -->
    get(attribute([])),
    get(verifier([])),
    get(goal([])).

%storage(attribute(As), As, 


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Meta-interpreter.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

mi(G, As) :-
    phrase(mi(G, As), _, _).
    %phrase(initialization, [Q0|_], [Q0]),
    %phrase(step([G]), [Q0|_], [Q]),
    %phrase(get(As), [Q|_], [Q]).


mi(G, As) -->
    initialization,
    step([G]),
    get(attribute(As)).
%mi(G, As0, As) -->
%    put(As0),
%    step([G]),
%    get(As).

solver([]).
solver([G0|Gs0]) :-
    G0 = G,
    % copy_term(G0, G),
    % unify(G0, G, As0, As),
    phrase(head_body(G), Gs0, Gs),
    solver(Gs0).

step([]) --> [].
step([G|_]) -->
    { '$variable'(G) }, !,
    { throw(error(instantiation_error,step//1)) }.
step([G|_]) -->
    { false },
    { writeq(call(G)), nl },
    { false }.
step([G0|Gs]) -->
    {   G0 =.. [call|[F|As0]],
        F =.. [N|As1],
        list_append(As1, As0, As),
        G =.. [N|As]
    },
    !,
    step([G|Gs]).
step([true|Gs]) -->
    !,
    step(Gs).
step([false|_]) -->
    !,
    { false }.
step([(G0,G)|Gs]) -->
    !,
    step([G0,G|Gs]).
step([(G0->G;_)|Gs]) -->
    step([G0]),
    !,
    step([G|Gs]).
step([(G;_)|Gs]) -->
    { G \= (_->_) },
    step([G|Gs]).
step([(_;G)|Gs]) -->
    step([G|Gs]).
step([(G0->G)|Gs]) -->
    step([G0]),
    !,
    step([G|Gs]).
step([put_attribute(S,V,D)|Gs]) -->
    !,
    put_attribute(S, V, D),
    step(Gs).
step([put_verifier(S,V,G__2)|Gs]) -->
    !,
    put_verifier(S, V, G__2),
    step(Gs).
step([put_goal(S,V,G__1)|Gs]) -->
    !,
    put_goal(S, V, G__1),
    step(Gs).
step([get_attribute(S,V,D)|Gs]) -->
    !,
    get_attribute(S, V, D),
    step(Gs).
step([get_verifier(S,V,G__2)|Gs]) -->
    !,
    get_verifier(S, V, G__2),
    step(Gs).
step([get_goal(S,V,G__1)|Gs]) -->
    !,
    get_goal(S, V, G__1),
    step(Gs).
step([G0|Gs0]) -->
    { copy(G0, G), phrase(head_body(G), Gs, Gs0) },
    unify(G0, G),
    invariants,
    step(Gs).

invariants -->
    get(attribute(Qs0)),
    { list_map(term_arg0(0), Qs0, Vs0), '$term_variables'(Vs0, Vs0) },
    get(verifier(Qs1)),
    { list_map(term_arg0(0), Qs1, Vs1), '$term_variables'(Vs1, Vs1) },
    % get(goal(Qs2)),
    % { list_map(term_arg0(0), Qs2, Vs2), '$term_variables'(Vs2, Vs2) },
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
    { list_map(term_arg0(0), Qs, Vs0), '$term_variables'(Vs0, Vs) }.

unify(Vs, G, G) -->
    { list_map('$variable', Vs), '$term_variables'(Vs, Vs) }, !.
unify(Vs, G0, G) -->
    {   phrase(equations(G0, G), Eqs0),
        phrase(map(unsafe_goal(Vs), Eqs0), Eqs)
        % permutation(Eqs1, Eqs)
    },
    % { writeq([G0,Eqs]), nl },
    foldl(trigger, Eqs, Gs, []),
    { G0 = G }, % { list_map(call, Eqs) },
    cleaner,
    invariants,
    step(Gs).

equations(X, Y) --> call('@equations'(X, Y)).

'@equations'(X, Y, Eqs0, Eqs) :-
    phrase('@equations'(Eqs0, X, Y), Eqs0, Eqs).

'@equations'(Eqs0, X, Y) -->
    { '$nonvariable'(X), '$nonvariable'(Y) }, !,
    {   term_functor(X, F), term_functor(Y, F),
        X =.. [N|Xs0], Y =.. [N|Ys0]
    },
    map('@equations'(Eqs0), Xs0, Ys0).
'@equations'(Eqs0, X, Y) -->
    { list_element([X=Y,Y=X], Eq), \+ list_map(\==(Eq), Eqs0) }, !.
'@equations'(Eqs0, X, Y) -->
    [X=Y].

unsafe_goal(Vs, G_0) -->
    { call(G_0), list_map('$variable', Vs), '$term_variables'(Vs, Vs) }, !.
unsafe_goal(_, G_0) -->
    [G_0].

trigger(X=Y, Gs0, Gs) -->
    foldl(call, [trigger(X,Y),trigger(Y,X)], Gs0, Gs),
    { X=Y }, cleaner, invariants. % It doesn't work.

trigger(X, Y, Gs0, Gs) -->
    { '$variable'(X) },
    get(verifier(Qs)),
    {   list_element(Qs, V-G__2s0), X == V,
        avlt_keys(pre, G__2s0, G__2s)
    }, !,
    foldl(trigger(X, Y), G__2s, Gs0, Gs).
trigger(_, _, Gs, Gs) --> [].

trigger(X, Y, G__2, Gs0, Gs) -->
    step([call(G__2,X,Y,Gs0,Gs)]).

cleaner -->
    get(attribute(Qs0)),
    { phrase(map(cleaner, Qs0), Qs1) },
    put(attribute(Qs1)),
    get(verifier(Qs2)),
    { phrase(map(cleaner, Qs2), Qs3), merger(Qs3, Qs4) },
    put(verifier(Qs4)),
    get(goal(Qs5)),
    { phrase(map(cleaner, Qs5), Qs6), merger(Qs6, Qs7) },
    put(goal(Qs7)).

cleaner(V-As) --> { '$variable'(V) }, !, [V-As].
cleaner(_) --> [].

merger(Qs0, Qs) :-
    list_foldl(list_select, [V0-Ts0,V1-Ts1], Qs0, Qs1),
    V0 == V1, !,
    avlt_merge(Ts0, Ts1, Ts),
    merger([V0-Ts|Qs1], Qs).
merger(Qs, Qs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Put.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

% put_attribute(S, V, D) -->
%     { '$variable'(S) },
%     !,
%     { throw(error(instantiation_error,put_attribute//3)) }.
% put_attribute(S, V, D) -->
%     { '$nonvariable'(V) },
%     !,
%     { throw(error(uninstantiation_error,put_attribute//3)) }.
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
    { '@simplify_attributes'(V, As, Qs1, Qs) },
    put(attribute(Qs)).
put_attribute(-, V, D) --> [].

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
    { '@simplify_attributes'(V, G__2s, Qs1, Qs) },
    put(verifier(Qs)).
put_verifier(-, V, G__2) --> [].

put_goal(+, V, G__1) -->
    get(goal(Qs0)),
    { list_select(V0-G__1s0, Qs0, Qs), V == V0 }, !,
    { avlt_insert(G__1, [], G__1s0, G__1s) },
    put(goal([V-G__1s|Qs])).
put_goal(+, V, G__1) -->
    get(goal(Qs)),
    { avlt_empty(G__1s0), avlt_insert(G__1, [], G__1s0, G__1s) },
    put(goal([V-G__1s|Qs])).
put_goal(-, V, G__1) -->
    get(goal(Qs0)),
    { list_select(V0-G__1s0, Qs0, Qs1), V == V0 },
    { avlt_remove(G__1, [], G__1s0, G__1s) }, !,
    { simplify(V, G__1s, Qs1, Qs) },
    put(goal(Qs)).
put_goal(-, V, G__1) --> [].

'@simplify_attributes'(_, t, Qs, Qs).
'@simplify_attributes'(W, t(K,V,H,L,R), Qs, [W-t(K,V,H,L,R)|Qs]).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Get.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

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

get_goal(+, V, G__1) -->
    get(goal(Qs)),
    { list_element(Qs, V0-G__1s0), V == V0 }, !,
    { avlt_search(G__1s0, G__1, []) }.
get_goal(-, V, G__1) -->
    get(goal(Qs)),
    { list_element(Qs, V0-G__1s0), V == V0 },
    { avlt_search(G__1s0, G__1, []) },
    !,
    { false }.
get_goal(-, V, G__1) --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Bodies.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_body(A=A) --> [].
head_body(p(a)) --> [].
head_body(p(b)) --> [].
head_body(variable(X)) --> { '$variable'(X) }.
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


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test.
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    false,
    mi(call(',', call(true), call(p, X)), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi((put_verifier(+,X,simple),X=a), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi((put_verifier(+,X,simple),put_verifier(+,Y,simple),X=Y), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi((put_attribute(+,X,a(1)),put_verifier(+,X,a),put_attribute(+,Y,a(2)),put_verifier(+,Y,a)), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi((put_attribute(+,X,a(1)),put_verifier(+,X,a),put_attribute(+,Y,a(2)),put_verifier(+,Y,a),X=Y), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi(freeze(X,A=a), As),
    writeq(As), nl,
    false.
test :-
    false,
    mi((freeze(X,A=a),X=x), As),
    writeq([As,X,A]), nl,
    false.
test :-
    % false,
    % mi((freeze(A,A=a),freeze(B,B=b),freeze(C,C=c),[C,C]=[A,B]), As),
    mi((freeze(A,A=a),freeze(B,B=b),freeze(C,C=c),[D,D,D]=[A,B,C]), As),
    writeq(As), nl,
    false.
