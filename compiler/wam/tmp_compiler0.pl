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


map_(GR_1, []) --> [].
map_(GR_1, [A|As]) --> call(GR_1, A), map_(GR_1, As).


dedup(Ts) --> dedup_([], Ts).

dedup_(Ts0, []) --> [].
dedup_(Ts0, [T|Ts]) --> { element(Ts0, T0), T0 == T }, !,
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

query(T, Is) :-
    var(T),
    throw(error(instantiation_error,query/2)).
query(Q, Is) :-
    functor(Q, A, N),
    Q =.. [A|As],
    map(args, As, Tss),
    append(Tss, Ts),
    Is = Ts.

args(A, Ts) :-
    phrase(post_order(A), Ts0),
    append(Ts1, [T], Ts0),
    filter(compound, Ts1, Ts2),
    append(Ts2, [T], Ts).

index_(_, []) --> [].
index_(N0, [E|Es]) --> [N0-E], { '$add'(N0, 1, N) }, index_(N, Es).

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

query_instr(Q, Is) :-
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

    get_constraints(Is, Gs1),
    put_constraints(Is, Gs2),
    append([Gs0,Gs1,Gs2], Gs),
    map(call, Gs),
    writeq([Gs0,Gs1,Gs2]), nl,
    between(0, N0, N),
    \+ \+ map(label(Gs, between(0,N)), Xs), !,
    map(label(Gs, between(0,N)), Xs).


label(Gs, G_1, x(N)) :-
    call(G_1, N),
    map(call, Gs).

% Goal constraints.
put_constraints(Is, Gs) :-
    element(Is, I),
    element([control(call(_/M,_)),control(execute(_/M))], I0), !,
    put_constraints_(M, Is, Gs).
put_constraints(_, []).

put_constraints_(M, [], []).
put_constraints_(M, [put(_,x(N))|Is], [map(\==(x(N)),Xs)|Gs]) :-
    N @< M,
    \+ (element(Is, put(_,A)), A == x(N)), !,
    phrase(map_(rw_, Is), Us0),
    filter(copy_term(w(x(_))), Us0, Us),
    map(arg(1), Us, Xs),
    put_constraints_(M, Is, Gs).
put_constraints_(M, [_|Is], Gs) :-
    put_constraints_(M, Is, Gs).

% Head constraints.
get_constraints([], []).
get_constraints(Is0, Gs) :-
    reverse(Is0, Is),
    get_constraints_([], Is, Gs).

get_constraints_(As, [], []).
get_constraints_(As, [get(_,A)|Is], [map(\==(A),Xs)|Gs]) :-
    A = x(_),
    map(\==(A), As), !,
    phrase(map_(rw_, Is), Us0),
    filter(copy_term(w(x(_))), Us0, Us),
    map(arg(1), Us, Xs),
    map(\==(A), Xs),
    % filter(\==(A), Xs0, Xs),
    get_constraints_([A|As], Is, Gs).
get_constraints_(As, [_|Is], Gs) :-
    get_constraints_(As, Is, Gs).

arg_constraint([], []).
arg_constraint([I|Is], [G|Gs]) :-
    arg_constraint_(Is, I, G),
    arg_constraint(Is, Gs).

arg_constraint_(Is, put(_,A), map(\==(A),Xs)) :-
    ground(A), !,
    phrase(ac_variables(Is), Vs),
    filter(copy_term(x(_)), Vs, Xs0),
    phrase(dedup(Xs0), Xs).
arg_constraint_(_, _, true).

ac_variables([]) --> [].
ac_variables([I|Is]) --> ac_variables_(I), ac_variables(Is).

% Put
ac_variables_(put(variable(V),A)) --> [V,A].
ac_variables_(put(value(_),A)) --> [A].
ac_variables_(put(unsafe_value(_),A)) --> [A].
ac_variables_(put(structure(_),X)) --> [X].
ac_variables_(put(list,X)) --> [X].
ac_variables_(put(constant(_),A)) --> [A].
% Get
ac_variables_(get(_,_)) --> [].
% Set
ac_variables_(set(variable(V))) --> [V].
ac_variables_(set(value(_))) --> [].
ac_variables_(set(local_value(_))) --> [].
ac_variables_(unify(_)) --> [].
% Control
ac_variables_(control(_)) --> [].
% Choice
ac_variables_(choice(_)) --> [].
% Indexing
ac_variables_(indexing(_)) --> [].
% Cut
ac_variables_(cut(_)) --> [].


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


