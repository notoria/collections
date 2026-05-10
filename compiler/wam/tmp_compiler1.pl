:- library("dcg").


% Test:
% ?- T = p(Z,h(Z,W),f(W)), phrase(post_order(T), Ts).

post_order(T, Ts) :-
    phrase(post_order_([T]), Ts).

post_order(T) --> post_order_([T]).

post_order_([]) --> [].
post_order_([T|Ts]) --> { var(T) }, !, [T], post_order_(Ts).
post_order_([T|Ts]) --> { atomic(T) }, !, [T], post_order_(Ts).
post_order_([T|Ts]) --> { compound(T) }, !,
    { T =.. [_|Ts0] },
    post_order_(Ts0),
    [T],
    post_order_(Ts).


% Test:
% ?- T = p(f(X),h(Y,f(a)),Y), phrase(pre_order(T), Ts).

pre_order(T, Ts) :-
    phrase(pre_order_([T]), Ts).

pre_order(T) --> pre_order_([T]).

pre_order_([]) --> [].
pre_order_([T|Ts]) --> { var(T) }, !, [T], pre_order_(Ts).
pre_order_([T|Ts]) --> { atomic(T) }, !, [T], pre_order_(Ts).
pre_order_([T|Ts0]) --> { compound(T) }, !,
    [T],
    { T =.. [_|Ts1], append(Ts0, Ts1, Ts) },
    pre_order_(Ts).


seq([]) --> [].
seq([E|Es]) --> [E], seq(Es).

% foldl(phrase, GRs, S0, S)
% foldl(foldl(G_3), Ess, S0, S)
%?- map(=(succ), G_2s), foldl(call, G_2s, 0, N).

foldl_(GR_3, [], S, S) --> [].
foldl_(GR_3, [A|As], S0, S) --> call(GR_3, A, S0, S1), foldl_(GR_3, As, S1, S).

map_(GR_1, []) --> [].
map_(GR_1, [A|As]) --> call(GR_1, A), map_(GR_1, As).


dedup(Ts) --> dedup_([], Ts).

dedup_(Ts0, []) --> [].
dedup_(Ts0, [T|Ts]) -->
    { element(Ts0, T0), T0 == T }, !,
    dedup_(Ts0, Ts).
dedup_(Ts0, [T|Ts]) -->
    [T],
    dedup_([T|Ts0], Ts).


term_variables(T) --> term_variables_([T]).
term_variables_([]) --> [].
term_variables_([T|Ts]) -->
    { var(T) }, !,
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
    select(V0, Vs, Vs0),
    V0 == V, !,
    map(\==(V), Vs0).

term_singletons_(Vs0, []) --> [].
term_singletons_(Vs0, [V|Vs]) -->
    { \+ unique_(Vs0, V) }, !,
    term_singletons_(Vs0, Vs).
term_singletons_(Vs0, [V|Vs]) -->
    [V],
    term_singletons_(Vs0, Vs).


filter(G_1, [], []).
filter(G_1, [A|As0], As) :-
    call(G_1, A), !,
    As = [A|As1],
    filter(G_1, As0, As1).
filter(G_1, [_|As0], As1) :-
    filter(G_1, As0, As1).


index_(E, N0, N) --> [N0-E], { succ(N0, N) }.

index_(_, []) --> [].
index_(N0, [E|Es]) --> [N0-E], { succ(N0, N) }, index_(N, Es).

unfold_and_(G) --> [G], { \+ subsumes_term((_,_), G) }, !.
unfold_and_((G0, G)) --> unfold_and_(G0), unfold_and_(G).

clause_instr(T, Is) :-
    var(T),
    throw(error(instantiation_error,clause_instr/2)).
clause_instr(T, Is) :-
    \+ subsumes_term((_:-_), T), !,
    phrase(fact_instr_(T, Yss), Iss0),
    map(void_pass, Iss0, Iss1),
    phrase(local_pass(Iss1, Yss), Iss),
    map(register_allocation(31), Iss),
    % TODO: Register allocation.
    Is = Iss.
clause_instr(T, Is) :-
    phrase(rule_instr_(T, Yss), Iss0),
    map(void_pass, Iss0, Iss1),
    phrase(local_pass(Iss1, Yss), Iss),
    map(register_allocation(31), Iss),
    % TODO: Register allocation.
    Is = Iss.

