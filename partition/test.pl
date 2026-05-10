#!/usr/bin/swipl -f

:- set_prolog_flag(verbose, silent).

%:- initialization main.

is_partition(Ls, N) :-
    N #> 0,
    is_increasing_order(Ls),
    Ls ins 1..N,
    sum(Ls, #=, N),

is_increasing_order([]) :- true.
is_increasing_order([_]).
% is_increasing_order([A0, A1]) :- A0 #=< A1.
% is_increasing_order([A0, A1|As]) :-
%     A0 #=< A1,
%     is_increasing_order([A1|As]).

% Finite version.
finite(M, N, Ls) :-
    M in 0..sup,
    N in 0..sup,
    M #=< N,
    % labeling([], [M]),
    % label([M]),
    length(Ls, M),
    Ls ins 1..sup,
    sum(Ls, #=, N),
    %labeling([], Ls),
    %portray_clause(Ls),
    true.

goal :-
    N #= 5,
    N1 in 1..N,
    labeling([], [N1]),
    % label([N1]),
    length(Ls, N1),
    Ls ins 1..sup,
    sum(Ls, #=, N),
    %label(Ls).
    labeling([], Ls),
    portray_clause(Ls),
    true.
