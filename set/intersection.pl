:- use_module(library(debug)).
:- use_module(library(dif)).
:- use_module(library(reif)).
:- use_module(library(lists)).

% /* Way harder than `intersection/3`.
union(As, Bs, Cs) :-
    all_dif(As), % Set.
    all_dif(Bs), % Set.
    append(As, Bs, Zs),
    unique_(Zs, Cs0),
    permutation(Cs0, Cs).
    % all_eq(Zs),
    % unique(Zs, Cs).
% */

unique_([], []).
unique_([T|As], [T|Ts]) :-
    % select(T, [A0|As0], As),
    subseq(As, Bs, Cs),
    maplist(=(T), Cs),
    maplist(dif(T), Bs),
    unique_(Bs, Ts).

unique([], []).
unique([T|Ts], [T|As]) :-
    maplist(dif(T), Ts), !,
    unique(Ts, As).
unique([_|Ts], As) :-
    unique(Ts, As).

all_eq([]).
all_eq([A|As]) :-
    % subset(As, Bs, Cs),
    subseq(As, Bs, Cs),
    maplist(=(A), Cs),
    maplist(dif(A), Bs),
    all_eq(Bs).

all_eq([], []).
all_eq([T|As], [T|Ts]) :-
    % subset(As, Bs, Cs),
    subseq(As, Bs, Cs),
    maplist(=(T), Cs),
    maplist(dif(T), Bs),
    all_eq(Bs, Ts).

all_dif([]).
all_dif([A|As]) :-
    maplist(dif(A), As),
    all_dif(As).

union_(Ts, [], [], []).
union_(Ts, [T|As], Bs, Cs) :-
    if_(memberd_t(T, Ts),
        union_(Ts, As, Bs, Cs),
        (Cs = [T|Cs0], union_([T|Ts], As, Bs, Cs0))
    ).
union_(Ts, As, [T|Bs], Cs) :-
    if_(memberd_t(T, Ts),
        union_(Ts, As, Bs, Cs),
        (Cs = [T|Cs0], union_([T|Ts], As, Bs, Cs0))
    ).

intersection(As0, Bs0, Cs) :-
    all_dif(As0), % Set.
    all_dif(Bs0), % Set.
    subset(As0, As, Cs),
    subset(Bs0, Bs, Cs),
    all_dif(Cs), % Set.
    % permutation(As0, As1),
    % permutation(Bs0, Bs1),
    % subseq(As1, As, Cs),
    % subseq(Bs1, Bs, Cs),
    all_dif(As, Bs).

bad(As0, Bs0, Cs) :-
    permutation(As0, As1),
    permutation(Bs0, Bs1),
    subseq(As1, As, Cs),
    subseq(Bs1, Bs, Cs),
    all_dif(As, Bs).

all_dif([], _).
all_dif([A|As], Bs) :-
    maplist(dif(A), Bs),
    all_dif(As, Bs).

ordered([]).
ordered([A|As]) :-
    ordered_(As, A).

ordered_([], _).
ordered_([A|As], A0) :-
    less(A0, A),
    ordered_(As, A).

less(T, _) :-
    var(T), !.
less(_, T) :-
    var(T), !.
less(T0, T) :-
    T0 @=< T, !.
less(T0, T) :-
    functor(T0, A0, N0),
    functor(T, A, N),
    (   N0 @< N ->
        true
    ;   N0 == N,
        (   A0 @< A ->
            true
        ;   A0 == A,
            T0 =.. [A0|Ts0],
            T =.. [A|Ts],
            maplist(less, Ts0, Ts)
        )
    ).

permutation(As0, As) :-
    same_length(As0, As),
    permutation_(As0, As).

permutation_([], []).
permutation_(As0, [A|As]) :-
    select(A, As0, As1),
    permutation_(As1, As).

subseq([], [], []).
subseq([A|As], Bs, [A|Cs]) :-
    subseq(As, Bs, Cs).
subseq([A|As], [A|Bs], Cs) :-
    subseq(As, Bs, Cs).

subset([], [], []).
subset([A0|As0], Bs, Cs) :-
    select(A, [A0|As0], As),
    subset_(A, As, Bs, Cs).

subset_(A, As, Bs, [A|Cs]) :-
    subset(As, Bs, Cs).
subset_(A, As, [A|Bs], Cs) :-
    subset(As, Bs, Cs).
