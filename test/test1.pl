% :- use_module(library(dif)).
% :- use_module(library(format)).
% :- use_module(library(lists)).

% :- set_prolog_flag(occurs_check, true).

% bad: ?- dif(A, B), C=[D|D], A=[D|E], B=[C|D], D=[E|E].

runner :-
    length(As0, N),
    writeq(N), nl,
    N @> 4,
    maplist(template, As0),
    term_variables(As0, Vs),
    call_nth(alleq(Vs), Count),
    % Count >= 555708416,
    Count >= 587493376,
    % Count >= 4*2^27,
    % (Count mod 2^27 =:= 0 -> writeq(user_error, N:Count), nl(user_error) ; true),
    % Count >= 3*2^27,
    % Count >= 4*2^27,
    % (Count mod 2^27 =:= 0 -> writeq(user_error, N:Count), nl(user_error) ; true),
    (Count mod 2^10 =:= 0 -> writeq(user_error, N:Count), nl(user_error) ; true),
    \+ \+ (
        maplist(call, As0),
        acyclic_term(As0)
        % ,(   member(T0, As0, As1),
        %     member(T1, As1),
        %     subsumes_term(T0, T1),
        %     subsumes_term(T1, T0), !,
        %     false
        % ;   true
        % )
    ),
    % phrase((..., [A=_], ..., [B=_], ...), As0),
    member(A=_, As0, As1),
    member(B=_, As1),
    % call_nth(take(As0, A=_, B=_), Count1),
    % writeq(user_error, N:Count:Count1), nl(user_error),
    A \== B,
    \+ \+ (
        maplist(call, As0),
        A \== B
        ,(   A = B ->
            acyclic_term(As0)
        ;   true
        )
    ),
    permutation([dif(A, B)|As0], As),
    portray_clause(As),
    \+ maplist(call, As),
    portray_clause(user_error, As),
    false.

template(_=[_|_]).

take(As0, A, B) :-
    member(A, As0, As1),
    member(B, As1).

member(A, [A|As], As).
member(A, [_|As0], As) :-
    member(A, As0, As).

alleq([]).
alleq([A|As]) :-
    split_eq(A, As, Cs),
    % split(As, Bs, Cs),
    % maplist(=(A), Bs),
    alleq(Cs).

split([], [], []).
split([A|As], [A|Bs], Cs) :-
    split(As, Bs, Cs).
split([A|As], Bs, [A|Cs]) :-
    split(As, Bs, Cs).

split_eq(_, [], []).
split_eq(Z, [Z|As], Bs) :-
    split_eq(Z, As, Bs).
split_eq(Z, [A|As], [A|Bs]) :-
    split_eq(Z, As, Bs).
