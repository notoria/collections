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
    { term_variable(T) }, !, [T].
post_order(T) -->
    { term_atomic(T) }, !, [T].
post_order(T) -->
    { term_compound(T) }, !, { T =.. [_|Ts] }, map(post_order, Ts), [T].


% Test:
% ?- T = p(f(X),h(Y,f(a)),Y), phrase(pre_order(T), Ts).

pre_order(T, Ts) :-
    phrase(pre_order(T), Ts).

pre_order(T) -->
    { term_variable(T) }, !, [T].
pre_order(T) -->
    { term_atomic(T) }, !, [T].
pre_order(T) -->
    { term_compound(T) }, !, [T], { T =.. [_|Ts] }, map(pre_order, Ts).

pair_key_value(K-V, K, V).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

%<Allocation> <Head> <Neck> <Get> <Body> <Deallocation> [control(proceed)]
load(live(Z)) --> state(s(Z,_,_,_,_,_,_)).
load(head(Z)) --> state(s(_,Z,_,_,_,_,_)).
load(neck(Z)) --> state(s(_,_,Z,_,_,_,_)).
load(get(Z))  --> state(s(_,_,_,Z,_,_,_)).
load(body(Z)) --> state(s(_,_,_,_,Z,_,_)).
load(dead(Z)) --> state(s(_,_,_,_,_,Z,_)).
load(ctrl(Z)) --> state(s(_,_,_,_,_,_,Z)).

store(live(A)) --> state(s(_,B,C,D,E,F,G), s(A,B,C,D,E,F,G)).
store(head(B)) --> state(s(A,_,C,D,E,F,G), s(A,B,C,D,E,F,G)).
store(neck(C)) --> state(s(A,B,_,D,E,F,G), s(A,B,C,D,E,F,G)).
store(get(D))  --> state(s(A,B,C,_,E,F,G), s(A,B,C,D,E,F,G)).
store(body(E)) --> state(s(A,B,C,D,_,F,G), s(A,B,C,D,E,F,G)).
store(dead(F)) --> state(s(A,B,C,D,E,_,G), s(A,B,C,D,E,F,G)).
store(ctrl(G)) --> state(s(A,B,C,D,E,F,_), s(A,B,C,D,E,F,G)).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Phase 1
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

phase1(T, Cs) :-
    phrase(phase1(T), [Cl]).