query_instr((?- B), Is) :-
    phrase(unfold_and_(B), Gs0),
    \+ \+ map(=.., Gs0, _),
    phrase(deduplicate_cut(Gs0), Gs1),
    phrase(map_(goal_, Gs1), Gs2),
    phrase(cut_instr(Neck, Get, Gs2), Gs3),
    permanent_variables(Gs3, ?-, Yss, Ps0),
    length(Ps0, N),


    % phrase(control_instr(Yss, Ps0, Allocate, Deallocate, Head, Gs), Is),
    phrase(allocate_instr(Gs3, N), Allocate),
    phrase(deallocate_instr(Gs3), Deallocate),

    phrase(goals_instr(Ps0, Ps0, N, Gs3, Yss), Gs4),
    % phrase(void_pass([H0|Gs4]), [H|Gs5]),
    phrase(void_pass(Gs4), Gs5),
    % phrase(local_pass([H0|Gs5]), [H|Gs5]),
    phrase(local_pass(Gs5, Yss, [], _), Gs6),
    writeq(local(Gs6)), nl,
    phrase(constraints(Gs6), Cs),
    label(Gs6),
    phrase(assemble(Gs6), Is0),

    % register_allocation(head([]), Gss),
    % phrase(map(seq, Gss), Gs),
    Iss = [[cut(block)],Allocate,Neck,Get,Is0,Deallocate,[control(proceed)]],
    phrase(map(seq, Iss), Is1),
    phrase(last_call_optimization(Is1), Is).
query_instr(Q, Is) :-
    false,
    phrase(query_instr_(Q, Yss), Iss0),
    map(void_pass, Iss0, Iss1),
    % term_variables(Iss1, Xs), map(copy_term(x(_)), Xs),
    phrase(local_pass(Iss1, Yss), Iss),
    % TODO: register allocation.
    map(register_allocation(31), Iss),
    % append([[cut(block)]|Iss], Is).
    Is = Iss.
    % Is = [cut(block)|Is1].


register_allocation(G_1, Is) :-
    register_allocation_(G_1, Is).

register_allocation_(N0, Is) :-
    once(phrase(v_instr(Is), Vs)),
    filter(copy_term(x(_)), Vs, Xs0),
    phrase(dedup(Xs0), Xs),
    map(constraint(Is), Xs, Gs0),
    % writeq([Vs,Xs,Gs0]), nl, !,

    head_constraints(Is, Gs1),
    goal_constraints(Is, Gs2),
    append([Gs0,Gs1,Gs2], Gs),
    map(call, Gs),
    between(0, N0, N),
    \+ \+ map(label(Gs, between(0,N)), Xs), !,
    map(label(Gs, between(0,N)), Xs).


label(Gs, G_1, x(N)) :-
    call(G_1, N),
    map(call, Gs).

% Goal constraints.
goal_constraints(Is, Gs) :-
    element(Is, I),
    element([control(call(_/M,_)),control(execute(_/M))], I0), !,
    goal_constraints_(M, Is, Gs).
goal_constraints(_, []).

goal_constraints_(M, [], []).
goal_constraints_(M, [put(_,x(N))|Is], [map(\==(x(N)),Xs)|Gs]) :-
    nonvar(N),
    integer(N),
    N @< M,
    \+ (element(Is, put(_,A)), A == x(N)), !,
    phrase(map_(rw_, Is), Us0),
    filter(copy_term(w(x(_))), Us0, Us),
    map(arg(1), Us, Xs),
    goal_constraints_(M, Is, Gs).
goal_constraints_(M, [_|Is], Gs) :-
    goal_constraints_(M, Is, Gs).

% Head constraints.
head_constraints([], []).
head_constraints(Is0, Gs) :-
    reverse(Is0, Is),
    head_constraints_([], Is, Gs).

head_constraints_(As, [], []).
head_constraints_(As, [get(_,A)|Is], [map(\==(A),Xs)|Gs]) :-
    ground(A),
    A = x(_),
    map(\==(A), As), !,
    phrase(map_(rw_, Is), Us0),
    filter(copy_term(w(x(_))), Us0, Us),
    map(arg(1), Us, Xs),
    map(\==(A), Xs),
    % filter(\==(A), Xs0, Xs),
    head_constraints_([A|As], Is, Gs).