void_pass(Is0, Is) :-
    term_singletons(Is0, Js),
    phrase(void_pass(Js, Is0), Is).

void_pass(Js, []) --> [].
void_pass(Js, [I|Is]) --> void_pass_(Js, Is, I).

void_pass_(Js, [], I) --> [I].
void_pass_(Js, [I1|Is], I0) -->
    void_step_(Js, I1, I0, I),
    void_pass_(Js, Is, I).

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


local_pass(Iss, Yss) -->
    local_pass(Iss, Yss, []).

local_pass([], [], _) --> [].
local_pass([Is0|Iss0], [Ys|Yss], Ps0) -->
    { phrase(local_pass(Is0, Ys, Ps0, Ps), Is) },
    [Is],
    local_pass(Iss0, Yss, Ps).

local_pass([], _, Ps, Ps) --> [].
local_pass([I|Is], Ys, Ps0, Ps) -->
    local_step_(I, Ys, Ps0, Ps1),
    local_pass(Is, Ys, Ps1, Ps).

local_step_(put(variable(y(N)),A), Ys, Ps0, [y(N)-heap|Ps]) -->
    {   element(Ys, Y0), Y0 == y(N),
        select(Y-stack(false), Ps0, Ps), Y == Y0
    }, !,
    [put(unsafe_value(Y),A)].
local_step_(put(S,X), Ys, Ps, [X-heap|Ps]) -->
    { element([structure(_),list], S) }, !,
    [put(S,X)].
local_step_(put(variable(V),A), Ys, Ps, Ps) -->
    { element(Ps, V0-_), V0 == V }, !,
    [put(value(V),A)].
local_step_(put(variable(x(N)),A), Ys, Ps, [x(N)-heap|Ps]) -->
    !,
    [put(variable(x(N)),A)].
local_step_(put(variable(y(N)),A), Ys, Ps, [y(N)-stack(false)|Ps]) -->
    !,
    [put(variable(y(N)),A)].
local_step_(get(variable(V),A), Ys, Ps, Ps) -->
    { element(Ps, V0-_), V0 == V }, !,
    [get(value(V),A)].
local_step_(get(variable(V),A), Ys, Ps, [V-stack(true)|Ps]) -->
    !,
    [get(variable(V),A)].
local_step_(set(variable(V)), Ys, Ps, Ps) -->
    { element(Ps, V0-S), V0 == V, local_storage(S, V, Value) }, !,
    [set(Value)].
local_step_(set(variable(V)), Ys, Ps, [V-heap|Ps]) -->
    !,
    [set(variable(V))].
local_step_(unify(variable(V)), Ys, Ps, Ps) -->
    { element(Ps, V0-S), V0 == V, local_storage(S, V, Value) }, !,
    [unify(Value)].
local_step_(unify(variable(V)), Ys, Ps, [V-heap|Ps]) -->
    !,
    [unify(variable(V))].
local_step_(I, Ys, Ps, Ps) --> [I].

local_storage(heap, V, value(V)).
local_storage(stack(_), V, local_value(V)).

last_call_optimization(Is0, Is) :-
    append(Is1, [control(call(PI,_)),control(proceed)], Is0), !,
    append(Is1, [control(execute(PI))], Is).
last_call_optimization(Is0, Is) :-
    append(
        Is1, [control(call(PI,_)),control(deallocate),control(proceed)], Is0
    ), !,
    append(Is1, [control(deallocate),control(execute(PI))], Is).
last_call_optimization(Is, Is).


deduplicate_cut([]) --> [].
deduplicate_cut([!,!|Gs]) --> !, deduplicate_cut([!|Gs]).
deduplicate_cut([G|Gs]) --> [G], deduplicate_cut(Gs).

ys_(_, []) --> [].
ys_(N0, [T|Ts]) --> [T-y(N0)], { succ(N0, N) }, ys_(N, Ts).

ys(Ts, Ys) :-
    phrase(ys_(0, Ts), Ys).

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



fact_instr_(T, [[]]) -->
    { phrase(head_instr_(T, [], _), Is, [control(proceed)]) },
    [Is].