phase1(T) -->
    { term_variable(T) }, !,
    { throw(error(instantiation_error,phase1//1)) }.
phase1(H) -->
    % { \+ (list_element([(_:-_),(?-_)], T), subsumes(T, H)) }, !,
    { \+ subsumes((_:-_), H), \+ subsumes((?-_), H) }, !,
    [c(H,[])].
phase1((H:-B)) -->
    { phrase(unfold_conjunction(B), Gs0), phrase(deduplicate_cut(Gs0), Gs) },
    [c(H,Gs)].
phase1((?-B)) -->
    { phrase(unfold_conjunction(B), Gs0), phrase(deduplicate_cut(Gs0), Gs) },
    [q(Gs)].

unfold_conjunction(G) -->
    { term_variable(G) }, !,
    { throw(error(instantiation_error,unfold_conjunction//1)) }.
unfold_conjunction(G) -->
    { \+ subsumes((_,_), G) }, !,
    [G].
unfold_conjunction((G0, G)) -->
    unfold_conjunction(G0),
    unfold_conjunction(G).

deduplicate_cut([]) --> [].
deduplicate_cut([!,!|Gs]) --> !, deduplicate_cut([!|Gs]).
deduplicate_cut([G|Gs]) --> [G], deduplicate_cut(Gs).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Phase 2
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Compiler
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

%<Allocation> <Head> <Neck> <Get> <Body> <Deallocation> [control(proceed)]
generate(Hs, Gs) -->
    load(live([])),
    load(head([])),
    load(neck([])),
    load(get([])),
    load(body([])),
    load(dead([])),
    load(ctrl([control(proceed)])),
    foldl(call, [compile_head(Hs),compile_body(Gs)], [], _),
    variables(Yss),
    local_pass(Yss),
    register_allocation,
    { true }.

compile_head(Hs, Ps0, Ps) -->
    { phrase(foldl(head_instr, Hs, Ps0, Ps), Is) },
    store(head(Is)).

compile_body(Gs0, Ps0, Ps) -->
    neck_cut(Gs0, Gs),
    get_cut(Gs, Ps0, Ps1),
    % body_instr(Gs, Ps1, Ps).
    { phrase(foldl(contain(goal_instr), Gs, Ps1, Ps), Iss) },
    store(body(Iss)).

neck_cut([!|Gs0], Gs) --> !, { Gs = Gs0 }, store(neck([cut(neck)])).
neck_cut(Gs, Gs)      --> [].

get_cut(Gs, Ps0, Ps) -->
    { list_element(Gs, !) }, !,
    { Ps = [!-Y|Ps0] },
    store(get([cut(get(Y))])).
get_cut(_, Ps, Ps)  --> [].

variables(Yss) -->
    load(head(Is)),
    load(body(Iss)),
    '@variables'(Is, Iss, Yss).

'@variables'(Is, [], []) -->
    % Temporary
    {   phrase(map(iregisters, Is), Vs),
        phrase(map(temporary, Vs), Xs),
        list_map(copy(x(_)), Xs)
    }.
'@variables'(Is0, [Is1], [[]]) -->
    !,
    % Temporary & Environment trimming
    {   list_append(Is0, Is1, Is),
        phrase(map(iregisters, Is), Vs),
        phrase(map(temporary, Vs), Xs),
        list_map(copy(x(_)), Xs),
        phrase(map(trim, Is1), Ns),
        list_map(=(0), Ns)
    }.
'@variables'(Is0, [Is1|Iss], Yss) -->
    % Settings
    {   list_append(Is0, Is1, Is),
        list_map(registers, [Is|Iss], [Vs0|Vss0])
    },
    variables_cut(Vs0, Vs),
    { Vss = [Vs|Vss0] },
    % Permanent
    {   list_map(permanents, Vss, Wss0),
        list_foldl(call, [list_map(list_reversed),list_reversed], Wss0, Wss),
        phrase(permanents(Wss, [], Ws), Yss0),
        phrase(map(map(identity), Yss0), Ys0),
        list_foldl(label_permanent, Ys0, 0, _)
    },
    % Temporary
    {   phrase(map(map(temporary), Vss), Xs),
        list_map(copy(x(_)), Xs)
    },
    % Environment trimming
    {   phrase(map(contain(map(trim)), [Is1|Iss]), Nss),
        list_foldl(call, [list_map(list_reversed),list_reversed], Yss0, Yss),
        phrase(map(map(identity), Yss), Ys),
        list_map(list_length, [Ys|Yss], [N|Ns]),
        list_foldl(trimmer, Ns, s(Nss,N), s([],0))
    },
    store(live([control(allocate(N))])),
    store(dead([control(deallocate)])).

variables_cut(Vs0, Vs) -->
    load(get([cut(get(Y))])), !,
    { Vs = [Y|Vs0] }.
variables_cut(Vs, Vs) --> [].

local_pass(Yss) -->
    foldl(call, [local_head,local_body(Yss)], [], _).

local_head(Ps0, Ps) -->
    load(head(Is0)),
    { phrase(foldl(local_head, Is0, Ps0, Ps), Is) },
    store(head(Is)).

local_head(I, Ps0, Ps) --> local([], I, Ps0, Ps).

local_body(Yss, Ps0, Ps) -->
    load(body(Iss0)),
    { list_equisized(Iss0, IYs), list_map(pair_key_value, IYs, Iss0, Yss) },
    { phrase(foldl(local_goal, IYs, Ps0, Ps), Iss) },
    store(body(Iss)).

local_goal(Is0-Ys, Ps0, Ps) -->
    [Is],
    { phrase(foldl(local(Ys), Is0, Ps0, Ps1), Is) },
    { phrase(map(local_only, Ps1), Ps) }.

local_only(V-Storage) --> '@local_only'(V, V-Storage).

'@local_only'(x(_), _) --> [].
'@local_only'(y(_), E) --> [E].

local(_, I, _, _) -->
    { term_variable(I) }, !,
    { throw(error(instantiation_error,local//4)) }.
local(Ys, put(variable(y(N)),A), Ps0, Ps) -->
    { list_element(Ys, y(N)), list_select(y(N)-stack, Ps0, Ps1) }, !,
    { Ps = [y(N)-heap|Ps1] },
    [put(unsafe_value(y(N)),A)].
local(_, put(variable(V),A), Ps0, Ps) -->
    { list_element(Ps0, V0-_), V0 == V }, !,
    { Ps = Ps0 },
    [put(value(V),A)].
local(_, put(variable(x(N)),A), Ps0, Ps) -->
    !,
    { Ps = [x(N)-heap|Ps0] },
    [put(variable(x(N)),A)].
local(_, put(variable(y(N)),A), Ps0, Ps) -->
    !,
    { Ps = [y(N)-stack|Ps0] },
    [put(variable(y(N)),A)].
local(_, put(V,A), Ps0, Ps) -->
    { list_element([structure(_),list,constant(_)], V) }, !,
    { Ps = [A-heap|Ps0] },
    [put(V,A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    { list_element(Ps0, V0-_), V0 == V }, !,
    { Ps = Ps0 },
    [get(value(V),A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    !,
    { Ps = [V-reg|Ps0] },
    [get(variable(V),A)].
local(_, get(V,A), Ps0, Ps) -->
    { list_element([structure(_),list,constant(_)], V) }, !,
    { Ps = [A-heap|Ps0] },
    [get(V,A)].
local(_, set(variable(V)), Ps0, Ps) -->
    { list_element(Ps0, V0-heap), V0 == V }, !,
    { Ps = Ps0 },
    [set(value(V))].
local(_, set(variable(V)), Ps0, Ps) -->
    { list_select(V0-_, Ps0, Ps1), V0 == V }, !,
    { Ps = [V-heap|Ps1] },
    [set(local_value(V))].
local(_, set(variable(V)), Ps0, Ps) -->
    !,
    { Ps = [V-heap|Ps0] },
    [set(variable(V))].
local(_, set(constant(C)), Ps0, Ps) -->
    !,
    { Ps = Ps0 },
    [set(constant(C))].
local(_, unify(variable(V)), Ps0, Ps) -->
    { list_element(Ps0, V0-heap), V0 == V }, !,
    { Ps = Ps0 },
    [unify(value(V))].
local(_, unify(variable(V)), Ps0, Ps) -->
    { list_select(V0-_, Ps0, Ps1), V0 == V }, !,
    { Ps = [V-heap|Ps1] },
    [unify(local_value(V))].
local(_, unify(variable(V)), Ps0, Ps) -->
    !,
    { Ps = [V-heap|Ps0] },
    [unify(variable(V))].
local(_, unify(constant(C)), Ps0, Ps) -->
    !,
    { Ps = Ps0 },
    [unify(constant(C))].
local(_, control(I), Ps, Ps) -->
    !,
    [control(I)].
local(_, cut(I), Ps, Ps) -->
    !,
    [cut(I)].
local(_, I, _, _) -->
    { throw(error(domain_error(instruction,I),local//4)) }.

register_allocation -->
    % constraints_head(Cs0),
    % constraints_body(Css0),
    % { writeq(Cs0-Css0), nl },
    load(head(Is)),
    load(body(Iss)),
    { constraintss(Is, Iss) },
    % foldl(constraintss, Css0, Cs0, []),
    { true }.

constraintss(Is, []) :-
    temporary_constraints(puts, Is, Cs),
    list_foldl(constraintss, [Is-[]], Cs, []).
constraintss(Is0, [Is1|Iss]) :-
    temporary_constraints(puts, Is0, Cs),
    list_map(temporary_constraints(gets), [Is1|Iss], Css),
    list_append(Is0, Is1, Is),
    list_equisized([Is|Iss], ICs),
    list_map(pair_key_value, ICs, [Is|Iss], Css),
    list_foldl(constraintss, ICs, Cs, []).

constraintss(Is-Cs2, Cs0, []) :-
    phrase(map(constraint, Is), Cs1),
    phrase(map(temporary_constraint, Cs1), Cs3),
    writeq(c(Is,Cs3)), nl,
    phrase(map(map(identity), [Cs0,Cs3,Cs2]), Cs),
    label_registers(Cs).

temporary_constraints(G_2, Is, Cs) :-
    G_2s = [registers,temporaries,grounds,'$terms_uniques',list_reversed,G_2],
    list_foldl(call, G_2s, Is, Cs).

temporary_constraint(put(V)) --> temporary_constraint(V, put(V)).
temporary_constraint(get(V)) --> temporary_constraint(V, get(V)).

temporary_constraint(x(_), E) --> [E].
temporary_constraint(y(_), E) --> [].

grounds(Ts0, Ts) :-
    phrase(map(ground, Ts0), Ts).

grounds(Ts) --> map(ground, Ts).

ground(T) --> { term_ground(T) }, !, [T].
ground(_) --> [].

label_registers(Cs) :-
    writeq(Cs), nl.

label_registers_puts(X, Cs0, Cs) :-
    list_append(Cs1, [put(X0)|_], Cs0),
    X0 == X, !,
    Cs = Cs1.
label_registers_puts(_, Cs, Cs).

label_registers_gets(X, Cs0, Cs) :-
    % list_append(Cs1, [get(X0)|Cs2], Cs0), X0 == X,
    list_append(Cs1, Cs2, Cs0),
    list_map(\==(get(X)), Cs2), !,
    Cs = Cs1.

% Constraints.
puts(Ts0, Ts) :-
    phrase(map(put, Ts0), Ts).

gets(Ts0, Ts) :-
    phrase(map(get, Ts0), Ts).

puts(Ts) --> map(put, Ts).
gets(Ts) --> map(get, Ts).

put(T) --> [put(T)].
get(T) --> [get(T)].

% Put.
constraint(put(V,A)) --> constraint_put(V), [put(A)].
% Get.
constraint(get(V,A)) --> [get(A)], constraint_get(V).
% Set
constraint(set(V)) --> constraint_set(V).
% Unify
constraint(unify(V)) --> constraint_unify(V).
% Control
constraint(control(_)) --> [].
% Choice
constraint(choice(_)) --> [].
% Indexing
constraint(indexing(_)) --> [].
% Cut
constraint(cut(V)) --> constraint_cut(V).

% Put.
constraint_put(variable(V)) --> [put(V)].
constraint_put(value(V)) --> [get(V)].
constraint_put(unsafe_value(V)) --> [get(V)].
constraint_put(structure(_)) --> [].
constraint_put(list) --> [].
constraint_put(constant(_)) --> [].
% Get.
constraint_get(variable(V)) --> [put(V)].
constraint_get(value(V)) --> [get(V)].
constraint_get(structure(_)) --> [].
constraint_get(list) --> [].
constraint_get(constant(_)) --> [].
% Set
constraint_set(variable(V)) --> [put(V)].
constraint_set(value(V)) --> [get(V)].
constraint_set(local_value(V)) --> [get(V)].
constraint_set(constant(_)) --> [].
constraint_set(void(_)) --> [].
% Unify
constraint_unify(variable(V)) --> [put(V)].
constraint_unify(value(V)) --> [get(V)].
constraint_unify(local_value(V)) --> [get(V)].
constraint_unify(constant(_)) --> [].
constraint_unify(void(_)) --> [].
% Cut
constraint_cut(block) --> [].
constraint_cut(neck) --> [].
constraint_cut(cut(V)) --> [get(V)].
constraint_cut(get(V)) --> [put(V)].
constraint_cut(set(V)) --> [get(V)].


registers(Is, Vs) :-
    phrase(registers(Is), Vs).

registers(Is) --> map(iregisters, Is).

% Put.
iregisters(put(V,A)) --> iregisters_put(V), [A].
% Get.
iregisters(get(V,A)) --> [A], iregisters_get(V).
% Set
iregisters(set(V)) --> iregisters_set(V).
% Unify
iregisters(unify(V)) --> iregisters_unify(V).
% Control
iregisters(control(_)) --> [].
% Choice
iregisters(choice(_)) --> [].
% Indexing
iregisters(indexing(_)) --> [].
% Cut
iregisters(cut(V)) --> iregisters_cut(V).

% Put.
iregisters_put(variable(V)) --> [V].
iregisters_put(value(V)) --> [V].
iregisters_put(unsafe_value(V)) --> [V].
iregisters_put(structure(_)) --> [].
iregisters_put(list) --> [].
iregisters_put(constant(_)) --> [].
% Get.
iregisters_get(variable(V)) --> [V].
iregisters_get(value(V)) --> [V].
iregisters_get(structure(_)) --> [].
iregisters_get(list) --> [].
iregisters_get(constant(_)) --> [].
% Set
iregisters_set(variable(V)) --> [V].
iregisters_set(value(V)) --> [V].
iregisters_set(local_value(V)) --> [V].
iregisters_set(constant(_)) --> [].
iregisters_set(void(_)) --> [].
% Unify
iregisters_unify(variable(V)) --> [V].
iregisters_unify(value(V)) --> [V].
iregisters_unify(local_value(V)) --> [V].
iregisters_unify(constant(_)) --> [].
iregisters_unify(void(_)) --> [].
% Cut
iregisters_cut(block) --> [].
iregisters_cut(neck) --> [].
iregisters_cut(cut(V)) --> [V].
iregisters_cut(get(V)) --> [V].
iregisters_cut(set(V)) --> [V].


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

trim(control(call(_,N))) --> !, [N].
trim(_)                  --> [].

trimmer(M, s([Ns|Nss],N0), s(Nss,N)) :-
    list_map(=(N0), Ns),
    '$number_sub'(N0, M, N).
    % '$integer_add'(M, N, N0).

permanents([], Ws, Ws) --> [].
permanents([Vs|Vss], Ws0, Ws) -->
    [Ys],
    { phrase(foldl(permanent(Vss), Vs, Ws0, Ws1), Ys) },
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

permanents(Is, Ys) :-
    phrase(map(permanent, Is), Ys).

permanent(V)    --> { term_variable(V) }, !, [V].
permanent(y(N)) --> !, [y(N)].
permanent(_)    --> [].

temporaries(Is, Xs) :-
    phrase(map(temporary, Is), Xs).

temporary(V)    --> { term_variable(V) }, !, [V].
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

% clause_instr(c(H,Gs)) --> compiler, compile([H], Gs).

clause_instr(c(H,Gs), Ps0, Ps) -->
    generate([H], Gs, Ps0, Ps).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Goal
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

goal_instr(T, Ps0, Ps) -->
    { T @\= ! }, !,
    { term_functor(T, A/M), T =.. [A|Ts] },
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
    { term_variable(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [put(variable(V),x(N0))].
put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { term_atomic(T) }, !,
    { Ps = Ps0 },
    [put(constant(T),x(N0))].
put_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { term_compound(T) }, !,
    { Ps = [T-V|Ps2], succ(N0, N) },
    {   term_functor(T, A/M),
        T =.. [A|As],
        pi_structure(A/M, S)
    },
    foldl(put_str, As, Ps0, Ps1),
    [put(S,x(N0))],
    foldl(set_instr, As, Ps1, Ps2),
    [get(variable(V),x(N0))].

put_str(T, Ps0, Ps) -->
    { term_variable(T) }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { term_atomic(T) }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { list_element(Ps0, T0-_), T0 == T }, !,
    { Ps = Ps0 }.
put_str(T, Ps0, Ps) -->
    { term_compound(T) }, !,
    { Ps = [T-V|Ps1] },
    {   term_functor(T, A/M),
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
    { term_variable(T) }, !,
    { Ps = [T-V|Ps0] },
    [set(variable(V))].
set_instr(T, Ps0, Ps) -->
    { term_atomic(T) }, !,
    { Ps = Ps0 },
    [set(constant(T))].
set_instr(T, _, _) -->
    { term_compound(T) }, !,
    { throw(error(unknown(T),set_instr//3)) }.


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Head
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

head_instr(T, Ps, _) -->
    { term_variable(T) }, !,
    { throw(error(instantiation_error,head_instr//3)) }.
head_instr(T, Ps0, Ps) -->
    { term_atomic(T) }, !,
    { Ps = Ps0 }.
head_instr(T, Ps0, Ps) -->
    { term_compound(T) }, !,
    { T =.. [_|Ts] },
    foldl(get_arg, Ts, s(Ps0,0), s(Ps,_)).

get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { list_element(Ps0, T0-V), T0 == T }, !,
    { Ps = Ps0, succ(N0, N) },
    [get(variable(V),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { term_variable(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [get(variable(V),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { term_atomic(T) }, !,
    { Ps = [T-V|Ps0], succ(N0, N) },
    [get(constant(T),x(N0))].
get_arg(T, s(Ps0,N0), s(Ps,N)) -->
    { term_compound(T) }, !,
    { Ps = [T-V|Ps2], succ(N0, N) },
    {   term_functor(T, A/M),
        T =.. [A|As],
        pi_structure(A/M, S)
    },
    [get(variable(V),x(N0))],
    [get(S,x(N0))],
    foldl(unify_instr, As, s(Ps0,Ts), s(Ps1,[])),
    foldl(get_str, Ts, Ps1, Ps2).

% get_str(T, Ps, Ps) -->
%     { term_variable(T) }, !.
% get_str(T, Ps, Ps) -->
%     { term_atomic(T) }, !.
get_str(T-V0, Ps0, [T-V|Ps]) -->
    { term_compound(T) }, !,
    {   term_functor(T, A/M),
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
    { term_variable(T) }, !,
    { Ps = [T-V|Ps0], Ts = Ts0 },
    [unify(variable(V))].
unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { term_atomic(T) }, !,
    { Ps = Ps0, Ts = Ts0 },
    [unify(constant(T))].
unify_instr(T, s(Ps0,Ts0), s(Ps,Ts)) -->
    { term_compound(T) }, !,
    { Ps = [T-x(N)|Ps0], Ts0 = [T-x(N)|Ts] },
    [unify(variable(x(N)))].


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
    false,
    T = (p(A,B) :- q(A,B), !, r(B,C), true),
    % T = p(f(X), h(Y,f(a)), Y),
    phrase(phase1(T), [Cl]),
    Ps0 = [!-Y0],
    phrase(clause_instr(Cl, Ps0, Ps), Iss0),
    writeq(Ps0-Ps), nl,
    writeq(Iss0), nl,
    variables(Y0, Iss0),
    writeq(Iss0), nl,
    false.
test :-
    % false,
    % T = (p(A,B) :- q(A,B), !, r(B,C), true),
    % T = (p(A,B) :- !, q(C,D), !, r(A,B,C,D), true),
    T = p(f(X), h(Y,f(a)), Y),
    phrase(phase1(T), [c(H,Gs)]),
    writeq(H-Gs), nl,
    phrase(generate([H],Gs), Qs, [Q]),
    writeq(Qs-Q), nl,
    false.
    % true.