head_constraints_(As, [_|Is], Gs) :-
    head_constraints_(As, Is, Gs).

constraint(Is0, X, true) :-
    ground(X), !.
constraint(Is0, X, map(\==(X),Xs)) :-
    append(_, [I0|Is1], Is0),
    phrase(v_instr_(I0), Vs0),
    element(Vs0, V0), V0 == X, !,
    append(Is, [I1|Is2], Is1),
    phrase(v_instr_(I1), Vs1),
    element(Vs1, V1), V1 == X,
    phrase(v_instr(Is2), Vs2),
    map(\==(X), Vs2), !,
    phrase(v_instr(Is), Ws0),
    % subseq(Ws0, Ws1, Ws),
    % map(==(X), Ws1),
    % map(\==(X), Ws),
    filter(\==(X), Ws0, Ws),
    % subseq(Ws, Xs, Ys),
    % map(copy_term(x(_)), Xs),
    % map(copy_term(y(_)), Ys),
    filter(copy_term(x(_)), Ws, Xs0),
    phrase(dedup(Xs0), Xs), !.


v_instr([]) --> [].
v_instr([I|Is]) --> v_instr_(I), v_instr(Is).

% Put.
v_instr_(put(variable(V),A)) --> [V,A].
v_instr_(put(value(V),A)) --> [V,A].
v_instr_(put(unsafe_value(V),A)) --> [V,A].
v_instr_(put(structure(_),X)) --> [X].
v_instr_(put(list,X)) --> [X].
v_instr_(put(constant(_),A)) --> [A].
% Get.
v_instr_(get(variable(V),A)) --> [A,V].
v_instr_(get(value(V),A)) --> [A,V].
v_instr_(get(structure(_),X)) --> [X].
v_instr_(get(list,X)) --> [X].
v_instr_(get(constant(_),A)) --> [A].
% Set
v_instr_(set(variable(V))) --> [V].
v_instr_(set(value(V))) --> [V].
v_instr_(set(local_value(V))) --> [V].
v_instr_(set(constant(_))) --> [].
v_instr_(set(void(_))) --> [].
% Unify
v_instr_(unify(variable(V))) --> [V].
v_instr_(unify(value(V))) --> [V].
v_instr_(unify(local_value(V))) --> [V].
v_instr_(unify(constant(_))) --> [].
v_instr_(unify(void(_))) --> [].
% Control
v_instr_(control(_)) --> [].
% Choice
v_instr_(choice(_)) --> [].
% Indexing
v_instr_(indexing(_)) --> [].
% Cut
v_instr_(cut(block)) --> [].
v_instr_(cut(neck)) --> [].
v_instr_(cut(get(V))) --> [V].
v_instr_(cut(set(V))) --> [V].

% TODO: Generalize -> Unify, Store, Load?
% Put.
rw_(put(variable(V),A)) --> [w(V),w(A)].
rw_(put(value(V),A)) --> [r(V),w(A)].
rw_(put(unsafe_value(V),A)) --> [r(V),w(A)].
rw_(put(structure(_),X)) --> [w(X)].
rw_(put(list,X)) --> [w(X)].
rw_(put(constant(_),A)) --> [w(A)].
% Get.
rw_(get(variable(V),A)) --> [r(A),w(V)].
rw_(get(value(V),A)) --> [r(A),w(V)].
rw_(get(structure(_),X)) --> [r(X)].
rw_(get(list,X)) --> [r(X)].
rw_(get(constant(_),A)) --> [r(A)].
% Set
rw_(set(variable(V))) --> [w(V)].
rw_(set(value(V))) --> [r(V)].
rw_(set(local_value(V))) --> [r(V)].
rw_(set(constant(_))) --> [].
rw_(set(void(_))) --> [].
% Unify
rw_(unify(variable(V))) --> [w(V)].
rw_(unify(value(V))) --> [r(V)].
rw_(unify(local_value(V))) --> [r(V)].
rw_(unify(constant(_))) --> [].
rw_(unify(void(_))) --> [].
% Control
rw_(control(_)) --> [].
% Choice
rw_(choice(_)) --> [].
% Indexing
rw_(indexing(_)) --> [].
% Cut
rw_(cut(block)) --> [].
rw_(cut(neck)) --> [].
rw_(cut(get(V))) --> [w(V)].
rw_(cut(set(V))) --> [r(V)].

