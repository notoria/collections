:- library("dcg").
:- library("list").


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Utils
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

identity(E) --> [E].

foldl(GR__3, [], S, S) --> [].
foldl(GR__3, [E|Es], S0, S) --> call(GR__3, E, S0, S1), foldl(GR__3, Es, S1, S).

map(GR__1, []) --> [].
map(GR__1, [E|Es]) --> call(GR__1, E), map(GR__1, Es).

contain(GR__0) --> [Es], { phrase(call(GR__0), Es) }.
contain(GR__1, E) --> [Es], { phrase(call(GR__1, E), Es) }.
contain(GR__2, E0, E) --> [Es], { phrase(call(GR__2, E0, E), Es) }.
contain(GR__3, E0, E1, E) --> [Es], { phrase(call(GR__3, E0, E1, E), Es) }.

phrase_call(GR__1, E, Es) :-
    phrase(call(GR__1, E), Es).

phrase_map(GR__1, [], []).
phrase_map(GR__1, [Es0|Ess0], [Es|Ess]) :-
    phrase(call(GR__1, Es0), Es),
    phrase_map(GR__1, Ess0, Ess).

% phrase_foldl(GR__3, [], [], S, S).
% phrase_foldl(GR__3, [Es0|Ess0], [Es|Ess], S0, S) :-
%     phrase(call(GR__3, Es0, S0, S1), Es),
%     phrase_foldl(GR__3, Ess0, Ess, S1, S).

% Test:
% ?- T = p(Z,h(Z,W),f(W)), phrase(post_order(T), Ts).

post_order(T, Ts) :-
    phrase(post_order(T), Ts).

post_order(T) -->
    { variable(T) }, !, [T].
post_order(T) -->
    { atomic(T) }, !, [T].
post_order(T) -->
    { compound(T) }, !, { T =.. [_|Ts] }, map(post_order, Ts), [T].


% Test:
% ?- T = p(f(X),h(Y,f(a)),Y), phrase(pre_order(T), Ts).

pre_order(T, Ts) :-
    phrase(pre_order(T), Ts).

pre_order(T) -->
    { variable(T) }, !, [T].
pre_order(T) -->
    { atomic(T) }, !, [T].
pre_order(T) -->
    { compound(T) }, !, [T], { T =.. [_|Ts] }, map(pre_order, Ts).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

dedup(Ts) --> dedup_([], Ts).

dedup_(Ts0, []) --> [].
dedup_(Ts0, [T|Ts]) -->
    { list_element(Ts0, T0), T0 == T }, !,
    dedup_(Ts0, Ts).
dedup_(Ts0, [T|Ts]) -->
    [T],
    dedup_([T|Ts0], Ts).


term_variables(T) --> term_variables_([T]).
term_variables_([]) --> [].
term_variables_([T|Ts]) -->
    { variable(T) }, !,
    [T],
    term_variables_(Ts).
term_variables_([T|Ts]) -->
    { atomic(T) }, !,
    term_variables_(Ts).
term_variables_([T|Ts]) -->
    { compound(T) }, !,
    { T =.. [_|Ts0] },
    term_variables_(Ts0),
    term_variables_(Ts).


term_singletons(T, Vs) :-
    phrase(term_variables(T), Vs0),
    phrase(term_singletons_(Vs0, Vs0), Vs).

unique_(Vs, V) :-
    list_select(V0, Vs, Vs0),
    V0 == V, !,
    map(\==(V), Vs0).

term_singletons_(Vs0, []) --> [].
term_singletons_(Vs0, [V|Vs]) -->
    { \+ unique_(Vs0, V) }, !,
    term_singletons_(Vs0, Vs).
term_singletons_(Vs0, [V|Vs]) -->
    [V],
    term_singletons_(Vs0, Vs).


terms_filter(G_1, [], []).
terms_filter(G_1, [E|Es0], Es) :-
    call(G_1, E), !,
    Es = [E|Es1],
    terms_filter(G_1, Es0, Es1).
terms_filter(G_1, [_|Es0], Es1) :-
    terms_filter(G_1, Es0, Es1).


index_(E, N0, N) --> [N0-E], { succ(N0, N) }.

unfold_and_(G) --> { \+ subsumes_term((_,_), G) }, !, [G].
unfold_and_((G0, G)) --> unfold_and_(G0), unfold_and_(G).


deduplicate_cut([]) --> [].
deduplicate_cut([!,!|Gs]) --> !, deduplicate_cut([!|Gs]).
deduplicate_cut([G|Gs]) --> [G], deduplicate_cut(Gs).


