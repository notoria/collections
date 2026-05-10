:- library("dcg").
:- library("list").


%/*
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

%*/


sequence([]) --> [].
sequence([E|Es]) --> [E], sequence(Es).

% foldl(phrase, GRs, S0, S)
% foldl(foldl(G_3), Ess, S0, S)
%?- map(=(succ), G_2s), foldl(call, G_2s, 0, N).

foldl(GR__3, [], S, S) --> [].
foldl(GR__3, [E|Es], S0, S) --> call(GR__3, E, S0, S1), foldl(GR__3, Es, S1, S).

map(GR__1, []) --> [].
map(GR__1, [E|Es]) --> call(GR__1, E), map(GR__1, Es).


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


filter(G_1, [], []).
filter(G_1, [A|As0], As) :-
    call(G_1, A), !,
    As = [A|As1],
    filter(G_1, As0, As1).
filter(G_1, [_|As0], As1) :-
    filter(G_1, As0, As1).


index_(E, N0, N) --> [N0-E], { succ(N0, N) }.

unfold_and_(G) --> { \+ subsumes_term((_,_), G) }, !, [G].
unfold_and_((G0, G)) --> unfold_and_(G0), unfold_and_(G).


deduplicate_cut([]) --> [].
deduplicate_cut([!,!|Gs]) --> !, deduplicate_cut([!|Gs]).
deduplicate_cut([G|Gs]) --> [G], deduplicate_cut(Gs).


xs_(T, N0, N) --> [T-x(N0)], { succ(N0, N) }.
ys_(T, N0, N) --> [T-y(N0)], { succ(N0, N) }.

% ys_(N0, N) --> [y(N0)], { succ(N0, N) }.

ys_(y(N0), N0, N) :-
    succ(N0, N).

ys(Ys, T, Y) :-
    list_element(Ys, T0-Y),
    T0 == T, !.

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
constraint(cut(get(V))) --> [put(V)].
constraint(cut(set(V))) --> [get(V)].


pi_structure(('.')/2, list) :- !.
pi_structure(PI, structure(PI)).


register(Ys, T, x(_), V) :-
    list_element(Ys, T0-Y),
    T0 == T, !,
    V = Y.
register(Ys, T, x(_), x(_)).


goal_instr(Ys, T, Ps0, Ps) -->
    { T =.. [_|Ts0], phrase(foldl(index_, Ts0, 0, _), Ts) },
    foldl(put_arg(Ys), Ts, Ps0, Ps).

put_arg(Ys, N-T, Ps, Ps) -->
    { list_element(Ps, T0-V), T0 == T }, !,
    [put(variable(V),x(N))].
put_arg(Ys, N-T, Ps, [T-V|Ps]) -->
    { variable(T), register(Ys, T, _, V) }, !,
    [put(variable(V),x(N))].
put_arg(Ys, _-T, Ps, Ps) -->
    { atomic(T) }, !,
    [put(constant(T),x(N))].
put_arg(Ys, N-T, Ps0, [T-V|Ps]) -->
    { compound(T) }, !,
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S),
        register(Ys, T, x(N), V),
        phrase(post_order(T), Ts0),
        once(list_append(Ts, [T], Ts0))
    },
    foldl(put_str(Ys), Ts, Ps0, Ps1),
    [put(S,x(N))],
    foldl(set_instr(Ys), As, Ps1, Ps),
    [get(variable(V),x(N))].

put_str(Ys, T, Ps, Ps) -->
    { variable(T) }, !.
put_str(Ys, T, Ps, Ps) -->
    { atomic(T) }, !.
put_str(Ys, T, Ps, Ps) -->
    { list_element(Ps, T0-V), T0 == T }, !.
put_str(Ys, T, Ps0, [T-V|Ps]) -->
    { compound(T) }, !,
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S),
        register(Ys, T, V0, V)
    },
    [put(S,V0)],
    foldl(set_instr(Ys), As, Ps0, Ps),
    [get(variable(V),V0)].

set_instr(Ys, T, Ps, Ps) -->
    { list_element(Ps, T0-V), T0 == T }, !,
    [set(variable(V))].
set_instr(Ys, T, Ps, [T-V|Ps]) -->
    { variable(T), register(Ys, T, _, V) }, !,
    [set(variable(V))].
set_instr(Ys, T, Ps, Ps) -->
    { atomic(T) }, !,
    [set(constant(T))].
set_instr(Ys, T, Ps, _) -->
    { compound(T) }, !,
    { throw(error(unknown(T),set_instr//4)) }.


head_instr(Ys, T, Ps0, Ps) -->
    { T =.. [_|Ts0], phrase(foldl(index_, Ts0, 0, _), Ts) },
    foldl(get_arg(Ys), Ts, []-Ps0, _-Ps).

get_arg(Ys, N-T, Us-Ps, Us-Ps) -->
    { list_element(Ps, T0-V), T0 == T }, !,
    [get(variable(V),x(N))].
get_arg(Ys, N-T, Us-Ps, Us-[T-V|Ps]) -->
    { variable(T), register(Ys, T, _, V) }, !,
    [get(variable(V),x(N))].
get_arg(Ys, _-T, Us-Ps, Us-Ps) -->
    { atomic(T) }, !,
    [get(constant(T),x(N))].
get_arg(Ys, N-T, Us0-Ps0, [T|Us]-[T-V|Ps]) -->
    { compound(T) }, !,
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S),
        register(Ys, T, x(N), V),
        phrase(pre_order(T), [T|Ts])
    },
    [get(variable(V),x(N))],
    [get(S,x(N))],
    foldl(unify_instr(Ys), As, Ps0, Ps1),
    foldl(get_str(Ys), Ts, Us0-Ps1, Us-Ps).

get_str(Ys, T, Us-Ps, Us-Ps) -->
    { variable(T) }, !.
get_str(Ys, T, Us-Ps, Us-Ps) -->
    { atomic(T) }, !.
get_str(Ys, T, Us-Ps, Us-Ps) -->
    { list_element(Us, T0), T0 == T }, !.
get_str(Ys, T, Us-Ps0, [T|Us]-[T-V|Ps]) -->
    { compound(T) }, !,
    {   functor(T, A, M),
        T =.. [A|As],
        pi_structure(A/M, S),
        list_select(T0-V0, Ps0, Ps1),
        T0 == T, !,
        register(Ys, T, V0, V)
    },
    [get(variable(V),V0)],
    [get(S,V0)],
    foldl(unify_instr(Ys), As, Ps1, Ps).

unify_instr(Ys, T, Ps, Ps) -->
    { list_element(Ps, T0-V), T0 == T }, !,
    [unify(variable(V))].
unify_instr(Ys, T, Ps, [T-V|Ps]) -->
    { variable(T), register(Ys, T, _, V) }, !,
    [unify(variable(V))].
unify_instr(Ys, T, Ps, Ps) -->
    { atomic(T) }, !,
    [unify(constant(T))].
unify_instr(Ys, T, Ps, [T-x(N)|Ps]) -->
    { compound(T) }, !,
    [unify(variable(x(N)))].