void_pass(Gs) --> { term_singletons(Gs, Js) }, map_(void_pass(Js), Gs).

void_pass(Js, i(Is0)) -->
    [i(Is)],
    { void_pass(Is0, Is) }.
void_pass(Js, h(Iss0,PI)) -->
    [h(Iss,PI)],
    { map(void_pass_(Js), Iss0, Iss) }.
void_pass(Js, g(Iss0,PI,N)) -->
    [g(Iss,PI,N)],
    { map(void_pass_(Js), Iss0, Iss) }.

% Issue if single instruction.
void_pass_(Js, [], []).
void_pass_(Js, [I0|Is0], Is) :-
    phrase(void_step_(Js, I0, none, I1), [none]),
    phrase(foldl_(void_step_(Js), Is0, I1, I), Is, [I]).

void_step_(Js, put(variable(V),A), I0, put(variable(A),A)) -->
    { element(Js, J), x(J) == V }, !,
    [I0].
void_step_(Js, get(variable(V), _), I0, I0) -->
    { element(Js, J), x(J) == V }, !.
void_step_(Js, set(variable(V)), set(void(N0)), set(void(N))) -->
    { element(Js, J), x(J) == V }, !,
    { succ(N0, N) }.
void_step_(Js, set(variable(V)), I0, set(void(1))) -->
    { element(Js, J), x(J) == V }, !,
    [I0].
void_step_(Js, unify(variable(V)), unify(void(N0)), unify(void(N))) -->
    { element(Js, J), x(J) == V }, !,
    { succ(N0, N) }.
void_step_(Js, unify(variable(V)), I0, unify(void(1))) -->
    { element(Js, J), x(J) == V }, !,
    [I0].
void_step_(Js, I, I0, I) --> [I0].


% local_pass(Gs, Yss) --> local_pass(Gs, Yss, [], _).

local_pass([], [], Ps, Ps) --> [].
local_pass([G|Gs], [Ys|Yss], Ps0, Ps) -->
    local_pass(G-Ys, Ps0, Ps1),
    local_pass(Gs, Yss, Ps1, Ps).

local_pass(i(Is0)-Ys, Ps0, Ps) -->
    [i(Is)],
    { phrase(foldl_(local_step_(Ys), Is0, Ps0, Ps), Is) }.
local_pass(h(Iss0,PI)-Ys, Ps0, Ps) -->
    [h(Iss,PI)],
    { phrase(foldl_(local_pass_(Ys), Iss0, Ps0, Ps), Iss) }.
local_pass(g(Iss0,PI,N)-Ys, Ps0, Ps) -->
    [g(Iss,PI,N)],
    {   phrase(foldl_(local_pass_(Ys), Iss0, Ps0, Ps1), Iss),
        filter(copy_term(y(_)-_), Ps1, Ps)
    }.

local_pass_(Ys, Is0, Ps0, Ps) -->
    [Is],
    { phrase(foldl_(local_step_(Ys), Is0, Ps0, Ps), Is) }.

local_step_(Ys, put(variable(y(N)),A), Ps0, [y(N)-heap|Ps]) -->
    {   element(Ys, Y0), Y0 == y(N),
        select(Y-stack(local), Ps0, Ps), Y == Y0
    }, !,
    [put(unsafe_value(Y),A)].
local_step_(Ys, put(S,X), Ps, [X-heap|Ps]) -->
    { element([structure(_),list], S) }, !,
    [put(S,X)].
local_step_(Ys, put(variable(V),A), Ps, Ps) -->
    { element(Ps, V0-_), V0 == V }, !,
    [put(value(V),A)].
local_step_(Ys, put(variable(x(N)),A), Ps, [x(N)-heap|Ps]) -->
    !,
    [put(variable(x(N)),A)].
local_step_(Ys, put(variable(y(N)),A), Ps, [y(N)-stack(local)|Ps]) -->
    !,
    [put(variable(y(N)),A)].
local_step_(Ys, get(variable(V),A), Ps, Ps) -->
    { element(Ps, V0-_), V0 == V }, !,
    [get(value(V),A)].