% Put.
constraint(put(variable(V),A)) --> [put(V),put(A)].
constraint(put(value(V),A)) --> [get(V),put(A)].
constraint(put(unsafe_value(V),A)) --> [get(V),put(A)].
constraint(put(structure(_),X)) --> [put(X)].
constraint(put(list,X)) --> [put(X)].
constraint(put(constant(_),A)) --> [put(A)].
% Get.
constraint(get(variable(V),A)) --> [get(A),put(V)].
constraint(get(value(V),A)) --> [get(A),get(V)].
constraint(get(structure(_),X)) --> [get(X)].
constraint(get(list,X)) --> [get(X)].
constraint(get(constant(_),A)) --> [get(A)].
% Set
constraint(set(variable(V))) --> [put(V)].
constraint(set(value(V))) --> [get(V)].
constraint(set(local_value(V))) --> [get(V)].
constraint(set(constant(_))) --> [].
constraint(set(void(_))) --> [].
% Unify
constraint(unify(variable(V))) --> [put(V)].
constraint(unify(value(V))) --> [get(V)].
constraint(unify(local_value(V))) --> [get(V)].
constraint(unify(constant(_))) --> [].
constraint(unify(void(_))) --> [].
% Control
constraint(control(_)) --> [].
% Choice
constraint(choice(_)) --> [].
% Indexing
constraint(indexing(_)) --> [].
% Cut
constraint(cut(block)) --> [].
constraint(cut(neck)) --> [].
constraint(cut(cut(V))) --> [get(V)].
constraint(cut(get(V))) --> [put(V)].
constraint(cut(set(V))) --> [get(V)].


% Put.
registers(put(variable(V),A)) --> [V,A].
registers(put(value(V),A)) --> [V,A].
registers(put(unsafe_value(V),A)) --> [V,A].
registers(put(structure(_),X)) --> [X].
registers(put(list,X)) --> [X].
registers(put(constant(_),A)) --> [A].
% Get.
registers(get(variable(V),A)) --> [A,V].
registers(get(value(V),A)) --> [A,V].
registers(get(structure(_),X)) --> [X].
registers(get(list,X)) --> [X].
registers(get(constant(_),A)) --> [A].
% Set
registers(set(variable(V))) --> [V].
registers(set(value(V))) --> [V].
registers(set(local_value(V))) --> [V].
registers(set(constant(_))) --> [].
registers(set(void(_))) --> [].
% Unify
registers(unify(variable(V))) --> [V].
registers(unify(value(V))) --> [V].
registers(unify(local_value(V))) --> [V].
registers(unify(constant(_))) --> [].
registers(unify(void(_))) --> [].
% Control
registers(control(_)) --> [].
% Choice
registers(choice(_)) --> [].
% Indexing
registers(indexing(_)) --> [].
% Cut
registers(cut(block)) --> [].
registers(cut(neck)) --> [].
registers(cut(cut(V))) --> [V].
registers(cut(get(V))) --> [V].
registers(cut(set(V))) --> [V].


pi_structure(PI, T) :-
    PI @= ('.')/2, !,
    T = list.