rule_instr_((H:-B), Yss) -->
    {   phrase(unfold_and_(B), Gs0),
        \+ \+ map(=.., [H|Gs0], _),
        phrase(deduplicate_cut(Gs0), Gs1)
    },
    {   phrase(cut_instr(neck, _, Gs1, Gs), Is1),
        map(goal_variables, Gs, Vss0),
        once(element([Vss0,[[]]], [Vs0|Vss])),
        term_variables(H+Vs0, Vs1),
        permanent([Vs1|Vss], Ys0, Yss0),
        % phrase(ys_(0, Ys0), Ys),
        ys(Ys0, Ys),
        map(map(ys(Ys)), Yss0, Yss),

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

query_instr_((?-B), Yss) -->
    {   phrase(unfold_and_(B), Gs0),
        \+ \+ map(=.., Gs0, _),
        phrase(deduplicate_cut(Gs0), Gs1)
    },
    {   phrase(cut_instr(neck, _, Gs1, Gs), Is1),
        map(goal_variables, Gs, Vss),
        permanent(Vss, Ys0, Yss0),
        % phrase(ys_(0, Ys0), Ys),
        ys(Ys0, Ys),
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


head_instr_(T, Ys, Vs) -->
    get_instr(T, Ys, Vs).

body_instr([], Vs, Ys, Yss) --> [[]].
body_instr([G|Gs], Vs, Ys, [Ys0|Yss]) -->
    { length(Ys, N0), length(Ys0, N1), '$sub'(N0, N1, N) },
    { phrase(goal_instr(Vs, G, N0), Is) },
    [Is],
    goals_instr(Ys, Gs, N, Yss).

cut_instr(neck, _, [!|Gs], Gs) --> !, [cut(neck)].
cut_instr(neck, _, Gs, Gs) --> [].
cut_instr(get, Ys, Gs, Gs) -->
    { element(Ys, T-V), T == ! }, !,
    [cut(get(V))].
cut_instr(get, Ys, Gs, Gs) --> [].
cut_instr(cut, Ys, [!|Gs], Gs) -->
    { element(Ys, T-V), T == ! }, !,
    [cut(cut(V))].


allocate_instr([], _) --> [].
allocate_instr([_|Gs], Ys) --> allocate_instr_(Gs, Ys).

allocate_instr_([], _) --> [].
allocate_instr_([_|_], Ys) --> { length(Ys, N) }, [control(allocate(N))].

deallocate_instr([]) --> [].
deallocate_instr([_|Gs]) --> deallocate_instr_(Gs).

deallocate_instr_([]) --> [].
deallocate_instr_([_|_]) --> [control(deallocate)].


% goals_instr(Ys, Gs, Yss) --> { length(Ys, N) }, goals_instr(Ys, Gs, N, Yss).

goals_instr(Ys, [], _, []) --> [].
goals_instr(Ys, [G|Gs0], N0, [Ys0|Yss]) -->
    { phrase(cut_instr(cut, Ys, [G|Gs0], Gs), Is) }, !,
    [Is],
    { length(Ys0, N1), '$sub'(N0, N1, N) },
    goals_instr(Ys, Gs, N, Yss).
goals_instr(Ys, [G|Gs], N0, [Ys0|Yss]) -->
    { length(Ys0, N1), '$sub'(N0, N1, N) },
    { phrase(goal_instr(Ys, G, N), Is) },
    [Is],
    goals_instr(Ys, Gs, N, Yss).

goal_instr(Ps, T, N) -->
    { functor(T, A, M) },
    put_instr(Ps, T),
    [control(call(A/M, N))].


pi_structure(('.')/2, list) :- !.
pi_structure(PI, structure(PI)).

get_instr(T, Ps0, Ps) -->
    { T =.. [_|As0], phrase(index_(0, As0), As) },
    get_arg(As, Ps0, Ps).

get_arg([], Ps, Ps) --> [].
get_arg([N-T|Ts], Ps0, Ps) -->
    { element(Ps0, T0-V), T0 == T }, !,
    [get(variable(V),x(N))],
    get_arg(Ts, Ps0, Ps).
get_arg([N-T|Ts], Ps0, Ps) -->
    { var(T) }, !,
    [get(variable(x(I)),x(N))],
    get_arg(Ts, [T-x(I)|Ps0], Ps).
get_arg([N-T|Ts], Ps0, Ps) -->
    { atomic(T) }, !,
    [get(constant(T), x(N))],
    get_arg(Ts, Ps0, Ps).
    % get_arg(Ts, [T-x(N)|Ps0], Ps).
get_arg([N-T|Ts], Ps0, Ps) -->
    { compound(T) }, !,
    { functor(T, A, M), T =.. [A|As], pi_structure(A/M, S) },
    [get(S,x(N))],
    unify_instr(As, Ts0, Ps0, Ps1),
    get_str(Ts0, Ps1, Ps2),
    get_arg(Ts, [T-x(N)|Ps2], Ps).

get_str([], Ps, Ps) --> [].
get_str([T|Ts], Ps0, Ps) -->
    { var(T) }, !,
    get_str(Ts, Ps0, Ps).
get_str([T|Ts], Ps0, Ps) -->
    { atomic(T) }, !,
    get_str(Ts, Ps0, Ps).
get_str([T|Ts], Ps0, Ps) -->
    { compound(T) }, !,
    { element(Ps0, T0-V), T0 == T, ! },
    { functor(T, A, M), T =.. [A|As], pi_structure(A/M, S) },
    [get(S,V)],
    unify_instr(As, Ts0, Ps0, Ps1),
    get_str(Ts0, Ps1, Ps2),
    get_str(Ts, Ps2, Ps).

unify_instr([], [], Ps, Ps) --> [].
unify_instr([T|Ts], Us, Ps0, Ps) -->
    { element(Ps0, T0-V), T0 == T }, !,
    [unify(variable(V))],
    unify_instr(Ts, Us, Ps0, Ps).
unify_instr([T|Ts], Us, Ps0, Ps) -->
    { var(T) }, !,
    [unify(variable(x(I)))],
    unify_instr(Ts, Us, [T-x(I)|Ps0], Ps).
unify_instr([T|Ts], Us, Ps0, Ps) -->
    { atomic(T) }, !,
    [unify(constant(T))],
    unify_instr(Ts, Us, Ps0, Ps).
unify_instr([T|Ts], [T|Us], Ps0, Ps) -->
    { compound(T) }, !,
    [unify(variable(x(I)))],
    unify_instr(Ts, Us, [T-x(I)|Ps0], Ps).


put_instr(Ps, T) -->
    { T =.. [_|As0], phrase(index_(0, As0), As) },
    put_arg(As, Ps, _).

put_arg([], Ps, Ps) --> [].
put_arg([N-T|Ts], Ps0, Ps) -->
    { element(Ps0, T0-V), T0 == T }, !,
    [put(variable(V),x(N))],
    put_arg(Ts, Ps0, Ps).
put_arg([N-T|Ts], Ps0, Ps) -->
    { var(T) }, !,
    [put(variable(x(I)),x(N))],
    put_arg(Ts, [T-x(I)|Ps0], Ps).
put_arg([N-T|Ts], Ps0, Ps) -->
    { atomic(T) }, !,
    [put(constant(T),x(N))],
    put_arg(Ts, Ps0, Ps).
    % put_arg(Ts, [T-x(N)|Ps0], Ps).
put_arg([N-T|Ts], Ps0, Ps) -->
    { compound(T) }, !,
    { functor(T, A, M), T =.. [A|Ts0], pi_structure(A/M, S) },
    put_str(Ts0, Ps0, Ps1),
    [put(S,x(N))],
    set_instr(Ts0, Ps1, Ps2),
    put_arg(Ts, [T-x(N)|Ps2], Ps).

put_str([], Ps, Ps) --> [].
put_str([T|Ts], Ps0, Ps) -->
    { var(T) }, !,
    put_str(Ts, Ps0, Ps).
put_str([T|Ts], Ps0, Ps) -->
    { atomic(T) }, !,
    put_str(Ts, Ps0, Ps).
put_str([T|Ts], Ps0, Ps) -->
    { compound(T), element(Ps0, T0-_), T0 == T }, !,
    put_str(Ts, Ps0, Ps).
put_str([T|Ts], Ps0, Ps) -->
    { compound(T) }, !,
    { functor(T, A, M), T =.. [A|Ts0], pi_structure(A/M, S) },
    put_str(Ts0, Ps0, Ps1),
    [put(S, x(I))],
    set_instr(Ts0, Ps1, Ps2),
    put_str(Ts, [T-x(I)|Ps2], Ps).

set_instr([], Ps, Ps) --> [].
set_instr([T|Ts], Ps0, Ps) -->
    { element(Ps0, T0-V), T0 == T }, !,
    [set(variable(V))],
    set_instr(Ts, Ps0, Ps).
set_instr([T|Ts], Ps0, Ps) -->
    { var(T) }, !,
    [set(variable(x(I)))],
    set_instr(Ts, [T-x(I)|Ps0], Ps).
set_instr([T|Ts], Ps0, Ps) -->
    { atomic(T) }, !,
    [set(constant(T))],
    set_instr(Ts, Ps0, Ps).
% set_instr([T|Ts], Ps0, Ps) -->
%     { compound(T) }, !,
%     { throw(error(unknown(T),set_instr//3)) }.