local_step_(Ys, get(variable(V),A), Ps, [V-stack(argument)|Ps]) -->
    !,
    [get(variable(V),A)].
local_step_(Ys, set(variable(V)), Ps, Ps) -->
    { element(Ps, V0-S), V0 == V, local_storage(S, V, Value) }, !,
    [set(Value)].
local_step_(Ys, set(variable(V)), Ps, [V-heap|Ps]) -->
    !,
    [set(variable(V))].
local_step_(Ys, unify(variable(V)), Ps, Ps) -->
    { element(Ps, V0-S), V0 == V, local_storage(S, V, Value) }, !,
    [unify(Value)].
local_step_(Ys, unify(variable(V)), Ps, [V-heap|Ps]) -->
    !,
    [unify(variable(V))].
local_step_(Ys, I, Ps, Ps) --> [I].

local_storage(heap, V, value(V)).
local_storage(stack(_), V, local_value(V)).


last_call_optimization([]) --> [].
last_call_optimization([control(call(PI,_)),control(proceed)]) -->
    !,
    [control(execute(PI))].
last_call_optimization(
    [control(call(PI,_)),control(deallocate),control(proceed)]
) -->
    !,
    [control(deallocate),control(execute(PI))].
last_call_optimization([I|Is]) --> [I], last_call_optimization(Is).


deduplicate_cut([]) --> [].
deduplicate_cut([!,!|Gs]) --> !, deduplicate_cut([!|Gs]).
deduplicate_cut([G|Gs]) --> [G], deduplicate_cut(Gs).


xs_(T, N0, N) --> [T-x(N0)], { succ(N0, N) }.
ys_(T, N0, N) --> [T-y(N0)], { succ(N0, N) }.

% ys_(N0, N) --> [y(N0)], { succ(N0, N) }.

ys_(y(N0), N0, N) :-
    succ(N0, N).

ys(Ys, T, Y) :-
    element(Ys, T0-Y),
    T0 == T, !.

goal_variables(!, [!]) :- !.
goal_variables(G, Vs) :-
    term_variables(G, Vs).

permanent(Vss0, Vs, Vss) :-
    reverse(Vss0, Vss1),
    map(reverse, Vss1, Vss2),
    permanent_(Vss2, Vs, Vs, Vss3),
    map(reverse, Vss3, Vss4),
    reverse(Vss4, Vss).

permanent_([], _, [], []).
permanent_([Vs0|Vss0], Ws0, Ws1, [Vs|Vss]) :-
    permanent_(Vss0, Vs0, Ws0, Ws1, Ws, Vs),
    permanent_(Vss0, Ws0, Ws, Vss).

permanent_(_, [], _, Ws, Ws, []).
permanent_(Vss0, [V0|Vs0], Ws0, Ws1, Ws, Vs) :-
    Ws0 \= [],
    \+ map(\==(V0), Ws0), !,
    % \+ \+ (Ws1 = [], element(Ws0, W0), W0 == V0), !,
    permanent_(Vss0, Vs0, Ws0, Ws1, Ws, Vs).
permanent_(Vss0, [V0|Vs0], Ws0, Ws1, Ws, Vs) :-
    V0 \== !,
    map(map(\==(V0)), Vss0), !,
    permanent_(Vss0, Vs0, Ws0, Ws1, Ws, Vs).
permanent_(Vss0, [V|Vs0], Ws0, [V|Ws1], Ws, [V|Vs]) :-
    permanent_(Vss0, Vs0, Ws0, Ws1, Ws, Vs).



% clause(Block, Allocate, Head, Body, Deallocate)
fact_instr_(T, [[]]) -->
    { phrase(head_instr_(T, [], _), Is, [control(proceed)]) },
    [Is].