pi_structure(PI, structure(PI)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Last Call Optimization
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

last_call_optimization([], []).
last_call_optimization([Is0|Iss0], [Is0|Iss]) :-
    list_append(Iss1, [Is1], Iss0),
    list_foldl(call, [list_last,list_last], Iss0, I),
    last_call_optimization(I, Iss0, Iss).

last_call_optimization(control(call(PI,_)), Iss0, Iss) :-
    list_append(Iss1, [Is0], Iss0),
    list_append(Is0, [Is], Iss),
    list_append(Iss1, [Is], Iss).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Variables
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

variables(_, [], []).
variables(_, [Is], [Is]) :-
    !,
    once(phrase(map(registers, Is), Vs)),
    phrase(map(temporary, Vs), Xs),
    list_map(copy_term(x(_)), Xs),
    phrase(map(trim, Is), Ns),
    list_map(=(0), Ns).
variables(_, [Is|Iss0], [[control(allocate(N))|Is]|Iss]) :-
    once(phrase(map(contain(map(registers)), [Is|Iss0]), Vss)),
    % Permanent
    list_append([Y|Vs0], Vs1, Vs),
    Vss1 = [Vs|Vss0],
    phrase(map(contain(map(permanent)), Vss1), Vss2),
    list_foldl(call, [list_map(list_reversed),list_reversed], Vss2, Vss),
    phrase(permanents(Vss, [], Ws), Ys0),
    list_foldl(label_permanent, Ys0, 0, _),
    % Temporary
    phrase(map(map(temporary), Vss1), Xs),
    list_map(copy_term(x(_)), Xs),
    % Trim
    phrase(map(contain(map(permanent)), Vss1), Yss0),
    list_map('$terms_uniques', Yss0, Yss),
    phrase(map(map(identity), Yss), Ys),
    list_map(list_length, [Ys|Yss], [N|Ns]),
    phrase(map(contain(map(trim)), Iss0), Nss),
    list_foldl(trimmer, Ns, s(Nss,N), s([],0)),
    % Last call optimization
    last_call_optimization(Iss0, Iss).

variables(_, []).
variables(Y, [Is|Iss]) :-
    once(phrase(map(contain(map(registers)), [Is|Iss]), Vss)),
    phrase(map(contain(map(trim)), Iss), Nss),
    % writeq(variables([Is|Iss])), nl,
    variables_(Y, Nss, Vss).

variables_(Y, Nss, [Vs0,Vs1|Vss0]) :-
    !,
    list_append([Y|Vs0], Vs1, Vs),
    Vss1 = [Vs|Vss0],
    phrase(map(contain(map(permanent)), Vss1), Vss2),
    list_foldl(call, [list_map(list_reversed),list_reversed], Vss2, Vss),
    phrase(permanents(Vss, [], Ws), Ys0),
    list_foldl(label_permanent, Ys0, 0, _),
    phrase(map(map(temporary), Vss1), Xs),
    list_map(copy_term(x(_)), Xs),
    phrase(map(contain(map(permanent)), Vss1), Yss0),
    list_map('$terms_uniques', Yss0, Yss),
    phrase(map(map(identity), Yss), Ys),
    list_map(list_length, [Ys|Yss], [N|Ns]),
    list_foldl(trimmer, Ns, s(Nss,N), s([],0)).
variables_(_, Nss, Vss) :-
    phrase(map(map(temporary), Vss), Xs),
    list_map(copy_term(x(_)), Xs),
    list_map(list_map(=(0)), Nss).

trim(control(call(_,N))) --> !, [N].
trim(_)                  --> [].

trimmer(M, s([Ns|Nss],N0), s(Nss,N)) :-
    list_map(=(N0), Ns),
    '$number_sub'(N0, M, N).

permanent(V)    --> { variable(V) }, !, [V].
permanent(y(N)) --> !, [y(N)].
permanent(_)    --> [].

permanents([], Ws, Ws) --> [].
permanents([Vs|Vss], Ws0, Ws) -->
    foldl(permanent(Vss), Vs, Ws0, Ws1),
    permanents(Vss, Ws1, Ws).

permanent(Vss, V, Ws0, Ws) -->
    { list_element(Ws0, W), W == V }, !,
    { Ws = Ws0 }.
permanent(Vss, V, Ws0, Ws) -->
    { list_element(Vss, Vs), list_element(Vs, W), W == V }, !,
    { Ws = [W|Ws0] },
    [W].
permanent(Vss, _, Ws, Ws) --> [].

label_permanent(y(N0), N0, N) :-
    succ(N0, N).

temporary(V)    --> { variable(V) }, !, [V].
temporary(x(N)) --> !, [x(N)].
temporary(_)    --> [].


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Query
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

query_instr(q(Gs), Ps0, Ps) -->
    generate([], Gs, Ps0, Ps).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Clause
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

clause_instr(c(H,Gs), Ps0, Ps) -->
    generate([H], Gs, Ps0, Ps).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Phase1
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

generate(Hs, Gs, Ps0, Ps) -->
    foldl(
        call,
        [foldl(contain(head_instr), Hs),foldl(contain(goal_instr), Gs)],
        Ps0,
        Ps
    ).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Goal
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

goal_instr(T, Ps0, Ps) -->
    { T @\= ! }, !,
    { functor(T, A, M), T =.. [A|Ts] },
    foldl(put_arg, Ts, s(Ps0,0), s(Ps,_)),
    [control(call(A/M,_))].
goal_instr(!, Ps0, Ps) -->
    { list_element(Ps0, T-V), T == ! }, !,
    { Ps = Ps0 },
    [cut(cut(V))].
goal_instr(!, Ps, [!-y(N)|Ps]) -->
    [cut(cut(y(N)))].

put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { list_element(Ps0, T0-V), T0 == T }, !,
    { Ps = Ps0, succ(N0, N) },
    [put(variable(V),x(N0))].
put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { variable(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [put(variable(V),x(N0))].
put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { atomic(T) }, !,
    { Ps = Ps0 },
    [put(constant(T),x(N0))].
put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { compound(T) }, !,
    { Ps = [T-V|Ps2], succ(N0, N) },
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S)
    },
    foldl(put_str, As, Ps0, Ps1),
    [put(S,x(N0))],
    foldl(set_instr, As, Ps1, Ps2),
    [get(variable(V),x(N0))].

put_str(T, Ps0, Ps) -->
    { variable(T) }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { atomic(T) }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { list_element(Ps0, T0-_), T0 == T }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { compound(T) }, !,
    { Ps = [T-V|Ps1] },
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S)
    },
    [put(S,x(N))],
    foldl(set_instr, As, Ps0, Ps1),
    [get(variable(V),x(N))].

