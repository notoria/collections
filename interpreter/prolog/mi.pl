% pr(A/N, [Cl|Cls]). Cs=cl(Head, Body, Rs), append(_, Rs, Body).

% [[]|Gss] -> [Gs|Gss]
% [[element("ab", E)]|Gss] -> [[], [element("b", E)]|Gss] -> [[element("b", E)]|Gss] -> [[], [element([], E)]|Gss] -> [[element([], E)]|Gss]

mi0(G) :-
    term_variables(G, Vs0),
    Vs =.. [vs|Vs0],
    mi_([[G]-Vs], Vs).

mi1(G) :-
    term_variables(G, Vs0),
    Vs =.. [vs|Vs0],
    mi([G], [], Vs, Vs).

% Reify backtracking.
mi(G) :-
    term_variables(G, Vs0),
    Vs =.. [vs|Vs0],
    % mi_([[G]-Vs], Vs).
    mi([G], [], Vs, Vs).
    % mi_([[G]-G], G).

% mi([], [], Vs, Vs) :- !.
mi([], _, Vs, Vs).
mi([], [Gs0|Gss0], _, Vs) :-
    mi(Gss0, Gs0, Vs).
mi([G0|Gs0], Gss0, Vs0, Vs) :-
    findall(Gs-Vs0, head_body(G0, Gs, Gs0), [Gs|Gss], Gss0),
    mi(Gss, Gs, Vs).


mi([], Gs0-Vs0, Vs) :-
    mi(Gs0, [], Vs0, Vs).
mi([Gs1|Gss0], Gs0-Vs0, Vs) :-
    mi(Gs0, [Gs1|Gss0], Vs0, Vs).

?- '$assemble'(mi_/2, [
    cut(block),
    indexing(switch_on_term(0,1,0,1,0)),
    choice(try_me_else(18)), % Level 0
    get(list,x(0)),
    unify(variable(x(0))),
    unify(variable(x(2))),
    get(structure((-)/2),x(0)),
    unify(constant([])),
    unify(local_value(x(1))),

    cut(get_level(x(0))), % Global.
    % Alternative to compile (;)/2, (->)/2 and !/0.
    cut(block),
    cut(get_level(x(1))), % Local.

    % TODO: How to set the number of arguments.
    % control(noa(3)),
    % choice(try(2)),
    % choice(trust(4)),

    choice(try_me_else(4)), % Level 1
    get(list,x(2)),
    cut(cut(x(1))),
    control(proceed),

    choice(trust_me), % Level 1
    get(constant([]),x(2)),
    cut(cut(x(0))),
    control(proceed),

    choice(trust_me), % Level 0
    control(allocate(2)),
    get(list,x(0)),
    unify(variable(x(0))),
    unify(variable(x(2))),
    get(variable(y(0)),x(1)),
    get(structure((-)/2),x(0)),
    unify(variable(x(0))),
    unify(variable(x(1))),
    put(variable(y(1)),x(3)),
    control(call(step/4,2)),
    put(unsafe_value(y(1)),x(0)),
    put(unsafe_value(y(0)),x(1)),
    control(deallocate),
    control(execute(mi_/2))
]).

% mi__ --> state(s([[]|_], [Vs|_], Vs)).
% mi__ --> state(s([Gs0|Gss0], [Vs0|Vss0], Vs), s(Gss, Vss, Vs)),
%     {   step(Gs0, Vs0, Gss0, Gss),
%     }.

% mi_([[]-Vs|_], Vs).
% mi_([Gs0-Vs0|Gss0], Vs) :-
%     step(Gs0, Vs0, Gss0, Gss),
%     % findall(Gs-Vs0, step(Gs0, Gs), Gss, Gss0),
%     mi_(Gss, Vs).

step([], _, Gss, Gss).
step([G0|Gs0], Vs0, Gss0, Gss) :-
    findall(Gs-Vs0, head_body(G0, Gs, Gs0), Gss, Gss0).
% step(Gs0, Vs0, Gss0, Gss) :-
%     findall(Gs-Vs0, step(Gs0, Gs), Gss, Gss0),

step([G|Gs0], Gs) :-
    head_body(G, Gs, Gs0).

% head_body(call(G_1, A), [G_0|Rs], Rs) :-
%     G_1 =.. As0,
%     append(As0, [A], As),
%     G_0 =.. As.
head_body(G, [G_0|Rs], Rs) :-
    nonvar(G),
    functor(G, call, _),
    G =.. [call, F|As],
    % assemble_goal(F, As, G_0).
    F =.. As0,
    append(As0, As, Zs),
    G_0 =.. Zs.
head_body(false, _, _) :-
    false.
head_body(true, Rs, Rs).
% head_body((G0, G1), [G0, G1|Rs], Rs).
head_body((G0, G1), Rs0, Rs) :-
    head_body(G0, Rs0, Rs1),
    head_body(G1, Rs1, Rs).
% head_body((G0 ; G1), [G|Rs], Rs) :-
%     element([G0, G1], G).
head_body((G0 ; G1), Rs0, Rs) :-
    element([G0, G1], G),
    head_body(G, Rs0, Rs).
head_body(A=A, Rs, Rs).
head_body(element([A|_], A), Rs, Rs).
head_body(element([_|As], A), [element(As, A)|Rs], Rs).
head_body(map(_, []), Rs, Rs).
head_body(map(G_1, [A|As]), [call(G_1, A), map(G_1, As)|Rs], Rs).
head_body(p(_), Rs, Rs).
head_body(p(a), Rs, Rs).


assemble_goal(A, As, G_0) :-
    atom(A), !,
    G_0 =.. [A|As].
assemble_goal(F, As, G_0) :-
    compound(F),
    F =.. As0,
    append(As0, As, Zs),
    G_0 =.. Zs.