rule_instr_((H:-B), Yss) -->
    {   phrase(unfold_and_(B), Gs0),
        \+ \+ map(=.., [H|Gs0], _),
        phrase(deduplicate_cut(Gs0), Gs1)
    },
    {   phrase(cut_instr(neck, _, Gs1, Gs), Is1),
        once(element([s(H,[G2|Gs2],[H+G2|Gs2]),s(H,[],[])], s(H,Gs,Gs3))),
        map(goal_variables, Gs3, Vss0),
        % once(element([Vss0,[[]]], [Vs0|Vss])),
        % term_variables(H+Vs0, Vs1),
        % permanent([Vs1|Vss], Ys0, Yss0),
        permanent(Vss0, Ys0, Yss0),
        writeq(here(Vss0,Ys0,Yss0)), nl,
        phrase(foldl_(ys_, Ys0, 0, _), Ys),
        % ys(Ys0, Ys),
        map(map(ys(Ys)), Yss0, Yss),
        writeq(y(Ys, Yss)), nl,

        phrase(allocate_instr(Gs, Ys), Is0, Js),
        phrase(head_instr_(H, Ys, Vs), Js),
        phrase(cut_instr(get, Ys, Gs, Gs), Is2),
        phrase(body_instr(Gs, Vs, Ys, Yss), [Is3|Iss0]),
        append([Is0,Is1,Is2,Is3], Is5),
        once(append(Iss1, [Is6], [Is5|Iss0])),
        phrase(deallocate_instr(Gs), Is7, [control(proceed)]),
        append([Is6,Is7], Is8),
        last_call_optimization(Is8, Is9),
        append(Iss1, [Is9], Iss)
    },
    seq(Iss).

% query(Block, Allocate, Body, Deallocate).
query_instr_((?-B), Yss) -->
    {   phrase(unfold_and_(B), Gs0),
        \+ \+ map(=.., Gs0, _),
        phrase(deduplicate_cut(Gs0), Gs1)
    },
    {   phrase(cut_instr(neck, _, Gs1, Gs), Is1),
        map(goal_variables, Gs, Vss),
        permanent(Vss, Ys0, Yss0),
        phrase(foldl_(ys_, Ys0, 0, _), Ys),
        map(map(ys(Ys)), Yss0, Yss),

        phrase(allocate_instr(Gs, Ys), Is0),
        phrase(cut_instr(get, Ys, Gs, Gs), Is2),
        phrase(body_instr(Gs, Ys, Ys, Yss), [Is3|Iss0]),
        append([Is0,Is1,Is2,Is3], Is4),
        once(append(Iss1, [Is5], [Is4|Iss0])),
        phrase(deallocate_instr(Gs), Is6),
        Is7 = [control(proceed)],
        append([Is5,Is6,Is7], Is8),
        last_call_optimization(Is8, Is9),
        append(Iss1, [Is9], Iss)
    },
    seq(Iss).


% head(HEAD)
head_instr_(T, Ys, Vs) -->
    get_instr(T, Ys, Vs).

goal_(!) --> !, [c].
goal_(G) --> [g(G)].

goal_variables_(c(V)) --> [c(V)].
goal_variables_(g(G)) --> [g(Vs)], { term_variables(G, Vs) }.

permanent_variables([], _, [], []).
permanent_variables([G|Gs], H, Yss, Ps) :-
    permanent_variables([H+G|Gs], Yss, Ps).

permanent_variables(Gs, Yss, Ps) :-
    element(Gs, c(V)), !,
    permanent_variables_([c(V)|Gs], [_|Yss], Ps).
    % map(term_variables, [c(V)|Gs], Vss0),
    % reverse(Vss0, Vss1),
    % map(reverse, Vss1, Vss),
    % phrase(pvariables_(Vss, [], _), Yss0),
    % copy_term(Yss0, Yss1),
    % phrase(map_(seq, Yss0), Ys0),
    % phrase(foldl_(ys_, Ys0, 0, _), Ps),
    % map(arg(2), Ps, Ys1),
    % phrase(map_(seq, Yss1), Ys1),
    % % foldl(ys_, Ys1, 0, _),
    % reverse(Yss1, [_|Yss]).
permanent_variables(Gs, Yss, Ps) :-
    permanent_variables_(Gs, Yss, Ps).

permanent_variables_(Gs, Yss, Ps) :-
    map(term_variables, Gs, Vss0),
    reverse(Vss0, Vss1),
    map(reverse, Vss1, Vss),
    phrase(pvariables_(Vss, [], _), Yss0),
    copy_term(Yss0, Yss1),
    phrase(map_(seq, Yss0), Ys0),
    phrase(foldl_(ys_, Ys0, 0, _), Ps),
    map(arg(2), Ps, Ys1),
    phrase(map_(seq, Yss1), Ys1),
    % foldl(ys_, Ys1, 0, _),
    reverse(Yss1, Yss).

