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

pair_key_value(K-V, K, V).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    State
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

state(S), [S] --> [S].
state(S0, S), [S] --> [S0].

get(head(Z)) --> state(s(Z,_,_)).
get(body(Z)) --> state(s(_,Z,_)).
get(code(Z)) --> state(s(_,_,Z)).

put(code(C)) --> state(s(A,B,_), s(A,B,C)).

%<Allocation> <Head> <Neck> <Get> <Body> <Deallocation> [control(proceed)]
load(live(Z)) --> get(code(c(Z,_,_,_,_,_,_))).
load(head(Z)) --> get(code(c(_,Z,_,_,_,_,_))).
load(neck(Z)) --> get(code(c(_,_,Z,_,_,_,_))).
load(get(Z))  --> get(code(c(_,_,_,Z,_,_,_))).
load(body(Z)) --> get(code(c(_,_,_,_,Z,_,_))).
load(dead(Z)) --> get(code(c(_,_,_,_,_,Z,_))).
load(ctrl(Z)) --> get(code(c(_,_,_,_,_,_,Z))).

store(live(A)) --> get(code(c(_,B,C,D,E,F,G))), put(code(c(A,B,C,D,E,F,G))).
store(head(B)) --> get(code(c(A,_,C,D,E,F,G))), put(code(c(A,B,C,D,E,F,G))).
store(neck(C)) --> get(code(c(A,B,_,D,E,F,G))), put(code(c(A,B,C,D,E,F,G))).
store(get(D))  --> get(code(c(A,B,C,_,E,F,G))), put(code(c(A,B,C,D,E,F,G))).
store(body(E)) --> get(code(c(A,B,C,D,_,F,G))), put(code(c(A,B,C,D,E,F,G))).
store(dead(F)) --> get(code(c(A,B,C,D,E,_,G))), put(code(c(A,B,C,D,E,F,G))).
store(ctrl(G)) --> get(code(c(A,B,C,D,E,F,_))), put(code(c(A,B,C,D,E,F,G))).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Phase 1
- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - */

phase1(T, Cs) :-
    phrase(phase1(T), [Cl]).