set_instr(T, Ps0, Ps) -->
    { list_element(Ps0, T0-V), T0 == T }, !,
    { Ps = Ps0 },
    [set(variable(V))].
set_instr(T, Ps0, Ps) -->
    { variable(T) }, !,
    { Ps = [T-V|Ps0] },
    [set(variable(V))].
set_instr(T, Ps0, Ps) -->
    { atomic(T) }, !,
    { Ps = Ps0 },
    [set(constant(T))].
set_instr(T, _, _) -->
    { compound(T) }, !,
    { throw(error(unknown(T),set_instr//3)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Head
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_instr(T, Ps, Ps) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,head_instr//3)) }.
head_instr(T, Ps, Ps) -->
    { atomic(T) }, !.
head_instr(T, Ps0, Ps) -->
    { compound(T) }, !,
    { T =.. [_|Ts] },
    foldl(get_arg, Ts, s(Ps0,0), s(Ps,_)).

get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { list_element(Ps0, T0-V), T0 == T }, !,
    { Ps = Ps0, succ(N0, N) },
    [get(variable(V),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { variable(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [get(variable(V),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { atomic(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [get(constant(T),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { compound(T) }, !,
    { Ps = [T-V|Ps2], succ(N0, N) },
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S)
    },
    [get(variable(V),x(N0))],
    [get(S,x(N0))],
    foldl(unify_instr, As, s(Ps0,Ts), s(Ps1,[])),
    foldl(get_str, Ts, Ps1, Ps2).

% get_str(T, Ps, Ps) -->
%     { variable(T) }, !.
% get_str(T, Ps, Ps) -->
%     { atomic(T) }, !.
get_str(T-V0, Ps0, [T-V|Ps]) -->
    { compound(T) }, !,
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S),
        list_select(T0-V0, Ps0, Ps1),
        T0 == T, !
    },
    [get(variable(V),V0)],
    [get(S,V0)],
    foldl(unify_instr, As, s(Ps1,Ts), s(Ps2,[])),
    foldl(get_str, Ts, Ps2, Ps).

unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { list_element(Ps0, T0-V), T0 == T }, !,
    { Ps = Ps0, Ts = Ts0 },
    [unify(variable(V))].
unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { variable(T) }, !,
    { Ps = [T-V|Ps0], Ts = Ts0 },
    [unify(variable(V))].
unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { atomic(T) }, !,
    { Ps = Ps0, Ts = Ts0 },
    [unify(constant(T))].
unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { compound(T) }, !,
    { Ps = [T-x(N)|Ps0], Ts0 = [T-x(N)|Ts] },
    [unify(variable(x(N)))].

% unify_instr(Ps0, T, Ps1, Ps) -->
%     { list_element(Ps0, T0-V), T0 == T }, !,
%     { Ps = Ps1 },
%     [unify(variable(V))].
% unify_instr(_, T, Ps0, Ps) -->
%     { list_element(Ps0, T0-V), T0 == T }, !,
%     { Ps = Ps0 },
%     [unify(variable(V))].
% unify_instr(_, T, Ps0, Ps) -->
%     { variable(T) }, !,
%     { Ps = [T-V|Ps0] },
%     [unify(variable(V))].
% unify_instr(_, T, Ps0, Ps) -->
%     { atomic(T) }, !,
%     { Ps = Ps0 },
%     [unify(constant(T))].
% unify_instr(_, T, Ps0, Ps) -->
%     { compound(T) }, !,
%     { Ps = [T-x(N)|Ps0] },
%     [unify(variable(x(N)))].



/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Test
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

test :-
    false,
    T = p(f(X),h(Y,f(a)),Y),
    phrase(head_instr(T, [], Ps), Is),
    writeq([Ps,Is]), nl,
    false.
test :-
    false,
    T = p(f(X),h(Y,f(X)),Y),
    phrase(head_instr(T, [], Ps), Is),
    writeq([Ps,Is]), nl,
    false.
test :-
    false,
    T = p(Z,h(Z,W),f(W)),
    phrase(goal_instr(T, [], Ps), Is),
    writeq([Ps,Is]), nl,
    false.
test :-
    false,
    T = p(h(Z,f(W))),
    phrase(goal_instr(T, [], Ps), Is),
    writeq([Ps,Is]), nl,
    false.
test :-
    %false,
    Cl = c(p(A,B),[q(A,B),!,r(B,C),true]),
    % Cl = c(p(f(X),h(Y,f(a)),Y), []),
    Ps0 = [!-Y0],
    phrase(clause_instr(Cl, Ps0, Ps), Iss0),
    writeq(Ps0-Ps), nl,
    writeq(Iss0), nl,
    variables(Y0, Iss0),
    writeq(Iss0), nl,
    false.