pvariables_([], Ys, Ys) --> [].
pvariables_([Vs|Vss], Ys0, Ys) -->
    [Zs],
    { phrase(foldl_(pv_(Vss), Vs, Ys0, Ys1), Zs) },
    pvariables_(Vss, Ys1, Ys).

pv_(Vss, V, Ys, Ys) -->
    { element(Ys, Y), Y == V }, !.
pv_(Vss, V, Ys, [V|Ys]) -->
    { element(Vss, Vs0), element(Vs0, V0), V0 == V }, !,
    [V].
pv_(Vss, _, Ys, Ys) --> [].

% control_instr(Allocate, Deallocate, Gs, N) -->
% control_instr(Yss, Ps0, Allocate, Deallocate, Head, Gs) -->
%     {   length(Ps0, N), phrase(allocate_instr(Gs, N), Allocate),
%         phrase(deallocate_instr(Gs), Deallocate)
%     }.

body_instr_(Gs0, Yss, s(Ys0,Vs)) -->
    { phrase(map_(goal_(Ys0), Gs0), Gs), length(Ys0, N0) },
    body_instr_(Gs, Yss, s(Ys0,Ys0,N0), S).

body_instr_([], [], S, S) --> [].
body_instr_([G|Gs], [Ys|Yss], s(Ys0,Vs,N0), S) -->
    { length(Ys, N1), '$sub'(N0, N1, N) },
    goal_instr_(Vs-N0, G),
    body_instr_(Gs, Yss, s(Ys0,Ys0,N), S).


% body(CutNeck, CutGet, Goals)
body_instr([], Vs, Ys, Yss) --> [[]].
body_instr([G|Gs], Vs, Ys, [Ys0|Yss]) -->
    { length(Ys, N0), length(Ys0, N1), '$sub'(N0, N1, N) },
    { phrase(goal_instr(Vs, G, N0), Is) },
    [Is],
    goals_instr(Ys, Gs, N, Yss).

cut_instr([], [], []) --> [].
cut_instr(Neck, Get, [c|Gs]) -->
    { Neck = [cut(neck)] },
    cut_instr_(Get, Gs).
cut_instr(Neck, Get, [g(G)|Gs]) -->
    { Neck = [] },
    [g(G)],
    cut_instr_(Get, Gs).

cut_instr_([cut(cut(Y))], Gs) -->
    { element(Gs0, c) }, !,
    map_(cut_(Y), Gs).
cut_instr_([], Gs) --> seq(Gs).

cut_(Y, c) --> !, [c(Y)].
cut_(Y, g(G)) --> [g(G)].


allocate_instr([], _) --> [].
allocate_instr([_|Gs], N) --> allocate_instr_(Gs, N).

allocate_instr_([], _) --> [].
allocate_instr_([_|_], N) --> [control(allocate(N))].

deallocate_instr([]) --> [].
deallocate_instr([_|Gs]) --> deallocate_instr_(Gs).

deallocate_instr_([]) --> [].
deallocate_instr_([_|_]) --> [control(deallocate)].


pi_structure(('.')/2, list) :- !.
pi_structure(PI, structure(PI)).


head_instr(h(H), Ps0, Ps) -->
    [h(Iss,A/M)],
    {   functor(H, A, M),
        H =.. [A|As0],
        phrase(foldl_(index_, As0, 0, _), As),
        phrase(head_instr(As, Ps0, Ps), Iss)
    }.

head_instr_([], Ps, Ps) --> [].
head_instr_([A|As], Ps0, Ps) -->
    [Is], { phrase(get_instr(A, Ps0, Ps1), Is) }, head_instr_(As, Ps1, Ps).

get_instr(N-T, Ps, Ps) -->
    { element(Ps, T0-V), T0 == T }, !,
    [get(variable(V),x(N))]. % value?
get_instr(N-T, Ps, [T-x(I)|Ps]) -->
    { var(T) }, !,
    [get(variable(x(I)),x(N))].
get_instr(N-T, Ps, Ps) -->
    { atomic(T) }, !,
    [get(constant(T),x(N))].