phase1(T) -->
    { variable(T) }, !,
    { throw(error(instantiation_error,phase1//1)) }.
phase1(H) -->
    % { \+ (list_element([(_:-_),(?-_)], T), subsumes_term(T, H)) }, !,
    { \+ subsumes_term((_:-_), H), \+ subsumes_term((?-_), H) }, !,
    [c(H,[])].
phase1((H:-B)) -->
    { phrase(unfold_conjunction(B), Gs0), phrase(deduplicate_cut(Gs0), Gs) },
    [c(H,Gs)].
phase1((?-B)) -->
    { phrase(unfold_conjunction(B), Gs0), phrase(deduplicate_cut(Gs0), Gs) },
    [q(Gs)].

unfold_conjunction(G) -->
    { variable(G) }, !,
    { throw(error(instantiation_error,unfold_conjunction//1)) }.
unfold_conjunction(G) -->
    { \+ subsumes_term((_,_), G) }, !,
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
    get(head(Hs)),
    get(body(Gs)),
    % get(code(Z)),
    load(live([])),
    load(head([])),
    load(neck([])),
    load(get([])),
    load(body([])),
    load(dead([])),
    load(ctrl([control(proceed)])),
    foldl(call, [compile_head(Hs),compile_body(Gs)], [], _),
    variables(Yss),
    % local_pass,
    local_pass(Yss),
    { true }.

compile_head(Hs, Ps0, Ps) -->
    { phrase(foldl(head_instr, Hs, Ps0, Ps), Is) },
    store(head(Is)).

compile_body(Gs0, Ps0, Ps) -->
    neck_cut(Gs0, Gs),
    get_cut(Gs, Ps0, Ps1),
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
    variables_(Is, Iss, Yss).

variables_(Is, [], []) -->
    % Temporary
    {   phrase(map(registers, Is), Vs),
        phrase(map(temporary, Vs), Xs),
        list_map(copy_term(x(_)), Xs)
    }.
variables_(Is0, [Is1], []) -->
    !,
    % Temporary & Environment trimming
    {   list_append(Is0, Is1, Is),
        phrase(map(registers, Is), Vs),
        phrase(map(temporary, Vs), Xs),
        list_map(copy_term(x(_)), Xs),
        phrase(map(trim, Is1), Ns),
        list_map(=(0), Ns)
    }.
variables_(Is0, [Is1|Iss], Yss) -->
    % Settings
    {   list_append(Is0, Is1, Is),
        phrase(map(contain(map(registers)), [Is|Iss]), [Vs0|Vss0])
    },
    variables_cut(Vs0, Vs),
    { Vss = [Vs|Vss0] },
    % Permanent
    {   phrase(map(contain(map(permanent)), Vss), Wss0),
        list_foldl(call, [list_map(list_reversed),list_reversed], Wss0, Wss),
        phrase(permanents(Wss, [], Ws), Yss0),
        phrase(map(map(identity), Yss0), Ys0),
        list_foldl(label_permanent, Ys0, 0, _)
    },
    % Temporary
    {   phrase(map(map(temporary), Vss), Xs),
        list_map(copy_term(x(_)), Xs)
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

local_goal(Is-Ys, Ps0, Ps) -->
    foldl(local(Ys), Is, Ps0, Ps1),
    { phrase(map(local_only, Ps1), Ps) }.

% local_pass -->
%     load(head(Is0)),
%     load(body(Iss0)),
%     {   phrase(map(contain(map(registers)), [Is0|Iss0]), Vss),
%         % list_equisized([Is0|Iss0], KVs),
%         % list_map(pair_key_value, KVs, [Is0|Iss0], [[]|Yss]),
%         phrase(map(contain(map(permanent)), Vss), Yss0),
%         list_map('$terms_uniques', Yss0, Yss)
%     },
%     { phrase(foldl(local_pass, [Is0|Iss0], s(h,Yss,[]), s(g,[],_)), [Is|Iss]) },
%     store(head(Is)),
%     store(body(Iss)).
% 
% local_pass(Is0, s(S0,[Ys|Yss],Ps0), s(g,Yss,Ps)) -->
%     [Is],
%     {   phrase(foldl(local(Yss), Is0, Ps0, Ps1), Is),
%         local_pass_(S0, Ps1, Ps)
%     }.
% 
% local_pass_(h, Ps, Ps).
% local_pass_(g, Ps0, Ps) :-
%     phrase(map(local_only, Ps0), Ps).

local_only(V-Storage) --> local_only_(V, V-Storage).

local_only_(x(_), _) --> [].
local_only_(y(_), E) --> [E].

local(_, I, _, _) -->
    { variable(I) }, !,
    { throw(error(instantiation_error,local//4)) }.
local(Yss, put(variable(y(N)),A), Ps0, Ps) -->
    {   list_map(list_map(@\=(y(N))), Yss),
        list_select(y(N)-stack, Ps0, Ps1)
    }, !,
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
    { list_element([structure(_),list], V) }, !,
    { Ps = [A-heap|Ps0] },
    [put(V,A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    { list_element(Ps0, V0-_), V0 == V }, !,
    { Ps = Ps0 },
    [get(value(V),A)].
local(_, get(variable(V),A), Ps0, Ps) -->
    !,
    { Ps = [V-arg|Ps0] },
    [get(variable(V),A)].
local(_, get(V,A), Ps0, Ps) -->
    { list_element([structure(_),list], V) }, !,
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
local(_, control(I), Ps, Ps) -->
    !,
    [control(I)].
local(_, cut(I), Ps, Ps) -->
    !,
    [cut(I)].
local(_, I, _, _) -->
    { throw(error(domain_error(instruction,I),local//4)) }.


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



index_(E, N0, N) --> [N0-E], { succ(N0, N) }.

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


% Put.
registers(put(V,A)) --> registers_put(V), [A].
% Get.
registers(get(V,A)) --> [A], registers_get(V).
% Set
registers(set(V)) --> registers_set(V).
% Unify
registers(unify(V)) --> registers_unify(V).
% Control
registers(control(_)) --> [].
% Choice
registers(choice(_)) --> [].
% Indexing
registers(indexing(_)) --> [].
% Cut
registers(cut(V)) --> registers_cut(V).

% Put.
registers_put(variable(V)) --> [V].
registers_put(value(V)) --> [V].
registers_put(unsafe_value(V)) --> [V].
registers_put(structure(_)) --> [].
registers_put(list) --> [].
registers_put(constant(_)) --> [].
% Get.
registers_get(variable(V)) --> [V].
registers_get(value(V)) --> [V].
registers_get(structure(_)) --> [].
registers_get(list) --> [].
registers_get(constant(_)) --> [].
% Set
registers_set(variable(V)) --> [V].
registers_set(value(V)) --> [V].
registers_set(local_value(V)) --> [V].
registers_set(constant(_)) --> [].
registers_set(void(_)) --> [].
% Unify
registers_unify(variable(V)) --> [V].
registers_unify(value(V)) --> [V].
registers_unify(local_value(V)) --> [V].
registers_unify(constant(_)) --> [].
registers_unify(void(_)) --> [].
% Cut
registers_cut(block) --> [].
registers_cut(neck) --> [].
registers_cut(cut(V)) --> [V].
registers_cut(get(V)) --> [V].
registers_cut(set(V)) --> [V].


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

% variables(_, [], []).
% variables(_, [Is], [Is]) :-
%     !,
%     phrase(map(registers, Is), Vs),
%     phrase(map(temporary, Vs), Xs),
%     list_map(copy_term(x(_)), Xs),
%     phrase(map(trim, Is), Ns),
%     list_map(=(0), Ns).
% variables(_, [Is|Iss0], [[control(allocate(N))|Is]|Iss]) :-
%     phrase(map(contain(map(registers)), [Is|Iss0]), Vss),
%     % Permanent
%     list_append([Y|Vs0], Vs1, Vs),
%     Vss1 = [Vs|Vss0],
%     phrase(map(contain(map(permanent)), Vss1), Vss2),
%     list_foldl(call, [list_map(list_reversed),list_reversed], Vss2, Vss),
%     phrase(permanents(Vss, [], Ws), Ys0),
%     list_foldl(label_permanent, Ys0, 0, _),
%     % Temporary
%     phrase(map(map(temporary), Vss1), Xs),
%     list_map(copy_term(x(_)), Xs),
%     % Trim
%     phrase(map(contain(map(permanent)), Vss1), Yss0),
%     list_map('$terms_uniques', Yss0, Yss),
%     phrase(map(map(identity), Yss), Ys),
%     list_map(list_length, [Ys|Yss], [N|Ns]),
%     phrase(map(contain(map(trim)), Iss0), Nss),
%     list_foldl(trimmer, Ns, s(Nss,N), s([],0)),
%     % Last call optimization
%     last_call_optimization(Iss0, Iss).
% 
% variables(_, []).
% variables(Y, [Is|Iss]) :-
%     phrase(map(contain(map(registers)), [Is|Iss]), Vss),
%     phrase(map(contain(map(trim)), Iss), Nss),
%     % writeq(variables([Is|Iss])), nl,
%     variables_(Y, Nss, Vss).
% 
% variables_(Y, Nss, [Vs0,Vs1|Vss0]) :-
%     !,
%     % Permanent
%     list_append([Y|Vs0], Vs1, Vs),
%     Vss1 = [Vs|Vss0],
%     phrase(map(contain(map(permanent)), Vss1), Vss2),
%     list_foldl(call, [list_map(list_reversed),list_reversed], Vss2, Vss),
%     phrase(permanents(Vss, [], Ws), Ys0),
%     list_foldl(label_permanent, Ys0, 0, _),
%     % Temporary
%     phrase(map(map(temporary), Vss1), Xs),
%     list_map(copy_term(x(_)), Xs),
%     % Trim
%     phrase(map(contain(map(permanent)), Vss1), Yss0),
%     list_map('$terms_uniques', Yss0, Yss),
%     phrase(map(map(identity), Yss), Ys),
%     list_map(list_length, [Ys|Yss], [N|Ns]),
%     list_foldl(trimmer, Ns, s(Nss,N), s([],0)).
% variables_(_, Nss, Vss) :-
%     phrase(map(map(temporary), Vss), Xs),
%     list_map(copy_term(x(_)), Xs),
%     list_map(list_map(=(0)), Nss).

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
    contain(foldl(permanent(Vss), Vs, Ws0, Ws1)),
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

% clause_instr(c(H,Gs)) --> compiler, compile([H], Gs).

clause_instr(c(H,Gs), Ps0, Ps) -->
    generate([H], Gs, Ps0, Ps).


/* - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
    Phase X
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
    T = (p(A,B) :- !, q(C,D), !, r(A,B,C,D), true),
    phrase(phase1(T), [c(H,Gs)]),
    writeq(H-Gs), nl,
    phrase(generate([H],Gs), Qs, [Q]),
    writeq(Qs-Q), nl,
    false.
    % true.

% <Allocation>, <Head>, <Neck>, <Get>, <Goal>, <Deallocation>, [control(proceed)]
% c(Is0,Iss1,Is2,Is3,Iss4,Is5,Is),