get_instr(N-T, Ps0, [T-x(N)|Ps]) -->
    { compound(T) }, !,
    { functor(T, A, M), T =.. [A|As], pi_structure(A/M, S) },
    [get(S,x(N))],
    foldl_(unify_instr, As, Ps0-[], Ps1-Ts),
    foldl_(get_str, Ts, Ps1, Ps).


get_str(T, Ps, Ps) -->
    { var(T) }, !.
get_str(T, Ps, Ps) -->
    { atomic(T) }, !.
get_str(T, Ps0, Ps) -->
    { compound(T) }, !,
    { element(Ps0, T0-V), T0 == T, ! },
    { functor(T, A, M), T =.. [A|As], pi_structure(A/M, S) },
    [get(S,V)],
    foldl_(unify_instr, As, Ps0-[], Ps1-Ts),
    foldl_(get_str, Ts, Ps1, Ps).

unify_instr(T, Ps-Ts, Ps-Ts) -->
    { element(Ps, T0-V), T0 == T }, !,
    [unify(variable(V))].
unify_instr(T, Ps-Ts, [T-x(I)|Ps]-Ts) -->
    { var(T) }, !,
    [unify(variable(x(I)))].
unify_instr(T, Ps-Ts, Ps-Ts) -->
    { atomic(T) }, !,
    [unify(constant(T))].
unify_instr(T, Ps-Ts, [T-x(I)|Ps]-[T|Ts]) -->
    { compound(T) }, !,
    [unify(variable(x(I)))].


goals_instr(Ps0, Ps, N0, [], []) --> [].
goals_instr(Ps0, Ps, N0, [G|Gs], [Ys|Yss]) -->
    { length(Ys, N1), '$sub'(N0, N1, N) },
    goal_instr(Ps-N, G),
    goals_instr(Ps0, Ps0, N, Gs, Yss).

goal_instr(Ps-_, c(V)) --> [i([cut(cut(V))])].
goal_instr(Ps-N, g(G)) -->
    [g(Iss,A/M,N)],
    {   functor(G, A, M),
        G =.. [A|As0],
        phrase(foldl_(index_, As0, 0, _), As),
        phrase(goal_instr_(Ps, As), Iss)
        % phrase(goal_instr_(Ps, As), Iss, [[control(call(A/M,N))]])
    }.

goal_instr_(Ps, []) --> [].
goal_instr_(Ps, [A|As]) -->
    [Is], { phrase(put_instr(A, Ps, _), Is) }, goal_instr_(Ps, As).

put_instr(N-T, Ps, Ps) -->
    { element(Ps, T0-V), T0 == T }, !,
    [put(variable(V),x(N))]. % value?
put_instr(N-T, Ps, [T-x(I)|Ps]) -->
    { var(T) }, !,
    [put(variable(x(I)),x(N))].
put_instr(N-T, Ps, Ps) -->
    { atomic(T) }, !,
    [put(constant(T),x(N))].
put_instr(N-T, Ps0, [T-x(N)|Ps]) -->
    { compound(T) }, !,
    { functor(T, A, M), T =.. [A|Ts], pi_structure(A/M, S) },
    foldl_(put_str, Ts, Ps0, Ps1),
    [put(S,x(N))],
    foldl_(set_instr, Ts, Ps1, Ps).

put_str(T, Ps, Ps) -->
    { var(T) }, !.
put_str(T, Ps, Ps) -->
    { atomic(T) }, !.
put_str(T, Ps, Ps) -->
    { compound(T), element(Ps, T0-_), T0 == T }, !.
put_str(T, Ps0, [T-x(I)|Ps]) -->
    { functor(T, A, M), T =.. [A|Ts], pi_structure(A/M, S) },
    foldl_(put_str, Ts, Ps0, Ps1),
    [put(S, x(I))],
    foldl_(set_instr, Ts, Ps1, Ps).

set_instr(T, Ps, Ps) -->
    { element(Ps, T0-V), T0 == T }, !,
    [set(value(V))]. % variable?
set_instr(T, Ps, [T-x(I)|Ps]) -->
    { var(T) }, !,
    [set(variable(x(I)))].
set_instr(T, Ps, Ps) -->
    { atomic(T) }, !,
    [set(constant(T))].
